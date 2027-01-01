import Foundation
import HealthKit

enum HealthManagerError: LocalizedError {
    case healthDataUnavailable
    case invalidDataType(String)
    case invalidDate(String)
    case dataTypeUnavailable(String)
    case invalidDateRange
    case operationFailed(String)

    var errorDescription: String? {
        switch self {
        case .healthDataUnavailable:
            return "Health data is not available on this device."
        case let .invalidDataType(identifier):
            return "Unsupported health data type: \(identifier)."
        case let .invalidDate(dateString):
            return "Invalid ISO 8601 date value: \(dateString)."
        case let .dataTypeUnavailable(identifier):
            return "The health data type \(identifier) is not available on this device."
        case .invalidDateRange:
            return "endDate must be greater than or equal to startDate."
        case let .operationFailed(message):
            return message
        }
    }
}

/// WorkoutType enum that maps TypeScript workout types to iOS HealthKit HKWorkoutActivityType values.
///
/// This enum provides bidirectional mapping between the plugin's TypeScript workout types and
/// native iOS HealthKit workout activity types. The mapping is designed to provide maximum
/// compatibility across all iOS versions.
///
/// iOS Version Compatibility:
/// - Most workout types are available on all supported iOS versions
/// - cardioDance and socialDance require iOS 14.0+ and fall back to .dance on older versions
/// - transition requires iOS 16.0+ and falls back to .other on older versions
/// - underwaterDiving requires iOS 17.0+ and falls back to .swimming on older versions
///
/// Note: Some cross-platform workout names and Android-specific aliases do not have a 1:1
/// HealthKit workout type. Those values are mapped to the closest supported HKWorkoutActivityType
/// when filtering workouts on iOS.
enum WorkoutType: String, CaseIterable {
    // Common cross-platform types
    case americanFootball
    case australianFootball
    case badminton
    case baseball
    case basketball
    case bowling
    case boxing
    case climbing
    case cricket
    case crossTraining
    case curling
    case cycling
    case dance
    case elliptical
    case fencing
    case functionalStrengthTraining
    case golf
    case gymnastics
    case handball
    case hiking
    case hockey
    case jumpRope
    case kickboxing
    case lacrosse
    case martialArts
    case pilates
    case racquetball
    case rowing
    case rugby
    case running
    case sailing
    case skatingSports
    case skiing
    case snowboarding
    case soccer
    case softball
    case squash
    case stairClimbing
    case strengthTraining
    case surfing
    case swimming
    case swimmingPool
    case swimmingOpenWater
    case tableTennis
    case tennis
    case trackAndField
    case traditionalStrengthTraining
    case volleyball
    case walking
    case waterFitness
    case waterPolo
    case waterSports
    case weightlifting
    case wheelchair
    case yoga

    // iOS specific types
    case archery
    case barre
    case cooldown
    case coreTraining
    case crossCountrySkiing
    case discSports
    case downhillSkiing
    case equestrianSports
    case fishing
    case fitnessGaming
    case flexibility
    case handCycling
    case highIntensityIntervalTraining
    case hunting
    case mindAndBody
    case mixedCardio
    case paddleSports
    case pickleball
    case play
    case preparationAndRecovery
    case snowSports
    case stairs
    case stepTraining
    case surfingSports
    case taiChi
    case transition
    case underwaterDiving
    case wheelchairRunPace
    case wheelchairWalkPace
    case wrestling
    case cardioDance
    case socialDance

    // Android-specific aliases accepted by the public API
    case backExtension
    case barbellShoulderPress
    case benchPress
    case benchSitUp
    case bikingStationary
    case bootCamp
    case burpee
    case calisthenics
    case crunch
    case dancing
    case deadlift
    case dumbbellCurlLeftArm
    case dumbbellCurlRightArm
    case dumbbellFrontRaise
    case dumbbellLateralRaise
    case dumbbellTricepsExtensionLeftArm
    case dumbbellTricepsExtensionRightArm
    case dumbbellTricepsExtensionTwoArm
    case exerciseClass
    case forwardTwist
    case frisbeedisc
    case guidedBreathing
    case iceHockey
    case iceSkating
    case jumpingJack
    case latPullDown
    case lunge
    case meditation
    case paddling
    case paraGliding
    case plank
    case rockClimbing
    case rollerHockey
    case rowingMachine
    case runningTreadmill
    case scubaDiving
    case skating
    case snowshoeing
    case stairClimbingMachine
    case stretching
    case upperTwist
    case other

