import Foundation

// =============================================================================
// MARK: - HƯỚNG DẪN THÊM 1 CUSTOM APP MỚI TRONG 30 GIÂY
// =============================================================================
//
// Bước 1: (Tùy chọn) Kéo thả ảnh icon và ảnh chụp màn hình vào `App/Assets.xcassets`
//         (ví dụ: "custom_myapp_icon", "custom_myapp_shot_1", "custom_myapp_shot_2").
//         Nếu muốn dùng ảnh gốc từ Apple CDN, chỉ cần điền `iconURL` và `screenshotURLs`.
//
// Bước 2: Lấy link External Testing từ App Store Connect -> TestFlight
//         (dạng: https://testflight.apple.com/join/XXXXXXXX).
//
// Bước 3: Thêm 1 phần tử `CustomAppPlacement(...)` vào mảng `CustomAppsCatalog.placements` bên dưới:
//         - `isCustomApp: true`
//         - `testFlightURL`: dán link TestFlight External Testing
//         - `customURLScheme`: (tùy chọn) ví dụ "tpbank://" để tự hiện nút "Mở" nếu máy đã cài app
//         - Chọn vị trí hiển thị:
//             + `replaceTargetTrackId: 450464147` -> thay thế chính xác app Apple gốc ở mọi nơi nó xuất hiện
//             + `pinToTodayHero: true`            -> đưa lên Hero Card #1 ở tab Hôm nay
//             + `pinToTopFreeAppsIndex: 0`        -> ghim vào hạng #1 Top Ứng Dụng Miễn Phí (0 = #1, 1 = #2, ...)
//             + `pinToTopFreeGamesIndex: 0`       -> ghim vào hạng #1 Top Trò Chơi Miễn Phí
//
// Lưu ý iOS: `LSApplicationQueriesSchemes` được TỰ ĐỘNG sinh khi build từ mọi dòng `customURLScheme: "xxx://"`
// trong file này (Scripts/sync_url_schemes.sh, tối đa 50 scheme). Chỉ cần điền scheme rồi build lại.
// Lấy scheme của app: `plutil -p Info.plist` -> CFBundleURLTypes -> CFBundleURLSchemes (từ IPA của app đó).
// =============================================================================

// MARK: - CustomAppPlacement

/// Khai báo vị trí chèn / thay thế cho một Custom App tự phát triển bên trong feed App Store.
struct CustomAppPlacement: Sendable {
    let app: AppItem
    /// Nếu điền Track ID của 1 app gốc từ Apple (ví dụ: TPBank Mobile = 450464147),
    /// Custom App này sẽ thay thế chính xác app gốc đó ở mọi nơi nó xuất hiện.
    let replaceTargetTrackId: Int?
    /// Đẩy lên làm thẻ Hero đầu tiên trên tab Hôm nay.
    let pinToTodayHero: Bool
    /// Ghim vào vị trí chỉ định trong bảng xếp hạng Top Ứng Dụng Miễn Phí (`0` = hạng #1, `1` = hạng #2...).
    let pinToTopFreeAppsIndex: Int?
    /// Ghim vào vị trí chỉ định trong bảng xếp hạng Top Trò Chơi Miễn Phí (`0` = hạng #1, `1` = hạng #2...).
    let pinToTopFreeGamesIndex: Int?

    init(
        app: AppItem,
        replaceTargetTrackId: Int? = nil,
        pinToTodayHero: Bool = false,
        pinToTopFreeAppsIndex: Int? = nil,
        pinToTopFreeGamesIndex: Int? = nil
    ) {
        self.app = app
        self.replaceTargetTrackId = replaceTargetTrackId
        self.pinToTodayHero = pinToTodayHero
        self.pinToTopFreeAppsIndex = pinToTopFreeAppsIndex
        self.pinToTopFreeGamesIndex = pinToTopFreeGamesIndex
    }
}

// MARK: - CustomAppsCatalog

