import SwiftData
import SwiftUI

@main
struct RenderRollApp: App {
    @StateObject private var accessPolicy = AccessPolicy()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            FilmRoll.self,
            FilmPhoto.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create SwiftData container: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(accessPolicy)
                .tint(.white)
        }
        .modelContainer(sharedModelContainer)
    }
}
