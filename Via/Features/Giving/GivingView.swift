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
    @State private var detailRequest: FundingRequest?

    private var requests: [FundingRequest] {
        SampleContent.fundingRequests.filter(\.status.isPubliclyVisible)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ViaSpacing.large) {
                header

                ForEach(requests) { request in
                    FundingCard(request: request) {
                        detailRequest = request
                    }
                }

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

    /// A worked example at the request's own fee arrangement, so the donor can see
    /// how the split behaves before entering any amount.
    private var exampleQuote: DonationQuote? {
        try? makeDonationQuote(forDonationOf: 2_500, to: request)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("What the funds are for") {
                    Text(request.title).font(.body.weight(.semibold))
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
                    LabeledContent(
                        "Goal",
                        value: money(request.goalCents)
                    )
                    LabeledContent(
                        "Received",
                        value: money(request.raisedCents)
                    )
                    LabeledContent(
                        "Remaining",
                        value: money(request.remainingCents)
                    )
                }

                if let exampleQuote {
                    Section {
                        LabeledContent(
                            "You would pay",
                            value: money(exampleQuote.totalCents)
                        )
                        LabeledContent(
                            "Platform fee (\(feePercentage))",
                            value: money(exampleQuote.platformFeeCents)
                        )
                        LabeledContent(
                            "To the beneficiary",
                            value: money(exampleQuote.beneficiaryCents)
                        )
                    } header: {
                        Text("Example: a \(money(2_500)) gift")
                    } footer: {
                        VStack(alignment: .leading, spacing: ViaSpacing.small) {
                            Text(request.feeDisposition.donorExplanation)
                            Text("""
                                Payment-provider fees are charged separately and are \
                                not included above. Final amounts are calculated by \
                                the server at the time of payment.
                                """)
                        }
                        .font(.footnote)
                    }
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
