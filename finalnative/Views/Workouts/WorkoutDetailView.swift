import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: workout.category.iconName)
                            .foregroundColor(.blue)
                        Text(workout.category.rawValue)
                            .font(.subheadline)
                            .fontWeight(.bold)
                    }
                    
                    Text(workout.title)
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                    
                    Text(workout.date.formatted(date: .long, time: .omitted))
                        .foregroundColor(.secondary)
                }
                .padding()
                
                
                HStack(spacing: 20) {
                    MetricView(label: "Duration", value: "\(Int(workout.duration)) min", icon: "clock")
                    MetricView(label: "Calories", value: "\(workout.caloriesBurned)", icon: "flame.fill")
                }
                .padding(.horizontal)
                
                
                if !workout.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.headline)
                        Text(workout.notes)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(10)
                    }
                    .padding()
                }
                
                Spacer()
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}


struct MetricView: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
}
