//
//  ParishLifeViews.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Events, volunteer needs, ministries, worldwide search, and listing details.
//

import MapKit
import SwiftUI

// MARK: - Events

struct ParishEventRow: View {
    let event: ParishEvent

    var body: some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            VStack(spacing: 0) {
                Text(event.startsAt.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption2.weight(.bold))
                    .textCase(.uppercase)
                Text(event.startsAt.formatted(.dateTime.day()))
                    .font(.system(.title3, design: .serif).weight(.semibold))
            }
            .foregroundStyle(ViaColors.onEmphasisSurface)
            .frame(width: 48, height: 52)
            .background(ViaColors.emphasisSurface, in: RoundedRectangle(cornerRadius: ViaRadius.small - 2))

            VStack(alignment: .leading, spacing: 2) {
                Label(event.kind.title, systemImage: event.kind.symbolName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ViaColors.brass)
                Text(event.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text("\(event.startsAt.formatted(.dateTime.weekday(.wide).hour().minute())) · \(event.location)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(ViaSpacing.medium)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct ParishEventDetailView: View {
    let event: ParishEvent

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: ViaSpacing.small) {
                    Label(event.kind.title, systemImage: event.kind.symbolName)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(ViaColors.brass)
                    Text(event.title).viaHeadline()
                    Text(event.detail).viaBody()
                }
                .padding(.vertical, ViaSpacing.xSmall)
            }

            Section("When and where") {
                LabeledContent("Begins", value: event.startsAt.formatted(date: .complete, time: .shortened))
                LabeledContent("Length", value: Duration.seconds(event.durationMinutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .wide)))
                LabeledContent("Where", value: event.location)
            }

            Section {
                VerificationBadge(level: event.verification, showsExplanation: true)
            }

            Section {
                ShareLink(
                    item: "\(event.title)\n\(event.startsAt.formatted(date: .complete, time: .shortened))\n\(event.location)",
                    subject: Text(event.title)
                ) {
                    Label("Share this event", systemImage: "square.and.arrow.up")
                }
            } footer: {
                Text("Illustrative event for the prototype. Confirm details with the parish.")
            }
        }
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Volunteering

struct VolunteerRow: View {
    let opportunity: VolunteerOpportunity

