import SwiftUI

/// Horizontal multi-row column carousel mirroring App Store Top Charts and Essential Apps shelves.
/// Automatically chunks `apps` into vertical columns of `rowsPerColumn` items with view-aligned snapping.
struct AppShelfColumnCarousel: View {
    let apps: [AppItem]
    let showRank: Bool
    let rowsPerColumn: Int
    let onSelectApp: ((AppItem) -> Void)?

    init(
        apps: [AppItem],
        showRank: Bool = false,
        rowsPerColumn: Int = 3,
        onSelectApp: ((AppItem) -> Void)? = nil
    ) {
        self.apps = apps
        self.showRank = showRank
        self.rowsPerColumn = max(1, rowsPerColumn)
        self.onSelectApp = onSelectApp
    }

    private struct ColumnChunk: Identifiable {
        let id: Int
        let startIndex: Int
        let items: [AppItem]
    }

    private var columns: [ColumnChunk] {
        stride(from: 0, to: apps.count, by: rowsPerColumn).enumerated().map { columnIndex, start in
            let end = min(start + rowsPerColumn, apps.count)
            return ColumnChunk(
                id: columnIndex,
                startIndex: start,
                items: Array(apps[start..<end])
            )
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: AppStoreSpacing.sm) {
                ForEach(columns) { column in
                    VStack(spacing: 0) {
                        ForEach(Array(column.items.enumerated()), id: \.element.id) { rowIndex, app in
                            let rankNumber = column.startIndex + rowIndex + 1

                            AppRowView(
                                app: app,
                                rank: showRank ? rankNumber : nil,
                                showDivider: rowIndex < column.items.count - 1,
                                showIAPCaption: true,
                                onSelect: onSelectApp.map { callback in
                                    { callback(app) }
                                }
                            )
                        }
                    }
                    .frame(minHeight: CGFloat(rowsPerColumn) * 76, alignment: .top)
                    .containerRelativeFrame(.horizontal) { length, _ in
                        // `length` already accounts for 40pt horizontal contentMargins -> `length - 8` == `screenWidth - 48`
                        max(length - 8, 280)
                    }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                SectionHeaderView(title: "Top Free Apps", showTopDivider: false)
                AppShelfColumnCarousel(apps: MockData.topFreeApps, showRank: true)

                SectionHeaderView(title: "Essential Apps")
                AppShelfColumnCarousel(apps: MockData.essentialApps, showRank: false)
            }
            .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
                SectionHeaderView(title: "Top Free Games", showTopDivider: false)
                AppShelfColumnCarousel(apps: MockData.topGames, showRank: true)
            }
            .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .preferredColorScheme(.dark)
}
