# BAN-DO-MA: AppStore clone (SwiftUI, Swift 6)

## Kien truc 3 lop (cap nhat 03/12/2026, chua commit)
- Lop 1: `Core/StoreManager.swift` (@Observable @MainActor): Top 50 Free Apps/Games VN, search 350ms, lookup lazy, `mergeCustomApps`, `activeEmbeddedApp`, `installedAppIDs`, `refreshInstallStates()`.
- Lop 2: `Core/Network/ImageCache.swift` (NSCache) + `Components/CachedAsyncImage.swift`; `URLCache` 200MB set trong `App/AppStoreApp.swift`.
- Lop 3: `Features/*`, `Components/*`. Custom app: `Core/Store/CustomAppsCatalog.swift` (13 app, `launchMode:`), `Features/CustomEmbedded/EmbeddedAppHostView.swift` (them `case "<moduleId>":`).
- Doi app sang embedded: sua dong `launchMode:` thanh `.embedded(moduleId: "x")`. App thu 14: them `CustomAppPlacement`.
- URL scheme 13 app dang rong (`""`), `Info.plist` `LSApplicationQueriesSchemes` rong: nut giu "Nhan" den khi co scheme that.

## Build / chay (may Mac, Xcode 26.5)
- `export DEVELOPER_DIR=/Applications/Xcode-26.5.app/Contents/Developer` (xcode-select dang tro CLT, tool simulator cua Claude khong chay).
- Sim: UDID `1AFBAE0D-F19B-4106-8AD2-37E6BA87B3F1`, bundle `com.duykhanh.AppStore`; build `lockf -k /tmp/aio-xcode.lock xcodebuild -project AppStore.xcodeproj -scheme AppStore -destination 'id=<UDID>' -derivedDataPath /private/tmp/claude-501/dd-sim CODE_SIGNING_ALLOWED=NO build`; mo/chup: `xcrun simctl install|launch|io screenshot`.
- iPhone that: UDID `00008130-00042C690A31001C`, team `H99U5DNGLZ`, bundle `com.duykhanh.AppStore`, `-allowProvisioningUpdates`, derivedData `/private/tmp/claude-501/dd`. Khong chup man hinh dien thoai that (co phien rieng tu).
- Project dung thu muc dong bo (objectVersion 77): them/xoa .swift khong can sua pbxproj.

## Tim kiem (03/12/2026)
- `StoreManager.searchScore` / `customSearchMatches` (0 ms, dong bo): 100 bat dau ten, 70 tu bat dau, 40 giua tu, 15 subtitle/developer (chi khi tu khoa >= 3 ky tu). `searchApps` gop Custom truoc + iTunes sau. Debounce 250 ms trong `SearchView`.
- Explore: 4 the Top + the the loai (`CategoryChartRoute` -> `CategoryChartView`, `StoreManager.fetchGenreChart`). Top tra phi: `topPaidApps/topPaidGames` (RSS `toppaidapplications`, nap nen).
- Anh bang xep hang: `enrichChartsWithArtwork` (lookup chia dot 40) de the su kien/banner co anh that.

