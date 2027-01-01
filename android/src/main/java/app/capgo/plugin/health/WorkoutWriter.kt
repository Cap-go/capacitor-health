package app.capgo.plugin.health

import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.os.RemoteException
import android.util.Log
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ActiveCaloriesBurnedRecord
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.ExerciseRoute
import androidx.health.connect.client.records.ExerciseSegment
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.metadata.DataOrigin
import androidx.health.connect.client.records.metadata.Device
import androidx.health.connect.client.records.metadata.Metadata
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import androidx.health.connect.client.units.Energy
import androidx.health.connect.client.units.Length
import com.getcapacitor.JSArray
import com.getcapacitor.JSObject
import java.time.Duration
import java.time.Instant
import java.time.OffsetDateTime
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.format.DateTimeParseException
import kotlin.math.roundToLong
import kotlin.reflect.KClass
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import org.json.JSONArray
import org.json.JSONObject

/**
 * Writes a complete workout to Health Connect for `saveWorkout`.
 *
 * One [ExerciseSessionRecord] (with the optional route and pause segments) plus the optional
 * distance, active-energy and heart-rate records are inserted in a single `insertRecords` call,
 * so the save is atomic. Steps are never written.
 *
 * Idempotency: when the caller passes a `clientRecordId`, the session uses it and the derived
 * records use `<id>:distance`, `<id>:energy` and `<id>:hr`. Every save gets a higher
 * `clientRecordVersion` than the previous one ([nextRecordVersion]), so a retry replaces the earlier
 * copy instead of duplicating it, and derived records the new save leaves out are deleted.
 */
class WorkoutWriter {

    /** Validated `saveWorkout` options, built by [parse]. */
    class WorkoutInput internal constructor(
        val exerciseType: Int,
        val startTime: Instant,
        val endTime: Instant,
        val clientRecordId: String?,
        val title: String?,
        val totalDistanceMeters: Double?,
        val totalEnergyKilocalories: Double?,
        val heartRateSamples: List<HeartRateRecord.Sample>,
        val route: List<ExerciseRoute.Location>,
        val pauses: List<ExerciseSegment>,
        val manualEntry: Boolean,
        val droppedHeartRateSamples: Int,
        val droppedRouteLocations: Int,
    )

