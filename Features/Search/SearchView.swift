import SwiftUI

/// Full App Store Search tab using the unified `AppStorePageHeader` (0pt-aligned across all 5 tabs),
/// an interactive search bar, Discover trending queries, 5 Suggested apps, 2-column Browse Categories,
/// and real-time search results with 3-column mini screenshot previews.
struct SearchView: View {
    var onAccountTap: (() -> Void)? = nil

    @State private var searchText: String
    @FocusState private var isSearchFieldFocused: Bool

    init(
        initialSearchText: String = "",
        onAccountTap: (() -> Void)? = nil
    ) {
        self._searchText = State(initialValue: initialSearchText)
        self.onAccountTap = onAccountTap
    }

    private struct BrowseCategoryTile: Identifiable {
        let id = UUID()
        let title: String
        let iconSymbol: String
        let theme: AppColorTheme
        let apps: [AppItem]
    }

    private var browseCategoryTiles: [BrowseCategoryTile] {
        [
            BrowseCategoryTile(title: "Games", iconSymbol: "gamecontroller.fill", theme: .indigo, apps: MockData.topGames),
            BrowseCategoryTile(title: "Apps", iconSymbol: "square.stack.3d.up.fill", theme: .ocean, apps: MockData.topFreeApps),
            BrowseCategoryTile(title: "Arcade", iconSymbol: "sparkles", theme: .crimson, apps: MockData.arcadeGames),
            BrowseCategoryTile(title: "Photo & Video", iconSymbol: "camera.fill", theme: .teal, apps: MockData.apps(for: MockData.appCategories[0])),
            BrowseCategoryTile(title: "Productivity", iconSymbol: "checkmark.circle.fill", theme: .emerald, apps: MockData.apps(for: MockData.appCategories[1])),
            BrowseCategoryTile(title: "Music", iconSymbol: "music.note", theme: .sunset, apps: MockData.apps(for: MockData.appCategories[4])),
            BrowseCategoryTile(title: "Finance", iconSymbol: "chart.pie.fill", theme: .forest, apps: MockData.apps(for: MockData.appCategories[2])),
            BrowseCategoryTile(title: "Education", iconSymbol: "graduationcap.fill", theme: .violet, apps: MockData.apps(for: MockData.appCategories[7]))
        ]
    }

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredApps: [AppItem] {
        guard !trimmedQuery.isEmpty else { return [] }

        let directMatches = MockData.allApps.filter { app in
            app.name.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.subtitle.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.category.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.developer.localizedCaseInsensitiveContains(trimmedQuery)
        }

        if !directMatches.isEmpty {
            return directMatches
        }

        let tokens = trimmedQuery
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)
            .filter { $0.count >= 3 }

        guard tokens.count > 1 else { return [] }

