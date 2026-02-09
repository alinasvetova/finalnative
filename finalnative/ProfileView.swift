import SwiftUI

struct ProfileView: View {
    // Data stored in UserDefaults
    @AppStorage("userName") private var userName = "User"
    @AppStorage("userEmail") private var userEmail = ""
    @AppStorage("userPhone") private var userPhone = ""
    @AppStorage("userWeight") private var userWeight = ""
    @AppStorage("userHeight") private var userHeight = "" // Новое поле: Рост
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    // UI States
    @State private var isEditing = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            ZStack {
                // Background Color
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        
                        // 1. Header & Avatar Section (Clean & Minimal)
                        VStack(spacing: 15) {
                            // Top Bar with Edit Button
                            HStack {
                                Spacer()
                                Button {
                                    withAnimation(.spring()) {
                                        isEditing.toggle()
                                    }
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: isEditing ? "checkmark.circle.fill" : "pencil.circle.fill")
                                        Text(isEditing ? "Done" : "Edit")
                                    }
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 10)
                            
                            // Avatar
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 130, height: 130)
                                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                                
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .foregroundColor(.gray.opacity(0.3))
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                                
                                if isEditing {
                                    Circle()
                                        .fill(Color.black.opacity(0.3))
                                        .frame(width: 120, height: 120)
                                        .overlay {
                                            Image(systemName: "camera.fill")
                                                .foregroundColor(.white)
                                                .font(.title)
                                        }
                                }
                            }
                            
                            // Name Display
                            VStack(spacing: 8) {
                                if isEditing {
                                    TextField("Enter Name", text: $userName)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .multilineTextAlignment(.center)
                                        .padding(10)
                                        .background(Color.white)
                                        .cornerRadius(10)
                                        .shadow(color: .black.opacity(0.05), radius: 2)
                                        .padding(.horizontal, 40)
                                } else {
                                    Text(userName.isEmpty ? "Your Name" : userName)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                }
                                
                                Text("Premium Member")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(Color.blue))
                            }
                        }
                        .padding(.bottom, 10)

                        // 2. Info Cards
                        VStack(spacing: 16) {
                            // Contact Info Card
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Contact Information", systemImage: "person.text.rectangle")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                
                                CustomRow(icon: "envelope.fill", title: "Email", value: $userEmail, isEditing: isEditing, keyboard: .emailAddress)
                                Divider()
                                CustomRow(icon: "phone.fill", title: "Phone", value: $userPhone, isEditing: isEditing, keyboard: .phonePad)
                            }
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                            
                            // Physical Stats Card
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Physical Stats", systemImage: "figure.arms.open")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                
                                CustomRow(icon: "scalemass.fill", title: "Weight (kg)", value: $userWeight, isEditing: isEditing, keyboard: .decimalPad)
                                Divider()
                                CustomRow(icon: "ruler.fill", title: "Height (cm)", value: $userHeight, isEditing: isEditing, keyboard: .numberPad) // Added Height
                            }
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                            
                            // Settings Card
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Preferences", systemImage: "gearshape.fill")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                
                                Toggle(isOn: $isDarkMode) {
                                    Text("Dark Mode")
                                        .fontWeight(.medium)
                                }
                                .tint(.blue)
                            }
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                        }
                        .padding(.horizontal)
                        
                        // 3. Action Buttons
                        if isEditing {
                            VStack(spacing: 15) {
                                Button {
                                    validateAndSave()
                                } label: {
                                    Text("Save Changes")
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .fontWeight(.bold)
                                        .cornerRadius(14)
                                        .shadow(color: .blue.opacity(0.3), radius: 5, x: 0, y: 3)
                                }
                                
                                Button(role: .destructive) {
                                    resetData()
                                } label: {
                                    Text("Reset Data")
                                        .foregroundColor(.red)
                                        .font(.subheadline)
                                        .padding(10)
                                }
                            }
                            .padding(20)
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .alert("Notification", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    // Logic & Validation
    private func validateAndSave() {
        // 1. Name Validation
        if userName.trimmingCharacters(in: .whitespaces).count < 2 {
            alertMessage = "Name is too short. Please enter at least 2 characters."
            showAlert = true
            return
        }
        
        // 2. Email Validation (Regex)
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        if !userEmail.isEmpty && !emailPred.evaluate(with: userEmail) {
            alertMessage = "Invalid email format. Please check your email."
            showAlert = true
            return
        }
        
        // 3. Phone Validation
        let phoneCleaned = userPhone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if !userPhone.isEmpty && phoneCleaned.count < 10 {
            alertMessage = "Phone number is too short (min 10 digits)."
            showAlert = true
            return
        }
        
        // 4. Weight Validation
        if let weight = Double(userWeight), (weight < 20 || weight > 300) {
            alertMessage = "Please enter a realistic weight (20 - 300 kg)."
            showAlert = true
            return
        }
        
        // 5. Height Validation
        if let height = Double(userHeight), (height < 50 || height > 250) {
            alertMessage = "Please enter a realistic height (50 - 250 cm)."
            showAlert = true
            return
        }
        
        // Success
        alertMessage = "Profile updated successfully!"
        showAlert = true
        withAnimation {
            isEditing = false
        }
    }
    
    private func resetData() {
        userName = ""
        userEmail = ""
        userPhone = ""
        userWeight = ""
        userHeight = ""
        isDarkMode = false
    }
}

// Helper View for Rows
struct CustomRow: View {
    let icon: String
    let title: String
    @Binding var value: String
    let isEditing: Bool
    var keyboard: UIKeyboardType = .default
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
            }
            
            if isEditing {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("Enter \(title)", text: $value)
                        .keyboardType(keyboard)
                        .font(.body)
                }
            } else {
                Text(title)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                Spacer()
                Text(value.isEmpty ? "-" : value)
                    .foregroundColor(.secondary)
            }
        }
        .frame(height: 40)
    }
}
