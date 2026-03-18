import SwiftUI
import SwiftData

@main
struct Salon_Great_MindsApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    var body: some View {
        LoadingScreen()
            .preferredColorScheme(.light)
            .modelContainer(for: [
                UserChallendge.self,
                ChallendgeModel.self,
                ReflectionModel.self,
                UserHabitModel.self
            ])
    }
}

#Preview {
    RootView()
}
