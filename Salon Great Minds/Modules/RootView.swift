import SwiftUI
import SwiftData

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
