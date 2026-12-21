import SwiftUI

/// Category page opened from the Games / Apps pill strip: the genre's Top Free chart (one request).
struct CategoryDetailView: View {
    let genre: AppleGenre

    var body: some View {
        CategoryChartView(route: CategoryChartRoute(title: genre.localizedName, genreId: genre.id))
    }
}