## Cap nhat 03/12/2026 (chua commit)
- `View.statusBarScrim(offset:)` (Core/Extensions/View+AppStoreStyle.swift): lop mo cao bang safe area tren, ap cho Today/Games/Apps/Arcade. Arcade co thanh sticky (hien khi cuon > 340pt) trong `ArcadeView.arcadeStickyBar`.
- Arcade that: `StoreManager.loadRealArcadeGames` (1 lookup, 12 id trong `arcadeTrackIDs`, cache `Caches/arcade-lookup-vn.json` 24h, offline dung cache cu). Dung cho tab Arcade + ke "Danh Cho Ban Trong Apple Arcade".
- `GetButton`: simulator (`#if targetEnvironment(simulator)`) bo qua TestFlight, tai gia -> "Mo"; may that van mo `testFlightURL`.
- Tieu de 4 tab dung chung `TodayPixelSpec.horizontalPadding` / `headerTopPadding`. Banner chon anh ngang (doc kich thuoc trong ten file mzstatic).
- Doi tab tuc thi: `MainTabView.tabContent` dung Binding + `Transaction(disablesAnimations)`; lop toi 32% duoi tab bar. Search: header luon ton tai (an bang opacity+height 0), "Huy" theo `!searchText.isEmpty`. Today bo dong ngay, refresh chay nen. Su kien/banner: `eventDescription`, `bannerTagline`, loai trung trackId voi banner/hero, `pinnedStoryGameTrackID` giu 1 anh the "Kham Pha".
- Khoi dong nhanh (03/12/2026): `StoreManager` luu snapshot `Caches/store-snapshot-<country>.json` (top app/game da co anh, spotlight, arcade, genreShelves), `restoreSnapshot()` trong init -> banner co anh ngay. Nap nen chay song song (arcade, spotlight, enrich, `loadGenreShelves`, paid). 
- Cuon vo han (03/12/2026): `StoreManager.loadMoreShelves(.apps/.games/.arcade)` (ke theo the loai, free/paid, trang 0-4, quay vong; Arcade xoay 12 game) -> `moreShelves`; `loadMoreDays()` them ngay cu cho Today -> `olderDays`. View co `Color.clear` sentinel cuoi LazyVStack goi ham nay. `chartCache` luu trong snapshot.
- Chan trang (03/12/2026): `Components/StoreFooterView.swift` (Lien Ket Nhanh theo tab, Quy doi / Gui qua / Nap tien, Dieu khoan) dat sau sentinel trong Today/Games/Apps/Arcade; nut hien alert "chua kha dung trong ban mo phong".
- Do dac vs app goc (03/12/2026, iPhone 15 Pro Max): lop mo tren = DUNG chieu cao status bar (59pt, mep cung, ultraThinMaterial + den 25% dark, lay tu window safeAreaInsets); lop toi duoi tab bar CHI iOS 26 (`#available`), iOS <26 dung thanh he thong dong nhat nhu goc.
- Header Hom nay (03/12/2026, do vs goc): avatar 33pt (goc 60px vs clone 69px), `headerTopPadding` 5.8 (tieu de len 2.2pt), avatar offset y 2.2 giu tam; them lai nhan ngay "3 thang 12" (secondary, semibold 20, canh baseline voi tieu de) trong `TodayView.todayDateLabel`.
- Icon tab bar (03/12/2026, do vs goc): 3 SVG tuy chinh (`TabTodayCard`, `TabGamesRocket`, `TabArcadeJoystick`) cat viewBox sat noi dung va dat size 18.7x22.1 / 23x23 / 25.5x26.4pt (truoc 16.5-19.5pt trong khung 24) de bang icon he thong goc.
- Icon tab v2 (03/12/2026): do pixel tren anh goc (px/pt ~1.34): Hom nay = SF `text.rectangle.page` (symbolVariants none, giong goc), Ung dung = SVG `TabAppsStack` 24.6x23.5pt (3 lop dac), Tro choi `TabGamesRocket` 23.9x23.9, Arcade `TabArcadeJoystick` 27.6x25.4 (gian ngang 1.124).
- Dong story (03/12/2026): `EditorialStoryDetailView` tu xu ly keo xuong de dong (DragGesture simultaneous, chi khi scroll o dinh; the co lai + bo goc theo ngon tay, qua 130pt hoac vuot nhanh thi dismiss; khong thi spring ve). Zoom transition mac dinh khong dong duoc khi keo cham.
- Icon tab v3 (03/12/2026): `TabGamesRocket` + `TabAppsStack` duoc truy vet (contour) tu anh app goc thanh path SVG evenodd (khong con ve tay). Do "mo" cua icon goc la do thanh tab trong suot nen mau noi dung phia sau lot qua, cung mau tint he thong.

## Search tab: podium + header (03/12)
- `Components/ExploreCategoryArtworkView.swift` `podiumArtwork`: Canvas 72x68, 3 khối isometric kính (gradient + highlight), sao vàng nhiều mặt (free) / đồng xu đồng tilt -12° (paid). Art tile scale 0.98 (SearchView).
- `Features/Search/SearchView.swift`: `searchHeader` qua `.safeAreaInset(edge: .top)`; `scrollOffset` từ `onScrollGeometryChange`; `collapse` 0..1 (44pt): tiêu đề lớn + avatar thu lại thành tiêu đề 17pt semibold ở giữa, nền `.ultraThinMaterial`, ô tìm kiếm ghim bên dưới.

