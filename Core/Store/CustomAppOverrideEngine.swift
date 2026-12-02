import Foundation

// MARK: - CustomAppOverrideEngine

/// Centralized, stateless, `Sendable` merge engine acting as the sole data gateway between
/// Apple API responses (`AppStoreAPIService`) and `AppStoreDataStore`.
///
/// Guarantees 100% preservation of all 13 Custom Apps in `CustomAppsCatalog` across:
/// - Rule 1: Global Track ID replacement (`450464147`, `561433133`, `1205807363`, `1061867449`, `1436283663`, `1548623362`)
/// - Rule 2: Fixed Top #1 -> #13 pinning on Top Free Apps with zero duplicate entries
/// - Rule 3: Automatic Finance (`genreId == 6015`) top placement & Today Hero #1 (`TPBank Mobile`)
/// - Rule 4: Priority Live Search merge across all 13 Custom Apps + deduplicated Apple Search results
enum CustomAppOverrideEngine: Sendable {
    /// Apple Finance genre ID (`Tài chính`).
    static let financeGenreId: Int = 6015

    // MARK: - Rule 1: Global Track ID Replacement

    /// Applies global Track ID replacement to ANY `[AppItem]` array returned by Apple API
    /// (Top Free, Top Paid, Top Grossing, any Genre, Search, You Might Also Like).
    /// Replaces matching items with their `CustomAppsCatalog` counterpart while inheriting
    /// fresh secondary metadata (`rating`, `ratingCountText`, `sizeText`, `screenshotURLs`) from Apple.
    static func applyGlobalReplacement(to items: [AppItem]) -> [AppItem] {
        let replacements = CustomAppsCatalog.replacementByTrackId
        let replaced = items.map { item -> AppItem in
            guard let trackId = item.trackId, let custom = replacements[trackId] else {
                return item
            }
            return mergeCustom(custom, withOriginal: item, preservedRank: item.chartRank)
        }
        return deduplicated(replaced)
    }

    // MARK: - Rule 2: Fixed Top #1 -> #13 for Top Free Apps (Zero Duplicates)

    /// Merges Apple's Top 100 Free Apps with the 13 fixed Custom Apps at indices `0...12` (`#1 -> #13`).
    /// 1. Captures fresh Apple metadata for the 6 replaced Track IDs, then strips all matching originals.
    /// 2. Pins all configured Custom Apps cleanly at indices `0...12` (`#1 -> #13`).
    /// 3. Appends all remaining real Apple apps from index `13` onward with sequential `chartRank` (`14, 15, ...`).
    static func mergeTopFreeApps(_ appleApps: [AppItem]) -> [AppItem] {
        let originalsByTrackId = indexByTrackId(appleApps)
        let excludedTrackIds = allCustomAndReplacedTrackIds()
        let excludedUUIDs = Set(CustomAppsCatalog.allCustomApps.map(\.id))

        // Step 1: Strip any original app whose trackId is replaced or already covered by CustomAppsCatalog
        let remainingAppleApps = appleApps.filter { item in
            if excludedUUIDs.contains(item.id) { return false }
            if let tid = item.trackId, excludedTrackIds.contains(tid) { return false }
            return true
        }

        // Step 2: Place pinned Custom Apps at their exact indices (0...12 -> #1...#13)
        let pins = CustomAppsCatalog.topFreeAppsPins
        var merged = remainingAppleApps
        for pin in pins {
            let enrichedCustom: AppItem = {
                if let tid = pin.app.trackId, let original = originalsByTrackId[tid] {
                    return mergeCustom(pin.app, withOriginal: original, preservedRank: nil)
                }
                return pin.app
            }()
            let safeIndex = min(max(0, pin.index), merged.count)
            merged.insert(enrichedCustom, at: safeIndex)
        }

        // Step 3: Deduplicate and assign continuous chart ranks (1, 2, ..., 13, 14, ..., 100+)
        return deduplicated(merged).enumerated().map { index, item in
            item.withChartRank(index + 1)
        }
    }

    /// Merges Apple's Top Free Games with any game-pinned Custom Apps + global replacement.
    static func mergeTopFreeGames(_ appleGames: [AppItem]) -> [AppItem] {
        var merged = applyGlobalReplacement(to: appleGames)
        let pins = CustomAppsCatalog.topFreeGamesPins
        if !pins.isEmpty {
            let pinnedIDs = Set(pins.map(\.app.id))
            merged.removeAll { pinnedIDs.contains($0.id) }
            for pin in pins {
                let safeIndex = min(max(0, pin.index), merged.count)
                merged.insert(pin.app, at: safeIndex)
            }
        }
        return deduplicated(merged).enumerated().map { index, item in
            item.withChartRank(index + 1)
        }
    }

