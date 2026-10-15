//
//  Lain_Via_Catholic_App_Design_2026App.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Created by Jacob Ignatius Lain on 10/14/26.
//

import SwiftUI
import SwiftData

@main
struct Lain_Via_Catholic_App_Design_2026App: App {
    private let modelContainer: ModelContainer
    @State private var environment: AppEnvironment

    init() {
        let schema = Schema(ViaSchema.models)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
            self.modelContainer = container
            self._environment = State(
                initialValue: AppEnvironment(context: container.mainContext)
            )
        } catch {
            // A store that cannot open is unrecoverable at launch. Before release
            // this must become a recovery path — offer to reset the local store —
            // rather than a crash in front of the user.
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ViaRootView(environment: environment)
        }
        .modelContainer(modelContainer)
    }
}
