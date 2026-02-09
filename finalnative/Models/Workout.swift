import Foundation

enum WorkoutCategory: String, CaseIterable, Codable, Hashable {
    case cardio = "Cardio"
    case strength = "Strength"
    case yoga = "Yoga"
    case running = "Running"
    
    var iconName: String {
        switch self {
        case .cardio: return "heart.fill"
        case .strength: return "figure.strengthtraining.traditional"
        case .yoga: return "figure.yoga"
        case .running: return "figure.run"
        }
    }
}

struct Workout: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var date: Date
    var duration: Double
    var caloriesBurned: Int
    var category: WorkoutCategory
    var isFavorite: Bool
    var notes: String
}
