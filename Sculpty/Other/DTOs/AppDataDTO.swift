//
//  AppDataDTO.swift
//  Sculpty
//
//  Created by Sean Lindsay on 5/17/25.
//

import Foundation

struct AppDataDTO: Codable {
    var exercises: [ExerciseDTO]
    var workouts: [WorkoutDTO]
    var workoutLogs: [WorkoutLogDTO]
    var measurements: [MeasurementDTO]
    var customFoods: [CustomFoodDTO]
    var caloriesLogs: [CaloriesLogDTO]
    var waterLogs: [WaterLogDTO]?
    var userSettings: UserSettingsDTO?
    
    func toModels() -> (
        exercises: [Exercise],
        workouts: [Workout],
        workoutLogs: [WorkoutLog],
        measurements: [Measurement],
        customFoods: [CustomFood],
        caloriesLogs: [CaloriesLog],
        waterLogs: [WaterLog]
    ) {
        let exerciseModels = exercises.map { $0.toModel() }
        let exerciseMap = Dictionary(uniqueKeysWithValues: exerciseModels.map { ($0.id, $0) })
        
        let workoutModels = workouts.map { $0.toModel(exerciseMap: exerciseMap) }
        
        var allSetModels: [ExerciseSet] = []
        for workout in workoutModels {
            for workoutExercise in workout.exercises {
                allSetModels.append(contentsOf: workoutExercise.sets)
            }
        }
        let setMap = Dictionary(uniqueKeysWithValues: allSetModels.map { ($0.id, $0) })
        
        let workoutLogModels = workoutLogs.map { $0.toModel(exerciseMap: exerciseMap, setMap: setMap) }
        let measurementModels = measurements.map { $0.toModel() }
        let customFoodModels = customFoods.map { $0.toModel() }
        let caloriesLogModels = caloriesLogs.map { $0.toModel() }
        let waterLogModels = (waterLogs ?? []).map { $0.toModel() }
        
        return (
            exercises: exerciseModels,
            workouts: workoutModels,
            workoutLogs: workoutLogModels,
            measurements: measurementModels,
            customFoods: customFoodModels,
            caloriesLogs: caloriesLogModels,
            waterLogs: waterLogModels
        )
    }
    
    static func export( // swiftlint:disable:this function_parameter_count
        exercises: [Exercise],
        workouts: [Workout],
        workoutLogs: [WorkoutLog],
        measurements: [Measurement],
        customFoods: [CustomFood],
        caloriesLogs: [CaloriesLog],
        waterLogs: [WaterLog],
        includeSettings: Bool = true
    ) -> Data? {
        let exerciseDTOs = exercises.map { ExerciseDTO(from: $0) }
        let workoutDTOs = workouts.map { WorkoutDTO(from: $0) }
        let workoutLogDTOs = workoutLogs.map { WorkoutLogDTO(from: $0) }
        let measurementDTOs = measurements.map { MeasurementDTO(from: $0) }
        let customFoodDTOs = customFoods.map { CustomFoodDTO(from: $0) }
        let caloriesLogDTOs = caloriesLogs.map { CaloriesLogDTO(from: $0) }
        let waterLogDTOs = waterLogs.map { WaterLogDTO(from: $0) }
        
        let userSettingsDTO = includeSettings ? UserSettingsDTO(from: CloudSettings.shared) : nil
        
        let appData = AppDataDTO(
            exercises: exerciseDTOs,
            workouts: workoutDTOs,
            workoutLogs: workoutLogDTOs,
            measurements: measurementDTOs,
            customFoods: customFoodDTOs,
            caloriesLogs: caloriesLogDTOs,
            waterLogs: waterLogDTOs,
            userSettings: userSettingsDTO
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let jsonData = try encoder.encode(appData)
            
            let base64String = jsonData.base64EncodedString()
            guard let base64Data = base64String.data(using: .utf8) else {
                debugLog("Error converting base64 string to data")
                
                return nil
            }
            
            return base64Data
        } catch {
            debugLog("Error encoding app data: \(error.localizedDescription)")
            
            return nil
        }
    }
    
    static func `import`(from data: Data) -> AppDataDTO? {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        if let base64String = String(data: data, encoding: .utf8),
           let decodedData = Data(base64Encoded: base64String) {
            do {
                return try decoder.decode(AppDataDTO.self, from: decodedData)
            } catch {
                debugLog("Error decoding Base64 encoded app data: \(error.localizedDescription)")
            }
        }
        
        do {
            return try decoder.decode(AppDataDTO.self, from: data)
        } catch {
            debugLog("Error decoding app data: \(error.localizedDescription)")
            
            return nil
        }
    }
}