## Audit video_2 (03/12)
- Search: tiêu đề "Được Đề Xuất >" (-> SeeAllAppsRoute) và "Khám Phá >" (-> `ExploreAllRoute`, `Features/Search/ExploreAllView.swift`: segmented Trò chơi/Ứng Dụng, tile theo AppleGenreCatalog, icon SF symbol tạm). Đăng ký destination trong MainTabView.searchStack.
- Account sheet: tên "Hà Khánh"/"HK", bỏ "Đăng ký" + 2 mục cập nhật, đổi chữ (Lịch sử mua, Gửi thẻ quà tặng bằng email, Nạp tiền vào Tài khoản Apple), thêm "Đăng xuất". Avatar header hiện chữ "HK" (ProfileAvatarButton).
- StoreFooterView `.arcade`: tường icon 2 hàng + logo Arcade + nút "Xem tất cả trò chơi" + Điều khoản (không còn Liên Kết Nhanh/Quy đổi). Arcade clone vẫn endless theo yêu cầu trước nên footer này chỉ thấy khi hết shelf.
- 13 Custom Apps không đụng tới.
- Arcade finite như gốc: `makeArcadeShelf` n<6, thứ tự Top(12 rank) -> Trò Chơi Mới -> Khám Phá Đặc Quyền -> Không Quảng Cáo Hay Mua In-App -> Loạt Game Đình Đám -> Chơi Bản Trọn Vẹn -> Cả Nhà Cùng Vui -> Chơi Thử Thách Mới Mỗi Ngày -> footer (tường icon, rộng = màn hình qua `screenWidthForWall`).
- ExploreAllView dùng ExploreCategoryArtwork có sẵn cho 16 thể loại + podium; còn lại SF symbol.
- `Components/ExploreCategoryArtworkExtras.swift`: 23 tranh Canvas bóng kính (cờ bàn, thẻ bài, xúc xắc, gia đình, nhạc, cờ đua, mô phỏng, bóng đá, chiến thuật; giải trí, mua sắm, sức khỏe, du lịch, nhạc, dẫn đường, đồ họa, sách, thời tiết, bóng rổ, y tế, tra cứu, dev tools, tạp chí). enum `ExploreCategoryArtwork` thêm 23 case; map genreId -> artwork ở `ExploreAllView.artworkByGenre`.
- Khám Phá đồng bộ video_2: `ExploreAllView.gameList/appList` (đúng tên/thứ tự/màu Hue của app gốc: Board Game, Hiệu Suất, Ẩm Thực...). Tranh vẽ lại khớp chủ thể gốc: ngựa cờ, mái vòm Gia Đình, cabin Mô Phỏng, đường Chiến Thuật, cờ hải tặc (`.adventure`), máy bay, huy hiệu dẫn đường, túi mua sắm, người chạy, khung trích dẫn, sân bóng, cờ lê+tua vít, sách, tạp chí. SearchView genreTiles: "Hiệu Suất", "Ẩm Thực".

## Arcade "Danh mục" + ExploreTileCard (video_2)
- `Features/Arcade/ArcadeView.swift`: `arcadeCategoryShelf` chèn ở section index 4 (sau "Không Quảng Cáo Hay Mua In-App"); lưới 2 hàng cuộn ngang, 8 thể loại game, tile rộng 186, chạm mở `CategoryDetailView`.
- `Features/Search/ExploreAllView.swift`: `ExploreTileCard` dùng chung (Explore + Arcade); `Hue`, `gameList` internal.
- Đã kiểm trên simulator iPhone 17 Pro: shelf hiển thị đúng vị trí.

## Trang quan tri web `admin/` (Next.js 16 + React, 03/12/2026, chua commit)
- Chay: `cd admin && npm i && npm run build && npm start` (cong 3100); dev: `npm run dev`. Test: `npm test` (validation). Seed 13 Custom App: `npm run seed` doc `Core/Store/CustomAppsCatalog.swift` (chi doc) -> `admin/data/custom-apps.json`.
- CSDL: JSON file `admin/data/db.json` (gitignore, tu seed lan dau; doi duong dan bang `DB_FILE`). Admin mac dinh `admin@appstore.local` / `admin12345` (doi bang `ADMIN_EMAIL`, `ADMIN_PASSWORD`; `AUTH_SECRET` cho chu ky token).
- Tai khoan demo co dinh: dang nhap `1` / mat khau `1` (vai tro admin, tu them neu thieu o `db.ts ensureDemo`); dang nhap nhan email HOAC ten dang nhap, dang ky van bat buoc email + mat khau >= 8 ky tu.
- `src/lib/`: `db.ts` (store), `auth.ts` (scrypt + token HMAC, cookie `as_session` cho web, `Authorization: Bearer` cho iOS), `validation.ts` (QUY TAC DANG KY/DANG NHAP DUNG CHUNG; `Core/Auth/AuthSession.swift` `AuthValidation` phai khop), `schema.ts` (mo ta tai nguyen -> bang + form CRUD chung `components/ResourceTable.tsx`).
- API cong khai `/api/v1`: `auth/register|login|me|logout`, `store` (app/banner/today/shelves da xuat ban), `downloads`, `reviews` (can dang nhap). API admin `/api/admin/[collection]` (+ `/[id]`, `stats`) chi vai tro admin. Custom App khong xoa duoc (chi an).
- Trang: `/login` (dang nhap + dang ky), `/` tong quan, `/apps /banners /today /shelves /users /downloads /reviews`. Dang ky tao vai tro `user`; admin cap quyen o trang Nguoi dung.
- iOS: `Core/Auth/AuthSession.swift` (Keychain token, `adminAPIBaseURL` mac dinh `http://localhost:3100`), `Features/Account/AuthSheetView.swift` (dang nhap/dang ky), `AccountSheetView` (chua dang nhap -> nut Dang nhap; da dang nhap -> ten/email/chu cai that + Dang xuat), `ProfileAvatarButton` dung chu cai tai khoan. `Info.plist` them `NSAllowsLocalNetworking`. iPhone that: nhap IP LAN may chay admin trong o "May chu".

