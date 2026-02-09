import Foundation


struct ExerciseInfo: Codable, Hashable {
    let name: String
    let type: String?        // Может отсутствовать
    let muscle: String?      // Может отсутствовать
    let equipment: String?   // Может отсутствовать
    let difficulty: String?  // Может отсутствовать
    let instructions: String? // Может отсутствовать
    
    
    var safeMuscle: String { muscle ?? "General" }
    var safeEquipment: String { equipment ?? "None" }
}
