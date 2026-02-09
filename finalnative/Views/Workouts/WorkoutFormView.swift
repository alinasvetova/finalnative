import SwiftUI

struct WorkoutFormView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: WorkoutViewModel
    
    var editingWorkout: Workout?
    var defaultDate: Date? = nil
    
    @State private var title: String = ""
    @State private var category: WorkoutCategory = .cardio
    @State private var date: Date = Date()
    @State private var duration: Double = 30
    @State private var calories: String = ""
    @State private var isFavorite: Bool = false
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Workout Title", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(WorkoutCategory.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                }
                
                Section("Metrics") {
                    
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    
                    Stepper("Duration: \(Int(duration)) min", value: $duration, in: 5...300, step: 5)
                    TextField("Calories", text: $calories)
                        .keyboardType(.numberPad)
                    
                    Toggle("Favorite", isOn: $isFavorite)
                        .tint(.yellow)
                }
                
                Section("Notes") {
                    TextField("Add notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle(editingWorkout == nil ? "New Activity" : "Edit Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveWorkout()
                    }
                    .fontWeight(.bold)
                    .disabled(title.isEmpty)
                }
            }
            .onAppear {
                setupForm()
            }
        }
    }
    
    private func setupForm() {
        if let workout = editingWorkout {
            
            title = workout.title
            category = workout.category
            date = workout.date
            duration = workout.duration
            calories = String(workout.caloriesBurned)
            isFavorite = workout.isFavorite
            notes = workout.notes
        } else if let passedDate = defaultDate {
            
            date = passedDate
        }
    }
    
    private func saveWorkout() {
        let workout = Workout(
            id: editingWorkout?.id ?? UUID(),
            title: title,
            date: date,
            duration: duration,
            caloriesBurned: Int(calories) ?? 0,
            category: category,
            isFavorite: isFavorite,
            notes: notes
        )
        viewModel.addOrUpdate(workout)
        dismiss()
    }
}