    func hkWorkoutActivityType() -> HKWorkoutActivityType {
        switch self {
        case .americanFootball:
            return .americanFootball
        case .australianFootball:
            return .australianFootball
        case .badminton:
            return .badminton
        case .baseball:
            return .baseball
        case .basketball:
            return .basketball
        case .bowling:
            return .bowling
        case .boxing:
            return .boxing
        case .climbing, .rockClimbing:
            return .climbing
        case .cricket:
            return .cricket
        case .crossTraining:
            return .crossTraining
        case .curling:
            return .curling
        case .cycling, .bikingStationary:
            return .cycling
        case .dance, .dancing:
            return .dance
        case .elliptical:
            return .elliptical
        case .fencing:
            return .fencing
        case .functionalStrengthTraining:
            return .functionalStrengthTraining
        case .golf:
            return .golf
        case .gymnastics:
            return .gymnastics
        case .handball:
            return .handball
        case .hiking:
            return .hiking
        case .hockey, .iceHockey, .rollerHockey:
            return .hockey
        case .jumpRope:
            return .jumpRope
        case .kickboxing:
            return .kickboxing
        case .lacrosse:
            return .lacrosse
        case .martialArts:
            return .martialArts
        case .pilates:
            return .pilates
        case .racquetball:
            return .racquetball
        case .rowing, .rowingMachine:
            return .rowing
        case .rugby:
            return .rugby
        case .running, .runningTreadmill:
            return .running
        case .sailing:
            return .sailing
        case .skatingSports, .skating, .iceSkating:
            return .skatingSports
        case .skiing:
            return .downhillSkiing
        case .snowboarding:
            return .snowboarding
        case .soccer:
            return .soccer
        case .softball:
            return .softball
        case .squash:
            return .squash
        case .stairClimbing:
            return .stairClimbing
        case .strengthTraining:
            return .traditionalStrengthTraining
        case .surfing, .surfingSports:
            return .surfingSports
        case .swimming, .swimmingPool, .swimmingOpenWater:
            return .swimming
        case .tableTennis:
            return .tableTennis
        case .tennis:
            return .tennis
        case .trackAndField:
            return .trackAndField
        case .traditionalStrengthTraining:
            return .traditionalStrengthTraining
        case .volleyball:
            return .volleyball
        case .walking:
            return .walking
        case .waterFitness:
            return .waterFitness
        case .waterPolo:
            return .waterPolo
        case .waterSports:
            return .waterSports
        case .weightlifting:
            return .functionalStrengthTraining
        case .wheelchair:
            return .wheelchairWalkPace
        case .yoga:
            return .yoga
        case .archery:
            return .archery
        case .barre:
            return .barre
        case .cooldown:
            return .cooldown
        case .coreTraining:
            return .coreTraining
        case .crossCountrySkiing:
            return .crossCountrySkiing
        case .discSports, .frisbeedisc:
            return .discSports
        case .downhillSkiing:
            return .downhillSkiing
        case .equestrianSports:
            return .equestrianSports
        case .fishing:
            return .fishing
        case .fitnessGaming:
            return .fitnessGaming
        case .flexibility, .stretching:
            return .flexibility
        case .handCycling:
            return .handCycling
        case .highIntensityIntervalTraining:
            return .highIntensityIntervalTraining
        case .hunting:
            return .hunting
        case .mindAndBody, .guidedBreathing, .meditation:
            return .mindAndBody
        case .mixedCardio:
            return .mixedCardio
        case .paddleSports, .paddling:
            return .paddleSports
        case .pickleball:
            return .pickleball
        case .play:
            return .play
        case .preparationAndRecovery:
            return .preparationAndRecovery
        case .snowSports, .snowshoeing:
            return .snowSports
        case .stairs:
            return .stairs
        case .stepTraining, .stairClimbingMachine:
            return .stepTraining
        case .taiChi:
            return .taiChi
        case .transition:
            if #available(iOS 16.0, *) {
                return .transition
            }
            return .other
        case .underwaterDiving:
            if #available(iOS 17.0, *) {
                return .underwaterDiving
            }
            return .swimming
        case .wheelchairRunPace:
            return .wheelchairRunPace
        case .wheelchairWalkPace:
            return .wheelchairWalkPace
        case .wrestling:
            return .wrestling
        case .cardioDance:
            if #available(iOS 14.0, *) {
                return .cardioDance
            }
            return .dance
        case .socialDance:
            if #available(iOS 14.0, *) {
                return .socialDance
            }
            return .dance
        case .scubaDiving:
            if #available(iOS 17.0, *) {
                return .underwaterDiving
            }
            return .swimming
        case .backExtension, .barbellShoulderPress, .benchPress, .benchSitUp,
             .bootCamp, .burpee, .calisthenics, .crunch, .deadlift,
             .dumbbellCurlLeftArm, .dumbbellCurlRightArm, .dumbbellFrontRaise,
             .dumbbellLateralRaise, .dumbbellTricepsExtensionLeftArm,
             .dumbbellTricepsExtensionRightArm, .dumbbellTricepsExtensionTwoArm,
             .exerciseClass, .forwardTwist, .jumpingJack, .latPullDown, .lunge,
             .paraGliding, .plank, .upperTwist, .other:
            return .other
        }
    }

    static func from(workout: HKWorkout) -> WorkoutType {
        if workout.workoutActivityType == .swimming {
            let rawLocation = (workout.metadata?[HKMetadataKeySwimmingLocationType] as? NSNumber)?.intValue
            switch rawLocation.flatMap(HKWorkoutSwimmingLocationType.init(rawValue:)) {
            case .pool?:
                return .swimmingPool
            case .openWater?:
                return .swimmingOpenWater
            default:
                return .swimming
            }
        }
        return fromHKWorkoutActivityType(workout.workoutActivityType)
    }

    static func fromHKWorkoutActivityType(_ hkType: HKWorkoutActivityType) -> WorkoutType {
        switch hkType {
        case .running:
            return .running
        case .cycling:
            return .cycling
        case .walking:
            return .walking
        case .swimming:
            return .swimming
        case .yoga:
            return .yoga
        case .traditionalStrengthTraining:
            return .strengthTraining
        case .hiking:
            return .hiking
        case .tennis:
            return .tennis
        case .basketball:
            return .basketball
        case .soccer:
            return .soccer
        case .americanFootball:
            return .americanFootball
        case .archery:
            return .archery
        case .australianFootball:
            return .australianFootball
        case .badminton:
            return .badminton
        case .barre:
            return .barre
        case .baseball:
            return .baseball
        case .bowling:
            return .bowling
        case .boxing:
            return .boxing
        case .climbing:
            return .climbing
        case .cooldown:
            return .cooldown
        case .coreTraining:
            return .coreTraining
        case .cricket:
            return .cricket
        case .crossCountrySkiing:
            return .crossCountrySkiing
        case .crossTraining:
            return .crossTraining
        case .curling:
            return .curling
        case .dance:
            return .dance
        case .discSports:
            return .discSports
        case .downhillSkiing:
            return .downhillSkiing
        case .elliptical:
            return .elliptical
        case .equestrianSports:
            return .equestrianSports
        case .fencing:
            return .fencing
        case .fishing:
            return .fishing
        case .fitnessGaming:
            return .fitnessGaming
        case .flexibility:
            return .flexibility
        case .functionalStrengthTraining:
            return .functionalStrengthTraining
        case .golf:
            return .golf
        case .gymnastics:
            return .gymnastics
        case .handball:
            return .handball
        case .handCycling:
            return .handCycling
        case .highIntensityIntervalTraining:
            return .highIntensityIntervalTraining
        case .hockey:
            return .hockey
        case .hunting:
            return .hunting
        case .jumpRope:
            return .jumpRope
        case .kickboxing:
            return .kickboxing
        case .lacrosse:
            return .lacrosse
        case .martialArts:
            return .martialArts
        case .mindAndBody:
            return .mindAndBody
        case .mixedCardio:
            return .mixedCardio
        case .paddleSports:
            return .paddleSports
        case .pickleball:
            return .pickleball
        case .pilates:
            return .pilates
        case .play:
            return .play
        case .preparationAndRecovery:
            return .preparationAndRecovery
        case .racquetball:
            return .racquetball
        case .rowing:
            return .rowing
        case .rugby:
            return .rugby
        case .sailing:
            return .sailing
        case .skatingSports:
            return .skatingSports
        case .snowboarding:
            return .snowboarding
        case .snowSports:
            return .snowSports
        case .softball:
            return .softball
        case .squash:
            return .squash
        case .stairs:
            return .stairs
        case .stepTraining:
            return .stepTraining
        case .surfingSports:
            return .surfingSports
        case .tableTennis:
            return .tableTennis
        case .taiChi:
            return .taiChi
        case .trackAndField:
            return .trackAndField
        case .volleyball:
            return .volleyball
        case .waterFitness:
            return .waterFitness
        case .waterPolo:
            return .waterPolo
        case .waterSports:
            return .waterSports
        case .wheelchairRunPace:
            return .wheelchairRunPace
        case .wheelchairWalkPace:
            return .wheelchairWalkPace
        case .wrestling:
            return .wrestling
        default:
            if #available(iOS 14.0, *) {
                if hkType == .cardioDance {
                    return .cardioDance
                }
                if hkType == .socialDance {
                    return .socialDance
                }
            }
            if #available(iOS 16.0, *) {
                if hkType == .transition {
                    return .transition
                }
            }
            if #available(iOS 17.0, *) {
                if hkType == .underwaterDiving {
                    return .underwaterDiving
                }
            }
            return .other
        }
    }
}

enum HealthDataType: String, CaseIterable {
    case steps
    case distance
    case calories
    case heartRate
    case weight
    case sleep
    case respiratoryRate
    case oxygenSaturation
    case restingHeartRate
    case heartRateVariability
    case vo2Max
    case bloodPressure
    case bloodGlucose
    case bodyTemperature
    case height
    case flightsClimbed
    case exerciseTime
    case distanceCycling
    case bodyFat
    case basalBodyTemperature
    case appleSleepingWristTemperature
    case basalCalories
    case totalCalories
    case mindfulness
    case appleStandHour
    case dietaryWater
    case dietaryEnergyConsumed
    case stateOfMind