## Noi store admin vao app (03/12/2026)
- `Core/Network/AdminStoreService.swift`: `AdminFeed` (decode `/api/v1/store`), `fetch()` timeout 6s, cache `Caches/admin-store.json`; loi mang bo qua, app van chay du lieu Apple + 13 Custom Apps.
- `StoreManager`: `adminFeed`, `loadAdminFeed()` (goi o dau `loadInitialData`), `injectAdminApps` (app admin them vao CUOI top free apps/games/arcade; Custom App co trackId trung catalog bi bo qua), `applyAdminBannersAndToday` (banner placement apps/games + the Hom nay len DAU), `applyAdminShelves` (ke apps/games chen vi tri 2, arcade vi tri 1; `appIds` la id admin hoac trackId). Gan vao `rebuildFeeds`.
- Chua ho tro: banner placement `today`/`arcade` (khong co cho hien), `imageURL` anh banner (ban hien dung icon app), an Custom App tu admin (cac Custom App giu nguyen).
- Kiem tren simulator voi admin that: the Hom nay, banner Ung dung, ke Arcade deu hien dung.

## Admin giao dien native (v0.2.0, 03/12/2026)
- Giao dien kieu Apple, khong thu vien UI: `admin/src/app/globals.css` (token he thong, sang/toi, sidebar mo kinh, mobile <=820px: thanh tab duoi + the thay bang, sheet day len).
- Schema dieu khien tat ca: `src/lib/schema.ts` (cot, the thong ke, bo loc, truong form). Them tai nguyen = them 1 khai bao.
- Thanh phan: `components/ui.tsx` (toast, xac nhan promise, Switch, Segmented, Sheet), `Shell.tsx` (sidebar, popover tai khoan, doi mat khau), `DataView.tsx` (trang thai o URL: q/the/f.*/sx/kt/trang; xoa + Hoan tac; chon nhieu; CSV BOM), `RecordSheet.tsx` (form, kiem tra khi roi o, Cmd+Enter luu, xac nhan khi dong form bi sua).
- Nhat ky `audit` (trang `/audit`), khoa dang nhap 5 lan sai / 15 phut (`lib/ratelimit.ts`), dang ky co "Nhap lai mat khau" (web + iOS `AuthSheetView`, quy tac chung `validation.ts` / `AuthValidation`).
- Loi cu da tranh: bang cat chu (trong so cot), chu trang tren nen xanh thieu tuong phan (`--accent-fill`), xoa Custom App (an nut), cookie mat sau khi restart (dang nhap lai).
- Test: `cd admin && npm test`. Kiem 9 trang + 6 API deu 200.

## Kiem soat thoi gian truy cap cua khach (03/12/2026)
- Moi nguoi dung co: `accessFrom`, `accessUntil` (ngay, gom ca ngay cuoi), `dailyFrom`, `dailyTo` (gio moi ngay, qua nua dem neu from > to), `lastSeenAt`. Gio Viet Nam. Quan tri vien khong bi gioi han. Sua o trang Nguoi dung (cot "Truy cap", the "Het han").
- Logic: `admin/src/lib/access.ts` (`accessDenied`, `validateAccess`, test `access.test.ts`). Chan o `login` (403), `currentUser` (mat hieu luc ngay khi admin sua, khong can doi token het han), `/api/v1/auth/me` (403 kem ly do). `sessionUser()` = theo token, chua kiem khung gio.
- iOS: `AuthSession.refresh()` goi `/me` khi mo app va khi quay lai; 401/403 -> dang xuat, luu ly do (`lastNotice`, hien do trong man Tai khoan) + hop thoai trong `MainTabView`. Chua kiem tren simulator: ban khong ky khong luu duoc Keychain, can thu tren iPhone that.