    // MARK: - Rule 3: Finance Genre (6015) & Today Hero #1

    /// Merges any per-genre chart (40 official VN genres):
    /// - For Finance (`6015`): applies Rule 1 + places all 13 Custom Apps at the top with zero duplicates,
    ///   followed by Apple's Top 100 Finance apps.
    /// - For all other genres: applies Rule 1 and preserves sequential `chartRank`.
    static func mergeGenreChart(_ appleApps: [AppItem], genreId: Int) -> [AppItem] {
        guard genreId == financeGenreId else {
            return applyGlobalReplacement(to: appleApps).enumerated().map { index, item in
                item.withChartRank(index + 1)
            }
        }

        let originalsByTrackId = indexByTrackId(appleApps)
        let excludedTrackIds = allCustomAndReplacedTrackIds()
        let excludedUUIDs = Set(CustomAppsCatalog.allCustomApps.map(\.id))

        // Enrich all 13 Custom Apps with live Finance API metadata where Track IDs match
        let enrichedCustomApps = CustomAppsCatalog.allCustomApps.map { custom -> AppItem in
            if let tid = custom.trackId, let original = originalsByTrackId[tid] {
                return mergeCustom(custom, withOriginal: original, preservedRank: nil)
            }
            return custom
        }

        // Strip originals already represented by the 13 Custom Apps so none of the 6 replaced apps repeat
        let remainingFinanceApps = appleApps.filter { item in
            if excludedUUIDs.contains(item.id) { return false }
            if let tid = item.trackId, excludedTrackIds.contains(tid) { return false }
            return true
        }

        return deduplicated(enrichedCustomApps + remainingFinanceApps).enumerated().map { index, item in
            item.withChartRank(index + 1)
        }
    }

    /// Resolves Today tab's Hero Card #1, always prioritizing `TPBank Mobile` (`pinToTodayHero == true`)
    /// enriched with live Apple metadata if present in the fetched pool.
    static func resolveTodayHero(from livePool: [AppItem], fallback: AppItem) -> AppItem {
        guard let heroCustom = CustomAppsCatalog.todayHeroApp else {
            return fallback
        }
        if let tid = heroCustom.trackId,
           let liveOriginal = livePool.first(where: { $0.trackId == tid && !$0.isCustomApp }) {
            return mergeCustom(heroCustom, withOriginal: liveOriginal, preservedRank: heroCustom.chartRank)
        }
        return heroCustom
    }

    // MARK: - Rule 4: Priority Live Search Merge

    /// Filters all 13 Custom Apps matching `query` first, puts them at the top of search results,
    /// applies Rule 1 to `remoteResults`, and appends deduplicated remote results right below.
    static func mergeSearchResults(
        query: String,
        remoteResults: [AppItem]
    ) -> [AppItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let originalsByTrackId = indexByTrackId(remoteResults)

        // 1. Match across all 13 Custom Apps (including Vietnamese bank keywords & abbreviations)
        let matchingCustomApps = CustomAppsCatalog.allCustomApps
            .filter { matchesSearchQuery(trimmed, app: $0) }
            .map { custom -> AppItem in
                if let tid = custom.trackId, let original = originalsByTrackId[tid] {
                    return mergeCustom(custom, withOriginal: original, preservedRank: nil)
                }
                return custom
            }

        // 2. Apply Rule 1 (global replacement) to remote iTunes Search results
        let overriddenRemote = applyGlobalReplacement(to: remoteResults)

        // 3. Custom matches on top, followed by deduplicated remote results
        return deduplicated(matchingCustomApps + overriddenRemote)
    }

    // MARK: - Private Helpers