    func sampleType() throws -> HKSampleType {
        switch self {
        case .sleep:
            guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
                throw HealthManagerError.dataTypeUnavailable(rawValue)
            }
            return type
        case .bloodPressure:
            guard let type = HKObjectType.correlationType(forIdentifier: .bloodPressure) else {
                throw HealthManagerError.dataTypeUnavailable(rawValue)
            }
            return type
        case .mindfulness:
            guard let type = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
                throw HealthManagerError.dataTypeUnavailable(rawValue)
            }
            return type
        case .appleStandHour:
            guard let type = HKObjectType.categoryType(forIdentifier: .appleStandHour) else {
                throw HealthManagerError.dataTypeUnavailable(rawValue)
            }
            return type
        case .stateOfMind:
            if #available(iOS 18.0, *) {
                return HKObjectType.stateOfMindType()
            } else {
                throw HealthManagerError.dataTypeUnavailable(rawValue)
            }
        default:
            return try quantityType()
        }
    }

    func quantityType() throws -> HKQuantityType {
        let identifier: HKQuantityTypeIdentifier
        switch self {
        case .steps:
            identifier = .stepCount
        case .distance:
            identifier = .distanceWalkingRunning
        case .calories:
            identifier = .activeEnergyBurned
        case .heartRate:
            identifier = .heartRate
        case .weight:
            identifier = .bodyMass
        case .respiratoryRate:
            identifier = .respiratoryRate
        case .oxygenSaturation:
            identifier = .oxygenSaturation
        case .restingHeartRate:
            identifier = .restingHeartRate
        case .heartRateVariability:
            identifier = .heartRateVariabilitySDNN
        case .vo2Max:
            identifier = .vo2Max
        case .bloodGlucose:
            identifier = .bloodGlucose
        case .bodyTemperature:
            identifier = .bodyTemperature
        case .height:
            identifier = .height
        case .flightsClimbed:
            identifier = .flightsClimbed
        case .exerciseTime:
            identifier = .appleExerciseTime
        case .distanceCycling:
            identifier = .distanceCycling
        case .bodyFat:
            identifier = .bodyFatPercentage
        case .basalBodyTemperature:
            identifier = .basalBodyTemperature
        case .appleSleepingWristTemperature:
            if #available(iOS 16.0, *) {
                identifier = .appleSleepingWristTemperature
            } else {
                throw HealthManagerError.dataTypeUnavailable(rawValue)
            }
        case .basalCalories:
            identifier = .basalEnergyBurned
        case .totalCalories:
            identifier = .activeEnergyBurned
        case .dietaryWater:
            identifier = .dietaryWater
        case .dietaryEnergyConsumed:
            identifier = .dietaryEnergyConsumed
        case .sleep:
            throw HealthManagerError.invalidDataType("Sleep is a category type, not a quantity type")
        case .bloodPressure:
            throw HealthManagerError.invalidDataType("Blood pressure is a correlation type, not a quantity type")
        case .mindfulness:
            throw HealthManagerError.invalidDataType("Mindfulness is a category type, not a quantity type")
        case .appleStandHour:
            throw HealthManagerError.invalidDataType("Apple Stand Hour is a category type, not a quantity type")
        case .stateOfMind:
            throw HealthManagerError.invalidDataType("State of Mind is not a quantity type")
        }

        guard let type = HKObjectType.quantityType(forIdentifier: identifier) else {
            throw HealthManagerError.dataTypeUnavailable(rawValue)
        }
        return type
    }

    var defaultUnit: HKUnit {
        switch self {
        case .steps:
            return HKUnit.count()
        case .distance:
            return HKUnit.meter()
        case .calories:
            return HKUnit.kilocalorie()
        case .heartRate, .restingHeartRate:
            return HKUnit.count().unitDivided(by: HKUnit.minute())
        case .weight:
            return HKUnit.gramUnit(with: .kilo)
        case .respiratoryRate:
            return HKUnit.count().unitDivided(by: HKUnit.minute())
        case .oxygenSaturation:
            return HKUnit.percent()
        case .heartRateVariability:
            return HKUnit.secondUnit(with: .milli)
        case .vo2Max:
            return HKUnit.literUnit(with: .milli)
                .unitDivided(by: HKUnit.gramUnit(with: .kilo).unitMultiplied(by: HKUnit.minute()))
        case .sleep:
            return HKUnit.minute()
        case .bloodPressure:
            return HKUnit.millimeterOfMercury()
        case .bloodGlucose:
            return HKUnit.gramUnit(with: .milli).unitDivided(by: HKUnit.literUnit(with: .deci))
        case .bodyTemperature, .basalBodyTemperature, .appleSleepingWristTemperature:
            return HKUnit.degreeCelsius()
        case .height:
            return HKUnit.meterUnit(with: .centi)
        case .flightsClimbed:
            return HKUnit.count()
        case .exerciseTime:
            return HKUnit.minute()
        case .distanceCycling:
            return HKUnit.meter()
        case .bodyFat:
            return HKUnit.percent()
        case .basalCalories:
            return HKUnit.kilocalorie()
        case .totalCalories:
            return HKUnit.kilocalorie()
        case .mindfulness:
            return HKUnit.minute()
        case .appleStandHour:
            return HKUnit.count()
        case .dietaryWater:
            return HKUnit.liter()
        case .dietaryEnergyConsumed:
            return HKUnit.kilocalorie()
        case .stateOfMind:
            // Valence is unitless; count is the neutral HKUnit carrier (the
            // payload's unitIdentifier reports "valence").
            return HKUnit.count()
        }
    }

    var unitIdentifier: String {
        switch self {
        case .steps:
            return "count"
        case .distance:
            return "meter"
        case .calories:
            return "kilocalorie"
        case .heartRate, .restingHeartRate, .respiratoryRate:
            return "bpm"
        case .weight:
            return "kilogram"
        case .oxygenSaturation:
            return "percent"
        case .heartRateVariability:
            return "millisecond"
        case .vo2Max:
            return "mL/min/kg"
        case .sleep:
            return "minute"
        case .bloodPressure:
            return "mmHg"
        case .bloodGlucose:
            return "mg/dL"
        case .bodyTemperature, .basalBodyTemperature, .appleSleepingWristTemperature:
            return "celsius"
        case .height:
            return "centimeter"
        case .flightsClimbed:
            return "count"
        case .exerciseTime:
            return "minute"
        case .distanceCycling:
            return "meter"
        case .bodyFat:
            return "percent"
        case .basalCalories:
            return "kilocalorie"
        case .totalCalories:
            return "kilocalorie"
        case .mindfulness:
            return "minute"
        case .appleStandHour:
            return "count"
        case .dietaryWater:
            return "liter"
        case .dietaryEnergyConsumed:
            return "kilocalorie"
        case .stateOfMind:
            return "valence"
        }
    }

    /// HealthKit `HKUnit.percent()` uses a 0.0-1.0 fraction; the plugin exposes 0-100 on all platforms.
    var usesPluginPercentScale: Bool {
        unitIdentifier == "percent"
    }

    func pluginValue(fromHealthKit healthKitValue: Double) -> Double {
        usesPluginPercentScale ? healthKitValue * 100.0 : healthKitValue
    }

    func healthKitValue(fromPlugin pluginValue: Double) throws -> Double {
        try validatePluginValue(pluginValue)
        return usesPluginPercentScale ? pluginValue / 100.0 : pluginValue
    }

    func validatePluginValue(_ value: Double) throws {
        guard value.isFinite else {
            throw HealthManagerError.operationFailed("Value must be a finite number.")
        }
        if usesPluginPercentScale, value < 0.0 || value > 100.0 {
            throw HealthManagerError.operationFailed("Percent values must be between 0 and 100, got \(value).")
        }
    }

    func writeUnit(pluginUnitIdentifier: String?) throws -> HKUnit {
        if let pluginUnitIdentifier = pluginUnitIdentifier {
            guard pluginUnitIdentifier == unitIdentifier else {
                throw HealthManagerError.operationFailed(
                    "Unsupported unit \(pluginUnitIdentifier) for \(rawValue). Expected \(unitIdentifier)."
                )
            }
        }
        return defaultUnit
    }

    static func parseMany(_ identifiers: [String]) throws -> [HealthDataType] {
        try identifiers.map { identifier in
            guard let type = HealthDataType(rawValue: identifier) else {
                throw HealthManagerError.invalidDataType(identifier)
            }
            return type
        }
    }
}

