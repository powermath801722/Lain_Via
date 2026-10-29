//
//  ParishSearchService.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Worldwide parish search against live Apple Maps results.
//
//  The rules — which words to search in which language, which listings to drop,
//  how a listing gets a stable identity — live in `ParishDirectory.swift`, free
//  of MapKit, so they can be tested. This file only asks Maps and translates.
//

import CoreLocation
import Foundation
import MapKit

nonisolated enum ParishSearchError: Error, Equatable {
    case emptyPlace
    case placeNotFound
    case searchFailed
}

@MainActor
enum ParishSearchService {

    /// Finds the place, then searches for Catholic churches around it in the
    /// place's own languages.
    static func search(place: String, scope: ParishSearchScope) async throws(ParishSearchError) -> [ParishSearchResult] {
        let trimmed = place.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .emptyPlace }

        // 1. Resolve the place the reader typed.
        guard let request = MKGeocodingRequest(addressString: trimmed) else { throw .emptyPlace }
        let placeItems: [MKMapItem]
        do {
            placeItems = try await request.mapItems
        } catch {
            throw .placeNotFound
        }
        guard let anchor = placeItems.first else { throw .placeNotFound }

        let center = anchor.location.coordinate
        let countryCode = anchor.addressRepresentations?.regionCode
        let region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: scope.radiusMeters * 2,
            longitudinalMeters: scope.radiusMeters * 2
        )

        // 2. Search each phrase, merging by stable identity.
        var merged: [UUID: ParishSearchResult] = [:]
        var anySucceeded = false

        for term in ParishQueryTerms.terms(forCountryCode: countryCode) {
            let searchRequest = MKLocalSearch.Request()
            searchRequest.naturalLanguageQuery = term
            searchRequest.region = region
            searchRequest.resultTypes = .pointOfInterest

            guard let response = try? await MKLocalSearch(request: searchRequest).start() else { continue }
            anySucceeded = true

            for item in response.mapItems {
                guard let result = result(from: item, near: anchor.location, countryCode: countryCode),
                      result.likelihood != .excluded,
                      let distance = result.distanceMeters,
                      distance <= scope.radiusMeters * 1.5
                else { continue }
                merged[result.id] = merged[result.id] ?? result
            }
        }

        guard anySucceeded else { throw .searchFailed }

        // Named Catholic listings first, then by distance.
        return merged.values.sorted { lhs, rhs in
            if lhs.likelihood != rhs.likelihood { return lhs.likelihood == .namedCatholic }
            return (lhs.distanceMeters ?? .infinity) < (rhs.distanceMeters ?? .infinity)
        }
    }

    /// Translates one map item into a parish reference labelled with its source.
    private static func result(
        from item: MKMapItem,
        near origin: CLLocation,
        countryCode: String?
    ) -> ParishSearchResult? {
        guard let name = item.name, !name.isEmpty else { return nil }
        let coordinate = item.location.coordinate
        let representations = item.addressRepresentations

        let reference = ParishReference(
            id: ParishIdentity.uuid(
                mapsIdentifier: item.identifier?.rawValue,
                name: name,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            ),
            name: name,
            dioceseName: nil,
            city: representations?.cityName ?? "",
            region: "",
            verification: .unverified,
            updatedAt: Date(),
            source: .appleMaps,
            country: representations?.regionName,
            address: item.address?.fullAddress,
            phoneNumber: item.phoneNumber,
            website: item.url,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            timeZoneIdentifier: item.timeZone?.identifier
        )

        return ParishSearchResult(
            reference: reference,
            likelihood: CatholicListingFilter.likelihood(name: name),
            distanceMeters: item.location.distance(from: origin)
        )
    }
}
