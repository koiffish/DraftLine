import SwiftUI

@main
struct DraftLineApp: App {
    init() {
        #if DEBUG
        Blueprint.selfCheck()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
