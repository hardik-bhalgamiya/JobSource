import SwiftUI

@main
struct JobBoardApp: App {
    
    // MARK: - Dependency Container
    private let container: DependencyContainer
    
    init() {
        self.container = DependencyContainer()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(container.makeJobListViewModel())
                .preferredColorScheme(.light)
        }
    }
}