## Kho MaxMin tham chieu + da MaxMin cho admin (03/12/2026)
- Kho keo ve: `/Users/tuan/DUYKHANH/KHO/alodev-aio-server` (clone cong khai `https://github.com/ALODEV-CO-LTD/alodev-aio-server`, `--depth 1 --filter=blob:none` + sparse-checkout: `*.md`, `viec/QUYET-DINH-STYLE*`, `dashboard/scripts/phep-kiem/anh-maxmin-nen-tang/`, `dashboard/src/components/{silk,ui}/`, `dashboard/src/app/globals.css`, `.claude/skills/aio-ui/`; 10 MB, o dia Mac con it). Them thu muc: `git sparse-checkout set --no-cone <cu> <moi>`. KHONG sua, chi doc.
- Anh chuan man quan tri MaxMin: `dashboard/scripts/phep-kiem/anh-maxmin-nen-tang/quan-tri-doi-tac-1512.png` (va 390, 2560).
- Da ap vao admin (khoi cuoi `admin/src/app/globals.css`, "Da MaxMin"): chi sang, nen #f4f5f7, the trang vien #dcdfe3 khong bong, nut/accent #1558d6, muc dang chon #e7ebfd, sidebar chi chu, tieu de 24 px, font Plus Jakarta Sans (`app/layout.tsx`), bang: chu thuong thay cho nhan mau (chi giu nhan co tone: ok/warn/bad/info).
- Chua lam: thanh tren day du kieu MaxMin, mau/anh 3D cua MaxMin, kiem o 2560, phep kiem `phep-kiem/*.mjs` (chua chay).

## Thu gon admin: Custom App + Nguoi dung + quyen theo tai khoan (03/12/2026, chua commit)
- Admin chi con 2 muc: `/apps` (13 Custom App, chi SUA, khong them/xoa) va `/users`. `/` chuyen ve `/apps`. Da xoa banner/today/shelves/downloads/reviews/audit/dashboard, API `v1/store|downloads|reviews`, `admin/stats`, `lib/audit.ts`, iOS `AdminStoreService`/overlay admin.
- DB (`admin/data/db.json`, tu migrate): `users` + `apps`. `apps.id` = UUID co dinh trong `CustomAppsCatalog` (seed: `node admin/scripts/seed-from-swift.mjs` -> `data/custom-apps.json`, day du truong chi tiet). Truong sua duoc: ten, phu de, nha phat trien, danh muc, phien ban, trang thai bat/tat, URL icon, anh man hinh (moi dong 1 URL), ma TestFlight, mo ta, co gi moi, do tuoi, dung luong, ngon ngu, diem, so luot danh gia, thu tu. `trackId` (app that bi thay) khoa.
- `users.customApps` = chuoi id phan tach dau phay (form: nhom "Custom App", o chon nhieu). Khong chon = chi thay app that. Admin thay tat ca (de thu). Logic: `admin/src/lib/entitlements.ts`.
- API moi `GET /api/v1/custom-apps` (Bearer): tra Custom App dang bat ma tai khoan duoc cap; 401/403 nhu `/auth/me`.
- iOS: `Core/Auth/CustomAppEntitlements.swift` (kho quyen + cache + `AppItem.applying`), `CustomAppsCatalog.allPlacements` (13 goc) va `placements` (da loc theo quyen, rong khi chua dang nhap). `AuthSession.syncEntitlements()` sau dang nhap/refresh, `clear` khi dang xuat, `entitlementVersion` -> `MainTabView` goi `StoreManager.entitlementsChanged()` (dung lai danh sach tu `rawFreeApps/rawFreeGames`).
- Da kiem simulator: chua dang nhap = app that (khong TPBank/VCB); tai khoan duoc cap TPBank + MB Bank = chi 2 app do thay the app that. Quet tuong phan che do toi: 0 loi.

- Admin KHONG tu tao app. Nguon la `Core/Store/CustomAppsCatalog.swift` (`allPlacements`): `admin/src/lib/catalog.ts` doc truc tiep file Swift (theo mtime, moi lan truy cap DB), app moi (UUID chua co) tu them vao admin, app cu giu nguyen chinh sua cua admin, app bi go khoi catalog van con (khong tu xoa). Doi duong dan bang `CATALOG_SWIFT`. Bo `scripts/seed-from-swift.mjs`; `data/custom-apps.json` chi la ban du phong.
- Hop chon: KHONG dung <select> goc (hop chon cua he dieu hanh toi, de len nut). Dung `Select` trong `admin/src/components/ui.tsx` (mo duoi nut, het cho thi lat len tren, phim mui ten/Enter/Esc). Mobile `.app` grid phai `minmax(0,1fr)` (1fr lam tran ngang). Kiem chong len: script quet cap phan tu tuong tac giao nhau o 390/1024, danh sach + form + menu + hop thoai.
- Form tao/sua (`Sheet` trong `admin/src/components/ui.tsx`): chuan bo nao (kn_logify_hop_thoai_tao_sua_nhan_su, CEO 05/11): desktop = hop thoai CAN GIUA 640px, dau (tieu de + X), than cuon, chan (Xoa trai; Huy + nut chinh phai); mobile (<=820) = to giay truot tu duoi, Huy/Luu o dau. Khong dung ngan keo ben suon.
- Focus: luat `:focus-visible` toan cuc KHONG dat border-radius (lam lech bo goc); nut phan doan/Select/.btn dung outline-offset -2px (vong nam TRONG khung); bam chuot khong hien vong.
- Nut phan doan `.seg`: o duoc chon = xanh dac (--accent) chu trang, o con lai nen khung xam nhat; khong dung xanh nhat de chon (de nham o nao dang bat).

