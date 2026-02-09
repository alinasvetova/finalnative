import Foundation
import Combine

class NutritionViewModel: ObservableObject {
    @Published var items: [ExerciseInfo] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    
    @Published var currentCategory: String = "Cardio"
    
    private let apiService = APIService()
    
    
    func loadData(type: String = "cardio") {
        isLoading = true
        errorMessage = nil
        currentCategory = type.capitalized
        
        
        items = []
        
        apiService.fetchExercises(type: type) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let data):
                    self?.items = data
                case .failure(let error):
                    self?.errorMessage = "Failed to load: \(error.localizedDescription)"
                }
            }
        }
    }
}
