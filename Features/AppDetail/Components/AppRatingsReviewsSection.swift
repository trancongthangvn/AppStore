import SwiftUI

/// Ratings summary (large score + 5-star histogram) and horizontal customer review cards.
struct AppRatingsReviewsSection: View {
    let app: AppItem

    @State private var isShowingAllReviews = false

    private struct ReviewMock: Identifiable {
        let id = UUID()
        let title: String
        let author: String
        let dateText: String
        let stars: Int
        let body: String
    }

    private var starDistribution: [(stars: Int, ratio: Double)] {
        let highWeight = min(max((app.rating - 4.0) * 0.25 + 0.68, 0.55), 0.88)
        let remaining = 1.0 - highWeight
        return [
            (5, highWeight),
            (4, remaining * 0.58),
            (3, remaining * 0.22),
            (2, remaining * 0.12),
            (1, remaining * 0.08)
        ]
    }

    private var sampleReviews: [ReviewMock] {
        [
            ReviewMock(
                title: "Thoughtfully designed & blazing fast",
                author: "minhnguyen_ios",
                dateText: "2d ago",
                stars: 5,
                body: "\(app.name) feels right at home on iPhone. Every animation is fluid, Dark Mode looks crisp, and it has quickly become part of my daily workflow."
            ),
            ReviewMock(
                title: "Worth every second",
                author: "claire_design",
                dateText: "1w ago",
                stars: 5,
                body: "I tried several alternatives in \(app.category) before settling here. The attention to detail from \(app.developer) really sets this apart."
            ),
            ReviewMock(
                title: "Clean interface, zero clutter",
                author: "khang_dev",
                dateText: "2w ago",
                stars: 4,
                body: "Super intuitive from the first launch and rock solid stability even on longer sessions. Would love even more widget customization in the next update."
            )
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.md) {
            SectionHeaderView(
                title: L10n.text(vi: "Xếp hạng & Nhận xét", en: "Ratings & Reviews"),
                actionTitle: L10n.text(vi: "Xem tất cả", en: "See All"),
                showTopDivider: true,
                onAction: { isShowingAllReviews = true }
            )

            // Summary Row: Big Rating + 5-Star Histogram
            HStack(alignment: .center, spacing: AppStoreSpacing.lg) {
                VStack(spacing: 2) {
                    Text(app.formattedRating)
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                        .foregroundStyle(AppStoreColors.primaryText)

                    Text(L10n.text(vi: "trên 5", en: "out of 5"))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }

                VStack(alignment: .trailing, spacing: 4) {
                    ForEach(starDistribution, id: \.stars) { row in
                        HStack(spacing: AppStoreSpacing.xs) {
                            HStack(spacing: 1) {
                                ForEach(0..<row.stars, id: \.self) { _ in
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 7))
                                        .foregroundStyle(AppStoreColors.secondaryText)
                                }
                            }
                            .frame(width: 44, alignment: .trailing)

                            GeometryReader { proxy in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(AppStoreColors.pillBackground)

                                    Capsule()
                                        .fill(AppStoreColors.secondaryText)
                                        .frame(width: max(4, proxy.size.width * row.ratio))
                                }
                            }
                            .frame(height: 4)
                        }
                    }

                    Text(L10n.text(vi: "\(app.ratingCountText) xếp hạng", en: "\(app.ratingCountText) Ratings"))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(AppStoreColors.secondaryText)
                        .padding(.top, 2)
                }
            }
            .appStoreHorizontalPadding()

            // AI Review Summary Card (Apple Intelligence Style)
            aiReviewSummaryCard
                .appStoreHorizontalPadding()

            // Horizontal Customer Reviews Carousel
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppStoreSpacing.sm) {
                    ForEach(sampleReviews) { review in
                        reviewCard(review)
                            .containerRelativeFrame(.horizontal) { length, _ in
                                max(length - 8, 280)
                            }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, AppStoreSpacing.horizontalPadding, for: .scrollContent)
        }
        .sheet(isPresented: $isShowingAllReviews) {
            NavigationStack {
                ScrollView {
                    LazyVStack(spacing: AppStoreSpacing.md) {
                        ForEach(sampleReviews) { review in
                            reviewCard(review)
                        }
                    }
                    .padding(.vertical, AppStoreSpacing.md)
                    .appStoreHorizontalPadding()
                }
                .background(AppStoreColors.background)
                .navigationTitle(L10n.text(vi: "Xếp hạng & Nhận xét", en: "Ratings & Reviews"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(L10n.text(vi: "Xong", en: "Done")) {
                            isShowingAllReviews = false
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
        }
    }

    // MARK: - Apple Intelligence Review Summary Card

    private var aiReviewSummaryCard: some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
            HStack(spacing: 6) {
                Text(L10n.text(vi: "Mọi người đang nói gì", en: "What People Are Saying"))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppStoreColors.primaryText)

                Spacer(minLength: AppStoreSpacing.xs)

                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(uiColor: .systemIndigo), Color(uiColor: .systemPurple), Color(uiColor: .systemPink)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text(L10n.text(vi: "Tóm tắt từ nhận xét", en: "Summarized from reviews"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppStoreColors.secondaryText)
                }
            }

            Text(generatedReviewSummary)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppStoreColors.primaryText)
                .lineSpacing(3.5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppStoreSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppStoreColors.secondaryBackground)
        .clipShape(.rect(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color(uiColor: .systemIndigo).opacity(0.35),
                            Color(uiColor: .systemPurple).opacity(0.28),
                            Color(uiColor: .systemPink).opacity(0.22),
                            AppStoreColors.hairlineBorder
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.75
                )
        }
    }

    /// Generates a natural 2–3 sentence category-aware summary so every live API app
    /// displays a realistic Apple Intelligence review digest.
    private var generatedReviewSummary: String {
        let lowerCategory = app.category.lowercased()
        let name = app.name

        if app.sectionType == .game || lowerCategory.contains("game") || lowerCategory.contains("trò chơi") {
            return L10n.text(
                vi: "Người chơi đánh giá cao \(name) nhờ điều khiển mượt mà, đồ hoạ sắc nét và nhịp chơi cuốn hút. Nhiều nhận xét khen tốc độ khung hình ổn định trên iPhone cùng các sự kiện mùa giải hấp dẫn.",
                en: "Players praise \(name) for its responsive controls, crisp visuals, and rewarding progression loop. Many reviewers highlight smooth frame rates on iPhone and frequent seasonal events that keep matches engaging."
            )
        }
        if lowerCategory.contains("photo") || lowerCategory.contains("video") || lowerCategory.contains("ảnh") {
            return L10n.text(
                vi: "Người dùng yêu thích \(name) nhờ bộ công cụ chỉnh sửa trực quan, tốc độ xuất nhanh và chất lượng sắc nét. Nhiều đánh giá khen các bộ lọc dựng sẵn giúp sáng tạo mỗi ngày dễ dàng hơn.",
                en: "Users love \(name) for its intuitive editing tools, fast export speeds, and clean results without a steep learning curve. Reviewers frequently note that presets and fine-grained adjustments make everyday creative work effortless."
            )
        }
        if lowerCategory.contains("finance") || lowerCategory.contains("tài chính") {
            return L10n.text(
                vi: "Người dùng đánh giá cao \(name) ở tốc độ chuyển khoản nhanh, theo dõi giao dịch rõ ràng và đăng nhập Face ID ổn định. Giao diện gọn gàng giúp kiểm tra số dư và thanh toán hàng ngày thuận tiện.",
                en: "Reviewers highlight \(name) for quick transfers, clear transaction tracking, and reliable Face ID sign-in. Many users appreciate the uncluttered layout that makes checking balances and managing daily payments straightforward."
            )
        }
        if lowerCategory.contains("social") || lowerCategory.contains("mạng xã hội") {
            return L10n.text(
                vi: "Người dùng khen \(name) hoạt động nhanh, ổn định khi nhắn tin và kết nối bạn bè. Nhiều nhận xét đánh giá cao chất lượng chia sẻ ảnh, video và khả năng kiểm soát thông báo linh hoạt.",
                en: "People frequently mention how fast and reliable \(name) feels for staying connected with friends and groups. Reviewers appreciate crisp media sharing, responsive messaging, and thoughtful notification controls."
            )
        }
        if lowerCategory.contains("music") || lowerCategory.contains("entertainment") || lowerCategory.contains("giải trí") || lowerCategory.contains("nhạc") {
            return L10n.text(
                vi: "Người dùng đánh giá cao \(name) ở gợi ý cá nhân hóa, phát nội dung mượt mà và hỗ trợ chạy nền ổn định. Tìm kiếm nhanh và tải ngoại tuyến là những điểm cộng được nhắc đến nhiều nhất.",
                en: "Listeners and viewers praise \(name) for personalized recommendations, smooth playback, and seamless background listening. Many reviewers highlight offline access and quick search as standout everyday features."
            )
        }
        if lowerCategory.contains("productivity") || lowerCategory.contains("business") || lowerCategory.contains("năng suất") || lowerCategory.contains("kinh doanh") {
            return L10n.text(
                vi: "Người dùng khen \(name) giúp sắp xếp công việc gọn gàng, đồng bộ iCloud nhanh và hoạt động ổn định. Giao diện tối giản giúp tập trung cao độ trong suốt ngày làm việc.",
                en: "Users commend \(name) for streamlining daily tasks with a clean, distraction-free workspace and fast iCloud syncing. Reviewers often note its speed, keyboard shortcuts, and dependable performance across busy workflows."
            )
        }
        if lowerCategory.contains("education") || lowerCategory.contains("giáo dục") {
            return L10n.text(
                vi: "Người học yêu thích \(name) nhờ bài học ngắn gọn, theo dõi tiến độ rõ ràng và nhắc nhở luyện tập mỗi ngày. Giao diện thân thiện phù hợp cả người mới bắt đầu.",
                en: "Learners praise \(name) for bite-sized lessons, clear progress tracking, and motivating daily practice reminders. Many reviewers highlight how approachable the interface feels for both beginners and returning learners."
            )
        }
        return L10n.text(
            vi: "Người dùng đánh giá cao \(name) về giao diện tinh gọn, tốc độ mở nhanh và độ ổn định cao trong mục \(app.category). Nhiều nhận xét khen khả năng tương thích mượt mà với iOS từ \(app.developer).",
            en: "Users frequently praise \(name) for its polished interface, fast launch times, and dependable everyday stability in \(app.category). Reviewers highlight thoughtful iOS integration and regular updates from \(app.developer)."
        )
    }

    private func reviewCard(_ review: ReviewMock) -> some View {
        VStack(alignment: .leading, spacing: AppStoreSpacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text(review.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppStoreColors.primaryText)
                    .lineLimit(1)

                Spacer(minLength: AppStoreSpacing.xs)

                Text(review.dateText)
                    .font(.system(size: 12))
                    .foregroundStyle(AppStoreColors.secondaryText)
            }

            HStack(spacing: AppStoreSpacing.xs) {
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index < review.stars ? "star.fill" : "star")
                            .font(.system(size: 11))
                            .foregroundStyle(.orange)
                    }
                }

                Spacer()

                Text(review.author)
                    .font(.system(size: 12))
                    .foregroundStyle(AppStoreColors.secondaryText)
                    .lineLimit(1)
            }

            Text(review.body)
                .font(.system(size: 14))
                .foregroundStyle(AppStoreColors.primaryText)
                .lineSpacing(3)
                .lineLimit(3)
                .padding(.top, 2)
        }
        .padding(AppStoreSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppStoreColors.secondaryBackground)
        .hairlineSquircle(AppStoreRadius.featuredBanner)
    }
}

// MARK: - Previews

#Preview("Light Mode") {
    ScrollView {
        AppRatingsReviewsSection(app: MockData.lumina)
            .padding(.vertical, AppStoreSpacing.md)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ScrollView {
        AppRatingsReviewsSection(app: MockData.proStudio)
            .padding(.vertical, AppStoreSpacing.md)
    }
    .background(AppStoreColors.background)
    .preferredColorScheme(.dark)
}
