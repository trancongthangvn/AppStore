import SwiftUI

/// Full App Store Today feed featuring the unified `AppStorePageHeader` ("Today  30 November"),
/// 5 varied editorial cards, an interleaved horizontal `InAppEventCarousel`, and the standard
/// App Store Today footer (`Redeem`, `Send Gift`, `Add Funds`, `Terms & Conditions`).
struct TodayView: View {
    var onAccountTap: (() -> Void)? = nil
    var onSelectApp: ((AppItem) -> Void)? = nil

    @State private var selectedEditorial: EditorialItem?

    private var formattedTodayShort: String {
        Date.now.formatted(.dateTime.day().month(.wide))
    }

    private var leadingEditorials: [EditorialItem] {
        Array(MockData.todayEditorials.prefix(3))
    }

    private var trailingEditorials: [EditorialItem] {
        Array(MockData.todayEditorials.dropFirst(3))
    }

    private var todayInAppEvents: [InAppEventItem] {
        Array(MockData.gameInAppEvents.prefix(2)) + Array(MockData.appInAppEvents.prefix(2))
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: AppStoreSpacing.xl) {
            // Cards 1–3: App of the Day, The Basics Collection, Game of the Day
            ForEach(leadingEditorials) { editorial in
                EditorialCardView(
                    item: editorial,
                    onSelectApp: { app in
                        onSelectApp?(app)
                    },
                    onSelectCard: { item in
                        selectedEditorial = item
                    }
                )
                .appStoreHorizontalPadding()
            }

            // Interleaved Horizontal In-App Events Carousel (bleeds to right edge)
            VStack(alignment: .leading, spacing: AppStoreSpacing.sm) {
                SectionHeaderView(
                    title: "In-App Events",
                    subtitle: "Happening right now on the App Store",
                    actionTitle: nil,
                    showTopDivider: true
                )

                InAppEventCarousel(events: todayInAppEvents)
            }

            // Cards 4–5: Behind the Scenes Story, Apps We Love Right Now Collection
            ForEach(trailingEditorials) { editorial in
                EditorialCardView(
                    item: editorial,
                    onSelectApp: { app in
                        onSelectApp?(app)
                    },
                    onSelectCard: { item in
                        selectedEditorial = item
                    }
                )
                .appStoreHorizontalPadding()
            }

            // Today Bottom Footer (Redeem / Send Gift / Add Funds + Terms)
            AppStoreFooterSection(showQuickLinks: false)
        }
        .padding(.top, AppStoreSpacing.xs)
        .appStoreScrollHeader(
            title: "Today",
            dateText: formattedTodayShort,
            onTapAvatar: onAccountTap
        )
        .sheet(item: $selectedEditorial) { editorial in
            EditorialStorySheetView(item: editorial) { app in
                onSelectApp?(app)
            }
        }
    }
}

// MARK: - Previews

private struct TodayPreviewWrapper: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            TodayView(onSelectApp: { app in
                path.append(app)
            })
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
        }
        .environment(AppDownloadStore())
    }
}

#Preview("Light Mode") {
    TodayPreviewWrapper()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    TodayPreviewWrapper()
        .preferredColorScheme(.dark)
}
