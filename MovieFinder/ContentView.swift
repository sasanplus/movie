import SwiftUI

private enum Palette {
    static let background = Color(red: 0.055, green: 0.075, blue: 0.13)
    static let surface = Color(red: 0.10, green: 0.13, blue: 0.21)
    static let surfaceRaised = Color(red: 0.14, green: 0.17, blue: 0.26)
    static let accent = Color(red: 1.0, green: 0.78, blue: 0.30)
    static let muted = Color(red: 0.62, green: 0.66, blue: 0.75)
}

struct ContentView: View {
    @AppStorage("tmdbAPIKey") private var apiKey = ""
    @AppStorage("movieRegion") private var regionCode = "US"

    @State private var searchText = ""
    @State private var movies: [Movie] = []
    @State private var selectedMovie: Movie?
    @State private var offerGroups: [OfferGroup] = []
    @State private var isSearching = false
    @State private var isLoadingOffers = false
    @State private var errorMessage: String?
    @State private var isShowingSettings = false

    private var selectedCountry: Country {
        Country.supported.first { $0.code == regionCode } ?? Country.supported[0]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Palette.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        header
                        searchPanel

                        if let errorMessage {
                            messageBanner(errorMessage, isError: true)
                        }

                        if isSearching {
                            loadingView("Finding movies...")
                        } else if let selectedMovie {
                            offerDetails(for: selectedMovie)
                        } else if !movies.isEmpty {
                            movieResults
                        } else {
                            discoverySection
                        }

                        attribution
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 32)
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $isShowingSettings) {
                settingsSheet
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(alignment: .center) {
            HStack(spacing: 10) {
                Image(systemName: "ticket.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(Palette.background)
                    .frame(width: 40, height: 40)
                    .background(Palette.accent, in: RoundedRectangle(cornerRadius: 13))

                Text("reel scout")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            Spacer()

            Button {
                isShowingSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(Palette.surface, in: Circle())
            }
            .accessibilityLabel("Settings")
        }
    }

    private var searchPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Where can you\nwatch it?")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Search a movie. Find it across your streaming services.")
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Palette.muted)
                TextField("Try “Dune: Part Two”", text: $searchText)
                    .font(.system(size: 16))
                    .submitLabel(.search)
                    .onSubmit { Task { await search() } }
                    .accessibilityLabel("Movie title")
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, 15)
            .frame(height: 54)
            .background(Palette.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }

            Button {
                Task { await search() }
            } label: {
                HStack(spacing: 9) {
                    if isSearching {
                        ProgressView().tint(Palette.background)
                    } else {
                        Image(systemName: "sparkle.magnifyingglass")
                    }
                    Text("Search streaming services")
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Palette.background)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Palette.accent, in: RoundedRectangle(cornerRadius: 16))
            }
            .disabled(isSearching || searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

            HStack(spacing: 7) {
                Image(systemName: "location.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Palette.accent)
                Text("Showing services in")
                    .foregroundStyle(Palette.muted)
                Button(selectedCountry.name) { isShowingSettings = true }
                    .foregroundStyle(.white)
                    .fontWeight(.semibold)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Palette.muted)
            }
            .font(.system(size: 13))
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 26)
                .fill(
                    LinearGradient(
                        colors: [Palette.surfaceRaised, Palette.surface],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 26)
                .stroke(.white.opacity(0.07), lineWidth: 1)
        }
    }

    private var discoverySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("QUICK SEARCHES")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.3)
                    .foregroundStyle(Palette.muted)
                Spacer()
                if apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Label("Demo mode", systemImage: "play.circle.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Palette.accent)
                }
            }

            ForEach(["Dune: Part Two", "The Batman", "Everything Everywhere All at Once"], id: \.self) { title in
                Button {
                    searchText = title
                    Task { await search() }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "film")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Palette.accent)
                            .frame(width: 38, height: 38)
                            .background(Palette.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                        Text(title)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "arrow.up.left")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Palette.muted)
                    }
                    .padding(12)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var movieResults: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionHeading("MOVIE MATCHES")
                Spacer()
                Button("New search") {
                    movies = []
                    selectedMovie = nil
                    offerGroups = []
                    errorMessage = nil
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.accent)
            }

            ForEach(movies) { movie in
                Button {
                    Task { await loadOffers(for: movie) }
                } label: {
                    movieRow(movie)
                }
                .buttonStyle(.plain)
                .disabled(isLoadingOffers)
            }

            if isLoadingOffers {
                loadingView("Checking where to watch...")
            }
        }
    }

    private func movieRow(_ movie: Movie) -> some View {
        HStack(spacing: 14) {
            poster(movie.posterPath, width: 58, height: 82)

            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                Text(movie.releaseDate.map { String($0.prefix(4)) } ?? "")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.muted)
                Text("See viewing options")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.accent)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Palette.muted)
        }
        .padding(12)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func offerDetails(for movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 17) {
            HStack(alignment: .top, spacing: 15) {
                poster(movie.posterPath, width: 92, height: 132)
                VStack(alignment: .leading, spacing: 9) {
                    Button {
                        selectedMovie = nil
                        offerGroups = []
                    } label: {
                        Label("Back to results", systemImage: "arrow.left")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Palette.accent)
                    }
                    Text(movie.title)
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    if let date = movie.releaseDate, date.count >= 4 {
                        Text(String(date.prefix(4)))
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                    }
                }
                Spacer(minLength: 0)
            }

            if let overview = movie.overview, !overview.isEmpty {
                Text(overview)
                    .font(.system(size: 13))
                    .lineSpacing(3)
                    .foregroundStyle(Palette.muted)
                    .lineLimit(4)
            }

            if apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                messageBanner("Demo data only — these services are examples, not current availability.", isError: false)
            }

            if isLoadingOffers {
                loadingView("Checking where to watch...")
            } else if offerGroups.isEmpty {
                messageBanner("No streaming offers are listed for this movie in \(selectedCountry.name). Availability can change by region.", isError: false)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("AVAILABLE ON")
                    ForEach(offerGroups) { group in
                        offerCard(group)
                    }
                    Text("Rental and purchase prices are set by each service and may vary.")
                        .font(.system(size: 11))
                        .foregroundStyle(Palette.muted)
                }
            }
        }
        .padding(16)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 22))
    }

    private func offerCard(_ group: OfferGroup) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Label(group.kind.title, systemImage: group.kind.icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(group.kind == .free ? Color.green : Palette.accent)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(group.providers) { provider in
                    HStack(spacing: 8) {
                        provider.logoPath.map { path in
                            AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w92\(path)")) { image in
                                image.resizable().scaledToFit()
                            } placeholder: {
                                Image(systemName: "play.rectangle.fill")
                                    .foregroundStyle(Palette.accent)
                            }
                            .frame(width: 25, height: 25)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                        Text(provider.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(9)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 11))
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 17))
    }

    private var settingsSheet: some View {
        NavigationStack {
            Form {
                Section("Your region") {
                    Picker("Country", selection: $regionCode) {
                        ForEach(Country.supported) { country in
                            Text(country.name).tag(country.code)
                        }
                    }
                }

                Section {
                    SecureField("TMDB API key", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Text("Add your personal TMDB API key to search current movie listings. Your key is stored on this device.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("Live streaming data")
                } footer: {
                    Link("Get an API key from TMDB", destination: URL(string: "https://www.themoviedb.org/settings/api")!)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { isShowingSettings = false }
                        .foregroundStyle(Palette.accent)
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private var attribution: some View {
        VStack(spacing: 6) {
            Text("Streaming availability varies by country and can change.")
            if !apiKey.isEmpty {
                Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
            }
        }
        .font(.system(size: 10))
        .foregroundStyle(Palette.muted.opacity(0.8))
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private func sectionHeading(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .bold))
            .tracking(1.3)
            .foregroundStyle(Palette.muted)
    }

    private func poster(_ path: String?, width: CGFloat, height: CGFloat) -> some View {
        AsyncImage(url: path.flatMap { URL(string: "https://image.tmdb.org/t/p/w342\($0)") }) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            RoundedRectangle(cornerRadius: 12)
                .fill(Palette.surfaceRaised)
                .overlay {
                    Image(systemName: "film")
                        .foregroundStyle(Palette.muted)
                }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func messageBanner(_ message: String, isError: Bool) -> some View {
        Label(message, systemImage: isError ? "exclamationmark.triangle.fill" : "info.circle.fill")
            .font(.system(size: 13))
            .foregroundStyle(isError ? Color.orange : Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 15))
    }

    private func loadingView(_ title: String) -> some View {
        HStack(spacing: 11) {
            ProgressView().tint(Palette.accent)
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(18)
    }

    @MainActor
    private func search() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        isSearching = true
        errorMessage = nil
        selectedMovie = nil
        offerGroups = []
        defer { isSearching = false }

        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if key.isEmpty {
            movies = DemoCatalog.search(query)
            if movies.isEmpty {
                errorMessage = "Demo mode has a few example movies. Add a TMDB API key in Settings to search the full catalog."
            }
            return
        }

        do {
            movies = try await TMDBService(apiKey: key).searchMovies(named: query)
            if movies.isEmpty {
                errorMessage = "No movies found. Try another title."
            }
        } catch {
            movies = []
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func loadOffers(for movie: Movie) async {
        selectedMovie = movie
        errorMessage = nil
        isLoadingOffers = true
        defer { isLoadingOffers = false }

        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if key.isEmpty {
            offerGroups = DemoCatalog.offers(for: movie)
            return
        }

        do {
            offerGroups = try await TMDBService(apiKey: key).offers(for: movie, in: selectedCountry)
        } catch {
            offerGroups = []
            errorMessage = error.localizedDescription
        }
    }
}

private enum DemoCatalog {
    private static let movies = [
        Movie(id: 1, title: "Dune: Part Two", overview: "Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.", releaseDate: "2024-02-27", posterPath: nil),
        Movie(id: 2, title: "The Batman", overview: "Batman ventures into Gotham City's underworld when a sadistic killer leaves behind a trail of cryptic clues.", releaseDate: "2022-03-01", posterPath: nil),
        Movie(id: 3, title: "Everything Everywhere All at Once", overview: "An exhausted laundromat owner is swept into an astonishing adventure across the multiverse.", releaseDate: "2022-03-24", posterPath: nil)
    ]

    static func search(_ query: String) -> [Movie] {
        movies.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    static func offers(for movie: Movie) -> [OfferGroup] {
        let providers: [OfferKind: [String]]
        switch movie.id {
        case 1:
            providers = [
                .subscription: ["Max", "HBO Max Amazon Channel"],
                .rent: ["Apple TV", "Amazon Video"],
                .buy: ["Apple TV", "Amazon Video"]
            ]
        case 2:
            providers = [
                .subscription: ["Max", "Paramount+ with Showtime"],
                .rent: ["Apple TV", "Amazon Video"],
                .buy: ["Apple TV", "Amazon Video"]
            ]
        default:
            providers = [
                .subscription: ["Paramount+", "Showtime"],
                .free: ["Plex"],
                .rent: ["Apple TV", "Amazon Video"],
                .buy: ["Apple TV"]
            ]
        }

        return OfferKind.allCases.compactMap { kind in
            guard let names = providers[kind] else { return nil }
            return OfferGroup(
                kind: kind,
                providers: names.enumerated().map { index, name in
                    Provider(providerID: index + 1, name: name, logoPath: nil)
                }
            )
        }
    }
}