    /**
     * Validates the `saveWorkout` options.
     *
     * Invalid values are rejected with an [IllegalArgumentException] that names the field and the
     * reason. Heart-rate readings and route locations outside the workout window
     * (`startDate` inclusive, `endDate` exclusive, which is what Health Connect enforces for routes)
     * are dropped and counted instead: device clocks and GPS fix times routinely land a moment
     * outside the session, and failing the whole workout for that would lose it. Route locations
     * in the same millisecond as an earlier one are dropped too, since Health Connect stores route
     * times in milliseconds and requires them to strictly increase.
     */
    fun parse(options: JSONObject): WorkoutInput {
        val workoutType = requiredString(options, "workoutType", "workoutType")
        val exerciseType = WorkoutType.fromString(workoutType)
            ?: throw IllegalArgumentException("Unsupported workoutType: $workoutType")

        val startTime = requiredInstant(options, "startDate", "startDate")
        val endTime = requiredInstant(options, "endDate", "endDate")
        if (!endTime.isAfter(startTime)) {
            throw IllegalArgumentException("endDate must be after startDate")
        }
        val isInWorkout = { time: Instant -> !time.isBefore(startTime) && time.isBefore(endTime) }

        val clientRecordId = optionalString(options, "clientRecordId", "clientRecordId")
        if (clientRecordId != null) {
            if (clientRecordId.isBlank()) {
                throw IllegalArgumentException("clientRecordId must not be blank")
            }
            if (clientRecordId.contains(':')) {
                throw IllegalArgumentException("clientRecordId must not contain ':'")
            }
            validateClientRecordIdLength(clientRecordId)
        }
        val title = optionalString(options, "title", "title")

        val totalDistanceMeters = optionalNumber(options, "totalDistance", "totalDistance")
        if (totalDistanceMeters != null && (totalDistanceMeters < 0.0 || totalDistanceMeters > MAX_DISTANCE_METERS)) {
            throw IllegalArgumentException("totalDistance must be between 0 and 1000000 meters, got $totalDistanceMeters")
        }

        val totalEnergyKilocalories = optionalNumber(options, "totalEnergyBurned", "totalEnergyBurned")
        if (totalEnergyKilocalories != null && (totalEnergyKilocalories < 0.0 || totalEnergyKilocalories > MAX_ENERGY_KILOCALORIES)) {
            throw IllegalArgumentException("totalEnergyBurned must be between 0 and 1000000 kilocalories, got $totalEnergyKilocalories")
        }

        val manualEntry = when (val recordingMethod = optionalString(options, "recordingMethod", "recordingMethod")) {
            null, "activelyRecorded" -> false
            "manualEntry" -> true
            else -> throw IllegalArgumentException(
                "Unsupported recordingMethod: $recordingMethod. Expected 'activelyRecorded' or 'manualEntry'."
            )
        }

        val heartRateSamples = mutableListOf<HeartRateRecord.Sample>()
        var droppedHeartRateSamples = 0
        optionalArray(options, "heartRateSamples", "heartRateSamples")?.let { array ->
            for (index in 0 until array.length()) {
                val path = "heartRateSamples[$index]"
                val item = requiredObject(array, index, path)
                val time = requiredInstant(item, "date", "$path.date")
                val bpm = requiredNumber(item, "bpm", "$path.bpm")
                if (bpm < MIN_BPM || bpm > MAX_BPM) {
                    throw IllegalArgumentException("$path.bpm must be between 1 and 300, got $bpm")
                }
                if (isInWorkout(time)) {
                    heartRateSamples.add(HeartRateRecord.Sample(time = time, beatsPerMinute = bpm.roundToLong()))
                } else {
                    droppedHeartRateSamples++
                }
            }
        }
        heartRateSamples.sortBy { it.time }

        val locations = mutableListOf<ExerciseRoute.Location>()
        var droppedRouteLocations = 0
        optionalArray(options, "route", "route")?.let { array ->
            for (index in 0 until array.length()) {
                val path = "route[$index]"
                val item = requiredObject(array, index, path)
                val time = requiredInstant(item, "date", "$path.date")
                val latitude = requiredNumber(item, "latitude", "$path.latitude")
                if (latitude < -90.0 || latitude > 90.0) {
                    throw IllegalArgumentException("$path.latitude must be between -90 and 90, got $latitude")
                }
                val longitude = requiredNumber(item, "longitude", "$path.longitude")
                if (longitude < -180.0 || longitude > 180.0) {
                    throw IllegalArgumentException("$path.longitude must be between -180 and 180, got $longitude")
                }
                val altitude = optionalNumber(item, "altitude", "$path.altitude")
                val horizontalAccuracy = optionalNumber(item, "horizontalAccuracy", "$path.horizontalAccuracy")
                if (horizontalAccuracy != null && horizontalAccuracy < 0.0) {
                    throw IllegalArgumentException("$path.horizontalAccuracy must be 0 or more, got $horizontalAccuracy")
                }
                val verticalAccuracy = optionalNumber(item, "verticalAccuracy", "$path.verticalAccuracy")
                if (verticalAccuracy != null && verticalAccuracy < 0.0) {
                    throw IllegalArgumentException("$path.verticalAccuracy must be 0 or more, got $verticalAccuracy")
                }
                if (!isInWorkout(time)) {
                    droppedRouteLocations++
                    continue
                }
                locations.add(
                    ExerciseRoute.Location(
                        time = time,
                        latitude = latitude,
                        longitude = longitude,
                        horizontalAccuracy = horizontalAccuracy?.let { Length.meters(it) },
                        verticalAccuracy = verticalAccuracy?.let { Length.meters(it) },
                        altitude = altitude?.let { Length.meters(it) },
                    )
                )
            }
        }
        // Health Connect stores route times in milliseconds and needs them to strictly increase, so
        // locations are deduplicated per millisecond. sortedBy is stable, so distinctBy keeps the
        // first location given for a millisecond.
        val route = locations.sortedBy { it.time }.distinctBy { it.time.toEpochMilli() }
        droppedRouteLocations += locations.size - route.size

        val pauses = mutableListOf<ExerciseSegment>()
        optionalArray(options, "pauses", "pauses")?.let { array ->
            for (index in 0 until array.length()) {
                val path = "pauses[$index]"
                val item = requiredObject(array, index, path)
                val pauseStart = requiredInstant(item, "startDate", "$path.startDate")
                val pauseEnd = requiredInstant(item, "endDate", "$path.endDate")
                if (!pauseEnd.isAfter(pauseStart)) {
                    throw IllegalArgumentException("$path.endDate must be after $path.startDate")
                }
                if (pauseStart.isBefore(startTime) || pauseEnd.isAfter(endTime)) {
                    throw IllegalArgumentException("$path must lie within the workout (between startDate and endDate)")
                }
                // Pause is a universal segment type in Health Connect: valid for every exercise type.
                pauses.add(
                    ExerciseSegment(
                        startTime = pauseStart,
                        endTime = pauseEnd,
                        segmentType = ExerciseSegment.EXERCISE_SEGMENT_TYPE_PAUSE,
                    )
                )
            }
        }
        pauses.sortBy { it.startTime }
        pauses.zipWithNext().forEach { (previous, next) ->
            if (previous.endTime.isAfter(next.startTime)) {
                throw IllegalArgumentException(
                    "pauses must not overlap: the pause ending at ${previous.endTime} overlaps the one starting at ${next.startTime}"
                )
            }
        }
        // Same rule as iOS, where HealthKit leaves paused time out of the workout: a workout needs some
        // active time to attribute its duration, distance and energy to.
        var coveredUntil = startTime
        for (pause in pauses) {
            if (pause.startTime.isAfter(coveredUntil)) break
            coveredUntil = maxOf(coveredUntil, pause.endTime)
        }
        if (!coveredUntil.isBefore(endTime)) {
            throw IllegalArgumentException(
                "pauses must not cover the whole workout: it needs active time between startDate and endDate"
            )
        }

        return WorkoutInput(
            exerciseType = exerciseType,
            startTime = startTime,
            endTime = endTime,
            clientRecordId = clientRecordId,
            title = title,
            totalDistanceMeters = totalDistanceMeters,
            totalEnergyKilocalories = totalEnergyKilocalories,
            heartRateSamples = heartRateSamples,
            route = route,
            pauses = pauses,
            manualEntry = manualEntry,
            droppedHeartRateSamples = droppedHeartRateSamples,
            droppedRouteLocations = droppedRouteLocations,
        )
    }

