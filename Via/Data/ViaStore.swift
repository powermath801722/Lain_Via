//
//  ViaStore.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Opening the reader's store, versioned for safe migration, and recovering
//  when it cannot open instead of crashing at launch.
//
//  Before changing any @Model after release: copy today's models into
//  `ViaSchemaV1` as nested types, add `ViaSchemaV2` with the new shape, and
//  add a stage to `ViaMigrationPlan`. Until then V1 describes the models as
//  they are, so the first release ships with a version to migrate from.
//

import Foundation
import SwiftData

/// The first released shape of the store.
nonisolated enum ViaSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { ViaSchema.models }
}

/// Every version, oldest first, and how to move between them.
nonisolated enum ViaMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [ViaSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

/// Opens stores for the app, the UI tests, and the App Intents.
nonisolated enum ViaStore {

    /// Where the store lives — SwiftData's default location, so data saved
    /// before versioning is kept.
    static var url: URL {
        URL.applicationSupportDirectory.appending(path: "default.store")
    }

    /// The reader's store on this device.
    static func openPersistent() throws -> ModelContainer {
        let schema = Schema(versionedSchema: ViaSchemaV1.self)
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        let configuration = ModelConfiguration(schema: schema, url: url)
        return try ModelContainer(
            for: schema,
            migrationPlan: ViaMigrationPlan.self,
            configurations: [configuration]
        )
    }

    /// A store that disappears when the app quits — for UI tests that need a
    /// fresh start every run.
    static func openInMemory() throws -> ModelContainer {
        let schema = Schema(versionedSchema: ViaSchemaV1.self)
        let configuration = ModelConfiguration(
            "via-ui-tests-\(UUID().uuidString)", schema: schema, isStoredInMemoryOnly: true
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    /// Deletes the store and its journal files. Only ever called after the
    /// reader confirms, from the recovery screen.
    static func deletePersistentStore() throws {
        let fileManager = FileManager.default
        for suffix in ["", "-shm", "-wal"] {
            let file = URL(filePath: url.path() + suffix)
            if fileManager.fileExists(atPath: file.path()) {
                try fileManager.removeItem(at: file)
            }
        }
    }
}

/// Opens the store at launch and holds what the app runs on, or the error.
@Observable
final class ViaLauncher {
    enum State {
        case ready(ModelContainer, AppEnvironment)
        case failed(String)
    }

    private(set) var state: State

    /// The environment, once the store is open — for App Intents, which may
    /// run before any window appears.
    var environment: AppEnvironment? {
        if case .ready(_, let environment) = state { environment } else { nil }
    }

    private let usesInMemoryStore: Bool

    init(usesInMemoryStore: Bool = false) {
        self.usesInMemoryStore = usesInMemoryStore
        self.state = Self.open(inMemory: usesInMemoryStore)
    }

    /// Tries again, as after freeing storage space.
    func retry() {
        state = Self.open(inMemory: usesInMemoryStore)
    }

    /// Deletes the store and starts fresh. Nothing on this device can be
    /// recovered afterward.
    func resetAndOpen() {
        do {
            try ViaStore.deletePersistentStore()
        } catch {
            state = .failed(error.localizedDescription)
            return
        }
        retry()
    }

    private static func open(inMemory: Bool) -> State {
        do {
            let container = inMemory ? try ViaStore.openInMemory() : try ViaStore.openPersistent()
            let environment = AppEnvironment(
                context: container.mainContext,
                vault: inMemory ? InMemoryCredentialVault() : KeychainCredentialVault()
            )
            return .ready(container, environment)
        } catch {
            return .failed(error.localizedDescription)
        }
    }
}