    /// Merges a Custom App with a matching live Apple `AppItem`:
    /// - Preserves 100% of Custom App identity, TestFlight URL, customURLScheme, local assets, and display name.
    /// - Automatically inherits fresh secondary metadata (`rating`, `ratingCountText`, `sizeText`,
    ///   `screenshotURLs` when custom has none) so `AppDetailView` stays rich and up-to-date.
    private static func mergeCustom(
        _ custom: AppItem,
        withOriginal original: AppItem,
        preservedRank: Int?
    ) -> AppItem {
        let inheritedRating = original.rating > 0 ? original.rating : custom.rating
        let inheritedRatingCount = !original.ratingCountText.isEmpty ? original.ratingCountText : custom.ratingCountText
        let inheritedSize = !original.sizeText.isEmpty ? original.sizeText : custom.sizeText
        let inheritedVersion = !original.version.isEmpty ? original.version : custom.version
        let inheritedAgeRating = !original.ageRating.isEmpty ? original.ageRating : custom.ageRating

        let resolvedIconURL = custom.iconURL ?? original.iconURL
        let resolvedScreenshotURLs = custom.screenshotURLs.isEmpty ? original.screenshotURLs : custom.screenshotURLs
        let resolvedScreenshots = custom.screenshots.isEmpty ? original.screenshots : custom.screenshots
        let resolvedWhatsNew = custom.whatsNew.isEmpty ? original.whatsNew : custom.whatsNew
        let resolvedDescription = custom.description.isEmpty ? original.description : custom.description

        return AppItem(
            id: custom.id,
            trackId: custom.trackId ?? original.trackId,
            name: custom.name,
            subtitle: custom.subtitle,
            developer: custom.developer,
            sectionType: custom.sectionType,
            category: custom.category,
            iconSymbol: custom.iconSymbol,
            iconStyle: custom.iconStyle,
            iconURL: resolvedIconURL,
            screenshotURLs: resolvedScreenshotURLs,
            storeURL: custom.storeURL,
            priceValue: custom.priceValue,
            defaultAction: custom.defaultAction,
            hasInAppPurchases: custom.hasInAppPurchases,
            isArcade: custom.isArcade,
            rating: inheritedRating,
            ratingCountText: inheritedRatingCount,
            ageRating: inheritedAgeRating,
            chartRank: preservedRank ?? custom.chartRank,
            sizeText: inheritedSize,
            languageText: custom.languageText,
            version: inheritedVersion,
            whatsNew: resolvedWhatsNew,
            description: resolvedDescription,
            screenshots: resolvedScreenshots,
            isCustomApp: true,
            localIconName: custom.localIconName,
            localScreenshotNames: custom.localScreenshotNames,
            testFlightURL: custom.testFlightURL,
            customURLScheme: custom.customURLScheme
        )
    }

    private static func matchesSearchQuery(_ query: String, app: AppItem) -> Bool {
        if app.name.localizedStandardContains(query) ||
            app.subtitle.localizedStandardContains(query) ||
            app.category.localizedStandardContains(query) ||
            app.developer.localizedStandardContains(query) ||
            app.description.localizedStandardContains(query) {
            return true
        }

        // Normalize whitespace for compact brand queries like "tp bank" <-> "tpbank", "mb bank" <-> "mbbank"
        let normalizedQuery = query
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "vi_VN"))
            .replacingOccurrences(of: " ", with: "")
        let normalizedHaystack = "\(app.name) \(app.subtitle) \(app.developer) \(app.category)"
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "vi_VN"))
            .replacingOccurrences(of: " ", with: "")

        if !normalizedQuery.isEmpty && normalizedHaystack.contains(normalizedQuery) {
            return true
        }

        // Common Vietnamese banking shorthand aliases
        if normalizedQuery == "tcb" && normalizedHaystack.contains("techcombank") { return true }
        if normalizedQuery == "tpb" && normalizedHaystack.contains("tpbank") { return true }
        if normalizedQuery == "stb" && normalizedHaystack.contains("sacombank") { return true }
        if (normalizedQuery == "nganhang" || normalizedQuery == "bank") &&
            (normalizedHaystack.contains("bank") || normalizedHaystack.contains("nganhang")) {
            return true
        }

        return false
    }

    private static func allCustomAndReplacedTrackIds() -> Set<Int> {
        var ids = Set(CustomAppsCatalog.replacementByTrackId.keys)
        for app in CustomAppsCatalog.allCustomApps {
            if let tid = app.trackId {
                ids.insert(tid)
            }
        }
        return ids
    }

    private static func indexByTrackId(_ items: [AppItem]) -> [Int: AppItem] {
        var map: [Int: AppItem] = [:]
        for item in items where !item.isCustomApp {
            if let tid = item.trackId, map[tid] == nil {
                map[tid] = item
            }
        }
        return map
    }

    /// Deduplicates an `[AppItem]` array by both `id` (UUID) and `trackId` (Int), preserving first occurrence.
    static func deduplicated(_ items: [AppItem]) -> [AppItem] {
        var seenUUIDs = Set<UUID>()
        var seenTrackIds = Set<Int>()
        return items.filter { item in
            let uuidInserted = seenUUIDs.insert(item.id).inserted
            guard uuidInserted else { return false }
            if let tid = item.trackId {
                return seenTrackIds.insert(tid).inserted
            }
            return true
        }
    }
}