/// Bảng cấu hình tập trung toàn bộ Custom Apps được chèn/thay thế vào dữ liệu thật từ Apple API.
enum CustomAppsCatalog {
    /// Danh sách các Custom App đang kích hoạt.
    static let placements: [CustomAppPlacement] = [
        // ---------------------------------------------------------------------
        // APP #1: TPBank Mobile (Track ID gốc: 450464147)
        // Thay thế trực tiếp TPBank Mobile từ Apple API ở mọi màn hình + gắn TestFlight External Testing
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000001-0000-4000-8000-000000000001") ?? UUID(),
                trackId: 450_464_147,
                name: "TPBank Mobile",
                subtitle: "TP Bank - Ngân hàng số thế hệ mới",
                developer: "TienPhongBank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "building.columns.fill",
                iconStyle: .violet,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/de/5d/d7/de5dd71f-c191-ef74-f909-40ef2dfda1be/AppIcon-0-0-1x_U007emarketing-0-8-0-sRGB-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/b9/e6/da/b9e6daf2-376f-f495-633c-a1fd135f50e7/f50d48d4-1b1c-42ec-8420-eefab6568c4a_iPhoneSmall_1.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/1a/68/06/1a680643-5f62-a102-a665-0aa83b206fbc/a2cfc059-68d2-406b-b994-c930e7394b96_iPhoneSmall_2.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/83/8d/01/838d016c-9177-b661-d901-410c07e15a6d/874bb539-b089-493e-85dc-54e96ff31cec_iPhoneSmall_3.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/b1/03/1a/b1031a49-5438-057e-0dc4-7da66d6c9e43/d4fe4b6b-f576-4d7e-a235-e318dbee91b4_iPhoneSmall_4.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/a5/d3/c5/a5d3c5dc-b201-37d2-834d-1feeb3bb613d/152ba547-ea11-4376-bc6c-a8184fa49a8d_iPhoneSmall_6.jpg/1920x1920bb.jpg"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/r1pBjWUf"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.4,
                ratingCountText: "57,3 N",
                ageRating: "12+",
                chartRank: 1,
                sizeText: "920,3 MB",
                languageText: "VI",
                version: "10.12.66",
                whatsNew: "TPBank - Phiên bản mới với nhiều tính năng hấp dẫn: Trò chuyện cùng chuyên gia ngân hàng số T'AioX và khám phá ưu đãi thẻ Flash 2in1.",
                description: "TPBank Mobile - Ứng dụng ngân hàng của Kỷ nguyên số. Gói gọn cả ngân hàng vào chiếc điện thoại của bạn để mở tài khoản dùng ngay, chuyển khoản nhanh và quản lý tài chính mọi lúc mọi nơi.",
                screenshots: [
                    ScreenshotMock(
                        title: "Ngân hàng số TPBank",
                        subtitle: "Giao dịch nhanh chóng, bảo mật cao ngay trên iPhone",
                        theme: .violet,
                        sfSymbol: "building.columns.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_tpbank_icon",
                localScreenshotNames: [
                    "custom_tpbank_shot_1",
                    "custom_tpbank_shot_2",
                    "custom_tpbank_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/r1pBjWUf"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: 450_464_147,
            pinToTodayHero: true,
            pinToTopFreeAppsIndex: 0,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #2: VCB Digibank / Vietcombank (Track ID gốc: 561433133)
        // Thay thế trực tiếp VCB Digibank từ Apple API ở mọi màn hình + gắn TestFlight External Testing
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000002-0000-4000-8000-000000000002") ?? UUID(),
                trackId: 561_433_133,
                name: "VCB Digibank",
                subtitle: "Vietcombank - Ngân hàng số",
                developer: "Vietcombank JSC",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "leaf.fill",
                iconStyle: .emerald,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/87/f1/95/87f19529-a9e9-01fc-1d10-3dde21cffbef/AppIcon-0-0-1x_U007emarketing-0-8-0-sRGB-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/21/78/ff/2178ff5a-a8a6-d92b-3740-34fc5e9c0f12/08f5e27f-ac35-4854-a9dc-4977a97b6384_5.5-en-1.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/e0/67/60/e067601c-6aac-17af-210f-0d6697b77bd3/ff1eae74-4933-4e84-b782-0799cdbf6afd_5.5-en-2.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/7d/ad/3f/7dad3f48-e60e-ed53-fa04-0075abf10acc/49aad5f2-8fff-4899-b1d0-cf0147adeb03_5.5-en-3.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bb/14/e3/bb14e30b-1696-34e5-f11f-c92ba3c9d599/47f47db3-a1fb-4f8d-8d02-503f27e13f09_5.5-en-4.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/f0/a5/09/f0a50966-0c8f-24f8-56bb-a3a1de857705/7b5e0e26-6094-4293-86fd-75a187704c82_5.5-en-5.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/S8v4kpGb"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.5,
                ratingCountText: "66,4 N",
                ageRating: "4+",
                chartRank: 2,
                sizeText: "893,0 MB",
                languageText: "VI",
                version: "6.6.3",
                whatsNew: "Cập nhật trải nghiệm Vietcombank Digibank và tối ưu tốc độ giao dịch trên iOS.",
                description: "VCB Digibank là ứng dụng ngân hàng số dành cho khách hàng cá nhân Vietcombank, hỗ trợ chuyển khoản nhanh, thanh toán QR và quản lý tài chính toàn diện.",
                screenshots: [
                    ScreenshotMock(
                        title: "VCB Digibank",
                        subtitle: "Trải nghiệm ngân hàng số nhanh chóng và bảo mật cao",
                        theme: .emerald,
                        sfSymbol: "leaf.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_vcb_icon",
                localScreenshotNames: [
                    "custom_vcb_shot_1",
                    "custom_vcb_shot_2",
                    "custom_vcb_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/S8v4kpGb"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: 561_433_133,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 1,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #3: MB Bank (Track ID gốc: 1205807363)
        // Thay thế trực tiếp MB Bank từ Apple API ở mọi màn hình + gắn TestFlight External Testing
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000003-0000-4000-8000-000000000003") ?? UUID(),
                trackId: 1_205_807_363,
                name: "MB Bank",
                subtitle: "Hòa bình dân tộc - Quản lý tài chính",
                developer: "MB Bank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "star.fill",
                iconStyle: .ocean,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/f5/25/2a/f5252a18-32bf-121c-d639-178578aa2e5f/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/15/51/63/15516303-0e87-5d83-baf9-58cc3c79437e/c2de155c-8554-4479-8b84-5160bcb38cc8_5.5_iPhone_-_01.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/34/02/bf34028d-05b8-5de1-7cb4-c1f921396617/0bde68bb-3c94-456e-afa9-4fbae50264d8_5.5_iPhone_-_02.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/9a/b3/14/9ab31416-a6ed-8110-e52d-a5a794926d89/1d01afa8-792d-4d54-9016-585d7f74aa74_5.5_iPhone_-_03.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/3d/24/91/3d2491a1-167a-97b4-c31c-820211a70b3b/a1b5a2fe-4dd2-46ca-8ca7-8d6c3648c0fc_5.5_iPhone_-_04.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/52/26/1c/52261cea-0ae5-cb2c-628a-3e570e61a90c/b7548062-9076-4402-a7af-0f518af2264c_5.5_iPhone_-_05.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/kTWWRrkb"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.7,
                ratingCountText: "2,1 Tr",
                ageRating: "4+",
                chartRank: 3,
                sizeText: "365,5 MB",
                languageText: "VI",
                version: "28.6.9",
                whatsNew: "Đăng ký tài khoản số đẹp 100% online, mở thẻ tín dụng ảo và miễn phí chuyển khoản trọn đời.",
                description: "MB Bank mang đến trải nghiệm ngân hàng số thông minh với giao diện hiện đại, hỗ trợ quản lý tài khoản, chuyển tiền nhanh 24/7 và thanh toán tiện lợi ngay trên iPhone.",
                screenshots: [
                    ScreenshotMock(
                        title: "MB Bank",
                        subtitle: "Quản lý tài chính thông minh và chuyển tiền nhanh 24/7",
                        theme: .ocean,
                        sfSymbol: "star.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_mbbank_icon",
                localScreenshotNames: [
                    "custom_mbbank_shot_1",
                    "custom_mbbank_shot_2",
                    "custom_mbbank_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/kTWWRrkb"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: 1_205_807_363,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 2,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #4: MB Bank Tự tin kết nối (TestFlight External Testing)
        // Hiển thị độc lập cùng hệ sinh thái MB Bank (không xung đột Track ID với bản #3)
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000004-0000-4000-8000-000000000004") ?? UUID(),
                trackId: 6_755_756_571,
                name: "MB Bank Tự tin kết nối",
                subtitle: "Ngân hàng số MB - Kết nối thông minh",
                developer: "MB Bank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "link.circle.fill",
                iconStyle: .indigo,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/f5/25/2a/f5252a18-32bf-121c-d639-178578aa2e5f/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/15/51/63/15516303-0e87-5d83-baf9-58cc3c79437e/c2de155c-8554-4479-8b84-5160bcb38cc8_5.5_iPhone_-_01.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/34/02/bf34028d-05b8-5de1-7cb4-c1f921396617/0bde68bb-3c94-456e-afa9-4fbae50264d8_5.5_iPhone_-_02.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/9a/b3/14/9ab31416-a6ed-8110-e52d-a5a794926d89/1d01afa8-792d-4d54-9016-585d7f74aa74_5.5_iPhone_-_03.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/3d/24/91/3d2491a1-167a-97b4-c31c-820211a70b3b/a1b5a2fe-4dd2-46ca-8ca7-8d6c3648c0fc_5.5_iPhone_-_04.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/52/26/1c/52261cea-0ae5-cb2c-628a-3e570e61a90c/b7548062-9076-4402-a7af-0f518af2264c_5.5_iPhone_-_05.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/SjFUjgDM"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.8,
                ratingCountText: "2,1 Tr",
                ageRating: "4+",
                chartRank: 4,
                sizeText: "365,5 MB",
                languageText: "VI",
                version: "28.6.9",
                whatsNew: "Phiên bản MB Bank Tự tin kết nối với giao diện mới, tối ưu tốc độ chuyển khoản và thanh toán QR.",
                description: "MB Bank Tự tin kết nối mang đến trải nghiệm ngân hàng số hiện đại, hỗ trợ giao dịch tài chính nhanh chóng, bảo mật và kết nối tiện ích mỗi ngày trên iPhone.",
                screenshots: [
                    ScreenshotMock(
                        title: "MB Bank Tự tin kết nối",
                        subtitle: "Ngân hàng số thông minh, giao dịch nhanh 24/7",
                        theme: .indigo,
                        sfSymbol: "link.circle.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_mbbank_connect_icon",
                localScreenshotNames: [
                    "custom_mbbank_connect_shot_1",
                    "custom_mbbank_connect_shot_2",
                    "custom_mbbank_connect_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/SjFUjgDM"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 3,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #5: BIDV SmartBanking (Track ID gốc: 1061867449)
        // Thay thế trực tiếp BIDV SmartBanking từ Apple API ở mọi màn hình + gắn TestFlight External Testing
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000005-0000-4000-8000-000000000005") ?? UUID(),
                trackId: 1_061_867_449,
                name: "BIDV SmartBanking",
                subtitle: "BIDV Bank - Ngân hàng số của tương lai",
                developer: "BIDV",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "creditcard.fill",
                iconStyle: .teal,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/56/e9/2f/56e92fdd-fb53-de80-d408-45515023e047/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/09/88/ec/0988ecd2-73ee-9731-567a-a0d71e491ae0/2_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/3f/2a/28/3f2a284c-810b-f965-dc68-dc3275d80ea9/4_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/4d/1a/42/4d1a4233-4f18-7892-52db-cc819f45ef47/1_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/54/9f/7b/549f7bac-c60d-de66-0c76-e294a5bb0a89/3_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/f4/91/39/f491391a-a676-446c-7158-3dd20fc895ce/5_1242x2208_ios_Banner.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/TBkrfJA2"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.0,
                ratingCountText: "70,0 N",
                ageRating: "4+",
                chartRank: 5,
                sizeText: "600,4 MB",
                languageText: "VI",
                version: "5.3.17",
                whatsNew: "Tìm kiếm thông minh, chủ động cài đặt hạn mức thẻ linh hoạt và tối ưu trải nghiệm thanh toán dịch vụ.",
                description: "BIDV SmartBanking mang đến trải nghiệm ngân hàng số cá nhân hóa mượt mà trên mọi điểm chạm, tích hợp trợ lý AI hỗ trợ giao dịch, thanh toán QR và quản lý tài chính toàn diện.",
                screenshots: [
                    ScreenshotMock(
                        title: "BIDV SmartBanking",
                        subtitle: "Ngân hàng số thế hệ mới tích hợp trợ lý AI",
                        theme: .teal,
                        sfSymbol: "creditcard.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_bidv_icon",
                localScreenshotNames: [
                    "custom_bidv_shot_1",
                    "custom_bidv_shot_2",
                    "custom_bidv_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/TBkrfJA2"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: 1_061_867_449,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 4,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #6: SACOMBANK PAY (Track ID gốc: 1436283663)
        // Thay thế trực tiếp SACOMBANK PAY từ Apple API ở mọi màn hình + gắn TestFlight External Testing
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000006-0000-4000-8000-000000000006") ?? UUID(),
                trackId: 1_436_283_663,
                name: "SACOMBANK PAY",
                subtitle: "Sacombank - Ngân hàng số toàn diện",
                developer: "Sacombank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "wallet.bifold.fill",
                iconStyle: .ocean,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/82/e7/bd/82e7bd30-4d22-f538-9e52-7f1f4a46f290/AppIcon-0-0-1x_U007epad-0-1-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/23/ab/e0/23abe01e-358e-4d15-5ffc-ae3f27fbad83/5.5_Inches-screen-1.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/ff/12/af/ff12af80-4af1-79de-4f73-bff7c3a5fb0e/5.5_Inches-screen-2.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/0b/5c/99/0b5c99a3-12d5-669e-c2d4-2bc0c2af4e01/5.5_Inches-screen-3.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/de/00/fd/de00fda7-fa30-00ad-266d-be7330de2f02/5.5_Inches-screen-4.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/e7/44/60/e744601f-932f-c530-c8e7-598698448334/5.5_Inches-screen-5.jpg/1920x1920bb.jpg"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/qt6pbFCw"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 3.6,
                ratingCountText: "25,9 N",
                ageRating: "4+",
                chartRank: 6,
                sizeText: "271,6 MB",
                languageText: "VI",
                version: "2.8.6",
                whatsNew: "Cập nhật giao diện Sacombank Pay, tối ưu chuyển tiền nhanh 24/7 và thanh toán QR tiện lợi.",
                description: "SACOMBANK PAY là ứng dụng quản lý tài chính và ngân hàng số của Sacombank, hỗ trợ chuyển khoản nhanh, thanh toán hóa đơn, quản lý thẻ và giao dịch an toàn mọi lúc mọi nơi.",
                screenshots: [
                    ScreenshotMock(
                        title: "SACOMBANK PAY",
                        subtitle: "Ngân hàng số và quản lý tài chính toàn diện",
                        theme: .ocean,
                        sfSymbol: "wallet.bifold.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_sacombank_icon",
                localScreenshotNames: [
                    "custom_sacombank_shot_1",
                    "custom_sacombank_shot_2",
                    "custom_sacombank_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/qt6pbFCw"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: 1_436_283_663,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 5,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #7: MB Bank Priority (Độc lập với các bản MB Bank #3 và #4)
        // Gắn TestFlight External Testing: https://testflight.apple.com/join/bT1UWycM
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000007-0000-4000-8000-000000000007") ?? UUID(),
                trackId: 6_755_145_760,
                name: "MB Bank Priority",
                subtitle: "Đặc quyền khách hàng ưu tiên MB",
                developer: "MB Bank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "crown.fill",
                iconStyle: .amber,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/f5/25/2a/f5252a18-32bf-121c-d639-178578aa2e5f/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/15/51/63/15516303-0e87-5d83-baf9-58cc3c79437e/c2de155c-8554-4479-8b84-5160bcb38cc8_5.5_iPhone_-_01.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/34/02/bf34028d-05b8-5de1-7cb4-c1f921396617/0bde68bb-3c94-456e-afa9-4fbae50264d8_5.5_iPhone_-_02.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/9a/b3/14/9ab31416-a6ed-8110-e52d-a5a794926d89/1d01afa8-792d-4d54-9016-585d7f74aa74_5.5_iPhone_-_03.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/3d/24/91/3d2491a1-167a-97b4-c31c-820211a70b3b/a1b5a2fe-4dd2-46ca-8ca7-8d6c3648c0fc_5.5_iPhone_-_04.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/52/26/1c/52261cea-0ae5-cb2c-628a-3e570e61a90c/b7548062-9076-4402-a7af-0f518af2264c_5.5_iPhone_-_05.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/bT1UWycM"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.9,
                ratingCountText: "18,5 N",
                ageRating: "4+",
                chartRank: 7,
                sizeText: "365,5 MB",
                languageText: "VI",
                version: "28.6.9",
                whatsNew: "Phiên bản MB Bank Priority dành riêng cho khách hàng ưu tiên với giao diện sang trọng và đặc quyền quản lý tài sản.",
                description: "MB Bank Priority mang đến trải nghiệm ngân hàng số cao cấp dành riêng cho khách hàng ưu tiên của MB, hỗ trợ quản lý tài sản, đặc quyền thẻ và giao dịch ưu tiên 24/7.",
                screenshots: [
                    ScreenshotMock(
                        title: "MB Bank Priority",
                        subtitle: "Đặc quyền ngân hàng số dành riêng cho khách hàng ưu tiên",
                        theme: .amber,
                        sfSymbol: "crown.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_mbbank_priority_icon",
                localScreenshotNames: [
                    "custom_mbbank_priority_shot_1",
                    "custom_mbbank_priority_shot_2",
                    "custom_mbbank_priority_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/bT1UWycM"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 6,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #8: MB Bank Khai xuân thịnh vượng (Độc lập - com.mb-tet)
        // Gắn TestFlight External Testing: https://testflight.apple.com/join/rqWHGkQR
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000008-0000-4000-8000-000000000008") ?? UUID(),
                trackId: 6_758_651_741,
                name: "MB Bank Khai xuân thịnh vượng",
                subtitle: "Phiên bản Tết - Quản lý tài chính MB",
                developer: "MB Bank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "sparkles",
                iconStyle: .crimson,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/f5/25/2a/f5252a18-32bf-121c-d639-178578aa2e5f/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/15/51/63/15516303-0e87-5d83-baf9-58cc3c79437e/c2de155c-8554-4479-8b84-5160bcb38cc8_5.5_iPhone_-_01.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/34/02/bf34028d-05b8-5de1-7cb4-c1f921396617/0bde68bb-3c94-456e-afa9-4fbae50264d8_5.5_iPhone_-_02.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/9a/b3/14/9ab31416-a6ed-8110-e52d-a5a794926d89/1d01afa8-792d-4d54-9016-585d7f74aa74_5.5_iPhone_-_03.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/3d/24/91/3d2491a1-167a-97b4-c31c-820211a70b3b/a1b5a2fe-4dd2-46ca-8ca7-8d6c3648c0fc_5.5_iPhone_-_04.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/52/26/1c/52261cea-0ae5-cb2c-628a-3e570e61a90c/b7548062-9076-4402-a7af-0f518af2264c_5.5_iPhone_-_05.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/rqWHGkQR"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.8,
                ratingCountText: "12,4 N",
                ageRating: "4+",
                chartRank: 8,
                sizeText: "365,5 MB",
                languageText: "VI",
                version: "28.6.9",
                whatsNew: "Phiên bản đặc biệt MB Bank Khai xuân thịnh vượng với giao diện Tết rực rỡ và lì xì nhanh 24/7.",
                description: "MB Bank Khai xuân thịnh vượng mang đến trải nghiệm ngân hàng số phiên bản mùa xuân với đầy đủ tiện ích chuyển khoản, lì xì trực tuyến và quản lý tài chính thông minh.",
                screenshots: [
                    ScreenshotMock(
                        title: "MB Bank Khai xuân thịnh vượng",
                        subtitle: "Phiên bản Tết - Giao dịch nhanh & lì xì tiện lợi",
                        theme: .crimson,
                        sfSymbol: "sparkles"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_mbbank_tet_icon",
                localScreenshotNames: [
                    "custom_mbbank_tet_shot_1",
                    "custom_mbbank_tet_shot_2",
                    "custom_mbbank_tet_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/rqWHGkQR"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 7,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #9: Techcombank Mobile (Track ID gốc: 1548623362)
        // Thay thế trực tiếp Techcombank Mobile từ Apple API ở mọi màn hình + gắn TestFlight External Testing
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000009-0000-4000-8000-000000000009") ?? UUID(),
                trackId: 1_548_623_362,
                name: "Techcombank Mobile",
                subtitle: "Techcombank - Ngân hàng số cá nhân hóa",
                developer: "Techcombank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "diamond.fill",
                iconStyle: .crimson,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/5c/55/71/5c557193-9464-66a0-5384-25325b84362f/AppIcon-0-0-1x_U007ephone-0-1-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/a3/7d/fb/a37dfb8c-ddc9-b47e-3767-5444f6b790ec/ios-5.5-en_01.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/7b/e1/1b/7be11bad-75c8-db44-e80b-6d47297a49f2/ios-5.5-en_02.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/cf/ca/5b/cfca5ba9-ff77-6e15-3979-983413185e68/ios-5.5-en_03.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/87/4d/9a/874d9a1d-6843-6e67-9195-e6140c4364a5/ios-5.5-en_04.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/14/7e/bf147e1e-d87d-6311-60a7-be274112746e/ios-5.5-en_05.jpg/1920x1920bb.jpg"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/edhG9ecH"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.8,
                ratingCountText: "946,3 N",
                ageRating: "4+",
                chartRank: 9,
                sizeText: "388,2 MB",
                languageText: "VI",
                version: "4.0.37",
                whatsNew: "Cải thiện tốc độ giao dịch, nâng cao trải nghiệm chuyển khoản nhanh và quản lý tài chính cá nhân hóa.",
                description: "Techcombank Mobile là ứng dụng ngân hàng số dành cho khách hàng cá nhân của Techcombank, mang đến trải nghiệm chuyển tiền, thanh toán QR và quản lý tài chính thông minh chỉ trên một thiết bị.",
                screenshots: [
                    ScreenshotMock(
                        title: "Techcombank Mobile",
                        subtitle: "Trải nghiệm ngân hàng số cá nhân hóa và giao dịch siêu tốc",
                        theme: .crimson,
                        sfSymbol: "diamond.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_techcombank_icon",
                localScreenshotNames: [
                    "custom_techcombank_shot_1",
                    "custom_techcombank_shot_2",
                    "custom_techcombank_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/edhG9ecH"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: 1_548_623_362,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 8,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #10: BIDV (Độc lập với bản BIDV SmartBanking #5 - BIDV-External)
        // Gắn TestFlight External Testing: https://testflight.apple.com/join/kXpC5CKW
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000010-0000-4000-8000-000000000010") ?? UUID(),
                trackId: 6_752_542_977,
                name: "BIDV",
                subtitle: "Ngân hàng số BIDV - Giao dịch nhanh",
                developer: "BIDV",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "building.columns.circle.fill",
                iconStyle: .emerald,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/56/e9/2f/56e92fdd-fb53-de80-d408-45515023e047/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/09/88/ec/0988ecd2-73ee-9731-567a-a0d71e491ae0/2_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/3f/2a/28/3f2a284c-810b-f965-dc68-dc3275d80ea9/4_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/4d/1a/42/4d1a4233-4f18-7892-52db-cc819f45ef47/1_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/54/9f/7b/549f7bac-c60d-de66-0c76-e294a5bb0a89/3_1242x2208_ios_Banner.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/f4/91/39/f491391a-a676-446c-7158-3dd20fc895ce/5_1242x2208_ios_Banner.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/kXpC5CKW"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.5,
                ratingCountText: "42,1 N",
                ageRating: "4+",
                chartRank: 10,
                sizeText: "600,4 MB",
                languageText: "VI",
                version: "5.3.17",
                whatsNew: "Phiên bản BIDV độc lập với giao diện trực quan, chuyển tiền nhanh 24/7 và thanh toán QR tiện lợi.",
                description: "Ứng dụng ngân hàng số BIDV mang đến trải nghiệm giao dịch tài chính an toàn, chuyển khoản nhanh 24/7, quản lý thẻ và thanh toán hóa đơn ngay trên iPhone.",
                screenshots: [
                    ScreenshotMock(
                        title: "BIDV",
                        subtitle: "Ngân hàng số giao dịch nhanh và bảo mật cao",
                        theme: .emerald,
                        sfSymbol: "building.columns.circle.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_bidv_ext_icon",
                localScreenshotNames: [
                    "custom_bidv_ext_shot_1",
                    "custom_bidv_ext_shot_2",
                    "custom_bidv_ext_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/kXpC5CKW"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 9,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #11: MB Bank 30/04/2026 (Độc lập - com.mb-30-4)
        // Gắn TestFlight External Testing: https://testflight.apple.com/join/3sH8yD12
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000011-0000-4000-8000-000000000011") ?? UUID(),
                trackId: 6_764_302_118,
                name: "MB Bank 30/04/2026",
                subtitle: "Phiên bản đặc biệt 30/04 - Ngân hàng số MB",
                developer: "MB Bank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "flag.fill",
                iconStyle: .crimson,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/f5/25/2a/f5252a18-32bf-121c-d639-178578aa2e5f/AppIcon-0-0-1x_U007emarketing-0-8-0-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/15/51/63/15516303-0e87-5d83-baf9-58cc3c79437e/c2de155c-8554-4479-8b84-5160bcb38cc8_5.5_iPhone_-_01.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/34/02/bf34028d-05b8-5de1-7cb4-c1f921396617/0bde68bb-3c94-456e-afa9-4fbae50264d8_5.5_iPhone_-_02.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/9a/b3/14/9ab31416-a6ed-8110-e52d-a5a794926d89/1d01afa8-792d-4d54-9016-585d7f74aa74_5.5_iPhone_-_03.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/3d/24/91/3d2491a1-167a-97b4-c31c-820211a70b3b/a1b5a2fe-4dd2-46ca-8ca7-8d6c3648c0fc_5.5_iPhone_-_04.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/52/26/1c/52261cea-0ae5-cb2c-628a-3e570e61a90c/b7548062-9076-4402-a7af-0f518af2264c_5.5_iPhone_-_05.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/3sH8yD12"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.9,
                ratingCountText: "15,2 N",
                ageRating: "4+",
                chartRank: 11,
                sizeText: "365,5 MB",
                languageText: "VI",
                version: "28.6.9",
                whatsNew: "Phiên bản đặc biệt MB Bank 30/04/2026 với giao diện kỷ niệm, chuyển khoản nhanh 24/7 và thanh toán QR.",
                description: "MB Bank 30/04/2026 là phiên bản ngân hàng số đặc biệt của MB với giao diện kỷ niệm nổi bật cùng đầy đủ tiện ích tài chính thông minh trên iPhone.",
                screenshots: [
                    ScreenshotMock(
                        title: "MB Bank 30/04/2026",
                        subtitle: "Phiên bản kỷ niệm 30/04 - Giao dịch nhanh 24/7",
                        theme: .crimson,
                        sfSymbol: "flag.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_mbbank_304_icon",
                localScreenshotNames: [
                    "custom_mbbank_304_shot_1",
                    "custom_mbbank_304_shot_2",
                    "custom_mbbank_304_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/3sH8yD12"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 10,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #12: Vietcombank Priority (Độc lập với VCB Digibank #2 - com.vcb.priority)
        // Gắn TestFlight External Testing: https://testflight.apple.com/join/65DkgHP9
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000012-0000-4000-8000-000000000012") ?? UUID(),
                trackId: 6_753_625_015,
                name: "Vietcombank Priority",
                subtitle: "Đặc quyền khách hàng ưu tiên VCB",
                developer: "Vietcombank JSC",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "crown.fill",
                iconStyle: .emerald,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/87/f1/95/87f19529-a9e9-01fc-1d10-3dde21cffbef/AppIcon-0-0-1x_U007emarketing-0-8-0-sRGB-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/21/78/ff/2178ff5a-a8a6-d92b-3740-34fc5e9c0f12/08f5e27f-ac35-4854-a9dc-4977a97b6384_5.5-en-1.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/e0/67/60/e067601c-6aac-17af-210f-0d6697b77bd3/ff1eae74-4933-4e84-b782-0799cdbf6afd_5.5-en-2.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/7d/ad/3f/7dad3f48-e60e-ed53-fa04-0075abf10acc/49aad5f2-8fff-4899-b1d0-cf0147adeb03_5.5-en-3.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bb/14/e3/bb14e30b-1696-34e5-f11f-c92ba3c9d599/47f47db3-a1fb-4f8d-8d02-503f27e13f09_5.5-en-4.png/1920x1920bb.png",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/f0/a5/09/f0a50966-0c8f-24f8-56bb-a3a1de857705/7b5e0e26-6094-4293-86fd-75a187704c82_5.5-en-5.png/1920x1920bb.png"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/65DkgHP9"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.8,
                ratingCountText: "24,6 N",
                ageRating: "4+",
                chartRank: 12,
                sizeText: "893,0 MB",
                languageText: "VI",
                version: "6.6.3",
                whatsNew: "Phiên bản Vietcombank Priority dành riêng cho khách hàng ưu tiên với giao diện cao cấp và đặc quyền quản lý tài chính.",
                description: "Vietcombank Priority mang đến trải nghiệm ngân hàng số cao cấp dành riêng cho khách hàng ưu tiên của Vietcombank với đầy đủ tiện ích giao dịch nhanh, thanh toán QR và quản lý tài sản.",
                screenshots: [
                    ScreenshotMock(
                        title: "Vietcombank Priority",
                        subtitle: "Đặc quyền khách hàng ưu tiên Vietcombank",
                        theme: .emerald,
                        sfSymbol: "crown.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_vcb_priority_icon",
                localScreenshotNames: [
                    "custom_vcb_priority_shot_1",
                    "custom_vcb_priority_shot_2",
                    "custom_vcb_priority_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/65DkgHP9"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 11,
            pinToTopFreeGamesIndex: nil
        ),

        // ---------------------------------------------------------------------
        // APP #13: Techcombank (Độc lập với Techcombank Mobile #9 - com.techcom-bank)
        // Gắn TestFlight External Testing: https://testflight.apple.com/join/cqASJbgb
        // ---------------------------------------------------------------------
        CustomAppPlacement(
            app: AppItem(
                id: UUID(uuidString: "A1000013-0000-4000-8000-000000000013") ?? UUID(),
                trackId: 6_759_027_861,
                name: "Techcombank",
                subtitle: "Ngân hàng số Techcombank - Giao dịch nhanh",
                developer: "Techcombank",
                sectionType: .app,
                category: "Tài chính",
                iconSymbol: "diamond.circle.fill",
                iconStyle: .crimson,
                iconURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/5c/55/71/5c557193-9464-66a0-5384-25325b84362f/AppIcon-0-0-1x_U007ephone-0-1-85-220.png/512x512bb.jpg"),
                screenshotURLs: [
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/a3/7d/fb/a37dfb8c-ddc9-b47e-3767-5444f6b790ec/ios-5.5-en_01.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/7b/e1/1b/7be11bad-75c8-db44-e80b-6d47297a49f2/ios-5.5-en_02.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/cf/ca/5b/cfca5ba9-ff77-6e15-3979-983413185e68/ios-5.5-en_03.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/87/4d/9a/874d9a1d-6843-6e67-9195-e6140c4364a5/ios-5.5-en_04.jpg/1920x1920bb.jpg",
                    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/bf/14/7e/bf147e1e-d87d-6311-60a7-be274112746e/ios-5.5-en_05.jpg/1920x1920bb.jpg"
                ].compactMap(URL.init(string:)),
                storeURL: URL(string: "https://testflight.apple.com/join/cqASJbgb"),
                priceValue: 0,
                defaultAction: .get,
                hasInAppPurchases: false,
                rating: 4.8,
                ratingCountText: "31,4 N",
                ageRating: "4+",
                chartRank: 13,
                sizeText: "388,2 MB",
                languageText: "VI",
                version: "4.0.37",
                whatsNew: "Phiên bản Techcombank độc lập với giao diện mượt mà, chuyển tiền nhanh 24/7 và thanh toán QR tiện lợi.",
                description: "Ứng dụng ngân hàng số Techcombank mang đến trải nghiệm chuyển khoản nhanh, thanh toán QR và quản lý tài chính thông minh ngay trên iPhone.",
                screenshots: [
                    ScreenshotMock(
                        title: "Techcombank",
                        subtitle: "Ngân hàng số giao dịch nhanh và bảo mật cao",
                        theme: .crimson,
                        sfSymbol: "diamond.circle.fill"
                    )
                ],
                isCustomApp: true,
                localIconName: "custom_techcombank_alt_icon",
                localScreenshotNames: [
                    "custom_techcombank_alt_shot_1",
                    "custom_techcombank_alt_shot_2",
                    "custom_techcombank_alt_shot_3"
                ],
                testFlightURL: URL(string: "https://testflight.apple.com/join/cqASJbgb"),
                customURLScheme: nil
            ),
            replaceTargetTrackId: nil,
            pinToTodayHero: false,
            pinToTopFreeAppsIndex: 12,
            pinToTopFreeGamesIndex: nil
        )
    ]

    // MARK: - Convenience Accessors

    /// Toàn bộ Custom Apps để phục vụ tìm kiếm ưu tiên và override.
    static var allCustomApps: [AppItem] {
        placements.map(\.app)
    }

    /// Custom App được ghim lên vị trí Hero Card #1 của tab Hôm nay (nếu có).
    static var todayHeroApp: AppItem? {
        placements.first(where: \.pinToTodayHero)?.app
    }

    /// Bản đồ `[replaceTargetTrackId: CustomApp]` cho phép thay thế nhanh trong O(1).
    static var replacementByTrackId: [Int: AppItem] {
        var map: [Int: AppItem] = [:]
        for placement in placements {
            if let targetId = placement.replaceTargetTrackId {
                map[targetId] = placement.app
            }
        }
        return map
    }

    /// Các Custom App được ghim vào Top Free Apps, sắp xếp theo index tăng dần.
    static var topFreeAppsPins: [(index: Int, app: AppItem)] {
        placements
            .compactMap { placement -> (Int, AppItem)? in
                guard let index = placement.pinToTopFreeAppsIndex else { return nil }
                return (max(0, index), placement.app)
            }
            .sorted { $0.0 < $1.0 }
    }

    /// Các Custom App được ghim vào Top Free Games, sắp xếp theo index tăng dần.
    static var topFreeGamesPins: [(index: Int, app: AppItem)] {
        placements
            .compactMap { placement -> (Int, AppItem)? in
                guard let index = placement.pinToTopFreeGamesIndex else { return nil }
                return (max(0, index), placement.app)
            }
            .sorted { $0.0 < $1.0 }
    }
}
