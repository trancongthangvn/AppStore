# BAN-DO-MA (AppStore clone, iOS)

- Bundle `appstore.people.vn` | Team `U579589GVL` (Individual) | Apple ID app 6842796942 | ky tu dong (Xcode da dang nhap).
- Danh sach app tuy chinh + TestFlight: `Core/Store/CustomAppsCatalog.swift`. `customURLScheme` tu sinh `LSApplicationQueriesSchemes` khi build (`Scripts/sync_url_schemes.sh`, phase "Sync URL Schemes", sandbox script tat). Chua co scheme: nut Mo mo trang TestFlight (`GetButton.swift`).
- Day TestFlight: `xcodebuild -project AppStore.xcodeproj -scheme AppStore -configuration Release -destination 'generic/platform=iOS' -archivePath <p>.xcarchive CURRENT_PROJECT_VERSION=$(date +%y%m%d%H%M) -allowProvisioningUpdates archive`, sau do `-exportArchive` voi plist method `app-store-connect`, destination `upload`, teamID `U579589GVL`.
- Build 2612211620 da len ASC (21/12/2026).