    var body: some View {
        HStack(alignment: .top, spacing: ViaSpacing.medium) {
            Image(systemName: "hands.sparkles")
                .font(.title3)
                .foregroundStyle(FormationTheme.charity.tint)
                .frame(width: 40, height: 40)
                .background(FormationTheme.charity.tint.opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(opportunity.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(opportunity.when)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(opportunity.spotsOpen == 1 ? "1 place open" : "\(opportunity.spotsOpen) places open")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(FormationTheme.charity.tint)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(ViaSpacing.medium)
        .background(ViaColors.surface, in: RoundedRectangle(cornerRadius: ViaRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: ViaRadius.medium).strokeBorder(ViaColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct VolunteerDetailView: View {
    let opportunity: VolunteerOpportunity

    @State private var hasNotedInterest = false

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: ViaSpacing.small) {
                    Text(opportunity.title).viaHeadline()
                    Text(opportunity.detail).viaBody()
                }
                .padding(.vertical, ViaSpacing.xSmall)
            }

            Section("Details") {
                LabeledContent("When", value: opportunity.when)
                LabeledContent("Places open", value: "\(opportunity.spotsOpen)")
                LabeledContent("Contact", value: opportunity.contactRole)
            }

            Section {
                VerificationBadge(level: opportunity.verification, showsExplanation: true)
            }

            Section {
                Button {
                    hasNotedInterest = true
                } label: {
                    Label(
                        hasNotedInterest ? "Noted — contact the parish office" : "I’d like to help",
                        systemImage: hasNotedInterest ? "checkmark.circle.fill" : "hand.raised"
                    )
                }
                .disabled(hasNotedInterest)
            } footer: {
                Text("""
                    Prototype: Via does not yet send anything to the parish. Signing up \
                    will require the parish’s own authenticated system, and Via will \
                    never share more than you choose.
                    """)
            }
        }
        .navigationTitle("Volunteer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Worldwide search

struct ParishSearchView: View {
    let environment: AppEnvironment

    @State private var place = ""
    @State private var scope: ParishSearchScope = .city
    @State private var results: [ParishSearchResult] = []
    @State private var isSearching = false
    @State private var message: String?
    @FocusState private var isEditing: Bool

    var body: some View {
        List {
            Section {
                Picker("Search within", selection: $scope) {
                    ForEach(ParishSearchScope.allCases) { scope in
                        Text(scope.title).tag(scope)
                    }
                }
                .pickerStyle(.segmented)

                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField(scope.prompt, text: $place)
                        .focused($isEditing)
                        .submitLabel(.search)
                        .onSubmit(search)
                        .autocorrectionDisabled()
                }

                Button {
                    search()
                } label: {
                    HStack {
                        Label("Find Catholic churches", systemImage: "building.columns")
                        Spacer()
                        if isSearching { ProgressView() }
                    }
                }
                .disabled(place.trimmingCharacters(in: .whitespaces).isEmpty || isSearching)
            } header: {
                Text("Anywhere in the world")
            } footer: {
                Text("Searches Apple Maps in the local language — iglesia, église, chiesa, Kirche, kościół — within about \(Measurement(value: scope.radiusMeters / 1_000, unit: UnitLength.kilometers).formatted(.measurement(width: .abbreviated, usage: .road))).")
            }

            if let message {
                Section {
                    Label(message, systemImage: "info.circle")
                        .foregroundStyle(.secondary)
                }
            }

            if !results.isEmpty {
                Section("\(results.count) places found") {
                    ForEach(results) { result in
                        NavigationLink {
                            ParishListingDetailView(environment: environment, reference: result.reference, likelihood: result.likelihood)
                        } label: {
                            resultRow(result)
                        }
                    }
                }
            }

            Section {
                ForEach(ParishDirectoryLinks.all) { link in
                    Link(destination: link.url) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label(link.title, systemImage: "arrow.up.right.square")
                                .font(.body.weight(.medium))
                            Text(link.detail)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("Official directories")
            } footer: {
                Text(ParishDirectoryLinks.announcementsNote)
            }
        }
        .navigationTitle("Find a parish")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func resultRow(_ result: ParishSearchResult) -> some View {
        VStack(alignment: .leading, spacing: ViaSpacing.xSmall) {
            Text(result.reference.name).font(.body.weight(.medium))
            Text(result.reference.address ?? result.reference.locationDescription)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            HStack(spacing: ViaSpacing.small) {
                likelihoodBadge(result.likelihood)
                if let distance = result.distanceMeters {
                    Text(Measurement(value: distance / 1_000, unit: UnitLength.kilometers)
                        .formatted(.measurement(width: .abbreviated, usage: .road)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func search() {
        isEditing = false
        isSearching = true
        message = nil
        let place = place
        let scope = scope
        Task {
            do {
                results = try await ParishSearchService.search(place: place, scope: scope)
                if results.isEmpty {
                    message = "No churches found there. Try a wider scope, or use an official directory below."
                }
            } catch {
                results = []
                message = switch error {
                case .emptyPlace: "Type a place to search."
                case .placeNotFound: "Apple Maps could not find that place. Check the spelling or add the country."
                case .searchFailed: "Search is unavailable right now. Check your connection and try again."
                }
            }
            isSearching = false
        }
    }
}

func likelihoodBadge(_ likelihood: CatholicListingFilter.Likelihood) -> some View {
    let (title, symbol, color): (String, String, Color) = switch likelihood {
    case .namedCatholic: ("Named Catholic", "checkmark.circle", ViaColors.success)
    case .unconfirmed: ("Not confirmed Catholic", "questionmark.circle", ViaColors.warning)
    case .excluded: ("Other denomination", "xmark.circle", ViaColors.danger)
    }
    return Label(title, systemImage: symbol)
        .font(.caption.weight(.semibold))
        .foregroundStyle(color)
}

/// A live listing: map, contact, and the choice to make it home or visit.
struct ParishListingDetailView: View {
    let environment: AppEnvironment
    let reference: ParishReference
    var likelihood: CatholicListingFilter.Likelihood?

    @Environment(\.dismiss) private var dismiss
    @State private var didChoose: String?

    var body: some View {
        List {
            if let latitude = reference.latitude, let longitude = reference.longitude {
                let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                Section {
                    Map(initialPosition: .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 800, longitudinalMeters: 800))) {
                        Marker(reference.name, systemImage: "building.columns", coordinate: coordinate)
                            .tint(ViaColors.forest)
                    }
                    .frame(height: 200)
                    .listRowInsets(EdgeInsets())
                }
            }

            Section {
                VStack(alignment: .leading, spacing: ViaSpacing.small) {
                    Text(reference.name).viaHeadline()
                    if let address = reference.address {
                        Text(address).font(.subheadline).foregroundStyle(.secondary)
                    }
                    if let likelihood { likelihoodBadge(likelihood) }
                }
                .padding(.vertical, ViaSpacing.xSmall)
            }

            Section("Contact") {
                if let phone = reference.phoneNumber,
                   let url = URL(string: "tel:\(phone.filter { $0.isNumber || $0 == "+" })") {
                    Link(destination: url) { Label(phone, systemImage: "phone") }
                }
                if let website = reference.website {
                    Link(destination: website) { Label(website.host() ?? "Website", systemImage: "safari") }
                }
                if let latitude = reference.latitude, let longitude = reference.longitude,
                   let url = URL(string: "https://maps.apple.com/?daddr=\(latitude),\(longitude)") {
                    Link(destination: url) { Label("Directions in Maps", systemImage: "arrow.triangle.turn.up.right.diamond") }
                }
                if reference.phoneNumber == nil, reference.website == nil, !reference.hasCoordinate {
                    Text("No contact details published.").viaSupporting()
                }
            }

            Section {
                Button {
                    choose { try environment.parishStore.setHomeParish(reference.id) }
                    didChoose = "Set as your home parish"
                } label: {
                    Label("Make this my home parish", systemImage: "house")
                }
                Button {
                    choose {
                        try environment.parishStore.beginVisit(to: reference.id, duration: .week, startingAt: Date())
                    }
                    didChoose = "Visiting for 7 days"
                } label: {
                    Label("Visit for 7 days", systemImage: "suitcase.rolling")
                }
                if let didChoose {
                    Label(didChoose, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(ViaColors.success)
                }
            } header: {
                Text("Use in Via")
            } footer: {
                Text("This changes what Via shows you. It is not a record of membership, and the parish is not told.")
            }

            Section {
                Text(reference.source.displayLabel).font(.footnote.weight(.semibold))
                Text(reference.source.explanation).viaDisclosure()
                VerificationBadge(level: reference.verification, showsExplanation: true)
            }
        }
        .navigationTitle("Listing")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func choose(_ action: () throws -> Void) {
        environment.perform {
            try environment.parishStore.cache(reference)
            try action()
        }
    }
}
