import SwiftUI

struct ExercisesListView: View {
    @ObservedObject var viewModel: NutritionViewModel
    
   
    @State private var currentQuote = "Yoga is the journey of the self, through the self, to the self."
    
    // Quotes
    private let quotes = [
        "Success starts with self-discipline.",
        "Your body can stand almost anything. It’s your mind that you have to convince.",
        "Yoga is the journey of the self, through the self, to the self.",
        "Inhale the future, exhale the past.",
        "Motivation is what gets you started. Habit is what keeps you going.",
        "The pain you feel today will be the strength you feel tomorrow.",
        "Don't stop when you're tired. Stop when you're done."
    ]
    
    // Updated Categories List
    private let categories = ["Cardio", "Yoga", "Strength", "Stretching", "Plyometrics", "Powerlifting"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // 1. MOTIVATION WIDGET
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("Daily Inspiration", systemImage: "sparkles")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white.opacity(0.9))
                                Spacer()
                                Button {
                                    withAnimation {
                                        currentQuote = quotes.randomElement()!
                                    }
                                } label: {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .foregroundColor(.white)
                                }
                            }
                            
                            Text("\"\(currentQuote)\"")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .lineSpacing(4)
                        }
                        .padding(20)
                        .background(
                            // Calm Ocean Gradient
                            LinearGradient(
                                colors: [Color.teal.opacity(0.8), Color.blue.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: .teal.opacity(0.2), radius: 10, x: 0, y: 5)
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        // 2. TRENDING 
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Trending Categories")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    // Manual Category Pills for quick access
                                    CategoryPill(title: "Cardio", icon: "heart.fill", color: .red) {
                                        viewModel.loadData(type: "cardio")
                                    }
                                    CategoryPill(title: "Yoga", icon: "figure.yoga", color: .purple) {
                                        viewModel.loadData(type: "yoga")
                                    }
                                    CategoryPill(title: "Strength", icon: "dumbbell.fill", color: .blue) {
                                        viewModel.loadData(type: "strength")
                                    }
                                    CategoryPill(title: "Stretching", icon: "figure.flexibility", color: .orange) {
                                        viewModel.loadData(type: "stretching")
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        // 3. FILTERS LIST
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Browse All")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(categories, id: \.self) { category in
                                        FilterPill(
                                            title: category,
                                            isSelected: viewModel.currentCategory == category
                                        ) {
                                            viewModel.loadData(type: category.lowercased())
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        // 4. EXERCISES LIST
                        VStack(alignment: .leading) {
                            HStack {
                                Text(viewModel.currentCategory + " Exercises")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Spacer()
                                if viewModel.isLoading {
                                    ProgressView()
                                }
                            }
                            .padding(.horizontal)
                            
                            if viewModel.items.isEmpty && !viewModel.isLoading {
                                ContentUnavailableView("No exercises found", systemImage: "figure.mind.and.body")
                                    .padding(.top, 40)
                                    .foregroundColor(.secondary)
                            } else {
                                LazyVStack(spacing: 16) {
                                    ForEach(viewModel.items, id: \.name) { exercise in
                                        ExerciseRowCard(exercise: exercise)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Discover")
            .onAppear {
                if viewModel.items.isEmpty {
                    viewModel.loadData() // Loads Cardio by default
                }
            }
        }
    }
}

// MARK: - Components

struct ExerciseRowCard: View {
    let exercise: ExerciseInfo
    
    var body: some View {
        Link(destination: URL(string: "https://www.youtube.com/results?search_query=\(exercise.name.replacingOccurrences(of: " ", with: "+"))+exercise")!) {
            HStack(spacing: 16) {
                SmartExerciseIcon(name: exercise.name)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name.capitalized)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack {
                        if let muscle = exercise.muscle {
                            Text(muscle.capitalized)
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.teal)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.teal.opacity(0.1))
                                .cornerRadius(4)
                        }
                        
                        Text(exercise.difficulty?.capitalized ?? "General")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray.opacity(0.5))
            }
            .padding(12)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
        }
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.1))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.blue.opacity(0.3), lineWidth: isSelected ? 0 : 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// Clickable Category Pill for Trending Section
struct CategoryPill: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .cornerRadius(12)
        }
    }
}

struct SmartExerciseIcon: View {
    let name: String
    
    var iconName: String {
        let n = name.lowercased()
        if n.contains("run") || n.contains("jog") { return "figure.run" }
        if n.contains("walk") || n.contains("hike") { return "figure.walk" }
        if n.contains("swim") { return "figure.pool.swim" }
        if n.contains("bike") || n.contains("cycle") { return "bicycle" }
        if n.contains("yoga") { return "figure.yoga" }
        if n.contains("jump") || n.contains("rope") { return "figure.jumprope" }
        if n.contains("box") || n.contains("kick") { return "figure.kickboxing" }
        if n.contains("dance") { return "figure.dance" }
        if n.contains("stair") || n.contains("climb") { return "figure.stairs" }
        if n.contains("stretch") { return "figure.flexibility" }
        return "figure.core.training"
    }
    
    var bgColor: Color {
        let colors: [Color] = [.blue, .purple, .orange, .pink, .teal, .indigo, .green]
        let index = abs(name.hashValue) % colors.count
        return colors[index]
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(bgColor.opacity(0.1))
                .frame(width: 50, height: 50)
            
            Image(systemName: iconName)
                .font(.system(size: 24))
                .foregroundColor(bgColor)
        }
    }
}
