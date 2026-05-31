import SwiftUI
import FirebaseCore

@main
struct PersonalBrandApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
