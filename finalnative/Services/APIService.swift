import Foundation

class APIService {
   
    private let apiKey = "l6WBC9DjL32dZ9cLCvF4uOczh43Zzs9MQxAW3t4T"
    
   
    func fetchExercises(type: String = "cardio", completion: @escaping (Result<[ExerciseInfo], Error>) -> Void) {
        
        let queryType = type.lowercased()
        guard let url = URL(string: "https://api.api-ninjas.com/v1/exercises?type=\(queryType)") else { return }
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            do {
                let decodedData = try JSONDecoder().decode([ExerciseInfo].self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decodedData))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