### Bảng dữ liệu admin: co theo bề rộng (04/12/2026)
- `admin/src/components/DataView.tsx` + `globals.css`: bảng `table-layout:auto`, không còn `colgroup` theo weight, không cắt chữ. Cột phụ ẩn dần theo bề rộng khung bảng bằng container query (`.tw` là container): `pri:3` ẩn khi khung ≤940px, `pri:2` ẩn khi ≤760px, ≤700px thu padding ô còn 10px. Dưới 820px chuyển sang thẻ (`.cards`).
- Khai báo ưu tiên cột ở `lib/schema.ts` (`pri?: 2|3` trên Field). Thêm cột list mới phải đặt `pri`, nếu không cột luôn hiện.
- Kiểm: quét `scrollWidth>clientWidth` trên th/td + cuộn ngang của `.tw` ở 900/1024/1180/1280/1440/1920 cho /users và /apps (0 ô bị cắt, 0 cuộn ngang).
- Tab bar dưới (≤820px): `grid-auto-flow:column; grid-auto-columns:1fr`, chia đều theo số mục, không còn dồn trái khi chỉ 3 mục.
- Thẻ thống kê: 521–820px xếp lưới tự xuống dòng (`minmax(150px,1fr)`, không cuộn ngang, không cắt mép); ≤520px vẫn cuộn ngang kiểu băng chuyền.

### Bỏ chú thích form; hạn mức phút bị gỡ (04/12/2026)
- Form admin không còn chú thích (`hint`, đoạn `sec-f`); dữ liệu `hint` trong `schema.ts` còn nhưng không hiển thị, hướng dẫn sẽ làm riêng.
- Đã thử rồi gỡ hẳn "hạn mức phút mỗi ngày" (`dailyMinutes`, API `/api/v1/usage`, báo giờ ở iOS) vì CEO muốn đặt khung giờ trong ngày, không phải số phút. Giới hạn theo giờ chỉ còn `dailyFrom`/`dailyTo` (nhóm "Giới hạn truy cập", `lib/access.ts`).

### Bảng cố định, không thanh trượt (04/12/2026, thay mục "co theo bề rộng" cùng ngày)
- `admin/src/components/DataView.tsx`: `ResizeObserver` đo khung bảng; `cols` = cột list, bỏ dần cột `pri:3` rồi `pri:2` (từ cuối) cho tới khi tổng `weight*52 + 44` vừa bề rộng. Vẫn không đủ cho cột chính thì `compact` → hiện dạng thẻ (`.as-cards`) thay vì cắt chữ. Bảng `table-layout:fixed`, `colgroup` theo % của `weight`, tiêu đề được xuống dòng, `.tw{overflow:hidden}` (không có cuộn ngang).
- Bỏ container query `.p2/.p3` cũ. Tìm kiếm, CSV, thẻ dùng `allCols` (không phụ thuộc bề rộng).
- Thêm cột list mới: đặt `weight` đủ cho nội dung dài nhất (email 4, "Tất cả (quản trị)" 3.2) và `pri` nếu là cột phụ.

### Triển khai trang quản trị lên CT360 (04/12/2026)
- Chạy tại pve5 → CT360 (`trader`, Ubuntu 22.04, node 20, pm2, nginx): thư mục `/root/appstore-admin`, pm2 `appstore-admin` cổng 3100 (`pm2 save`), `AUTH_SECRET` trong `/root/appstore-admin/.env.production`; bản sao khóa ở `~/.alodev/appstore-admin-ct360.env` (không commit).
- nginx vhost `/etc/nginx/sites-available/adminappstore.yeuthuong.online` → `127.0.0.1:3100` (cổng 80, tunnel đưa traffic vào nginx như `tp.yeuthuong.online`).
- Cách đẩy: build ở máy này (`admin/`), tar `.next public data/custom-apps.json package*.json next.config.mjs` → `scp pve5` → `pct push 360` → `npm ci --omit=dev` → `pm2 restart appstore-admin`. DB `data/db.json` của CT360 tách khỏi máy dev (tạo mới, admin `1`/`1`).
- Catalog trên CT360 lấy từ `data/custom-apps.json` (13 app), KHÔNG tự đồng bộ từ `CustomAppsCatalog.swift` vì file Swift không có trên server; app mới phải đẩy lại `custom-apps.json` hoặc đặt `CATALOG_SWIFT`.
- Đã mở ra internet (04/12/2026): tunnel `cloudflared-yeuthuong` (id `209f80db-…`, tài khoản Cloudflare `3cc9d836…`, zone `yeuthuong.online` `2bce9dd3…`) thêm ingress `adminappstore.yeuthuong.online` → `http://127.0.0.1:80` và CNAME proxied tới `<id>.cfargotunnel.com`. Token zone lưu `~/.alodev/cloudflare-yeuthuong.env`; bản sao cấu hình tunnel trước khi sửa: `~/.alodev/backup-tunnel-yeuthuong-*.json` (khôi phục = PUT lại cấu hình này).