    /**
     * Saves [input] in one `insertRecords` call and returns the `saveWorkout` result.
     *
     * Only the exercise write permission is required: without it this throws
     * [SecurityException] and nothing is written. The Health Connect sheet lets the user untick
     * single types, so a missing distance / active-calories / heart-rate permission does not fail
     * the save: that record is left out and reported in `skippedRecords`. A missing route
     * permission likewise only drops the route (`routeSaved: false`).
     *
     * With a `clientRecordId`, the derived records this save does not write (for example a distance
     * the caller no longer sends) are then deleted, for the types the app can write, so a
     * replacement does not keep them from the earlier save.
     */
    suspend fun save(client: HealthConnectClient, input: WorkoutInput, packageName: String): JSObject =
        WRITE_LOCK.withLock { insert(client, input, packageName) }

    private suspend fun insert(client: HealthConnectClient, input: WorkoutInput, packageName: String): JSObject {
        val granted = client.permissionController.getGrantedPermissions()

        if (EXERCISE_WRITE_PERMISSION !in granted) {
            throw SecurityException(
                "Missing Health Connect write permission for workouts. " +
                    "Request write access to 'workouts' with requestAuthorization() first."
            )
        }

        val writeDistance = input.totalDistanceMeters != null && DISTANCE_WRITE_PERMISSION in granted
        val writeEnergy = input.totalEnergyKilocalories != null && ACTIVE_CALORIES_WRITE_PERMISSION in granted
        val writeHeartRate = input.heartRateSamples.isNotEmpty() && HEART_RATE_WRITE_PERMISSION in granted
        val skippedRecords = JSArray().apply {
            if (input.totalDistanceMeters != null && !writeDistance) put("distance")
            if (input.totalEnergyKilocalories != null && !writeEnergy) put("energy")
            if (input.heartRateSamples.isNotEmpty() && !writeHeartRate) put("heartRate")
        }

        val routeSaved = input.route.isNotEmpty() && HealthPermission.PERMISSION_WRITE_EXERCISE_ROUTE in granted
        val version = nextRecordVersion()
        val startZoneOffset = zoneOffset(input.startTime)
        val endZoneOffset = zoneOffset(input.endTime)

        val records = mutableListOf<Record>()
        records.add(
            ExerciseSessionRecord(
                startTime = input.startTime,
                startZoneOffset = startZoneOffset,
                endTime = input.endTime,
                endZoneOffset = endZoneOffset,
                metadata = metadata(input, null, version),
                exerciseType = input.exerciseType,
                title = input.title,
                segments = input.pauses,
                exerciseRoute = if (routeSaved) ExerciseRoute(input.route) else null,
            )
        )
        input.totalDistanceMeters?.takeIf { writeDistance }?.let { meters ->
            records.add(
                DistanceRecord(
                    startTime = input.startTime,
                    startZoneOffset = startZoneOffset,
                    endTime = input.endTime,
                    endZoneOffset = endZoneOffset,
                    distance = Length.meters(meters),
                    metadata = metadata(input, DISTANCE_ID_SUFFIX, version),
                )
            )
        }
        input.totalEnergyKilocalories?.takeIf { writeEnergy }?.let { kilocalories ->
            records.add(
                ActiveCaloriesBurnedRecord(
                    startTime = input.startTime,
                    startZoneOffset = startZoneOffset,
                    endTime = input.endTime,
                    endZoneOffset = endZoneOffset,
                    energy = Energy.kilocalories(kilocalories),
                    metadata = metadata(input, ENERGY_ID_SUFFIX, version),
                )
            )
        }
        if (writeHeartRate) {
            records.add(
                HeartRateRecord(
                    startTime = input.startTime,
                    startZoneOffset = startZoneOffset,
                    endTime = input.endTime,
                    endZoneOffset = endZoneOffset,
                    samples = input.heartRateSamples,
                    metadata = metadata(input, HEART_RATE_ID_SUFFIX, version),
                )
            )
        }

        // Health Connect returns the ids in the order of the inserted records: the session is first.
        val response = client.insertRecords(records)
        val platformId = response.recordIdsList.firstOrNull()
            ?: throw IllegalStateException("Health Connect did not return an id for the saved workout.")

        input.clientRecordId?.let { id ->
            val written = setOfNotNull(
                DistanceRecord::class.takeIf { writeDistance },
                ActiveCaloriesBurnedRecord::class.takeIf { writeEnergy },
                HeartRateRecord::class.takeIf { writeHeartRate },
            )
            COMPANION_RECORDS.forEach { (recordClass, idSuffix) ->
                if (recordClass !in written && HealthPermission.getWritePermission(recordClass) in granted) {
                    try {
                        deleteCompanionRecords(
                            client,
                            recordClass,
                            packageName,
                            listOf(companionClientRecordId(id, idSuffix)),
                        )
                    } catch (e: CancellationException) {
                        throw e
                    } catch (e: Exception) {
                        // Below API 34 a missing clientRecordId can surface as RemoteException after the session
                        // is committed; the workout save must still succeed.
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            throw e
                        }
                        Log.d(TAG, "Skipped deleting omitted ${recordClass.simpleName} companion: ${e.message}")
                    }
                }
            }
        }

