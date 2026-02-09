import Foundation


class PersistenceController {
    private let workoutsKey = "saved_workouts"
    
    
    func saveWorkouts(_ workouts: [Workout]) {
        if let encoded = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encoded, forKey: workoutsKey)
        }
    }
    
   
    func loadWorkouts() -> [Workout] {
        if let data = UserDefaults.standard.data(forKey: workoutsKey),
           let decoded = try? JSONDecoder().decode([Workout].self, from: data) {
            return decoded
        }
        return []
    }
}