## Kết nối app iOS ↔ trang quản trị (04/12/2026)
- `Core/Auth/AuthSession.swift` `defaultBase` = `https://adminappstore.yeuthuong.online` (CT360). Cố định, KHÔNG còn ô nhập máy chủ trong app (`baseURL` luôn = `defaultBase`).
- App gọi: `POST api/v1/auth/login|register`, `GET api/v1/auth/me` (401/403 → đăng xuất, hiện lý do hết hạn/ngoài khung giờ/khóa), `GET api/v1/custom-apps` (danh sách Custom App theo quyền người dùng).

## Đợt 04/12/2026 (chiều)
- Không có đăng ký: `Features/Account/AuthSheetView.swift` chỉ còn Đăng nhập; web `admin/src/app/login/page.tsx` bỏ link Đăng ký; `api/v1/auth/register` luôn trả 403. Tài khoản chỉ do admin tạo.
- Tìm kiếm mất bàn phím sau ký tự đầu: `Features/Search/SearchView.swift` dùng MỘT `ScrollView` cho mọi trạng thái (đổi nội dung bên trong, không thay cả khung cuộn).
- Sửa người dùng (`admin/src/components/RecordSheet.tsx`, `FieldRow` có `isNew`): chia "Được cấp phép" / "Chưa được cấp phép"; thêm mới giữ danh sách cũ. CSS `.pick-h` trong `globals.css`.
- Cài máy thật: `xcodebuild ... -destination id=<UDID> -allowProvisioningUpdates DEVELOPMENT_TEAM=H99U5DNGLZ`, rồi `xcrun devicectl device install app` + `process launch com.duykhanh.AppStore` (iPhone "Duy Khanh" 00008130-00042C690A31001C).
- Đã deploy bản 04/12 chiều lên CT360; rollback: `pct exec 360 -- bash -c 'cd /root/appstore-admin && rm -rf .next && mv .next.bak .next && pm2 restart appstore-admin'`.

- Mã TestFlight (`testflightJoin`): bỏ khỏi bảng (`list:false`), trong form dùng `mask:true` → `MaskedField` trong `RecordSheet.tsx` (che mặc định, nút Hiện/Sao chép). Dữ liệu vẫn lưu và vẫn gửi cho app. Chưa deploy CT360.
- Form Custom App chỉ còn 3 mục: Tên (chỉ xem, `lock`), Trạng thái, Mã TestFlight (che). Các ô khác `noForm` trong `admin/src/lib/schema.ts` (cuối file); dữ liệu vẫn trong DB và app vẫn nhận. Chưa deploy CT360.
- Sidebar thiết kế lại theo CHUẨN bộ não (`skills/aio-ui/references/chuan-sidebar.md`, CEO 12/11 + 16/11): `admin/src/components/Shell.tsx` + khối cuối `admin/src/app/globals.css`. Hàng 44px, icon 22px cố định trái, mặc định đơn sắc/chỉ mục chọn có màu + vạch 3px; KHÔNG có chế độ thu gọn (CEO bỏ 04/12): chỉ còn sidebar mở rộng. Chưa deploy CT360.
- Tài khoản TỐI GIẢN (CEO 04/12): `admin/src/lib/validation.ts` PASSWORD_MIN=1, NAME_MIN=1, không bắt định dạng email (đăng nhập kiểu 1/1); bỏ kiểm tra 8 ký tự ở `RecordSheet.tsx` và route PATCH users; iOS `AuthValidation.passwordMin=1`. Cần bảo mật thì nâng các hằng này. Chưa deploy CT360.
- Đã commit bf8cc88 + push + deploy CT360 (04/12 chiều, bản có sidebar chuẩn, tài khoản tối giản, form Custom App 3 mục). Rollback: `.next.bak` trên CT360 như trên.

