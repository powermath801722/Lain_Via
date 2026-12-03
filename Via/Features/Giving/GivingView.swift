//
//  GivingView.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Funding requests with an honest breakdown.
//
//  Nothing here moves money. The donate action is deliberately disabled until the
//  legal entity, payment provider, fee disposition, refund policy, and App Store
//  eligibility are resolved (Charter, "Money").
//

import SwiftUI

struct GivingView: View {
    private enum Filter: String, CaseIterable, Identifiable {
        case open = "Open"
        case completed = "Completed"
        var id: String { rawValue }
    }

    @State private var detailRequest: FundingRequest?
    @State private var filter: Filter = .open
    @State private var scope: FundingScope?
    @State private var category: FundingCategory?
    @State private var closingSoonOnly = false
    @State private var isShowingHowItWorks = false

    private var today: Date { Date() }

    private var visible: [FundingRequest] {
        SampleContent.fundingRequests.filter(\.status.isPubliclyVisible)
    }

    private var requests: [FundingRequest] {
        FundingFilter.apply(visible, scope: scope, category: category, closingSoonOnly: closingSoonOnly, at: today)
            .filter { filter == .open ? $0.status.acceptsDonations : !$0.status.acceptsDonations }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.large) {
                header
                filterChips

                Picker("Show", selection: $filter) {
                    ForEach(Filter.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                if requests.isEmpty {
                    ContentUnavailableView(
                        "Nothing here",
                        systemImage: "line.3.horizontal.decrease.circle",
                        description: Text(filter == .open ? "No open requests match these filters." : "No completed requests match these filters.")
                    )
                }

                ForEach(requests) { request in
                    FundingCard(request: request) {
                        detailRequest = request
                    }
                }

                FormationOrnament()

                beyondBlock
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .viaScreenBackground()
        .navigationTitle("Give")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("How giving works", systemImage: "info.circle") {
                    isShowingHowItWorks = true
                }
                .accessibilityIdentifier("give.howItWorks")
            }
        }
        // Presented from the optional item itself, so the sheet can never open
        // without a request to show.
        .sheet(item: $detailRequest) { request in
            FundingDetailView(request: request)
        }
        // The fine print lives one tap away instead of under every request.
        .sheet(isPresented: $isShowingHowItWorks) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: ViaSpacing.large) {
                        principlesBlock
                        feesBlock
                        lifecycleBlock
                        prerequisiteNotice
                    }
                    .padding(ViaSpacing.large)
                }
                .viaScreenBackground()
                .navigationTitle("How giving works")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { isShowingHowItWorks = false }
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text("Give where it’s needed")
                .viaDisplay()
            Text("Your gifts stay private. No rankings, no pressure.")
                .viaSupporting()
        }
    }

    private var filterChips: some View {
        FlowLayout(spacing: ViaSpacing.small) {
                // Where the need is, as one compact menu rather than a shelf
                // of cards.
                Menu {
                    Picker("Where", selection: $scope) {
                        Label("Everywhere", systemImage: "square.grid.2x2").tag(FundingScope?.none)
                        ForEach(FundingScope.allCases) { item in
                            Label(item.title, systemImage: item.symbolName).tag(FundingScope?.some(item))
                        }
                    }
                } label: {
                    FormationChip(
                        text: .verbatim(scope?.title ?? String(localized: "Everywhere")),
                        symbol: "chevron.down",
                        tint: ViaColors.accent,
                        isSelected: scope != nil
                    )
                }
                Button { closingSoonOnly.toggle() } label: {
                    FormationChip(text: "Closing soon", symbol: "calendar.badge.clock", tint: ViaColors.warning, isSelected: closingSoonOnly)
                }
                ForEach(FundingCategory.allCases) { item in
                    Button { category = (category == item) ? nil : item } label: {
                        FormationChip(text: .verbatim(item.title), symbol: item.symbolName, tint: ViaColors.accent, isSelected: category == item)
                    }
                }
                if category != nil || closingSoonOnly || scope != nil {
                    Button {
                        category = nil
                        closingSoonOnly = false
                        scope = nil
                    } label: {
                        FormationChip(text: "Clear", symbol: "xmark", tint: ViaColors.mutedInk)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Explanations

    private var principlesBlock: some View {
        StudyBlock(eyebrow: "How Via handles giving", title: "Charity is not a competition", tint: FormationTheme.charity.tint) {
            HorizontalShelf {
                ForEach([
                    ("trophy", "No leaderboards", "No badges or points for giving — ever."),
                    ("list.number", "Plain ordering", "Open first, then by deadline. Never by how urgent a request can be made to sound."),
                    ("eye.slash", "Dignity first", "Beneficiaries are described without names, photographs, or medical details."),
                    ("checkmark.shield", "Verified", "Every request shows who verified it and what that means."),
                    ("percent", "Fees shown", "Before you give, in the request’s own arrangement.")
                ], id: \.1) { item in
                    ShelfCard(width: 200, tint: FormationTheme.charity.tint) {
                        Image(systemName: item.0).font(.title3).foregroundStyle(FormationTheme.charity.tint)
                        Text(item.1).font(.subheadline.weight(.semibold))
                        Text(item.2).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            CitationLabel(text: "Matthew 6:3–4 · CCC 2447")
        }
    }

    private var feesBlock: some View {
        let deducted = try? makeDonationQuote(totalCents: 2_500, feeBasisPoints: 200)
        let added = try? makeDonationQuoteAddingFee(donationCents: 2_500, feeBasisPoints: 200)

        return StudyBlock(eyebrow: "Two arrangements", title: "Where the fee comes from", tint: FormationTheme.charity.tint) {
            HStack(alignment: .top, spacing: ViaSpacing.small) {
                if let deducted {
                    feeCard("Deducted", explanation: .verbatim(PlatformFeeDisposition.deductedFromDonation.donorExplanation), quote: deducted)
                }
                if let added {
                    feeCard("Added", explanation: .verbatim(PlatformFeeDisposition.addedToPayment.donorExplanation), quote: added)
                }
            }
            Text("Example: a $25.00 gift at a 2% platform fee. Payment-provider fees are separate and not included.")
                .viaSupporting()
        }
    }

    private func feeCard(_ title: LocalizedStringResource, explanation: LocalizedStringResource, quote: DonationQuote) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            Text(title).font(.subheadline.weight(.semibold))
            Text(explanation)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Divider()
            LabeledContent("You pay", value: MoneyFormatter.string(cents: quote.totalCents, currencyCode: quote.currencyCode))
            LabeledContent("Fee", value: MoneyFormatter.string(cents: quote.platformFeeCents, currencyCode: quote.currencyCode))
            LabeledContent("They receive", value: MoneyFormatter.string(cents: quote.beneficiaryCents, currencyCode: quote.currencyCode))
        }
        .font(.caption)
        .padding(ViaSpacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
    }

    private var lifecycleBlock: some View {
        StudyBlock(eyebrow: "After you give", title: "How a gift moves", tint: FormationTheme.charity.tint) {
            NumberedSteps(
                steps: DonationLifecycleState.happyPath.map { StudySection(title: $0.title, paragraphs: [$0.explanation]) },
                tint: FormationTheme.charity.tint
            )
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text("If something goes wrong").viaEyebrow()
                ForEach(DonationLifecycleState.exceptions, id: \.self) { state in
                    HStack(alignment: .top, spacing: ViaSpacing.medium) {
                        Image(systemName: state.symbolName)
                            .foregroundStyle(ViaColors.warning)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(state.title).font(.subheadline.weight(.semibold))
                            Text(state.explanation)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(ViaSpacing.medium)
            .background(ViaColors.warning.opacity(0.06), in: RoundedRectangle(cornerRadius: ViaRadius.medium))
            Text("A campaign’s balance counts only settled money, so an interrupted payment can never inflate it.")
                .viaDisclosure()
        }
    }

    private var beyondBlock: some View {
        StudyBlock(eyebrow: "Beyond the parish", title: "Other ways to give", tint: FormationTheme.charity.tint) {
            NavigationLink {
                OrganizationDirectoryView(area: .charity, theme: .charity)
                    .environment(\.formationTopic, .charity)
            } label: {
                FormationLinkRow(
                    title: "Catholic charities",
                    detail: "Relief, refugees, health, and the poor — on their own sites",
                    symbol: "building.2",
                    tint: FormationTheme.charity.tint,
                    trailing: "\(OrganizationDirectory.organizations(in: .charity).count)"
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                OrganizationDirectoryView(area: .mission, theme: .mission)
                    .environment(\.formationTopic, .mission)
            } label: {
                FormationLinkRow(
                    title: "Mission organizations",
                    detail: "Mission dioceses, lay mission, and evangelization",
                    symbol: "globe.americas",
                    tint: FormationTheme.mission.tint,
                    trailing: "\(OrganizationDirectory.organizations(in: .mission).count)"
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                CharityFormationView()
                    .environment(\.formationTopic, .charity)
            } label: {
                FormationLinkRow(
                    title: "The works of mercy",
                    detail: "Fourteen ways to give that need no money at all",
                    symbol: "heart",
                    tint: FormationTheme.charity.tint
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var prerequisiteNotice: some View {
        ViaCard {
            Label("Not yet transactional", systemImage: "exclamationmark.triangle")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(ViaColors.warning)

            Text("""
                These requests are illustrative. Before a real donation can be \
                enabled, Via must establish which legal entity receives the funds, \
                an approved payment provider arrangement, verification of each \
                organization, refund and chargeback handling, who issues tax \
                receipts, and eligibility under the App Store Review Guidelines.
                """)
            .viaDisclosure()
        }
    }
}

/// Everything a donor is owed before deciding.
struct FundingDetailView: View {
    let request: FundingRequest

    @Environment(\.dismiss) private var dismiss

    /// Amounts in minor units. The donor can adjust before seeing the split.
    @State private var amountCents: Int64 = 2_500

    private let presets: [Int64] = [1_000, 2_500, 5_000, 10_000]

    private var quote: DonationQuote? {
        try? makeDonationQuote(forDonationOf: amountCents, to: request)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: ViaSpacing.small) {
                        Text(request.status.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(request.status.acceptsDonations ? ViaColors.accent : ViaColors.success)
                        Text(request.title).viaHeadline()
                        ProgressView(value: request.progress).tint(ViaColors.accent)
                        Text("\(money(request.raisedCents)) of \(money(request.goalCents)) · \(Int((request.progress * 100).rounded()))%")
                            .font(.subheadline.weight(.medium))
                            .monospacedDigit()
                    }
                    .padding(.vertical, ViaSpacing.xSmall)
                }

                Section("What the funds are for") {
                    Text(request.summary).viaBody()
                    LabeledContent("Beneficiary", value: request.publicBeneficiaryDescription)
                }

                Section("Who is responsible") {
                    LabeledContent("Organization", value: request.organizationName)
                    VerificationBadge(level: request.verification, showsExplanation: true)
                    if let approvedAt = request.approvedAt {
                        LabeledContent(
                            "Approved",
                            value: approvedAt.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                    LabeledContent("Status", value: request.status.title)
                }

                Section("Amounts") {
                    LabeledContent("Goal", value: money(request.goalCents))
                    LabeledContent("Received", value: money(request.raisedCents))
                    LabeledContent("Remaining", value: money(request.remainingCents))
                    LabeledContent("Deadline", value: request.expiresAt?.formatted(date: .abbreviated, time: .omitted) ?? "None set")
                    LabeledContent("Reach", value: request.scope.title)
                }

                Section("When the goal is met") {
                    Label(request.whenFullyFunded, systemImage: "checkmark.seal")
                        .fixedSize(horizontal: false, vertical: true)
                }

                if request.status.acceptsDonations {
                    calculatorSection
                }

                Section("If the goal is passed or the request closes") {
                    Text(request.surplusPolicy).viaBody()
                }

                Section("Tax treatment") {
                    switch request.isTaxDeductible {
                    case true:
                        Text("Gifts to this request are tax-deductible.")
                    case false:
                        Text("Gifts to this request are not tax-deductible.")
                    case nil:
                        // Silence is correct here: claiming deductibility that has not
                        // been legally established would be a misrepresentation.
                        Text("""
                            Deductibility has not been established for this request. \
                            Via will not state a tax treatment until it has been \
                            confirmed for the receiving entity.
                            """)
                        .viaDisclosure()
                    }
                }

                Section {
                    Button("Donate") {}
                        .disabled(true)

                    Text("Giving opens soon. Nothing will be charged in this preview.")
                        .viaDisclosure()
                }
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var calculatorSection: some View {
        Section {
            HStack(spacing: ViaSpacing.small) {
                ForEach(presets, id: \.self) { preset in
                    Button {
                        amountCents = preset
                    } label: {
                        Text(money(preset))
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, ViaSpacing.small)
                            .background(
                                amountCents == preset ? ViaColors.accent : ViaColors.accent.opacity(0.1),
                                in: RoundedRectangle(cornerRadius: ViaRadius.small - 4)
                            )
                            .foregroundStyle(amountCents == preset ? ViaColors.onAccent : ViaColors.accent)
                    }
                    .buttonStyle(.plain)
                }
            }

            Stepper(value: $amountCents, in: 100...1_000_000, step: 100) {
                LabeledContent("Gift", value: money(amountCents))
            }

            if let quote {
                LabeledContent("You would pay", value: money(quote.totalCents))
                LabeledContent("Platform fee (\(feePercentage))", value: money(quote.platformFeeCents))
                LabeledContent("To the beneficiary", value: money(quote.beneficiaryCents))
                    .fontWeight(.semibold)
            }
        } header: {
            Text("See the split before you decide")
        } footer: {
            Text(request.feeDisposition.donorExplanation)
                .font(.footnote)
        }
    }

    private func money(_ cents: Int64) -> String {
        MoneyFormatter.string(cents: cents, currencyCode: request.currencyCode)
    }

    private var feePercentage: String {
        (Double(request.feeBasisPoints) / 10_000).formatted(
            .percent.precision(.fractionLength(0...2))
        )
    }
}

#Preview("Give") {
    NavigationStack {
        GivingView()
    }
}

#Preview("Funding details") {
    FundingDetailView(request: SampleContent.fundingRequests[0])
}
