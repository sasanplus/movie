import Foundation

enum TMDBError: LocalizedError {
    case invalidURL
    case requestFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "Could not create the movie service request."
        case .requestFailed:
            "The movie service could not complete the request. Check your API key and connection, then try again."
        }
    }
}

struct TMDBService {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func searchMovies(named title: String) async throws -> [Movie] {
        let response: MovieSearchResponse = try await request(
            path: "/search/movie",
            queryItems: [
                URLQueryItem(name: "query", value: title),
                URLQueryItem(name: "include_adult", value: "false")
            ]
        )
        return response.results
    }

    func offers(for movie: Movie, in country: Country) async throws -> [OfferGroup] {
        let response: ProviderResponse = try await request(
            path: "/movie/\(movie.id)/watch/providers",
            queryItems: []
        )
        guard let region = response.regions[country.code] else { return [] }

        return [
            OfferGroup(kind: .subscription, providers: region.subscription ?? []),
            OfferGroup(kind: .free, providers: (region.free ?? []) + (region.ads ?? [])),
            OfferGroup(kind: .rent, providers: region.rent ?? []),
            OfferGroup(kind: .buy, providers: region.buy ?? [])
        ].filter { !$0.providers.isEmpty }
    }

    private func request<Response: Decodable>(
        path: String,
        queryItems: [URLQueryItem]
    ) async throws -> Response {
        var components = URLComponents(string: "https://api.themoviedb.org/3\(path)")
        components?.queryItems = [URLQueryItem(name: "api_key", value: apiKey)] + queryItems
        guard let url = components?.url else { throw TMDBError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw TMDBError.requestFailed
        }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}
