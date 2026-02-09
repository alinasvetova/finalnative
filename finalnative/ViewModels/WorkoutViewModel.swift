import Foundation
import SwiftUI
import FirebaseDatabase
import Combine

class WorkoutViewModel: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var isLoading: Bool = false
    
    // Database reference
    private let db = Database.database().reference().child("workouts")
    
    init() {
        observeFirebaseData()
    }

    // Read Data
    func observeFirebaseData() {
        isLoading = true
        db.observe(.value) { [weak self] snapshot in
            var fetchedWorkouts: [Workout] = []
            
            for child in snapshot.children {
                if let snapshot = child as? DataSnapshot,
                   let value = snapshot.value as? [String: Any] {
                    
                    // Manual data parsing for reliability
                    let idString = value["id"] as? String ?? UUID().uuidString
                    let title = value["title"] as? String ?? "Unknown"
                    let duration = value["duration"] as? Double ?? 0.0
                    let calories = value["calories"] as? Int ?? 0
                    let categoryString = value["category"] as? String ?? "Cardio"
                    let isFavorite = value["isFavorite"] as? Bool ?? false
                    let notes = value["notes"] as? String ?? ""
                    let dateNum = value["date"] as? TimeInterval ?? Date().timeIntervalSince1970
                    
                    let workout = Workout(
                        id: UUID(uuidString: idString) ?? UUID(),
                        title: title,
                        date: Date(timeIntervalSince1970: dateNum),
                        duration: duration,
                        caloriesBurned: calories,
                        category: WorkoutCategory(rawValue: categoryString) ?? .cardio,
                        isFavorite: isFavorite,
                        notes: notes
                    )
                    fetchedWorkouts.append(workout)
                }
            }
            
            DispatchQueue.main.async {
                self?.workouts = fetchedWorkouts.sorted(by: { $0.date > $1.date })
                self?.isLoading = false
            }
        }
    }

    // Create and Update
    func addOrUpdate(_ workout: Workout) {
        // Convert workout to simple dictionary
        let workoutDict: [String: Any] = [
            "id": workout.id.uuidString,
            "title": workout.title,
            "date": workout.date.timeIntervalSince1970, // Save as number
            "duration": workout.duration,
            "calories": workout.caloriesBurned,
            "category": workout.category.rawValue,
            "isFavorite": workout.isFavorite,
            "notes": workout.notes
        ]
        
        print("Saving: \(workout.title)")
        
        db.child(workout.id.uuidString).setValue(workoutDict) { error, _ in
            if let error = error {
                print("Firebase error: \(error.localizedDescription)")
            } else {
                print("Successfully saved!")
            }
        }
    }

    // Delete
    func deleteWorkout(at offsets: IndexSet) {
        offsets.forEach { index in
            let workout = workouts[index]
            db.child(workout.id.uuidString).removeValue()
        }
    }
    
    func toggleFavorite(_ workout: Workout) {
        var updatedWorkout = workout
        updatedWorkout.isFavorite.toggle()
        addOrUpdate(updatedWorkout)
    }
}
