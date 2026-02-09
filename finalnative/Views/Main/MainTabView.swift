import SwiftUI

struct MainTabView: View {
    @StateObject private var workoutVM = WorkoutViewModel()
    @StateObject private var nutritionVM = NutritionViewModel()
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    var body: some View {
        TabView {
            NavigationStack {
                WorkoutListView(viewModel: workoutVM)
            }
            .tabItem { Label("Workouts", systemImage: "figure.run") }
            
            
            NavigationStack {
                ExercisesListView(viewModel: nutritionVM)
            }
            .tabItem { Label("Discover", systemImage: "magnifyingglass") }
            
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.fill") }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .environmentObject(workoutVM) 
    }
}
