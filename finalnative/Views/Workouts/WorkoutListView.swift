import SwiftUI

struct WorkoutListView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    // UI States
    @State private var selectedDate: Date = Date()
    @State private var searchText = ""
    @State private var isShowingAddForm = false
    @State private var workoutToEdit: Workout?
    @State private var showFavoritesOnly = false

    
    private var calendarDays: [Date] {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysToSubtract = (weekday + 5) % 7
        
        guard let startOfWeek = calendar.date(byAdding: .day, value: -daysToSubtract, to: today) else { return [] }
        
        var days: [Date] = []
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                days.append(date)
            }
        }
        return days
    }

    var filteredWorkouts: [Workout] {
        var list = viewModel.workouts
        
        // 1. Сначала фильтруем по дате
        list = list.filter { workout in
            Calendar.current.isDate(workout.date, inSameDayAs: selectedDate)
        }
        
        // 2. Затем по избранному
        if showFavoritesOnly {
            list = list.filter { $0.isFavorite }
        }
        
        // 3. И поиск
        if !searchText.isEmpty {
            list = list.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
        
        return list
    }
    
    var dailyCalories: Int {
        filteredWorkouts.reduce(0) { $0 + $1.caloriesBurned }
    }

    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. WEEK CALENDAR
                VStack(spacing: 15) {
                    HStack {
                        Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month()))
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        Spacer()
                        
                        if !Calendar.current.isDateInToday(selectedDate) {
                            Button("Today") {
                                withAnimation { selectedDate = Date() }
                            }
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                            .padding(.trailing)
                        }
                    }
                    .padding(.top, 10)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(calendarDays, id: \.self) { date in
                                DayPill(date: date, isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate))
                                    .onTapGesture {
                                        withAnimation {
                                            selectedDate = date
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                    }
                }
                .background(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 5)
                
                // 2. DASHBOARD SUMMARY
                HStack(spacing: 15) {
                    SummaryCard(title: "Workouts", value: "\(filteredWorkouts.count)", icon: "figure.run", color: .blue)
                    SummaryCard(title: "Calories", value: "\(dailyCalories)", icon: "flame.fill", color: .orange)
                }
                .padding(16)
                
                // 3. WORKOUTS LIST
                if filteredWorkouts.isEmpty {
                    Spacer()
                    ContentUnavailableView {
                        Label(searchText.isEmpty ? "Free Day" : "No Results", systemImage: searchText.isEmpty ? "mug.fill" : "magnifyingglass")
                    } description: {
                        Text(searchText.isEmpty ? "No workouts scheduled for this day." : "Could not find any workout matching '\(searchText)'.")
                    } actions: {
                        if searchText.isEmpty {
                            Button("Add Workout") {
                                isShowingAddForm = true
                            }
                            .buttonStyle(.borderedProminent)
                            .cornerRadius(20)
                        }
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(filteredWorkouts) { workout in
                            WorkoutCardView(workout: workout)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .onTapGesture {
                                    workoutToEdit = workout
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        withAnimation { viewModel.toggleFavorite(workout) }
                                    } label: {
                                        Image(systemName: workout.isFavorite ? "star.slash" : "star.fill")
                                    }
                                    .tint(.yellow)
                                }
                        }
                        .onDelete(perform: viewModel.deleteWorkout)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("Schedule")
        .navigationBarTitleDisplayMode(.inline)
        
        .searchable(text: $searchText, placement: .automatic, prompt: "Search activity...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    isShowingAddForm = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                        .font(.system(size: 28))
                        .foregroundColor(.blue)
                }
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    withAnimation { showFavoritesOnly.toggle() }
                } label: {
                    Image(systemName: showFavoritesOnly ? "star.fill" : "star")
                        .foregroundColor(showFavoritesOnly ? .yellow : .primary)
                }
            }
        }
        .sheet(isPresented: $isShowingAddForm) {
            WorkoutFormView(viewModel: viewModel, editingWorkout: nil, defaultDate: selectedDate)
        }
        .sheet(item: $workoutToEdit) { workout in
            WorkoutFormView(viewModel: viewModel, editingWorkout: workout)
        }
    }
}

// MARK: - Components


struct DayPill: View {
    let date: Date
    let isSelected: Bool
    
    var weekDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).uppercased()
    }
    
    var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(weekDay)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
            
            Text(dayNumber)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(isSelected ? .white : .primary)
            
            if isToday {
                Circle()
                    .fill(isSelected ? .white : .blue)
                    .frame(width: 4, height: 4)
            } else {
                Spacer().frame(height: 4)
            }
        }
        .frame(width: 55, height: 85)
        .background(
            ZStack {
                if isSelected {
                    Capsule()
                        .fill(Color.blue)
                        .shadow(color: .blue.opacity(0.4), radius: 8, x: 0, y: 4)
                } else {
                    Capsule()
                        .fill(Color(UIColor.secondarySystemGroupedBackground))
                        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                }
            }
        )
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fontWeight(.medium)
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            Spacer()
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .padding(10)
                .background(color.opacity(0.1))
                .clipShape(Circle())
        }
        .padding(12)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
    }
}
