//
//  AccountSettingsView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Settings → Account: the profile, sign-in, and membership plans, bought
//  through StoreKit (`MembershipStore`).
//

import StoreKit
import SwiftUI

/// Settings → Account: the profile, sign-in, and membership, and nothing else.
struct AccountSettingsView: View {
    let environment: AppEnvironment

    @State private var isEditingProfile = false
    @State private var authenticationMode: AuthenticationMode?
    @State private var isConfirmingDelete = false

    private var profile: AccountProfile? {
        (try? environment.accountStore.profile()) ?? nil
    }

    var body: some View {
        List {
            profileSection

            // Only rows that do something: the patron saint and saved prayers
            // need an account, so they appear once there is one, and the Sign
            // in buttons above stand in for them until then.
            if profile != nil {
                YourViaSection(environment: environment, isSignedIn: true)
            }

            Section {
                NavigationLink {
                    MembershipView(environment: environment)
                } label: {
                    LabeledContent {
                        Text(environment.membershipStore.currentTier.title)
                    } label: {
                        Label("Plan", systemImage: "graduationcap")
                    }
                }
            } header: {
                Text("Membership")
            } footer: {
                Text("Prayer, parish information, and giving are always free.")
            }
        }
        .viaListBackground()
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ViaInfoButton("About accounts", title: "About your account") {
                    ViaInfoSection("Never required", symbol: "person.crop.circle.badge.questionmark",
                        "You never need an account to pray or find a parish. Prayer, parish information, and giving are always free.")
                    ViaInfoSection("What an account adds", symbol: "star",
                        "A patron saint, whose feast Via greets you on, and prayers saved to find again.")
                    ViaInfoSection("Where it’s kept", symbol: "iphone",
                        "For now your account stays on this device, and an email address isn’t verified. With Sign in with Apple, Apple can hide your email from Via, and Via never sees your Apple Account password.")
                    ViaInfoWhy(.innerLifeIsYours, "Prayer needs no sign-in. An account only adds what you ask for, and it stays with you.")
                }
            }
        }
        .sheet(isPresented: $isEditingProfile) {
            ProfileEditor(environment: environment, profile: profile)
                .viaDisplayPreferences()
        }
        .sheet(item: $authenticationMode) { mode in
            AuthenticationSheet(environment: environment, mode: mode)
                .viaDisplayPreferences()
        }
        .confirmationDialog(
            "Delete your account?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete account", role: .destructive) {
                environment.perform { try environment.accountStore.deleteAccount() }
                environment.memberStore.clearAccountData()
            }
        } message: {
            Text("Your name, email, password, patron saint, and saved prayers are removed from this device. Your practices, journal, intentions, and reading plans stay. Subscriptions are managed by Apple and are not cancelled.")
        }
    }

    @ViewBuilder
    private var profileSection: some View {
        Section {
            if let profile {
                HStack(spacing: ViaSpacing.medium) {
                    ProfileAvatar(profile: profile, size: 56)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(profile.displayName).font(.headline)
                        if let email = profile.email {
                            Text(email).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Text("Member since \(profile.createdAt.formatted(.dateTime.month(.wide).year()))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, ViaSpacing.xSmall)

                Button("Edit profile", systemImage: "pencil") { isEditingProfile = true }
                Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right") {
                    environment.perform { try environment.accountStore.signOut() }
                }
                Button("Delete account", systemImage: "person.crop.circle.badge.minus", role: .destructive) {
                    isConfirmingDelete = true
                }
            } else {
                HStack(spacing: ViaSpacing.medium) {
                    ViaIcon(variant: .seasonal)
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Not signed in").font(.headline)
                        Text("Sign in to pick a patron saint and save prayers.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Button("Sign in", systemImage: "person.crop.circle") {
                    authenticationMode = .signIn
                }
                .accessibilityIdentifier("account.signIn")
                Button("Create an account", systemImage: "person.crop.circle.badge.plus") {
                    authenticationMode = .createAccount
                }
                .accessibilityIdentifier("account.createAccount")
            }
        } header: {
            Text("Profile")
        } footer: {
            Text("You never need an account to pray or find a parish.")
        }
    }
}

/// Initials in the house colors.
struct ProfileAvatar: View {
    let profile: AccountProfile
    var size: CGFloat = 44

    var body: some View {
        Text(profile.initials)
            .font(.system(size: size * 0.4, weight: .semibold, design: .serif))
            .foregroundStyle(ViaColors.onEmphasisSurface)
            .frame(width: size, height: size)
            .background(ViaColors.emphasisSurface, in: Circle())
            .accessibilityHidden(true)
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
                    if profile?.method == .email {
                        LabeledContent("Email", value: email)
                    } else {
                        TextField("Email (optional)", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                } footer: {
                    Text(profile?.method == .email
                         ? "Up to \(AccountValidation.maximumNameLength) characters. You sign in with this email, so it can’t be changed here."
                         : "Up to \(AccountValidation.maximumNameLength) characters. Your email is not verified or used until Via has a server.")
                }
            }
            .navigationTitle("Edit profile")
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
    let environment: AppEnvironment

    @State private var isManagingSubscription = false
    @State private var purchasing: MembershipProduct?

    private var store: MembershipStore { environment.membershipStore }

    var body: some View {
        FormationPage(title: "Plans") {
            Text("Everything essential is free.")
                .font(.system(.title2, design: .serif))
                .fixedSize(horizontal: false, vertical: true)

            ForEach(MembershipTier.personal) { tier in
                tierCard(tier)
            }

            HStack(spacing: ViaSpacing.medium) {
                Button("Restore purchases") {
                    Task { await store.restore() }
                }
                if store.currentTier != .free {
                    Spacer()
                    Button("Manage subscription") { isManagingSubscription = true }
                }
            }
            .font(.subheadline.weight(.semibold))

            VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
                Text("For organizations").viaEyebrow()
                Text("Schools, parishes, dioceses, and archdioceses")
                    .font(.system(.title3, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Text("Arranged with Via’s team, not bought by individuals.")
                    .viaSupporting()
            }

            ForEach(MembershipTier.organizations) { tier in
                tierCard(tier)
            }

            StudyBlock(eyebrow: "In every plan, forever", title: "Never behind a paywall", tint: ViaColors.success) {
                StudyBulletList(items: MembershipPolicy.neverGated, tint: ViaColors.success, symbol: "lock.open", symbolScale: .caption)
            }

            Text("Prices come from the App Store and show before you confirm.")
                .viaDisclosure()

            // Required wherever subscriptions are sold (App Review 3.1.2).
            HStack(spacing: ViaSpacing.large) {
                Link("Terms of Use", destination: MembershipPolicy.termsOfUseURL)
                NavigationLink("Privacy Policy") { PrivacyPolicyView() }
            }
            .font(.footnote.weight(.semibold))
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ViaInfoButton("About plans", title: "About plans") {
                    ViaInfoSection("What a plan adds", symbol: "graduationcap",
                        "Subscriptions add depth of study. They never gate prayer, the sacraments, parish information, giving, or your data.")
                    ViaInfoSection("Prices and billing", symbol: "creditcard",
                        "Prices and billing periods come from the App Store and are shown before you confirm.",
                        "Your access comes from a verified App Store transaction, never from a setting on this device.",
                        "You can cancel at any time in your Apple Account settings.")
                    ViaInfoSection("For organizations", symbol: "building.columns",
                        "Plans for schools, parishes, dioceses, and archdioceses are licensed to the institution and arranged with Via’s team, not bought by individuals.",
                        "Each includes Via Formation Plus for its staff.")
                }
            }
        }
        .manageSubscriptionsSheet(isPresented: $isManagingSubscription)
        .task { await store.load() }
        .alert(
            "Waiting for approval",
            isPresented: Binding(get: { store.isPendingApproval }, set: { store.isPendingApproval = $0 })
        ) {
            Button("OK") { store.isPendingApproval = false }
        } message: {
            Text("The purchase needs approval from the family organizer. Your plan changes as soon as it’s approved.")
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })
        ) {
            Button("OK") { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "")
        }
    }

    private func tierCard(_ tier: MembershipTier) -> some View {
        let isCurrent = tier == store.currentTier

        return VStack(alignment: .leading, spacing: ViaSpacing.medium) {
            HStack(alignment: .top) {
                Image(systemName: tier.symbolName)
                    .font(.title2)
                    .foregroundStyle(isCurrent ? ViaColors.onEmphasisSurface : ViaColors.brass)
                    .accessibilityHidden(true)
                Spacer()
                if isCurrent {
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
                // Promised, not yet available — said plainly.
                ForEach(tier.comingFeatures, id: \.self) { feature in
                    Label {
                        Text("\(feature) — Coming")
                    } icon: {
                        Image(systemName: "clock")
                    }
                    .font(.footnote)
                    .opacity(0.75)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text("Coming: \(feature)"))
                }
            }

            if tier.isComingSoon {
                Label("Coming soon — when Via accounts can invite people across households", systemImage: "clock")
                    .font(.caption.weight(.semibold))
                    .opacity(0.8)
            } else if tier.isPurchasable {
                HStack(spacing: ViaSpacing.small) {
                    ForEach(MembershipProduct.products(for: tier)) { product in
                        purchaseButton(product, onEmphasis: isCurrent)
                    }
                }
                if store.products.isEmpty, !store.isLoading {
                    Text("Prices come from the App Store and aren’t available right now.")
                        .font(.caption)
                        .opacity(0.75)
                } else if let trial = trialText(for: tier) {
                    Text(trial)
                        .font(.caption)
                        .opacity(0.75)
                }
            } else if tier.isOrganization {
                Text("Arranged directly with your school, parish, or diocese.")
                    .font(.caption)
                    .opacity(0.75)
            }
        }
        .foregroundStyle(isCurrent ? ViaColors.onEmphasisSurface : .primary)
        .padding(ViaSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            isCurrent ? AnyShapeStyle(ViaColors.emphasisSurface) : AnyShapeStyle(ViaColors.surface),
            in: RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.xLarge, style: .continuous)
                .strokeBorder(isCurrent ? Color.clear : ViaColors.hairline, lineWidth: 1)
        }
    }

    private func purchaseButton(_ product: MembershipProduct, onEmphasis: Bool) -> some View {
        let storeProduct = store.product(for: product)
        let isOwned = store.currentProductID == product.rawValue

        return Button {
            purchasing = product
            Task {
                await store.purchase(product)
                purchasing = nil
            }
        } label: {
            VStack(spacing: 2) {
                if purchasing == product {
                    ProgressView()
                } else {
                    Text(product.isAnnual ? "Annual" : "Monthly")
                        .font(.footnote.weight(.semibold))
                    Text(isOwned ? String(localized: "Current") : storeProduct.map { "\($0.displayPrice) \(product.periodLabel)" } ?? "—")
                        .font(.caption)
                        .opacity(0.8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, ViaSpacing.small)
            .background(onEmphasis ? ViaColors.onEmphasisSurface.opacity(0.15) : ViaColors.hairline.opacity(0.5),
                        in: RoundedRectangle(cornerRadius: 8))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .disabled(storeProduct == nil || isOwned || purchasing != nil)
        .accessibilityLabel(Text("\(product.tier.title), \(product.isAnnual ? String(localized: "annual") : String(localized: "monthly"))"))
        .accessibilityValue(Text(isOwned ? String(localized: "Current plan") : storeProduct.map { "\($0.displayPrice) \(product.periodLabel)" } ?? ""))
    }

    /// "Annual plans start with a one-week free trial", when the App Store
    /// offers one to this person.
    private func trialText(for tier: MembershipTier) -> String? {
        guard let annual = tier.products.first(where: \.isAnnual),
              let offer = store.product(for: annual)?.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial
        else { return nil }
        let unit: Calendar.Component = switch offer.period.unit {
        case .day: .day
        case .week: .weekOfMonth
        case .month: .month
        case .year: .year
        @unknown default: .day
        }
        var components = DateComponents()
        components.setValue(offer.period.value, for: unit)
        let length = DateComponentsFormatter.localizedString(from: components, unitsStyle: .full) ?? ""
        return String(localized: "The annual plan starts with a free trial of \(length).")
    }
}

// MARK: - Privacy policy

/// What Via does with data, in plain words — taken from how the app is built,
/// not from aspirations. Linked from Plans, where Apple requires it.
struct PrivacyPolicyView: View {
    private let sections: [StudySection] = [
        StudySection(title: "What stays on your device", paragraphs: ["Your rule of life, practice records, journal, prayer intentions, saint reflections, recorded gifts and service, parish choices, and profile are stored on this device only. Nothing is uploaded, and Via has no server today."]),
        StudySection(title: "Accounts", paragraphs: ["An email account keeps your name and email on this device, with a salted hash of your password in the Keychain — never the password itself. Sign in with Apple gives Via an identifier and, the first time only, the name and email you choose to share; Apple can hide your real email."]),
        StudySection(title: "Purchases", paragraphs: ["Subscriptions are handled by Apple. Via learns which plan you have from a verified App Store transaction and never sees your payment details."]),
        StudySection(title: "Location", paragraphs: ["Via does not ask for your device’s location. Parish search sends the place you type to Apple Maps to find churches there, and Via never uses location to guess whether you are at Mass."]),
        StudySection(title: "What Via never does", paragraphs: ["No advertising, no tracking across apps, no selling of data. Your prayer notes, reflections, intentions, and giving are never shared with a parish, included in analytics, or sent to an AI service."]),
        StudySection(title: "Your control", paragraphs: ["Settings › Privacy and your data exports everything as readable JSON or deletes everything, at any time, in every plan. Account › Delete account removes your profile and password."])
    ]

    var body: some View {
        FormationPage(title: "Privacy Policy") {
            Text("Your inner life is yours.")
                .font(.system(.title2, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            NumberedSteps(steps: sections, tint: ViaColors.success)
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
            Text("Five commitments")
                .font(.system(.title2, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            NumberedSteps(steps: principles, tint: ViaColors.brass)
        }
    }
}
