import SwiftUI

@main
struct ExploreApp: App {
    init() {
        DeunaTestingAgent.startIfRequested()
    }

    var body: some Scene {
        WindowGroup {
            ExploreAppView(initialConfig: AppBootstrap.initialConfig())
                .preferredColorScheme(.light)
        }
    }
}
