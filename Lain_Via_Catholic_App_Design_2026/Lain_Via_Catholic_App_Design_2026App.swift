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
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
