import Foundation


struct FitnessGoal: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var targetValue: Double
    var currentValue: Double
    var isCompleted: Bool
    
    
    var progress: Double {
        guard targetValue > 0 else { return 0 }
        return min(currentValue / targetValue, 1.0)
    }
}
