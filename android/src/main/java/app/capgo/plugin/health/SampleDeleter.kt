package app.capgo.plugin.health

import android.os.RemoteException
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.Record
import com.getcapacitor.JSObject
import kotlin.reflect.KClass
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.sync.withLock
import org.json.JSONArray
import org.json.JSONObject

/**
 * Deletes records this app wrote, for `deleteSamples`, by Health Connect record id (`platformIds`)
 * and/or `clientRecordIds`.
 *
 * Health Connect only lets an app delete its own records and needs the type's write permission.
 * `deleteRecords` does not report how many records it deleted, so the result is the number of ids
 * requested. Ids matching no record are skipped (see [deleteIds]); on Android 13 and lower Health
 * Connect reports them as `RemoteException`, which fails the whole batch, so the ids are then retried
 * one by one.
 */
class SampleDeleter {

    /** Validated `deleteSamples` options, built by [parse]. */
    class DeleteInput internal constructor(
        val dataType: String,
        val recordClass: KClass<out Record>,
        val isWorkout: Boolean,
        val clientRecordIds: List<String>,
        val platformIds: List<String>,
    )

    /** Throws [IllegalArgumentException] naming the offending option and the reason. */
    fun parse(options: JSONObject): DeleteInput {
        val dataType = (options.opt("dataType") as? String)?.takeIf { it.isNotBlank() }
            ?: throw IllegalArgumentException("dataType is required")
        val recordClass: KClass<out Record> = when (dataType) {
            "workouts" -> ExerciseSessionRecord::class
            "workoutRoute" -> throw IllegalArgumentException(
                "workoutRoute cannot be deleted on its own: delete the workout with dataType 'workouts'"
            )
            else -> HealthDataType.from(dataType)?.recordClass
                ?: throw IllegalArgumentException("Unsupported data type: $dataType")
        }

        val clientRecordIds = idList(options, "clientRecordIds")
        val platformIds = idList(options, "platformIds")
        if (clientRecordIds.isEmpty() && platformIds.isEmpty()) {
            throw IllegalArgumentException("Provide at least one id in clientRecordIds or platformIds")
        }
        val count = clientRecordIds.size + platformIds.size
        if (count > MAX_IDS) {
            throw IllegalArgumentException("At most $MAX_IDS ids can be deleted per call, got $count")
        }

        return DeleteInput(dataType, recordClass, dataType == "workouts", clientRecordIds, platformIds)
    }

    /**
     * Deletes the records. Throws [SecurityException] when the type's write permission is missing.
     * For workouts, the companion records saveWorkout wrote for the given clientRecordIds
     * (`<id>:distance`, `<id>:energy`, `<id>:hr`) are deleted too, for the types the app can still
     * write; a companion the workout was saved without is skipped.
     */
    suspend fun delete(client: HealthConnectClient, input: DeleteInput, packageName: String): JSObject = WorkoutWriter.WRITE_LOCK.withLock {
        val granted = client.permissionController.getGrantedPermissions()
        if (HealthPermission.getWritePermission(input.recordClass) !in granted) {
            throw SecurityException(
                "Missing Health Connect write permission for ${input.dataType}. " +
                    "Deleting needs write access to '${input.dataType}': request it with requestAuthorization() first."
            )
        }

        // `workouts` is not a HealthDataType: its ids are used as given.
        val healthDataType = HealthDataType.from(input.dataType)
        val scopedClientRecordIds = input.clientRecordIds.map { id ->
            healthDataType?.let { WorkoutWriter.scopeClientRecordId(it, id) } ?: id
        }
        deleteIds(client, input.recordClass, input.platformIds, scopedClientRecordIds)

        if (input.isWorkout && input.clientRecordIds.isNotEmpty()) {
            WorkoutWriter.COMPANION_RECORDS.forEach { (recordClass, idSuffix) ->
                if (HealthPermission.getWritePermission(recordClass) in granted) {
                    WorkoutWriter.deleteCompanionRecords(
                        client,
                        recordClass,
                        packageName,
                        input.clientRecordIds.map { WorkoutWriter.companionClientRecordId(it, idSuffix) },
                    )
                }
            }
        }

        JSObject().apply { put("deleted", input.clientRecordIds.size + input.platformIds.size) }
    }

    /** A missing key or JSON `null` is an empty list; duplicates are dropped. */
    private fun idList(options: JSONObject, key: String): List<String> {
        val value = options.opt(key)
        if (value == null || value == JSONObject.NULL) {
            return emptyList()
        }
        val array = value as? JSONArray ?: throw IllegalArgumentException("$key must be an array of strings")
        return (0 until array.length()).map { index ->
            (array.opt(index) as? String)?.takeIf { it.isNotBlank() }
                ?: throw IllegalArgumentException("$key[$index] must be a non-empty string")
        }.distinct()
    }

    /**
     * Batch delete first; per-id fallback only when the batch fails on missing records.
     *
     * Missing-id behavior: ids that match no record are skipped, and the other requested ids are still
     * deleted. Android 14+ ignores missing ids (or reports [IllegalArgumentException]); Android 13 and
     * lower report them as [RemoteException], the same type Health Connect uses for IPC and transport
     * failures. To tell them apart, a [RemoteException] is only treated as a missing id when a follow-up
     * Health Connect call ([transportAlive]) succeeds; otherwise the original exception propagates.
     */
    private suspend fun deleteIds(
        client: HealthConnectClient,
        recordClass: KClass<out Record>,
        platformIds: List<String>,
        clientRecordIds: List<String>,
    ) {
        if (platformIds.isEmpty() && clientRecordIds.isEmpty()) {
            return
        }
        try {
            client.deleteRecords(recordClass, platformIds, clientRecordIds)
            return
        } catch (e: CancellationException) {
            throw e
        } catch (e: RemoteException) {
            if (!transportAlive(client)) {
                throw e
            }
        } catch (_: IllegalArgumentException) {
            // Missing id reported as an argument error: fall back to per-id deletes below.
        }
        var remoteFailure: RemoteException? = null
        platformIds.forEach { id ->
            deleteId(client, recordClass, platformId = id, clientRecordId = null)?.let { remoteFailure = it }
        }
        clientRecordIds.forEach { id ->
            deleteId(client, recordClass, platformId = null, clientRecordId = id)?.let { remoteFailure = it }
        }
        remoteFailure?.let { if (!transportAlive(client)) throw it }
    }

    /** Returns the [RemoteException] of a failed single-id delete (missing id or IPC failure), else null. */
    private suspend fun deleteId(
        client: HealthConnectClient,
        recordClass: KClass<out Record>,
        platformId: String?,
        clientRecordId: String?,
    ): RemoteException? {
        try {
            client.deleteRecords(
                recordClass,
                listOfNotNull(platformId),
                listOfNotNull(clientRecordId),
            )
        } catch (e: CancellationException) {
            throw e
        } catch (_: IllegalArgumentException) {
            // Missing id reported as an argument error.
        } catch (e: RemoteException) {
            // Missing id on Android 13 and lower, or an IPC failure: the caller checks the transport.
            return e
        }
        return null
    }

    /** True when Health Connect still answers, so a preceding [RemoteException] was a missing id. */
    private suspend fun transportAlive(client: HealthConnectClient): Boolean = try {
        client.permissionController.getGrantedPermissions()
        true
    } catch (e: CancellationException) {
        throw e
    } catch (_: Exception) {
        false
    }

    companion object {
        private const val MAX_IDS = 100
    }
}