struct AuthorizationStatusPayload {
    let readAuthorized: [String]
    let readDenied: [String]
    let writeAuthorized: [String]
    let writeDenied: [String]
    let workoutRouteWriteAuthorized: Bool?

    func toDictionary() -> [String: Any] {
        var dictionary: [String: Any] = [
            "readAuthorized": readAuthorized,
            "readDenied": readDenied,
            "writeAuthorized": writeAuthorized,
            "writeDenied": writeDenied
        ]
        if let workoutRouteWriteAuthorized = workoutRouteWriteAuthorized {
            dictionary["workoutRouteWriteAuthorized"] = workoutRouteWriteAuthorized
        }
        return dictionary
    }
}

final class Health {
    /// Shared with WorkoutWriter so the plugin keeps a single store.
    let healthStore = HKHealthStore()
    private let isoFormatter: ISO8601DateFormatter
    private let emptyWriteTypesSet = Set<HKSampleType>()
    
    /// Small time offset used to move the workout pagination cursor past the last item of a page.
    private let paginationOffsetSeconds: TimeInterval = 0.001

    init() {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        isoFormatter = formatter
    }

    func availabilityPayload() -> [String: Any] {
        let available = HKHealthStore.isHealthDataAvailable()
        if available {
            return [
                "available": true,
                "platform": "ios"
            ]
        }

        return [
            "available": false,
            "platform": "ios",
            "reason": "Health data is not available on this device."
        ]
    }

    func requestAuthorization(readIdentifiers: [String], writeIdentifiers: [String], completion: @escaping (Result<AuthorizationStatusPayload, Error>) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(.failure(HealthManagerError.healthDataUnavailable))
            return
        }

        do {
            // Separate "workouts" from regular health data types
            let (readTypes, includeWorkouts) = try parseTypesWithWorkouts(readIdentifiers)
            // `workouts` / `workoutRoute` write access (saveWorkout) is handled by WorkoutWriter
            let (writeDataTypeIdentifiers, workoutWriteIdentifiers) = WorkoutWriter.splitWriteIdentifiers(writeIdentifiers)
            let writeTypes = try HealthDataType.parseMany(writeDataTypeIdentifiers)
            try rejectReadOnlyWriteTypes(writeTypes)

            var readObjectTypes = try readAuthorizationObjectTypes(for: readTypes)
            // Include workout type if explicitly requested
            if includeWorkouts {
                readObjectTypes.insert(HKObjectType.workoutType())
            }
            // Routes need read + share access to workouts and routes (Apple, "Creating a workout route")
            readObjectTypes.formUnion(WorkoutWriter.readTypes(forWriteIdentifiers: workoutWriteIdentifiers))
            let writeSampleTypes = try sampleTypes(for: writeTypes)
                .union(WorkoutWriter.shareTypes(forWriteIdentifiers: workoutWriteIdentifiers))

            healthStore.requestAuthorization(toShare: writeSampleTypes, read: readObjectTypes) { [weak self] success, error in
                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                if success {
                    let healthStore = self.healthStore
                    self.evaluateAuthorizationStatus(readTypes: readTypes, includeWorkouts: includeWorkouts, writeTypes: writeTypes) { result in
                        completion(.success(WorkoutWriter.addingWriteStatus(of: workoutWriteIdentifiers, to: result, healthStore: healthStore)))
                    }
                } else {
                    completion(.failure(HealthManagerError.operationFailed("Authorization request was not granted.")))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func checkAuthorization(readIdentifiers: [String], writeIdentifiers: [String], completion: @escaping (Result<AuthorizationStatusPayload, Error>) -> Void) {
        do {
            let (readTypes, includeWorkouts) = try parseTypesWithWorkouts(readIdentifiers)
            let (writeDataTypeIdentifiers, workoutWriteIdentifiers) = WorkoutWriter.splitWriteIdentifiers(writeIdentifiers)
            let writeTypes = try HealthDataType.parseMany(writeDataTypeIdentifiers)
            try rejectReadOnlyWriteTypes(writeTypes)

            let healthStore = self.healthStore
            evaluateAuthorizationStatus(readTypes: readTypes, includeWorkouts: includeWorkouts, writeTypes: writeTypes) { payload in
                completion(.success(WorkoutWriter.addingWriteStatus(of: workoutWriteIdentifiers, to: payload, healthStore: healthStore)))
            }
        } catch {
            completion(.failure(error))
        }
    }

    func readSamples(dataTypeIdentifier: String, startDateString: String?, endDateString: String?, limit: Int?, ascending: Bool, completion: @escaping (Result<[[String: Any]], Error>) -> Void) throws {
        let dataType = try parseDataType(identifier: dataTypeIdentifier)
        let sampleType = try dataType.sampleType()

        let startDate = try parseDate(startDateString, defaultValue: Date().addingTimeInterval(-86400))
        let endDate = try parseDate(endDateString, defaultValue: Date())

        guard endDate >= startDate else {
            throw HealthManagerError.invalidDateRange
        }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: [])
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: ascending)
        let queryLimit = limit ?? 100

        // Handle sleep as a category sample
        if dataType == .sleep {
            let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: queryLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let categorySamples = samples as? [HKCategorySample] else {
                    completion(.success([]))
                    return
                }

                let results = categorySamples.compactMap { sample -> [String: Any]? in
                    let sleepValue = sample.value
                    let durationMinutes = sample.endDate.timeIntervalSince(sample.startDate) / 60.0
                    guard var payload = self.readSamplePayload(
                        dataType: dataType,
                        value: durationMinutes,
                        startDate: sample.startDate,
                        endDate: sample.endDate
                    ) else {
                        return nil
                    }

                    let sleepState = self.sleepStateFromValue(sleepValue)
                    if let sleepState = sleepState {
                        payload["sleepState"] = sleepState
                        payload["stages"] = [[
                            "startDate": self.isoFormatter.string(from: sample.startDate),
                            "endDate": self.isoFormatter.string(from: sample.endDate),
                            "stage": sleepState,
                            "durationMinutes": durationMinutes
                        ]]
                        payload["hasStageData"] = true
                    } else {
                        payload["hasStageData"] = false
                    }

                    self.addSampleMetadata(sample, to: &payload)

                    return payload
                }

                completion(.success(results))
            }
            healthStore.execute(query)
            return
        }

        // Handle mindfulness as a category sample
        if dataType == .mindfulness {
            let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: queryLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let categorySamples = samples as? [HKCategorySample] else {
                    completion(.success([]))
                    return
                }

                let results = categorySamples.compactMap { sample -> [String: Any]? in
                    let durationMinutes = sample.endDate.timeIntervalSince(sample.startDate) / 60.0
                    guard var payload = self.readSamplePayload(
                        dataType: dataType,
                        value: durationMinutes,
                        startDate: sample.startDate,
                        endDate: sample.endDate
                    ) else {
                        return nil
                    }

                    self.addSampleMetadata(sample, to: &payload)

                    return payload
                }

                completion(.success(results))
            }
            healthStore.execute(query)
            return
        }

