import SwiftUI
import FirebaseCore

@main
struct FitFlowApp: App {
    
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
