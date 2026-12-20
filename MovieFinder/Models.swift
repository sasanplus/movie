import Foundation

struct Movie: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    let overview: String?
    let releaseDate: String?
    let posterPath: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case releaseDate = "release_date"
        case posterPath = "poster_path"
    }
}

struct MovieSearchResponse: Decodable {
    let results: [Movie]
}

struct Provider: Decodable, Identifiable, Hashable {
    let providerID: Int
    let name: String
    let logoPath: String?

    var id: Int { providerID }

    enum CodingKeys: String, CodingKey {
        case providerID = "provider_id"
        case name = "provider_name"
        case logoPath = "logo_path"
    }
}

struct ProviderRegion: Decodable {
    let subscription: [Provider]?
    let rent: [Provider]?
    let buy: [Provider]?
    let free: [Provider]?
    let ads: [Provider]?

    enum CodingKeys: String, CodingKey {
        case subscription = "flatrate"
        case rent
        case buy
        case free
        case ads
    }
}

struct ProviderResponse: Decodable {
    let regions: [String: ProviderRegion]

    enum CodingKeys: String, CodingKey {
        case regions = "results"
    }
}

enum OfferKind: String, CaseIterable, Identifiable {
    case subscription
    case free
    case rent
    case buy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .subscription: "Included with subscription"
        case .free: "Free (including ad-supported)"
        case .rent: "Available to rent"
        case .buy: "Available to buy"
        }
    }

    var icon: String {
        switch self {
        case .subscription: "play.rectangle.fill"
        case .free: "gift.fill"
        case .rent: "clock.fill"
        case .buy: "cart.fill"
        }
    }
}

struct OfferGroup: Identifiable {
    let kind: OfferKind
    let providers: [Provider]

    var id: OfferKind { kind }
}

struct Country: Identifiable, Hashable {
    let code: String
    let name: String

    var id: String { code }

    static let supported = [
        Country(code: "US", name: "United States"),
        Country(code: "GB", name: "United Kingdom"),
        Country(code: "CA", name: "Canada"),
        Country(code: "AU", name: "Australia"),
        Country(code: "IN", name: "India"),
        Country(code: "DE", name: "Germany"),
        Country(code: "FR", name: "France")
    ]
}
