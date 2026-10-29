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

    private var visible: [FundingRequest] {
        SampleContent.fundingRequests.filter(\.status.isPubliclyVisible)
    }

    private var requests: [FundingRequest] {
        switch filter {
        case .open: visible.filter(\.status.acceptsDonations)
        case .completed: visible.filter { !$0.status.acceptsDonations }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.large) {
                header
                stats

                Picker("Show", selection: $filter) {
                    ForEach(Filter.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                if requests.isEmpty {
                    Text(filter == .open ? "No requests are open right now." : "No completed requests yet.")
                        .viaSupporting()
                }

                ForEach(requests) { request in
                    FundingCard(request: request) {
                        detailRequest = request
                    }
                }

                if SampleContent.hiddenRequestCount > 0 {
                    Label(
                        "\(SampleContent.hiddenRequestCount) request\(SampleContent.hiddenRequestCount == 1 ? " is" : "s are") still under review and not shown. Requests appear only after approval.",
                        systemImage: "clock.badge.questionmark"
                    )
                    .font(.footnote)
                    .foregroundStyle(ViaColors.mutedInk)
                }

                FormationOrnament()

                principlesBlock
                feesBlock
                lifecycleBlock
                beyondBlock
                prerequisiteNotice
            }
            .padding(ViaSpacing.large)
            .viaPage()
        }
        .background(ViaColors.background.ignoresSafeArea())
        .navigationTitle("Give")
        // Presented from the optional item itself, so the sheet can never open
        // without a request to show.
        .sheet(item: $detailRequest) { request in
            FundingDetailView(request: request)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: ViaSpacing.small) {
            ViaSectionLabel(text: "Give where it is needed")
            Text("Make a concrete difference.")
                .viaDisplay()
            Text("""
                Your giving history is private. Via does not rank donors and does not \
                reward larger gifts.
                """)
            .viaSupporting()
        }
    }

    private var stats: some View {
        let open = visible.filter(\.status.acceptsDonations)
        let remaining = open.reduce(Int64(0)) { $0 + $1.remainingCents }
        let completed = visible.count(where: { $0.status == .funded })

        return HStack(spacing: ViaSpacing.small) {
            StatTile(value: "\(open.count)", label: "Open requests")
            StatTile(value: MoneyFormatter.string(cents: remaining, currencyCode: "USD"), label: "Still needed")
            StatTile(value: "\(completed)", label: "Fully funded")
        }
    }

    // MARK: - Explanations

    private var principlesBlock: some View {
        StudyBlock(eyebrow: "How Via handles giving", title: "Charity is not a competition", tint: FormationTheme.charity.tint) {
            StudyBulletList(items: [
                "No leaderboards, badges, or points for giving — ever.",
                "Requests are ordered by plain criteria, never by how urgent they can be made to sound.",
                "Beneficiaries are described without names, photographs, or medical details.",
                "Every request shows who verified it and what that verification means.",
                "Fees are shown before you give, in the request’s own arrangement."
            ], tint: FormationTheme.charity.tint, symbol: "checkmark", symbolScale: .caption.weight(.bold))
            CitationLabel(text: "Matthew 6:3–4 · CCC 2447")
        }
    }

    private var feesBlock: some View {
        let deducted = try? makeDonationQuote(totalCents: 2_500, feeBasisPoints: 200)
        let added = try? makeDonationQuoteAddingFee(donationCents: 2_500, feeBasisPoints: 200)

        return StudyBlock(eyebrow: "Two arrangements", title: "Where the fee comes from", tint: FormationTheme.charity.tint) {
            HStack(alignment: .top, spacing: ViaSpacing.small) {
                if let deducted {
                    feeCard("Deducted", explanation: PlatformFeeDisposition.deductedFromDonation.donorExplanation, quote: deducted)
                }
                if let added {
                    feeCard("Added", explanation: PlatformFeeDisposition.addedToPayment.donorExplanation, quote: added)
                }
            }
            Text("Example: a $25.00 gift at a 2% platform fee. Payment-provider fees are separate and not included.")
                .viaSupporting()
        }
    }

    private func feeCard(_ title: String, explanation: String, quote: DonationQuote) -> some View {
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
                        Text(request.status.title.uppercased())
                            .font(.caption.weight(.bold))
                            .tracking(1.2)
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

                    Text("""
                        Donations are not enabled in this build. This request is not \
                        connected to a real parish or payment processor — do not \
                        attempt to submit a payment.
                        """)
                    .viaDisclosure()
                }
            }
            .navigationTitle("Funding details")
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
            VStack(alignment: .leading, spacing: ViaSpacing.small) {
                Text(request.feeDisposition.donorExplanation)
                Text("""
                    Payment-provider fees are charged separately and are not \
                    included above. Final amounts are calculated by the server at \
                    the time of payment.
                    """)
            }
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
