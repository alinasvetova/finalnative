import SwiftUI

struct WorkoutCardView: View {
    let workout: Workout
    
    
    var categoryColor: Color {
        switch workout.category {
        case .cardio: return .red
        case .strength: return .purple
        case .yoga: return .orange
        case .running: return .blue
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [categoryColor.opacity(0.2), categoryColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: workout.category.iconName)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(categoryColor)
            }
            
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(workout.title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if workout.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                            .padding(6)
                            .background(Color.yellow.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
                
                
                HStack(spacing: 12) {
                    Label {
                        Text("\(Int(workout.duration)) min")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    } icon: {
                        Image(systemName: "clock")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                    
                    Label {
                        Text("\(workout.caloriesBurned) kcal")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    } icon: {
                        Image(systemName: "flame")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground)) // White in Light Mode, Dark Gray in Dark Mode
        .cornerRadius(20)
        
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
