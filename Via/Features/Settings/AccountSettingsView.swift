//
//  AccountView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Settings, privacy, membership, and the reader's control over their data.
//

import SwiftUI

/// Settings, privacy, and the less frequent actions.
struct AccountView: View {
    @Bindable var environment: AppEnvironment
    let onEnterMassMode: () -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var isEditingProfile = false
    @State private var isConfirmingDelete = false
    @State private var exportText: String?

    private var profile: AccountProfile? {
        (try? environment.accountStore.profile()) ?? nil
    }

    private var isQuiet: Bool {
        (try? environment.parishStore.isQuietModeEnabled()) ?? false
    }

    var body: some View {
        NavigationStack {
            List {
                profileSection

                Section("During worship") {
                    Button("Enter Mass Mode", systemImage: "moon.stars") {
                        onEnterMassMode()
                    }

                    NavigationLink {
                        QuietModeSettingsView(environment: environment)
                    } label: {
                        LabeledContent {
                            Text(isQuiet ? "On" : "Off")
                        } label: {
                            Label("Quiet Mode", systemImage: "speaker.slash")
                        }
                    }
                }

                Section {
                    Toggle(isOn: $environment.transfersSolemnitiesToSunday) {
                        Label("Sunday transfers", systemImage: "calendar")
                    }
                    .tint(ViaColors.accent)
                } header: {
                    Text("Liturgical calendar")
                } footer: {
                    Text("Moves Epiphany, Ascension, and Corpus Christi to Sunday, as in most of the United States. Match your bishops’ conference.")
                }

                Section {
                    NavigationLink {
                        MembershipView()
                    } label: {
                        Label("Plans", systemImage: "graduationcap")
                    }
                } header: {
                    Text("Membership")
                } footer: {
                    Text("Prayer, the sacraments, parish information, giving, and your own data are never behind a subscription.")
                }

                dataSection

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

                aboutSection
            }
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $isEditingProfile) {
                ProfileEditor(environment: environment, profile: profile)
            }
            .confirmationDialog(
                "Delete everything Via has stored?",
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button("Delete all my data", role: .destructive) {
                    environment.deleteAllDataAndReset()
                    exportText = nil
                }
            } message: {
                Text("Your practices, records, journal, intentions, profile, and parish choices will be removed from this device. This cannot be undone.")
            }
        }
    }

    // MARK: - Profile

    @ViewBuilder
    private var profileSection: some View {
        Section {
            if let profile {
                HStack(spacing: ViaSpacing.medium) {
                    Text(profile.initials)
                        .font(.system(.title2, design: .serif).weight(.semibold))
                        .foregroundStyle(ViaColors.onEmphasisSurface)
                        .frame(width: 56, height: 56)
                        .background(ViaColors.emphasisSurface, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(profile.displayName).font(.headline)
                        if let email = profile.email {
                            Text(email).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Text("Since \(profile.createdAt.formatted(date: .abbreviated, time: .omitted)) · on this device")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, ViaSpacing.xSmall)

                Button("Edit profile", systemImage: "pencil") { isEditingProfile = true }
                Button("Remove profile", systemImage: "person.crop.circle.badge.minus", role: .destructive) {
                    environment.perform { try environment.accountStore.removeProfile() }
                }
            } else {
                HStack(spacing: ViaSpacing.medium) {
                    ViaIcon(variant: .standard)
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("No profile").font(.headline)
                        Text("Via works fully without one.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Button("Create a local profile", systemImage: "person.crop.circle.badge.plus") {
                    isEditingProfile = true
                }
            }
        } header: {
            Text("Profile")
        } footer: {
            Text("Stored on this device only. Sign in with Apple and sync arrive when Via has a server; neither is required.")
        }
    }

    // MARK: - Data

    private var dataSection: some View {
        Section {
            if let exportText {
                ShareLink(
                    item: exportText,
                    subject: Text("My Via data"),
                    preview: SharePreview("My Via data")
                ) {
                    Label("Share export", systemImage: "square.and.arrow.up")
                }
                Text("\(exportText.count.formatted()) characters of JSON, ready to save or share.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Button("Export my data", systemImage: "doc.text") {
                    environment.perform {
                        exportText = try environment.accountStore.exportJSON()
                    }
                }
            }

            Button("Delete all my data", systemImage: "trash", role: .destructive) {
                isConfirmingDelete = true
            }
        } header: {
            Text("Your data")
        } footer: {
            Text("The export includes your practices, records, journal, intentions, profile, and saved parishes. Nothing is uploaded.")
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        Section {
            ViaLockup(size: 44)
                .padding(.vertical, ViaSpacing.small)
            LabeledContent("Version", value: appVersion)
            NavigationLink {
                CharterView()
            } label: {
                Label("Why Via works the way it does", systemImage: "text.book.closed")
            }
        } header: {
            Text("About")
        }
    }

    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

// MARK: - Profile editor

private struct ProfileEditor: View {
    let environment: AppEnvironment
    let profile: AccountProfile?

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                    TextField("Email (optional)", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } footer: {
                    Text("Up to \(AccountValidation.maximumNameLength) characters. Your email is not verified or used until Via has a server.")
                }
            }
            .navigationTitle(profile == nil ? "New profile" : "Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var saved = false
                        environment.perform {
                            try environment.accountStore.saveProfile(name: name, email: email)
                            saved = true
                        }
                        if saved { dismiss() }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                name = profile?.displayName ?? ""
                email = profile?.email ?? ""
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Membership

struct MembershipView: View {
    var body: some View {
        FormationPage(title: "Plans") {
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text("Membership").viaEyebrow()
                Text("Everything essential is free.").viaDisplay()
                Text("Subscriptions add depth of study. They never gate prayer, the sacraments, parish information, giving, or your data.")
                    .viaSupporting()
            }

            ForEach(MembershipTier.allCases) { tier in
                tierCard(tier)
            }

            StudyBlock(eyebrow: "In every plan, forever", title: "Never behind a paywall", tint: ViaColors.success) {
                StudyBulletList(items: MembershipPolicy.neverGated, tint: ViaColors.success, symbol: "lock.open", symbolScale: .caption)
            }

            Text(MembershipPolicy.disclosure).viaDisclosure()
        }
    }

    private func tierCard(_ tier: MembershipTier) -> some View {
        let isFree = tier == .free

        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .top) {
                Image(systemName: tier.symbolName)
                    .font(.title2)
                    .foregroundStyle(isFree ? ViaColors.onEmphasisSurface : ViaColors.brass)
                Spacer()
                if isFree {
                    FormationChip(text: "Your plan", tint: ViaColors.onEmphasisSurface, isSelected: false)
                }
            }
            Text(tier.title).font(.system(.title2, design: .serif))
            Text(tier.tagline)
                .font(.subheadline)
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                ForEach(tier.features, id: \.self) { feature in
                    Label(feature, systemImage: "checkmark")
                        .font(.footnote)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if tier.isPurchasable {
                HStack(spacing: ViaSpacing.small) {
                    ForEach(MembershipProduct.products(for: tier)) { product in
                        Text(product.isAnnual ? "Annual" : "Monthly")
                            .font(.footnote.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, ViaSpacing.small)
                            .background(ViaColors.hairline.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                Text("Prices come from the App Store. StoreKit is not configured in this build.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if tier == .parish {
                Text("Arranged with a parish or diocese, not purchased by individuals.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(isFree ? ViaColors.onEmphasisSurface : .primary)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            isFree ? AnyShapeStyle(ViaColors.emphasisSurface) : AnyShapeStyle(ViaColors.surface),
            in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
                .strokeBorder(isFree ? Color.clear : ViaColors.hairline, lineWidth: 1)
        }
    }
}

// MARK: - Charter

/// The product's commitments, in plain words.
struct CharterView: View {
    private let principles: [StudySection] = [
        StudySection(title: "Grace is not a score", paragraphs: ["Virtue Points and streaks are optional and off by default. They record what you choose to track and never claim to measure holiness. The parish illustration never changes because of anything you did privately."]),
        StudySection(title: "Sacraments are protected", paragraphs: ["Via helps you understand and prepare for the sacraments and find them at a parish. It never records, verifies, or rewards their reception."]),
        StudySection(title: "Charity is not a competition", paragraphs: ["No donor rankings, no rewards for larger gifts, no beneficiary photographs or names. Every fee is shown before you give."]),
        StudySection(title: "Teaching is reviewed", paragraphs: ["Study notes carry their sources and their review status. Nothing unreviewed is presented as the Church’s teaching."]),
        StudySection(title: "Your inner life is yours", paragraphs: ["Reflections, intentions, and examinations of conscience stay on your device and are never sent to a parish or an AI service."])
    ]

    var body: some View {
        FormationPage(title: "Charter") {
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text("Product charter").viaEyebrow()
                Text("Five commitments").viaDisplay()
            }
            NumberedSteps(steps: principles, tint: ViaColors.brass)
        }
    }
}
