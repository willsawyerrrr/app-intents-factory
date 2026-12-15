import SwiftUI

@main
struct FactoryApp: App {
    init() {
        Telemetry.bootstrap(namespace: "app-intents-factory", service: "ios")
        Log.info("Launched")
    }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