        return JSObject().apply {
            put("platformId", platformId)
            put("routeSaved", routeSaved)
            put("skippedRecords", skippedRecords)
            put("droppedRouteLocations", input.droppedRouteLocations)
            put("droppedHeartRateSamples", input.droppedHeartRateSamples)
        }
    }

    private fun metadata(input: WorkoutInput, idSuffix: String?, version: Long): Metadata {
        val clientRecordId = input.clientRecordId?.let { id ->
            if (idSuffix == null) id else companionClientRecordId(id, idSuffix)
        }
        clientRecordId?.let { validateClientRecordIdLength(it) }
        return recordMetadata(clientRecordId, input.manualEntry, version)
    }

    private fun validateClientRecordIdLength(clientRecordId: String) {
        if (clientRecordId.length > MAX_CLIENT_RECORD_ID_LENGTH) {
            throw IllegalArgumentException(
                "clientRecordId must be at most $MAX_CLIENT_RECORD_ID_LENGTH characters, got ${clientRecordId.length}"
            )
        }
    }

    private fun zoneOffset(instant: Instant): ZoneOffset? {
        return ZoneId.systemDefault().rules.getOffset(instant)
    }

    /** JSON `null` and a missing key both mean "not provided". */
    private fun valueOrNull(obj: JSONObject, key: String): Any? {
        val value = obj.opt(key)
        return if (value == null || value == JSONObject.NULL) null else value
    }

    private fun optionalString(obj: JSONObject, key: String, path: String): String? {
        val value = valueOrNull(obj, key) ?: return null
        return value as? String ?: throw IllegalArgumentException("$path must be a string")
    }

    private fun requiredString(obj: JSONObject, key: String, path: String): String {
        val value = optionalString(obj, key, path)
        if (value.isNullOrBlank()) {
            throw IllegalArgumentException("$path is required")
        }
        return value
    }

    private fun optionalNumber(obj: JSONObject, key: String, path: String): Double? {
        val value = valueOrNull(obj, key) ?: return null
        val number = (value as? Number)?.toDouble() ?: throw IllegalArgumentException("$path must be a number")
        if (number.isNaN() || number.isInfinite()) {
            throw IllegalArgumentException("$path must be a finite number")
        }
        return number
    }

    private fun requiredNumber(obj: JSONObject, key: String, path: String): Double {
        return optionalNumber(obj, key, path) ?: throw IllegalArgumentException("$path is required")
    }

    private fun requiredInstant(obj: JSONObject, key: String, path: String): Instant {
        val value = requiredString(obj, key, path)
        return try {
            Instant.parse(value)
        } catch (e: DateTimeParseException) {
            // Older Android runtimes only accept the `Z` suffix in Instant.parse; accept offsets too.
            try {
                OffsetDateTime.parse(value).toInstant()
            } catch (fallback: DateTimeParseException) {
                throw IllegalArgumentException("$path must be an ISO 8601 date, got $value")
            }
        }
    }

    private fun optionalArray(obj: JSONObject, key: String, path: String): JSONArray? {
        val value = valueOrNull(obj, key) ?: return null
        return value as? JSONArray ?: throw IllegalArgumentException("$path must be an array")
    }

    private fun requiredObject(array: JSONArray, index: Int, path: String): JSONObject {
        return array.opt(index) as? JSONObject ?: throw IllegalArgumentException("$path must be an object")
    }

    companion object {
        private const val TAG = "HealthWorkoutWriter"

        // Limits enforced by Health Connect itself: HeartRateRecord.Sample, DistanceRecord.MAX_DISTANCE
        // and ActiveCaloriesBurnedRecord.MAX_ENERGY. Checked here so the error names the option.
        private const val MIN_BPM = 1.0
        private const val MAX_BPM = 300.0
        private const val MAX_DISTANCE_METERS = 1_000_000.0
        private const val MAX_ENERGY_KILOCALORIES = 1_000_000.0
        /** Health Connect `clientRecordId` limit; companion ids add suffixes such as `:distance`. */
        private const val MAX_CLIENT_RECORD_ID_LENGTH = 191

        private val PHONE_DEVICE = Device(type = Device.TYPE_PHONE)

        /** Suffixes of the companion records' clientRecordIds (`<id>:distance`, ...). */
        private const val DISTANCE_ID_SUFFIX = "distance"
        private const val ENERGY_ID_SUFFIX = "energy"
        private const val HEART_RATE_ID_SUFFIX = "hr"

        /** Records saved next to the exercise session, with their clientRecordId suffix; SampleDeleter uses them too. */
        internal val COMPANION_RECORDS: List<Pair<KClass<out Record>, String>> = listOf(
            DistanceRecord::class to DISTANCE_ID_SUFFIX,
            ActiveCaloriesBurnedRecord::class to ENERGY_ID_SUFFIX,
            HeartRateRecord::class to HEART_RATE_ID_SUFFIX,
        )

        /**
         * Serializes saveWorkout and deleteSamples. Both make several Health Connect calls (the
         * insert or delete, then the companion records), so a save and a delete of the same
         * `clientRecordId` must not interleave: the delete could remove the new save's companions.
         */
        internal val WRITE_LOCK = Mutex()

        internal fun companionClientRecordId(clientRecordId: String, idSuffix: String): String = "$clientRecordId:$idSuffix"

        /** Companion id shapes of both platforms: `<id>:distance`, `:energy`, `:hr`, `:route`, optionally `:<n>`. */
        private val RESERVED_COMPANION_ID = Regex(":(distance|energy|hr|route)(:\\d+)?$")

        /**
         * True when [clientRecordId] has the shape of a workout companion id. saveSample rejects such
         * ids, so a later saveWorkout of the prefix cannot take a standalone sample for its companion.
         */
        internal fun isReservedCompanionClientRecordId(clientRecordId: String): Boolean =
            RESERVED_COMPANION_ID.containsMatchIn(clientRecordId)

        /**
         * Same check on the id as stored for [dataType] ([scopeClientRecordId]): a `distance` sample with
         * id `distance` is stored as `distance:distance`, the companion id of a workout named `distance`.
         */
        internal fun isReservedCompanionClientRecordId(dataType: HealthDataType, clientRecordId: String): Boolean =
            isReservedCompanionClientRecordId(clientRecordId) ||
                isReservedCompanionClientRecordId(scopeClientRecordId(dataType, clientRecordId))

        /**
         * Deletes the companion records with [clientRecordIds] of [recordClass] that exist, and only those.
         *
         * On Android 14+, ids are resolved with [existingClientRecordIds] (full app history). Below that,
         * the 30-day own-data read window finds recent companions; older ids are deleted by clientRecordId
         * directly so stale records outside the window are still removable. Lookup or delete failures
         * propagate so IPC errors are not swallowed.
         */
        internal suspend fun deleteCompanionRecords(
            client: HealthConnectClient,
            recordClass: KClass<out Record>,
            packageName: String,
            clientRecordIds: List<String>,
        ) {
            if (clientRecordIds.isEmpty()) {
                return
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                val existing = existingClientRecordIds(
                    client,
                    recordClass,
                    packageName,
                    clientRecordIds.toSet(),
                    Instant.EPOCH,
                )
                if (existing.isNotEmpty()) {
                    client.deleteRecords(recordClass, emptyList(), existing.toList())
                }
                return
            }
            val recent = existingClientRecordIds(
                client,
                recordClass,
                packageName,
                clientRecordIds.toSet(),
                Instant.now().minus(LEGACY_OWN_DATA_READ_WINDOW),
            )
            if (recent.isNotEmpty()) {
                client.deleteRecords(recordClass, emptyList(), recent.toList())
            }
            clientRecordIds.filter { it !in recent }.forEach { id ->
                deleteCompanionRecordById(client, recordClass, id)
            }
        }

        /**
         * Deletes one companion older than the readable window. A missing id (Android 13 and lower report
         * it as [RemoteException], newer versions may use [IllegalArgumentException]) is skipped so the
         * remaining companions are still cleaned up.
         */
        private suspend fun deleteCompanionRecordById(
            client: HealthConnectClient,
            recordClass: KClass<out Record>,
            clientRecordId: String,
        ) {
            try {
                client.deleteRecords(recordClass, emptyList(), listOf(clientRecordId))
            } catch (e: CancellationException) {
                throw e
            } catch (e: IllegalArgumentException) {
                Log.d(TAG, "Skipped missing ${recordClass.simpleName} companion: ${e.message}")
            } catch (e: RemoteException) {
                Log.d(TAG, "Skipped missing ${recordClass.simpleName} companion: ${e.message}")
            }
        }

        private suspend fun existingClientRecordIds(
            client: HealthConnectClient,
            recordClass: KClass<out Record>,
            packageName: String,
            clientRecordIds: Set<String>,
            readableFrom: Instant,
        ): Set<String> {
            val found = mutableSetOf<String>()
            var pageToken: String? = null
            do {
                val response = client.readRecords(
                    ReadRecordsRequest(
                        recordType = recordClass,
                        timeRangeFilter = TimeRangeFilter.after(readableFrom),
                        dataOriginFilter = setOf(DataOrigin(packageName)),
                        pageToken = pageToken,
                    )
                )
                response.records.forEach { record ->
                    record.metadata.clientRecordId?.takeIf { it in clientRecordIds }?.let { found.add(it) }
                }
                pageToken = response.pageToken?.takeIf { it.isNotEmpty() }
            } while (pageToken != null && found.size < clientRecordIds.size)
            return found
        }

        private val LEGACY_OWN_DATA_READ_WINDOW: Duration = Duration.ofDays(30)

        /** Scopes ids for record classes that share one Health Connect type (for example nutrition, distance). */
        internal fun scopeClientRecordId(dataType: HealthDataType, clientRecordId: String): String {
            return when (dataType) {
                HealthDataType.DIETARY_ENERGY, HealthDataType.DIETARY_PROTEIN,
                HealthDataType.DISTANCE, HealthDataType.DISTANCE_CYCLING,
                -> "${dataType.identifier}:$clientRecordId"
                else -> clientRecordId
            }
        }

        private var lastRecordVersion = 0L
        private var versionStore: SharedPreferences? = null
        private const val VERSION_STORE_NAME = "app.capgo.plugin.health.record_version"
        private const val VERSION_STORE_KEY = "lastRecordVersion"

        /**
         * Persists the last handed-out `clientRecordVersion`, so a save after an app restart with the
         * clock moved back still gets a higher version than the record it replaces.
         */
        @Synchronized
        internal fun initVersionStore(context: Context) {
            val store = context.applicationContext.getSharedPreferences(VERSION_STORE_NAME, Context.MODE_PRIVATE)
            versionStore = store
            lastRecordVersion = maxOf(lastRecordVersion, store.getLong(VERSION_STORE_KEY, 0L))
        }

        /**
         * `clientRecordVersion` for a save (saveWorkout and saveSample): the current time in
         * milliseconds, but always higher than the previous version handed out, so two saves in the
         * same millisecond, or after the clock moved back while the app runs, still replace each
         * other. Health Connect keeps the record with the highest version.
         */
        @Synchronized
        internal fun nextRecordVersion(): Long {
            lastRecordVersion = maxOf(System.currentTimeMillis(), lastRecordVersion + 1)
            versionStore?.edit()?.putLong(VERSION_STORE_KEY, lastRecordVersion)?.apply()
            return lastRecordVersion
        }

        /**
         * Health Connect metadata for a record this plugin writes (saveWorkout and saveSample).
         * With a [clientRecordId], [version] makes a later save replace the earlier one. Actively
         * recorded records are attributed to a phone device; manual entries have no device.
         */
        internal fun recordMetadata(clientRecordId: String?, manualEntry: Boolean, version: Long): Metadata {
            clientRecordId?.let {
                if (it.length > MAX_CLIENT_RECORD_ID_LENGTH) {
                    throw IllegalArgumentException(
                        "clientRecordId must be at most $MAX_CLIENT_RECORD_ID_LENGTH characters, got ${it.length}"
                    )
                }
            }
            return if (manualEntry) {
                if (clientRecordId != null) Metadata.manualEntry(clientRecordId, version) else Metadata.manualEntry()
            } else {
                if (clientRecordId != null) {
                    Metadata.activelyRecorded(PHONE_DEVICE, clientRecordId, version)
                } else {
                    Metadata.activelyRecorded(PHONE_DEVICE)
                }
            }
        }

        private val EXERCISE_WRITE_PERMISSION = HealthPermission.getWritePermission(ExerciseSessionRecord::class)
        private val DISTANCE_WRITE_PERMISSION = HealthPermission.getWritePermission(DistanceRecord::class)
        private val ACTIVE_CALORIES_WRITE_PERMISSION = HealthPermission.getWritePermission(ActiveCaloriesBurnedRecord::class)
        private val HEART_RATE_WRITE_PERMISSION = HealthPermission.getWritePermission(HeartRateRecord::class)
    }
}
