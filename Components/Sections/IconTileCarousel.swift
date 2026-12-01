import SwiftUI

/// Single-row horizontal strip of 96pt app tiles featuring an 88x88pt `AppIconView`,
/// 1-line title, category label, and compact `GetButton` (App Store "Quick Picks" style).
struct IconTileCarousel: View {
    let apps: [AppItem]
    var onSelectApp: ((AppItem) -> Void)? = nil

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(apps) { app in
                    IconTileCard(app: app, onSelectApp: onSelectApp)
                }
            }
        }
        .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
    }
}

// MARK: - Icon Tile

private struct IconTileCard: View {
    let app: AppItem
    let onSelectApp: ((AppItem) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
            if let onSelectApp {
                Button {
                    onSelectApp(app)
                } label: {
                    tileIdentity
                }
                .buttonStyle(.plain)
            } else {
                NavigationLink(value: app) {
                    tileIdentity
                }
                .buttonStyle(.plain)
            }

            GetButton(
                app: app,
                style: .tinted,
                showIAPCaption: false
            )
        }
        .frame(width: 96, alignment: .leading)
        .appStoreContextMenu(
            app: app,
            onOpenDetail: onSelectApp.map { callback in
                { callback(app) }
            }
        )
    }

    private var tileIdentity: some View {
        VStack(alignment: .leading, spacing: 5) {
            AppIconView(app: app, size: 88)

            VStack(alignment: .leading, spacing: 1) {
                Text(app.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(app.category)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
        .frame(width: 96, alignment: .leading)
        .contentShape(Rectangle())
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    NavigationStack {
        ScrollView {
            IconTileCarousel(apps: Array(MockData.allApps.prefix(8)))
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    NavigationStack {
        ScrollView {
            IconTileCarousel(apps: Array(MockData.allApps.prefix(8)))
                .padding(.vertical, AppStoreSpacing.md)
        }
        .background(AppStoreColors.background)
        .navigationDestination(for: AppItem.self) { app in
            AppDetailView(app: app)
        }
    }
    .environment(AppDownloadStore())
    .preferredColorScheme(.dark)
}