        // Handle Apple Stand Hours as a category sample. Each sample spans one
        // hour; HKCategoryValueAppleStandHour.stood has raw value 0, so emit a
        // normalized value (stood = 1, idle = 0) plus a standState label;
        // summing value per day yields the Activity ring's stand-hour count.
        if dataType == .appleStandHour {
            let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: queryLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let categorySamples = samples as? [HKCategorySample] else {
                    completion(.success([]))
                    return
                }

                let results = categorySamples.compactMap { sample -> [String: Any]? in
                    let stood = sample.value == HKCategoryValueAppleStandHour.stood.rawValue
                    guard var payload = self.readSamplePayload(
                        dataType: dataType,
                        value: stood ? 1.0 : 0.0,
                        startDate: sample.startDate,
                        endDate: sample.endDate
                    ) else {
                        return nil
                    }

                    payload["standState"] = stood ? "stood" : "idle"

                    self.addSampleMetadata(sample, to: &payload)

                    return payload
                }

                completion(.success(results))
            }
            healthStore.execute(query)
            return
        }

        // Handle State of Mind (iOS 18+). HKStateOfMind carries a valence in
        // [-1, 1] (unpleasant to pleasant) plus a kind: a momentary emotion
        // check-in vs the day's overall mood. The valence is emitted as the
        // sample value with unit identifier "valence".
        if dataType == .stateOfMind {
            guard #available(iOS 18.0, *) else {
                completion(.failure(HealthManagerError.dataTypeUnavailable(dataTypeIdentifier)))
                return
            }
            let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: queryLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let stateOfMindSamples = samples as? [HKStateOfMind] else {
                    completion(.success([]))
                    return
                }

                let results = stateOfMindSamples.compactMap { sample -> [String: Any]? in
                    guard var payload = self.readSamplePayload(
                        dataType: dataType,
                        value: sample.valence,
                        startDate: sample.startDate,
                        endDate: sample.endDate
                    ) else {
                        return nil
                    }

                    switch sample.kind {
                    case .momentaryEmotion:
                        payload["stateOfMindKind"] = "momentaryEmotion"
                    case .dailyMood:
                        payload["stateOfMindKind"] = "dailyMood"
                    @unknown default:
                        // A kind introduced after this plugin version: omit the
                        // optional field rather than mislabel the sample; the
                        // valence still flows.
                        break
                    }

                    self.addSampleMetadata(sample, to: &payload)

                    return payload
                }

                completion(.success(results))
            }
            healthStore.execute(query)
            return
        }

        // Handle blood pressure as a correlation sample
        if dataType == .bloodPressure {
            let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: queryLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
                guard let self = self else { return }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let correlations = samples as? [HKCorrelation] else {
                    completion(.success([]))
                    return
                }

                let results = correlations.compactMap { correlation -> [String: Any]? in
                    guard let systolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic),
                          let diastolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic),
                          let systolicSample = correlation.objects(for: systolicType).first as? HKQuantitySample,
                          let diastolicSample = correlation.objects(for: diastolicType).first as? HKQuantitySample else {
                        return nil
                    }
                    
                    let systolicValue = systolicSample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
                    let diastolicValue = diastolicSample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
                    guard systolicValue.isFinite,
                          diastolicValue.isFinite,
                          var payload = self.readSamplePayload(
                              dataType: dataType,
                              value: systolicValue,
                              startDate: correlation.startDate,
                              endDate: correlation.endDate
                          ) else {
                        return nil
                    }

                    payload["systolic"] = systolicValue
                    payload["diastolic"] = diastolicValue

                    self.addSampleMetadata(correlation, to: &payload)

                    return payload
                }

                completion(.success(results))
            }
            healthStore.execute(query)
            return
        }

        // Handle quantity samples
        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: queryLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let self = self else { return }

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let quantitySamples = samples as? [HKQuantitySample] else {
                completion(.success([]))
                return
            }

            let results = quantitySamples.compactMap { sample -> [String: Any]? in
                let rawValue = sample.quantity.doubleValue(for: dataType.defaultUnit)
                let value = dataType.pluginValue(fromHealthKit: rawValue)
                guard var payload = self.readSamplePayload(
                    dataType: dataType,
                    value: value,
                    startDate: sample.startDate,
                    endDate: sample.endDate
                ) else {
                    return nil
                }

                self.addSampleMetadata(sample, to: &payload)

                return payload
            }

            completion(.success(results))
        }

        healthStore.execute(query)
    }

    func readSamplePayload(dataType: HealthDataType, value: Double, startDate: Date, endDate: Date) -> [String: Any]? {
        guard value.isFinite else {
            return nil
        }

        return [
            "dataType": dataType.rawValue,
            "value": value,
            "unit": dataType.unitIdentifier,
            "startDate": isoFormatter.string(from: startDate),
            "endDate": isoFormatter.string(from: endDate)
        ]
    }
    
    private func addSampleMetadata(_ sample: HKSample, to payload: inout [String: Any]) {
        let source = sample.sourceRevision.source
        payload["sourceName"] = source.name
        payload["sourceId"] = source.bundleIdentifier
        payload["platformId"] = sample.uuid.uuidString
    }

    private func sleepStateFromValue(_ value: Int) -> String? {
        switch value {
        case HKCategoryValueSleepAnalysis.inBed.rawValue:
            return "inBed"
        case HKCategoryValueSleepAnalysis.asleep.rawValue:
            return "asleep"
        case HKCategoryValueSleepAnalysis.awake.rawValue:
            return "awake"
        default:
            // Handle iOS 16+ sleep states
            if #available(iOS 16.0, *) {
                switch value {
                case HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue:
                    return "asleep"
                case HKCategoryValueSleepAnalysis.asleepCore.rawValue:
                    return "light"
                case HKCategoryValueSleepAnalysis.asleepDeep.rawValue:
                    return "deep"
                case HKCategoryValueSleepAnalysis.asleepREM.rawValue:
                    return "rem"
                default:
                    return nil
                }
            }
            return nil
        }
    }

    func saveSample(dataTypeIdentifier: String, value: Double, unitIdentifier: String?, startDateString: String?, endDateString: String?, metadata: [String: String]?, systolic: Double?, diastolic: Double?, clientRecordId: String?, recordingMethod: String?, completion: @escaping (Result<Void, Error>) -> Void) throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthManagerError.healthDataUnavailable
        }

        let dataType = try parseDataType(identifier: dataTypeIdentifier)

        let startDate = try parseDate(startDateString, defaultValue: Date())
        let endDate = try parseDate(endDateString, defaultValue: startDate)

        guard endDate >= startDate else {
            throw HealthManagerError.invalidDateRange
        }

        var metadataDictionary: [String: Any]?
        if let metadata = metadata, !metadata.isEmpty {
            metadataDictionary = metadata.reduce(into: [String: Any]()) { result, entry in
                result[entry.key] = entry.value
            }
        }
        // clientRecordId / recordingMethod: sync identifier and user-entered flag (see SyncMetadata)
        let syncMetadata = try SyncMetadata.forSample(clientRecordId: clientRecordId, recordingMethod: recordingMethod)
        if !syncMetadata.isEmpty {
            metadataDictionary = (metadataDictionary ?? [:]).merging(syncMetadata) { _, syncValue in syncValue }
        }

        // Handle sleep as a category sample
        if dataType == .sleep {
            guard let categoryType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
                throw HealthManagerError.dataTypeUnavailable(dataTypeIdentifier)
            }
            // For sleep, the value parameter should represent a sleep state value from HKCategoryValueSleepAnalysis
            // If value is 0 or not specified, default to asleep (HKCategoryValueSleepAnalysis.asleep.rawValue)
            let sleepValue = Int(value) == 0 ? HKCategoryValueSleepAnalysis.asleep.rawValue : Int(value)
            let sample = HKCategorySample(type: categoryType, value: sleepValue, start: startDate, end: endDate, metadata: metadataDictionary)
            
            healthStore.save(sample) { success, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                if success {
                    completion(.success(()))
                } else {
                    completion(.failure(HealthManagerError.operationFailed("Failed to save the sample.")))
                }
            }
            return
        }
        
        // Handle mindfulness as a category sample
        if dataType == .mindfulness {
            guard let categoryType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
                throw HealthManagerError.dataTypeUnavailable(dataTypeIdentifier)
            }
            let sample = HKCategorySample(type: categoryType, value: 0, start: startDate, end: endDate, metadata: metadataDictionary)
            
            healthStore.save(sample) { success, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                if success {
                    completion(.success(()))
                } else {
                    completion(.failure(HealthManagerError.operationFailed("Failed to save the sample.")))
                }
            }
            return
        }
        
        // Handle blood pressure as a correlation sample
        if dataType == .bloodPressure {
            guard let systolicValue = systolic, let diastolicValue = diastolic else {
                throw HealthManagerError.operationFailed("Blood pressure requires both systolic and diastolic values")
            }
            
            guard let systolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic),
                  let diastolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic),
                  let correlationType = HKObjectType.correlationType(forIdentifier: .bloodPressure) else {
                throw HealthManagerError.dataTypeUnavailable(dataTypeIdentifier)
            }
            
            let systolicQuantity = HKQuantity(unit: HKUnit.millimeterOfMercury(), doubleValue: systolicValue)
            let diastolicQuantity = HKQuantity(unit: HKUnit.millimeterOfMercury(), doubleValue: diastolicValue)
            
            // With a clientRecordId the two samples get derived sync identifiers too (see SyncMetadata.part)
            let systolicSample = HKQuantitySample(type: systolicType, quantity: systolicQuantity, start: startDate, end: endDate,
                                                  metadata: SyncMetadata.part("systolic", of: syncMetadata))
            let diastolicSample = HKQuantitySample(type: diastolicType, quantity: diastolicQuantity, start: startDate, end: endDate,
                                                   metadata: SyncMetadata.part("diastolic", of: syncMetadata))
            
            let correlation = HKCorrelation(type: correlationType, start: startDate, end: endDate, objects: [systolicSample, diastolicSample], metadata: metadataDictionary)
            
            healthStore.save(correlation) { success, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                if success {
                    completion(.success(()))
                } else {
                    completion(.failure(HealthManagerError.operationFailed("Failed to save the sample.")))
                }
            }
            return
        }

        // Handle quantity samples
        let sampleType = try dataType.quantityType()
        let unit = try dataType.writeUnit(pluginUnitIdentifier: unitIdentifier)
        let healthKitValue = try dataType.healthKitValue(fromPlugin: value)
        let quantity = HKQuantity(unit: unit, doubleValue: healthKitValue)
        let sample = HKQuantitySample(type: sampleType, quantity: quantity, start: startDate, end: endDate, metadata: metadataDictionary)

        healthStore.save(sample) { success, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            if success {
                completion(.success(()))
            } else {
                completion(.failure(HealthManagerError.operationFailed("Failed to save the sample.")))
            }
        }
    }

    /// Rejects read-only data types from the write authorization scope up front
    /// instead of authorizing a share grant that every saveSample call would refuse.
    private func rejectReadOnlyWriteTypes(_ writeTypes: [HealthDataType]) throws {
        if writeTypes.contains(.stateOfMind) {
            throw HealthManagerError.invalidDataType("stateOfMind is read-only and cannot be write-authorized")
        }
    }

    private func evaluateAuthorizationStatus(readTypes: [HealthDataType], includeWorkouts: Bool, writeTypes: [HealthDataType], completion: @escaping (AuthorizationStatusPayload) -> Void) {
        let writeStatus = writeAuthorizationStatus(for: writeTypes)

        readAuthorizationStatus(for: readTypes, includeWorkouts: includeWorkouts) { readAuthorized, readDenied in
            let payload = AuthorizationStatusPayload(
                readAuthorized: readAuthorized,
                readDenied: readDenied,
                writeAuthorized: writeStatus.authorized.map { $0.rawValue },
                writeDenied: writeStatus.denied.map { $0.rawValue },
                workoutRouteWriteAuthorized: nil
            )
            completion(payload)
        }
    }

    private func writeAuthorizationStatus(for types: [HealthDataType]) -> (authorized: [HealthDataType], denied: [HealthDataType]) {
        var authorized: [HealthDataType] = []
        var denied: [HealthDataType] = []

        for type in types {
            // Blood pressure share authorization is tracked on the component quantity
            // types, not the correlation type (which always reports notDetermined).
            if type == .bloodPressure {
                if let systolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic),
                   let diastolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic),
                   healthStore.authorizationStatus(for: systolicType) == .sharingAuthorized,
                   healthStore.authorizationStatus(for: diastolicType) == .sharingAuthorized {
                    authorized.append(type)
                } else {
                    denied.append(type)
                }
                continue
            }

            guard let sampleType = try? type.sampleType() else {
                denied.append(type)
                continue
            }

            switch healthStore.authorizationStatus(for: sampleType) {
            case .sharingAuthorized:
                authorized.append(type)
            case .sharingDenied, .notDetermined:
                denied.append(type)
            @unknown default:
                denied.append(type)
            }
        }

        return (authorized, denied)
    }

    private func readAuthorizationStatus(for types: [HealthDataType], includeWorkouts: Bool, completion: @escaping ([String], [String]) -> Void) {
        guard !types.isEmpty || includeWorkouts else {
            completion([], [])
            return
        }

        let group = DispatchGroup()
        let lock = NSLock()
        var authorized: [String] = []
        var denied: [String] = []

        for type in types {
            guard let readSet = try? readAuthorizationObjectTypes(for: type) else {
                denied.append(type.rawValue)
                continue
            }

            group.enter()
            healthStore.getRequestStatusForAuthorization(toShare: emptyWriteTypesSet, read: readSet) { status, error in
                defer { group.leave() }

                if error != nil {
                    lock.lock(); denied.append(type.rawValue); lock.unlock()
                    return
                }

                switch status {
                case .unnecessary:
                    lock.lock(); authorized.append(type.rawValue); lock.unlock()
                case .shouldRequest, .unknown:
                    lock.lock(); denied.append(type.rawValue); lock.unlock()
                @unknown default:
                    lock.lock(); denied.append(type.rawValue); lock.unlock()
                }
            }
        }

        if includeWorkouts {
            group.enter()
            healthStore.getRequestStatusForAuthorization(toShare: emptyWriteTypesSet, read: [HKObjectType.workoutType()]) { status, error in
                defer { group.leave() }

                if error != nil {
                    lock.lock(); denied.append("workouts"); lock.unlock()
                    return
                }

                switch status {
                case .unnecessary:
                    lock.lock(); authorized.append("workouts"); lock.unlock()
                case .shouldRequest, .unknown:
                    lock.lock(); denied.append("workouts"); lock.unlock()
                @unknown default:
                    lock.lock(); denied.append("workouts"); lock.unlock()
                }
            }
        }

        group.notify(queue: .main) {
            completion(authorized, denied)
        }
    }

    private func parseDataType(identifier: String) throws -> HealthDataType {
        guard let type = HealthDataType(rawValue: identifier) else {
            throw HealthManagerError.invalidDataType(identifier)
        }
        return type
    }

    private func parseTypesWithWorkouts(_ identifiers: [String]) throws -> ([HealthDataType], Bool) {
        var types: [HealthDataType] = []
        var includeWorkouts = false
        
        for identifier in identifiers {
            if identifier == "workouts" {
                includeWorkouts = true
            } else {
                guard let type = HealthDataType(rawValue: identifier) else {
                    throw HealthManagerError.invalidDataType(identifier)
                }
                types.append(type)
            }
        }
        
        return (types, includeWorkouts)
    }

    private func parseDate(_ string: String?, defaultValue: Date) throws -> Date {
        guard let value = string else {
            return defaultValue
        }

        if let date = isoFormatter.date(from: value) {
            return date
        }

        throw HealthManagerError.invalidDate(value)
    }

    private func readAuthorizationObjectTypes(for dataType: HealthDataType) throws -> Set<HKObjectType> {
        if dataType == .bloodPressure {
            guard let systolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic),
                  let diastolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic) else {
                throw HealthManagerError.dataTypeUnavailable(dataType.rawValue)
            }
            return [systolicType, diastolicType]
        }

        return [try dataType.sampleType()]
    }

    private func readAuthorizationObjectTypes(for dataTypes: [HealthDataType]) throws -> Set<HKObjectType> {
        var set = Set<HKObjectType>()
        for dataType in dataTypes {
            let types = try readAuthorizationObjectTypes(for: dataType)
            set.formUnion(types)
        }
        return set
    }

    private func sampleTypes(for dataTypes: [HealthDataType]) throws -> Set<HKSampleType> {
        var set = Set<HKSampleType>()
        for dataType in dataTypes {
            // Blood pressure is an HKCorrelationType; requesting SHARE authorization for a
            // correlation type throws an uncatchable NSException. Substitute the component
            // quantity types instead, mirroring readAuthorizationObjectTypes(for:).
            if dataType == .bloodPressure {
                guard let systolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic),
                      let diastolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic) else {
                    throw HealthManagerError.dataTypeUnavailable(dataType.rawValue)
                }
                set.insert(systolicType)
                set.insert(diastolicType)
                continue
            }
            let type = try dataType.sampleType()
            set.insert(type)
        }
        return set
    }

    func queryAggregated(dataTypeIdentifier: String, startDateString: String?, endDateString: String?, bucketString: String?, aggregations aggregationInput: [String], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        do {
            let dataType = try parseDataType(identifier: dataTypeIdentifier)
            
            // Sleep aggregation is not supported as it's categorical data
            if dataType == .sleep {
                completion(.failure(HealthManagerError.operationFailed("Aggregated queries are not supported for sleep data. Use readSamples instead.")))
                return
            }
            
            // Instantaneous measurement types don't support meaningful aggregation
            // These should use readSamples instead
            if dataType == .respiratoryRate || dataType == .oxygenSaturation || dataType == .heartRateVariability {
                completion(.failure(HealthManagerError.operationFailed("Aggregated queries are not supported for \(dataType.rawValue). Use readSamples instead.")))
                return
            }
            
            let quantityType = try dataType.quantityType()
            
            let startDate = try parseDate(startDateString, defaultValue: Date().addingTimeInterval(-86400))
            let endDate = try parseDate(endDateString, defaultValue: Date())
            
            guard endDate >= startDate else {
                completion(.failure(HealthManagerError.invalidDateRange))
                return
            }
            
            // Default bucket is "day".
            let bucket = bucketString ?? "day"

            // Restrict to the same data types and aggregations Android supports, so an identical
            // queryAggregated call behaves the same on both platforms. Cumulative types (steps,
            // distance, calories) support only `sum`; discrete types (heart rate, weight, resting
            // heart rate) support only `average`/`min`/`max`. Every other type is rejected here,
            // mirroring Android's validateAggregation / the per-type default in HealthPlugin.kt.
            let supportedAggregations: Set<String>
            let defaultAggregation: String
            switch dataType {
            case .steps, .distance, .calories, .dietaryWater, .dietaryEnergyConsumed:
                supportedAggregations = ["sum"]
                defaultAggregation = "sum"
            case .heartRate, .weight, .restingHeartRate:
                supportedAggregations = ["average", "min", "max"]
                defaultAggregation = "average"
            default:
                completion(.failure(HealthManagerError.operationFailed("Aggregated queries are not supported for \(dataType.rawValue). Use readSamples instead.")))
                return
            }

            // Normalize to a de-duplicated, order-preserving list of aggregations, falling back to
            // the per-type default when none were requested.
            var aggregations: [String] = []
            for aggregation in (aggregationInput.isEmpty ? [defaultAggregation] : aggregationInput) where !aggregations.contains(aggregation) {
                aggregations.append(aggregation)
            }

            for aggregation in aggregations where !supportedAggregations.contains(aggregation) {
                completion(.failure(HealthManagerError.operationFailed("Unsupported aggregation '\(aggregation)' for \(dataType.rawValue).")))
                return
            }

            // Determine the anchor date and interval based on bucket type
            var anchorComponents = Calendar.current.dateComponents([.year, .month, .day], from: startDate)
            var intervalComponents = DateComponents()
            
            switch bucket {
            case "hour":
                anchorComponents.hour = 0
                intervalComponents.hour = 1
            case "day":
                intervalComponents.day = 1
            case "week":
                intervalComponents.day = 7
            case "month":
                // Note: Using 30 days as an approximation. This may not align exactly with calendar months
                // but provides consistent bucket sizes. For calendar-month accuracy, consider using
                // readSamples with appropriate date ranges instead.
                intervalComponents.day = 30
            default:
                intervalComponents.day = 1
            }
            
            guard let anchor = Calendar.current.date(from: anchorComponents) else {
                completion(.failure(HealthManagerError.operationFailed("Failed to create anchor date")))
                return
            }
            
            // Determine the statistics options by combining the flags for every requested aggregation.
            var options: HKStatisticsOptions = []
            for aggregation in aggregations {
                switch aggregation {
                case "sum":
                    options.insert(.cumulativeSum)
                case "average":
                    options.insert(.discreteAverage)
                case "min":
                    options.insert(.discreteMin)
                case "max":
                    options.insert(.discreteMax)
                default:
                    options.insert(.cumulativeSum)
                }
            }
            
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
            
            let query = HKStatisticsCollectionQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: options,
                anchorDate: anchor,
                intervalComponents: intervalComponents
            )
            
            query.initialResultsHandler = { [weak self] _, collection, error in
                guard let self = self else { return }
                
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let collection = collection else {
                    completion(.success(["samples": []]))
                    return
                }
                
                var samples: [[String: Any]] = []
                
                collection.enumerateStatistics(from: startDate, to: endDate) { statistics, _ in
                    var values: [String: Double] = [:]
                    var primaryValue: Double?

                    for aggregation in aggregations {
                        let value: Double?
                        switch aggregation {
                        case "sum":
                            value = statistics.sumQuantity()?.doubleValue(for: dataType.defaultUnit)
                        case "average":
                            value = statistics.averageQuantity()?.doubleValue(for: dataType.defaultUnit)
                        case "min":
                            value = statistics.minimumQuantity()?.doubleValue(for: dataType.defaultUnit)
                        case "max":
                            value = statistics.maximumQuantity()?.doubleValue(for: dataType.defaultUnit)
                        default:
                            value = statistics.sumQuantity()?.doubleValue(for: dataType.defaultUnit)
                        }

                        if let value = value {
                            let pluginValue = dataType.pluginValue(fromHealthKit: value)
                            values[aggregation] = pluginValue
                            if primaryValue == nil {
                                primaryValue = pluginValue
                            }
                        }
                    }

                    if let primaryValue = primaryValue {
                        let sample: [String: Any] = [
                            "startDate": self.isoFormatter.string(from: statistics.startDate),
                            "endDate": self.isoFormatter.string(from: statistics.endDate),
                            "value": primaryValue,
                            "values": values,
                            "unit": dataType.unitIdentifier
                        ]
                        samples.append(sample)
                    }
                }
                
                completion(.success(["samples": samples]))
            }
            
            healthStore.execute(query)
        } catch {
            completion(.failure(error))
        }
    }

    func queryWorkouts(workoutTypeString: String?, startDateString: String?, endDateString: String?, limit: Int?, ascending: Bool, anchorString: String?, completion: @escaping (Result<[String: Any], Error>) -> Void) {
        let startDate = (try? parseDate(startDateString, defaultValue: Date().addingTimeInterval(-86400))) ?? Date().addingTimeInterval(-86400)
        let endDate = (try? parseDate(endDateString, defaultValue: Date())) ?? Date()

        guard endDate >= startDate else {
            completion(.failure(HealthManagerError.invalidDateRange))
            return
        }

        // The iOS anchor is an ISO 8601 cursor emitted by the previous query.
        // When sorting ascending it advances the lower bound; when sorting descending
        // it pulls the upper bound backward.
        var effectiveStartDate = startDate
        var effectiveEndDate = endDate
        if let anchorString = anchorString {
            let defaultCursor = ascending ? startDate : endDate
            if let anchorDate = try? parseDate(anchorString, defaultValue: defaultCursor) {
                if ascending {
                    effectiveStartDate = anchorDate
                } else {
                    effectiveEndDate = anchorDate
                }
            }
        }

        var predicate = HKQuery.predicateForSamples(withStart: effectiveStartDate, end: effectiveEndDate, options: [])

        // Filter by workout type if specified
        if let workoutTypeString = workoutTypeString, let workoutType = WorkoutType(rawValue: workoutTypeString) {
            let typePredicate: NSPredicate
            if workoutType == .wheelchair {
                typePredicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
                    HKQuery.predicateForWorkouts(with: .wheelchairRunPace),
                    HKQuery.predicateForWorkouts(with: .wheelchairWalkPace),
                ])
            } else if workoutType == .swimmingPool {
                typePredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                    HKQuery.predicateForWorkouts(with: .swimming),
                    HKQuery.predicateForObjects(
                        withMetadataKey: HKMetadataKeySwimmingLocationType,
                        allowedValues: [NSNumber(value: HKWorkoutSwimmingLocationType.pool.rawValue)]
                    ),
                ])
            } else if workoutType == .swimmingOpenWater {
                typePredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                    HKQuery.predicateForWorkouts(with: .swimming),
                    HKQuery.predicateForObjects(
                        withMetadataKey: HKMetadataKeySwimmingLocationType,
                        allowedValues: [NSNumber(value: HKWorkoutSwimmingLocationType.openWater.rawValue)]
                    ),
                ])
            } else {
                typePredicate = HKQuery.predicateForWorkouts(with: workoutType.hkWorkoutActivityType())
            }
            predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [predicate, typePredicate])
        }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: ascending)
        let queryLimit = limit ?? 100

        let workoutSampleType = HKObjectType.workoutType()

        let query = HKSampleQuery(
            sampleType: workoutSampleType,
            predicate: predicate,
            limit: queryLimit,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] _, samples, error in
            guard let self = self else { return }

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let workouts = samples as? [HKWorkout] else {
                completion(.success(["workouts": []]))
                return
            }

            let workoutPayloads = workouts.map { self.workoutToPayload($0) }

            // Generate next anchor if we have results and reached the limit
            var response: [String: Any] = ["workouts": workoutPayloads]
            if !workouts.isEmpty && workouts.count >= queryLimit {
                let lastWorkout = workouts.last!
                let nextAnchorDate = ascending
                    ? lastWorkout.endDate.addingTimeInterval(self.paginationOffsetSeconds)
                    : lastWorkout.startDate.addingTimeInterval(-self.paginationOffsetSeconds)
                response["anchor"] = self.isoFormatter.string(from: nextAnchorDate)
            }

            completion(.success(response))
        }

        healthStore.execute(query)
    }
    
    private func workoutToPayload(_ workout: HKWorkout) -> [String: Any] {
        var payload: [String: Any] = [
            "workoutType": WorkoutType.from(workout: workout).rawValue,
            "duration": Int(workout.duration),
            "startDate": isoFormatter.string(from: workout.startDate),
            "endDate": isoFormatter.string(from: workout.endDate)
        ]

        // Add total energy burned if available
        if let totalEnergyBurned = workout.totalEnergyBurned {
            let energyInKilocalories = totalEnergyBurned.doubleValue(for: HKUnit.kilocalorie())
            payload["totalEnergyBurned"] = energyInKilocalories
        }

        // Add total distance if available
        if let totalDistance = workout.totalDistance {
            let distanceInMeters = totalDistance.doubleValue(for: HKUnit.meter())
            payload["totalDistance"] = distanceInMeters
        }

        // Add source information and platform ID
        addSampleMetadata(workout, to: &payload)

        // Add metadata if available
        if let metadata = workout.metadata, !metadata.isEmpty {
            var metadataDict: [String: String] = [:]
            for (key, value) in metadata {
                if let stringValue = value as? String {
                    metadataDict[key] = stringValue
                } else if let numberValue = value as? NSNumber {
                    metadataDict[key] = numberValue.stringValue
                }
            }
            if !metadataDict.isEmpty {
                payload["metadata"] = metadataDict
            }
        }

        if let events = workout.workoutEvents, !events.isEmpty {
            let lapEvents = events.filter { $0.type == .lap }
            if !lapEvents.isEmpty {
                payload["workoutEvents"] = lapEvents.enumerated().map { index, event in
                    let nextDate = index + 1 < lapEvents.count
                        ? lapEvents[index + 1].date
                        : workout.endDate
                    let durationSeconds = max(0, nextDate.timeIntervalSince(event.date))
                    var lapPayload: [String: Any] = [
                        "type": "lap",
                        "date": isoFormatter.string(from: event.date),
                        "durationSeconds": durationSeconds,
                    ]
                    if let metadata = event.metadata,
                       let lapLength = metadata[HKMetadataKeyLapLength] as? HKQuantity {
                        lapPayload["distanceMeters"] = lapLength.doubleValue(for: HKUnit.meter())
                    }
                    return lapPayload
                }
            }
        }

        return payload
    }
}
