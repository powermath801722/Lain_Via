//
//  AppEnvironment.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Owns the engines and is the one place that converts a thrown error into
//  something the interface can show. A failed save is never swallowed.
//

import Foundation
import SwiftData
import SwiftUI

@Observable
final class AppEnvironment {
    let practiceEngine: PracticeEngine
    let parishStore: ParishContextStore

    /// Set when an operation fails. Views present it and clear it.
    var errorMessage: String?

    /// Set when a temporary visit lapsed while the app was not running, so the
    /// user is told rather than silently moved back to their home parish.
    var visitExpiredNotice: Bool = false

    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.calendar = calendar
        self.practiceEngine = PracticeEngine(context: context, calendar: calendar)
        self.parishStore = ParishContextStore(context: context, calendar: calendar)
    }

    /// Prepares the store for use. Safe to call on every launch.
    func bootstrap(at date: Date = Date()) {
        perform {
            try practiceEngine.seedDefaultRuleOfLifeIfEmpty()
        }

        // Cache the illustrative parishes so parish selection has something to show.
        for parish in SampleContent.parishes {
            perform { try parishStore.cache(parish) }
        }

        perform {
            if try parishStore.parishContext().homeParishID == nil {
                // An illustrative starting parish. Real onboarding asks the user.
                try parishStore.setHomeParish(SampleContent.saintBrigidID)
            }
        }

        refreshVisitExpiry(at: date)
    }

    /// Drops a lapsed visit and records whether one was actually dropped.
    func refreshVisitExpiry(at date: Date = Date()) {
        perform {
            if try parishStore.pruneExpiredVisit(at: date) {
                visitExpiredNotice = true
            }
        }
    }

    // MARK: - Error handling

    /// Runs a **write** triggered by the user, surfacing any failure instead of
    /// discarding it.
    ///
    /// Only call this from an action closure. There is deliberately no
    /// error-recording equivalent for reads: a read happens while SwiftUI is
    /// evaluating a view body, and setting `errorMessage` there would mutate
    /// observable state during view update. Views read with `try?` and render an
    /// empty state instead.
    func perform(_ operation: () throws -> Void) {
        do {
            try operation()
        } catch {
            errorMessage = Self.message(for: error)
        }
    }

    private static func message(for error: any Error) -> String {
        switch error {
        case PracticeEngineError.unknownHabit, ParishContextError.unknownParish:
            "That item could no longer be found. Pull to refresh and try again."
        case PracticeEngineError.saveFailed, ParishContextError.saveFailed:
            "Your change could not be saved. Please try again."
        case ParishContextError.invalidVisit(.endsBeforeItStarts):
            "A visit has to end after it begins. Choose a later end date."
        case ParishContextError.invalidVisit(.visitingHomeParish):
            "This is already your home parish, so there is nothing to visit."
        default:
            "Something went wrong. Please try again."
        }
    }
}

/// Presents `AppEnvironment.errorMessage` as an alert.
struct ViaErrorAlert: ViewModifier {
    @Bindable var environment: AppEnvironment

    func body(content: Content) -> some View {
        content.alert(
            "Something went wrong",
            isPresented: Binding(
                get: { environment.errorMessage != nil },
                set: { if !$0 { environment.errorMessage = nil } }
            )
        ) {
            Button("OK") { environment.errorMessage = nil }
        } message: {
            Text(environment.errorMessage ?? "")
        }
    }
}

extension View {
    func viaErrorAlert(_ environment: AppEnvironment) -> some View {
        modifier(ViaErrorAlert(environment: environment))
    }
}