        return MockData.allApps.filter { app in
            let searchableCorpus = [
                app.name,
                app.subtitle,
                app.category,
                app.developer,
                app.sectionType.displayName,
                app.description
            ].joined(separator: " ")

            return tokens.contains { token in
                searchableCorpus.localizedCaseInsensitiveContains(token)
            }
        }
    }

    private var suggestedApps: [AppItem] {
        Array(MockData.allApps.prefix(5))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.lg) {
            searchBar

            if trimmedQuery.isEmpty {
                discoverContent
            } else if filteredApps.isEmpty {
                ContentUnavailableView.search(text: searchText)
                    .frame(maxWidth: .infinity)
                    .padding(.top, AppStoreSpacing.xxl)
            } else {
                searchResultsContent
            }
        }
        .padding(.top, AppStoreSpacing.xs)
        .padding(.bottom, AppStoreSpacing.xxl)
        .appStoreScrollHeader(
            title: "Search",
            onTapAvatar: onAccountTap
        )
    }

    // MARK: - Search Field

    private var searchBar: some View {
        HStack(spacing: AppStoreSpacing.xs) {
            HStack(spacing: AppStoreSpacing.xs) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppStoreColors.secondaryText)

                TextField("Games, Apps, Stories, and More", text: $searchText)
                    .focused($isSearchFieldFocused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.search)

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(AppStoreColors.secondaryText)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, AppStoreSpacing.sm)
            .frame(height: 38)
            .background(AppStoreColors.pillBackground)
            .squircle(10)

            if isSearchFieldFocused || !searchText.isEmpty {
                Button("Cancel") {
                    withAnimation(.snappy(duration: 0.22)) {
                        searchText = ""
                        isSearchFieldFocused = false
                    }
                }
                .font(.system(size: 16))
                .foregroundStyle(AppStoreColors.accent)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.snappy(duration: 0.22), value: isSearchFieldFocused || !searchText.isEmpty)
        .appStoreHorizontalPadding()
    }

    // MARK: - Discover State (3 Vertical Sections)

    private var discoverContent: some View {
        LazyVStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
            // 1. Discover Trending Terms (2 columns)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Discover",
                    actionTitle: nil,
                    showTopDivider: false
                )

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: AppStoreSpacing.md),
                        GridItem(.flexible(), spacing: AppStoreSpacing.md)
                    ],
                    spacing: 0
                ) {
                    ForEach(MockData.trendingSearchTerms, id: \.self) { term in
                        Button {
                            searchText = term
                        } label: {
                            VStack(spacing: 0) {
                                HStack(spacing: AppStoreSpacing.xs) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(AppStoreColors.accent)

                                    Text(term)
                                        .font(.system(size: 16, weight: .regular))
                                        .foregroundStyle(AppStoreColors.accent)
                                        .lineLimit(1)
                                        .truncationMode(.tail)

                                    Spacer(minLength: 0)
                                }
                                .padding(.vertical, AppStoreSpacing.sm)

                                Divider()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .appStoreHorizontalPadding()
            }

            // 2. Suggested Apps (5 rows)
            VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
                SectionHeaderView(
                    title: "Suggested",
                    actionTitle: nil,
                    showTopDivider: false
                )

                VStack(spacing: 0) {
                    ForEach(Array(suggestedApps.enumerated()), id: \.element.id) { index, app in
                        AppRowView(
                            app: app,
                            showDivider: index < suggestedApps.count - 1,
                            showIAPCaption: true
                        )
                    }
                }
                .appStoreHorizontalPadding()
            }

            // 3. Browse Categories (2-column gradient cards)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "Browse Categories",
                    actionTitle: nil,
                    showTopDivider: true
                )

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: AppStoreSpacing.sm),
                        GridItem(.flexible(), spacing: AppStoreSpacing.sm)
                    ],
                    spacing: AppStoreSpacing.sm
                ) {
                    ForEach(browseCategoryTiles) { tile in
                        NavigationLink(
                            value: SeeAllAppsRoute(
                                title: tile.title,
                                apps: tile.apps,
                                showRank: false
                            )
                        ) {
                            browseCategoryCard(tile)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .appStoreHorizontalPadding()
            }
        }
    }

    private func browseCategoryCard(_ tile: BrowseCategoryTile) -> some View {
        ZStack(alignment: .topLeading) {
            tile.theme.gradient

            // Decorative oversized symbol at bottom-right
            Image(systemName: tile.iconSymbol)
                .font(.system(size: 46, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.28))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, AppStoreSpacing.sm)
                .padding(.bottom, AppStoreSpacing.xs)

            LinearGradient(
                colors: [.black.opacity(0.2), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Text(tile.title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .padding(AppStoreSpacing.sm)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 92)
        .hairlineSquircle(12)
    }

    // MARK: - Search Results State

    private var searchResultsContent: some View {
        LazyVStack(alignment: .leading, spacing: AppStoreSpacing.lg) {
            ForEach(Array(filteredApps.enumerated()), id: \.element.id) { index, app in
                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    SearchResultItemView(app: app)

                    if index < filteredApps.count - 1 {
                        Divider()
                            .padding(.top, AppStoreSpacing.xs)
                    }
                }
            }
        }
        .appStoreHorizontalPadding()
    }
}

// MARK: - Search Result Card with 3 Mini Screenshots

private struct SearchResultItemView: View {
    let app: AppItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
            AppRowView(
                app: app,
                rank: nil,
                iconSize: .medium,
                showDivider: false,
                showIAPCaption: true
            )

            NavigationLink(value: app) {
                VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                    HStack(spacing: AppStoreSpacing.md) {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 11))
                            Text("\(app.formattedRating) (\(app.ratingCountText))")
                                .font(.system(size: 12, weight: .medium))
                        }

                        Label(app.developer, systemImage: "person.crop.square")
                            .font(.system(size: 12))
                            .lineLimit(1)

                        Spacer(minLength: 0)

                        Text(app.ageRating)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(AppStoreColors.secondaryText)

                    HStack(spacing: AppStoreSpacing.xs) {
                        ForEach(Array(app.screenshots.prefix(3))) { screenshot in
                            MiniScreenshotPreviewCard(screenshot: screenshot)
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

private struct MiniScreenshotPreviewCard: View {
    let screenshot: ScreenshotMock

    var body: some View {
        ZStack {
            screenshot.theme.gradient

            VStack(spacing: AppStoreSpacing.xs) {
                Image(systemName: screenshot.sfSymbol)
                    .font(.system(size: 28, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(screenshot.theme.foregroundColor)

                Text(screenshot.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(screenshot.theme.foregroundColor)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, AppStoreSpacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 176)
        .hairlineSquircle(10)
    }
}

// MARK: - Previews

#Preview("Discover · Light") {
    NavigationStack {
        SearchView()
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.light)
}

#Preview("Discover · Dark") {
    NavigationStack {
        SearchView()
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
            .navigationDestination(for: SeeAllAppsRoute.self) { route in
                SeeAllAppsView(route: route)
            }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.dark)
}

#Preview("Results · Mini Screenshots") {
    NavigationStack {
        SearchView(initialSearchText: "Photo")
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.light)
}