## Do toc do tai (04/12/2026)
- `AppPreviewVideoService.fetch` chi tim `videoUrl` trong phan moi nhan (khong quet lai ca bo dem). Do tren may: them tam `print` + `devicectl device process launch --console`.
- Dang nhap la TUY CHON (CEO 04/12/2026): khong co man chan. Bang Top App: iTunes RSS truoc, Marketing Tools du phong (hay treo). Ke vo han: tai san 3 ke, tai tiep khi con 3 ke.
- Day App Store Connect: `set -a; . ~/.alodev/asc-appstore.env; set +a; scripts/deploy-tf.sh` (bundle appstore.people.vn ghi de luc archive; build gan nhat 4 VALID, 04/12/2026; ten tai len phai la AppStore, khong phai "App Store" (loi 90129)).

## Custom App từ admin + đẩy TestFlight (20/12/2026)
- Hai nơi chạy admin: CT360 (bản của repo này, deploy theo mục trên) và `sing1` (bản KHÁC, dữ liệu 37 app, nơi thấy db.json đang dùng khi sửa lỗi này; xác nhận domain adminappstore.yeuthuong.online trỏ vào đâu trước khi deploy). `sing1`: ssh `sing1`, `/root/appstore-admin` (pm2 `appstore-admin`, cổng 3100, domain adminappstore.yeuthuong.online). Mã trên server KHÁC thư mục `admin/` của repo này (có TPBank, OTA, accounts, sync banklive): KHÔNG ghi đè từ repo. Server đã tự tách mã TestFlight từ link.
- iOS (`Core/Auth/CustomAppEntitlements.swift`): app có UUID ngoài 13 app cứng của `CustomAppsCatalog.allPlacements` giờ được dựng thẳng từ server (trackId > 0 thì thay app thật, = 0 thì chỉ ghim Top Miễn Phí). Trước đó bị bỏ nên vẫn hiện app thật.
- Đẩy TF: `set -a; . ~/.alodev/asc-appstore.env; set +a; scripts/deploy-tf.sh --build N` (N phải lớn hơn build đã có trên ASC), rồi `python3 -I scripts/tf-external.py N` (thêm vào nhóm External, gửi duyệt beta). Link công khai: https://testflight.apple.com/join/Uhv1CpTX. Build 8 = bản này.

## TestFlight + mo app theo bundle ID (21/12/2026)
- Bundle `appstore.people.vn`, Team `U579589GVL`, ky tu dong. Day TF: archive Release + `-exportArchive` (method app-store-connect, destination upload); khong dung ASC key, Xcode da dang nhap.
- `Core/Store/CustomAppLauncher.swift`: mo trang tham gia beta bang `itms-beta://` (du phong https); tra bundle ID tu trackId (iTunes lookup, cache UserDefaults) va hoi/mo app bang `LSApplicationWorkspace` (API khong cong khai, ghep chuoi luc chay). Thu tu mo: URL scheme -> bundle ID -> TestFlight. `StoreManager.refreshInstallStates` cung dung bundle ID.
- Dong bo tu banklive: tren sing1 chay `php artisan tinker` goi `App\Services\AppStoreSyncService::push($app)` cho moi app (/srv/banklive/app) de day sang admin.
- Cai len may that: `xcodebuild ... -destination id=<UDID> -allowProvisioningUpdates build` + `xcrun devicectl device install app --device <UDID> <.app>`. iPhone test: UDID 00008130-0011248E1A04001C.

## TestFlight + đồng bộ Custom App (22/12/2026)
- Nhánh sống (bản trên iPhone và TestFlight): `DUNG/youthful-nash-66bff7`. Bundle `appstore.people.vn`, team `U579589GVL`, app ASC 6842796942; iPhone UDID `00008130-00042C690A31001C`.
- Đẩy TF (chỉ khi CEO lệnh): `set -a; . ~/.alodev/asc-appstore.env; set +a; scripts/deploy-tf.sh --build $(date +%y%m%d%H%M)` rồi `python3 -I scripts/tf-external.py <build>`. Link thử: https://testflight.apple.com/join/Uhv1CpTX
- Custom App: banklive.site -> quản trị `sing1:/root/appstore-admin` (pm2 `appstore-admin`, cổng 3100). `scripts/appstore-sync/sync.py` (launchd `vn.alodev.appstore-sync` mỗi 10 phút, bản chạy và log ở `~/.alodev/appstore-sync/`) điền `urlScheme`, `trackId`; `--thu` chỉ xem. Ngân hàng mới: thêm 1 dòng `REAL_APPS`.
- Quản trị không build Turbopack trên sing1 (glibc cũ).
