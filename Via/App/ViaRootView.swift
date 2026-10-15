//
//  ViaRootView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Five destinations. Settings, account, and subscription management sit behind an
//  account entry point rather than taking a tab.
//

import SwiftUI

enum ViaTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case practice
    case parish
    case give
    case learn

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .practice: "Practice"
        case .parish: "Parish"
        case .give: "Give"
        case .learn: "Learn"
        }
    }

    /// Outline variants. The system picks the filled variant in the tab bar.
    var symbol: String {
        switch self {
        case .home: "house"
        case .practice: "checkmark.circle"
        case .parish: "building.2"
        case .give: "heart"
        case .learn: "book.closed"
        }
    }
}

struct ViaRootView: View {
    let environment: AppEnvironment

    @State private var selectedTab: ViaTab = .home
    @State private var isShowingAccount = false
    @State private var isShowingMassMode = false

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(ViaTab.home.title, systemImage: ViaTab.home.symbol, value: .home) {
                NavigationStack {
                    HomeView(
                        environment: environment,
                        onSelectPractice: { selectedTab = .practice },
                        onSelectParish: { selectedTab = .parish },
                        onSelectGive: { selectedTab = .give }
                    )
                    .toolbar { accountToolbar }
                }
            }

            Tab(ViaTab.practice.title, systemImage: ViaTab.practice.symbol, value: .practice) {
                NavigationStack {
                    PracticeView(environment: environment)
                        .toolbar { accountToolbar }
                }
            }

            Tab(ViaTab.parish.title, systemImage: ViaTab.parish.symbol, value: .parish) {
                NavigationStack {
                    ParishView(environment: environment)
                        .toolbar { accountToolbar }
                }
            }

            Tab(ViaTab.give.title, systemImage: ViaTab.give.symbol, value: .give) {
                NavigationStack {
                    GivingView()
                        .toolbar { accountToolbar }
                }
            }

            Tab(ViaTab.learn.title, systemImage: ViaTab.learn.symbol, value: .learn) {
                NavigationStack {
                    FormationView()
                        .toolbar { accountToolbar }
                }
            }
        }
        .tint(ViaColors.accent)
        .task { environment.bootstrap() }
        .onChange(of: scenePhase) { _, phase in
            // A visit can lapse while the app is backgrounded, so expiry is
            // re-evaluated on return rather than trusted from the last launch.
            if phase == .active { environment.refreshVisitExpiry() }
        }
        .sheet(isPresented: $isShowingAccount) {
            AccountView(
                environment: environment,
                onEnterMassMode: {
                    isShowingAccount = false
                    isShowingMassMode = true
                }
            )
        }
        .fullScreenCover(isPresented: $isShowingMassMode) {
            MassModeView(environment: environment)
        }
        .alert(
            "Your parish visit has ended",
            isPresented: Binding(
                get: { environment.visitExpiredNotice },
                set: { if !$0 { environment.visitExpiredNotice = false } }
            )
        ) {
            Button("OK") { environment.visitExpiredNotice = false }
        } message: {
            Text("Via is showing your home parish again. You can start a new visit at any time.")
        }
        .viaErrorAlert(environment)
    }

    @ToolbarContentBuilder
    private var accountToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Account", systemImage: "person.crop.circle") {
                isShowingAccount = true
            }
        }
    }
}

/// Settings, privacy, and the less frequent actions.
struct AccountView: View {
    let environment: AppEnvironment
    let onEnterMassMode: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("During worship") {
                    Button("Enter Mass Mode", systemImage: "moon.stars") {
                        onEnterMassMode()
                    }

                    NavigationLink {
                        QuietModeSettingsView(environment: environment)
                    } label: {
                        Label("Quiet Mode", systemImage: "speaker.slash")
                    }
                }

                Section {
                    ViaPlaceholderRow(
                        title: "Account and sign-in",
                        systemImage: "person.crop.circle",
                        detail: "Prototype: this build stores everything on this device only."
                    )
                    ViaPlaceholderRow(
                        title: "Subscription",
                        systemImage: "creditcard",
                        detail: "Prototype: StoreKit products are not configured."
                    )
                    ViaPlaceholderRow(
                        title: "Export or delete my data",
                        systemImage: "square.and.arrow.up",
                        detail: "Required before release. Not implemented in this build."
                    )
                } header: {
                    Text("Account")
                }

                Section {
                    Text("""
                        Your prayer notes, reflections, intentions, and giving history \
                        are private. Via does not share them with your parish, does \
                        not include them in analytics, and does not send them to an \
                        AI service.
                        """)
                    .viaDisclosure()
                } header: {
                    Text("Privacy")
                }
            }
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
