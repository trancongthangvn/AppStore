import SwiftUI

/// Visual artwork kind for the 20 App Store Search Explore category cards.
enum ExploreCategoryArtwork: String, CaseIterable, Hashable, Sendable {
    case topFreeApps
    case topFreeGames
    case topPaidApps
    case topPaidGames
    case productivity
    case photoVideo
    case socialNetworking
    case utilities
    case finance
    case lifestyle
    case actionGames
    case triviaGames
    case foodDrink
    case news
    case puzzleGames
    case rpgGames
    case education
    case wordGames
    case casualGames
    case business
    case board, card, casino, family, musicGame, racing, simulation, sportsGame, strategy
    case entertainment, shopping, health, travel, musicApp, navigation, design, books, weather, sportsApp
    case medical, reference, developerTools, magazines, adventure
}

/// Cohesive 100% pure-SwiftUI 3D-shaded studio illustrations matching the native
/// App Store Search Explore category cards with unified top-left key lighting
/// and soft grounded cast shadows.
struct ExploreCategoryArtworkView: View {
    let artwork: ExploreCategoryArtwork

    var body: some View {
        Group {
            switch artwork {
            case .topFreeApps:
                podiumArtwork(
                    top: Color(red: 0.56, green: 0.80, blue: 1.0),
                    front: Color(red: 0.25, green: 0.58, blue: 0.96),
                    side: Color(red: 0.16, green: 0.44, blue: 0.84),
                    isPaidCoin: false
                )
            case .topFreeGames:
                podiumArtwork(
                    top: Color(red: 1.0, green: 0.68, blue: 0.48),
                    front: Color(red: 0.96, green: 0.43, blue: 0.26),
                    side: Color(red: 0.80, green: 0.30, blue: 0.18),
                    isPaidCoin: false
                )
            case .topPaidApps:
                podiumArtwork(
                    top: Color(red: 0.52, green: 0.92, blue: 0.56),
                    front: Color(red: 0.18, green: 0.74, blue: 0.28),
                    side: Color(red: 0.12, green: 0.56, blue: 0.20),
                    isPaidCoin: true
                )
            case .topPaidGames:
                podiumArtwork(
                    top: Color(red: 0.74, green: 0.60, blue: 1.0),
                    front: Color(red: 0.48, green: 0.32, blue: 0.92),
                    side: Color(red: 0.36, green: 0.22, blue: 0.76),
                    isPaidCoin: true
                )
            case .productivity:
                origamiPaperPlane
            case .photoVideo:
                dslrCamera
            case .socialNetworking:
                glossySpeechBubbles
            case .utilities:
                pocketCalculator
            case .finance:
                stackedCreditCards
            case .lifestyle:
                redArmchair
            case .actionGames:
                comicStarburst
            case .triviaGames:
                glossyQuestionMarks
            case .foodDrink:
                cutleryAndGlass
            case .news:
                foldedNewspaper
            case .puzzleGames:
                extrudedPuzzlePiece
            case .rpgGames:
                vikingHelmet
            case .education:
                graduationCap
            case .wordGames:
                crosswordTiles
            case .casualGames:
                launchingBlueRocket
            case .business:
                leatherBriefcase
            default:
                extraArtwork(artwork)
            }
        }
        .frame(width: 72, height: 68)
        .shadow(color: .black.opacity(0.22), radius: 6, x: 1, y: 5)
    }

    // MARK: - 1–4. Isometric 3D Podiums

    private func podiumArtwork(top: Color, front: Color, side: Color, isPaidCoin: Bool) -> some View {
        Canvas { ctx, _ in
            // Soft grounded shadow
            ctx.fill(Path(ellipseIn: CGRect(x: 4, y: 56, width: 66, height: 9)), with: .color(.black.opacity(0.16)))

            // (x, baseY, width, height) of the left, centre and right glass blocks.
            let blocks: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                (5, 57, 17, 19), (23, 59, 21, 32), (45, 61, 20, 22)
            ]
            let depth: CGFloat = 5, lift: CGFloat = 4
            for (x, base, w, h) in blocks {
                let y = base - h
                var frontFace = Path(); frontFace.addRoundedRect(in: CGRect(x: x, y: y, width: w, height: h), cornerSize: CGSize(width: 2.5, height: 2.5))
                var topFace = Path()
                topFace.move(to: CGPoint(x: x, y: y)); topFace.addLine(to: CGPoint(x: x + w, y: y))
                topFace.addLine(to: CGPoint(x: x + w + depth, y: y - lift)); topFace.addLine(to: CGPoint(x: x + depth, y: y - lift)); topFace.closeSubpath()
                var sideFace = Path()
                sideFace.move(to: CGPoint(x: x + w, y: y)); sideFace.addLine(to: CGPoint(x: x + w + depth, y: y - lift))
                sideFace.addLine(to: CGPoint(x: x + w + depth, y: base - lift)); sideFace.addLine(to: CGPoint(x: x + w, y: base)); sideFace.closeSubpath()

                ctx.fill(sideFace, with: .linearGradient(Gradient(colors: [side, side.opacity(0.78)]), startPoint: CGPoint(x: x + w, y: y), endPoint: CGPoint(x: x + w + depth, y: base)))
                ctx.fill(frontFace, with: .linearGradient(Gradient(colors: [front.opacity(0.95), front, side.opacity(0.85)]), startPoint: CGPoint(x: x, y: y), endPoint: CGPoint(x: x + w, y: base)))
                ctx.fill(frontFace, with: .linearGradient(Gradient(colors: [.white.opacity(0.28), .clear]), startPoint: CGPoint(x: x, y: y), endPoint: CGPoint(x: x + w * 0.6, y: y + h * 0.7)))
                ctx.fill(topFace, with: .linearGradient(Gradient(colors: [.white.opacity(0.75), top]), startPoint: CGPoint(x: x, y: y - lift), endPoint: CGPoint(x: x + w, y: y)))
                ctx.stroke(frontFace, with: .color(.white.opacity(0.30)), lineWidth: 0.6)
                ctx.stroke(topFace, with: .color(.white.opacity(0.35)), lineWidth: 0.5)
            }

            let cx: CGFloat = 35, cy: CGFloat = 13
            if isPaidCoin {
                // Tilted copper-gold coin with an embossed star.
                var coin = ctx
                coin.translateBy(x: cx, y: cy); coin.rotate(by: .degrees(-12))
                let rim = Path(ellipseIn: CGRect(x: -10 + 2, y: -12, width: 20, height: 25))
                coin.fill(rim, with: .color(Color(red: 0.62, green: 0.34, blue: 0.08)))
                let face = Path(ellipseIn: CGRect(x: -10, y: -12.5, width: 20, height: 25))
                coin.fill(face, with: .linearGradient(Gradient(colors: [Color(red: 1.0, green: 0.82, blue: 0.45), Color(red: 0.86, green: 0.50, blue: 0.16)]), startPoint: CGPoint(x: -8, y: -10), endPoint: CGPoint(x: 8, y: 11)))
                coin.stroke(Path(ellipseIn: CGRect(x: -8, y: -10.5, width: 16, height: 21)), with: .color(Color(red: 0.70, green: 0.38, blue: 0.10).opacity(0.55)), lineWidth: 1)
                coin.fill(starPath(center: .zero, outer: 6.2, inner: 2.7), with: .color(Color(red: 1.0, green: 0.86, blue: 0.55)))
                coin.stroke(face, with: .color(.white.opacity(0.45)), lineWidth: 0.6)
            } else {
                // Faceted gold star.
                let star = starPath(center: CGPoint(x: cx, y: cy), outer: 12.5, inner: 5.4)
                ctx.fill(starPath(center: CGPoint(x: cx, y: cy + 1.6), outer: 12.5, inner: 5.4), with: .color(Color(red: 0.80, green: 0.50, blue: 0.08)))
                ctx.fill(star, with: .linearGradient(Gradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.62), Color(red: 0.98, green: 0.72, blue: 0.18)]), startPoint: CGPoint(x: cx - 10, y: cy - 12), endPoint: CGPoint(x: cx + 10, y: cy + 12)))
                for i in 0..<5 {
                    let ang = (-90 + Double(i) * 72) * .pi / 180
                    var f = Path(); f.move(to: CGPoint(x: cx, y: cy))
                    f.addLine(to: CGPoint(x: cx + 12.5 * cos(ang), y: cy + 12.5 * sin(ang)))
                    ctx.stroke(f, with: .color(Color(red: 0.86, green: 0.58, blue: 0.10).opacity(0.55)), lineWidth: 0.6)
                }
                ctx.stroke(star, with: .color(.white.opacity(0.5)), lineWidth: 0.5)
            }
        }
    }

    private func starPath(center: CGPoint, outer: CGFloat, inner: CGFloat) -> Path {
        var path = Path()
        for i in 0..<10 {
            let r = i.isMultiple(of: 2) ? outer : inner
            let ang = (-90 + Double(i) * 36) * .pi / 180
            let pt = CGPoint(x: center.x + r * CGFloat(cos(ang)), y: center.y + r * CGFloat(sin(ang)))
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }

    // MARK: - 5. 3D Origami Paper Airplane (Productivity)

    private var origamiPaperPlane: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let tip = CGPoint(x: w * 0.90, y: h * 0.14)
            let leftWing = CGPoint(x: w * 0.10, y: h * 0.46)
            let creaseTop = CGPoint(x: w * 0.42, y: h * 0.60)
            let creaseBottom = CGPoint(x: w * 0.46, y: h * 0.84)
            let rightWing = CGPoint(x: w * 0.72, y: h * 0.82)

            // Upper bright wing
            var upper = Path()
            upper.move(to: tip)
            upper.addLine(to: leftWing)
            upper.addLine(to: creaseTop)
            upper.closeSubpath()
            context.fill(upper, with: .linearGradient(
                Gradient(colors: [.white, Color(white: 0.92)]),
                startPoint: leftWing,
                endPoint: tip
            ))

            // Deep inner fold shadow
            var fold = Path()
            fold.move(to: tip)
            fold.addLine(to: creaseTop)
            fold.addLine(to: creaseBottom)
            fold.closeSubpath()
            context.fill(fold, with: .linearGradient(
                Gradient(colors: [Color(white: 0.74), Color(white: 0.58)]),
                startPoint: tip,
                endPoint: creaseBottom
            ))

            // Right shaded wing
            var lower = Path()
            lower.move(to: tip)
            lower.addLine(to: creaseTop)
            lower.addLine(to: rightWing)
            lower.closeSubpath()
            context.fill(lower, with: .linearGradient(
                Gradient(colors: [Color(white: 0.96), Color(white: 0.84)]),
                startPoint: tip,
                endPoint: rightWing
            ))
        }
        .frame(width: 62, height: 56)
    }

    // MARK: - 6. 3D Matte-Black DSLR Camera (Photo & Video)

    private var dslrCamera: some View {
        ZStack {
            // Top viewfinder hump + shutter
            VStack(spacing: -2) {
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(white: 0.34), Color(white: 0.16)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 24, height: 11)

                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color(white: 0.78))
                        .frame(width: 8, height: 4)
                        .offset(y: 2)
                }
                .offset(x: 4)

                // Main camera body
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(white: 0.30), Color(white: 0.13)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 38)
                    .overlay {
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .strokeBorder(.white.opacity(0.18), lineWidth: 0.75)
                    }
                    .overlay(alignment: .topTrailing) {
                        Circle()
                            .fill(Color(uiColor: .systemRed))
                            .frame(width: 4, height: 4)
                            .padding(6)
                    }
            }

            // Multi-layer protruding lens barrel
            ZStack {
                Circle()
                    .fill(Color(white: 0.08))
                    .frame(width: 30, height: 30)
                    .offset(y: 2)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(white: 0.75), Color(white: 0.25)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 28, height: 28)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(red: 0.14, green: 0.24, blue: 0.42), Color(white: 0.06)],
                            center: .center,
                            startRadius: 2,
                            endRadius: 12
                        )
                    )
                    .frame(width: 21, height: 21)

                // Optical glass reflection
                Ellipse()
                    .fill(.white.opacity(0.55))
                    .frame(width: 7, height: 4)
                    .rotationEffect(.degrees(-32))
                    .offset(x: -4, y: -4)

                Circle()
                    .fill(Color(uiColor: .systemCyan).opacity(0.45))
                    .frame(width: 4, height: 4)
                    .offset(x: 4, y: 4)
            }
            .offset(x: -2, y: 5)
        }
        .rotationEffect(.degrees(-5))
    }

    // MARK: - 7. 3D Glossy Speech Bubbles (Social Networking)

    private var glossySpeechBubbles: some View {
        ZStack {
            // Back coral-red glossy bubble
            ZStack {
                Image(systemName: "bubble.left.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(Color(red: 0.74, green: 0.14, blue: 0.20))
                    .offset(y: 2)

                Image(systemName: "bubble.left.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.56, blue: 0.54), Color(red: 0.94, green: 0.24, blue: 0.30)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Ellipse()
                    .fill(.white.opacity(0.42))
                    .frame(width: 14, height: 6)
                    .rotationEffect(.degrees(-18))
                    .offset(x: -6, y: -9)
            }
            .offset(x: -10, y: -5)

            // Front glossy sky-blue bubble
            ZStack {
                Image(systemName: "bubble.right.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color(red: 0.08, green: 0.38, blue: 0.76))
                    .offset(y: 2)

                Image(systemName: "bubble.right.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 0.42, green: 0.86, blue: 1.0), Color(red: 0.12, green: 0.54, blue: 0.96)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Ellipse()
                    .fill(.white.opacity(0.48))
                    .frame(width: 11, height: 5)
                    .rotationEffect(.degrees(-16))
                    .offset(x: -4, y: -7)
            }
            .offset(x: 11, y: 7)
        }
    }

    // MARK: - 8. 3D White Pocket Calculator (Utilities)

    private var pocketCalculator: some View {
        ZStack {
            // Extruded body thickness
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color(white: 0.72))
                .frame(width: 46, height: 58)
                .offset(x: 1.5, y: 2.5)

            VStack(spacing: 4.5) {
                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.84, green: 0.87, blue: 0.84), Color(red: 0.76, green: 0.80, blue: 0.77)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 13)
                    .overlay(alignment: .trailing) {
                        Text("95,014")
                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(white: 0.22))
                            .padding(.horizontal, 3)
                    }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.fixed(7), spacing: 3), count: 4),
                    spacing: 3
                ) {
                    ForEach(0..<12, id: \.self) { index in
                        Circle()
                            .fill(
                                index % 4 == 3
                                    ? Color(uiColor: .systemOrange)
                                    : (index < 3 ? Color(white: 0.52) : Color(white: 0.76))
                            )
                            .frame(width: 6.5, height: 6.5)
                    }
                }
            }
            .padding(6)
            .frame(width: 46, height: 58)
            .background(
                LinearGradient(
                    colors: [.white, Color(white: 0.90)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(.white.opacity(0.85), lineWidth: 0.8)
            }
        }
        .rotationEffect(.degrees(7))
    }

    // MARK: - 9. 3D Stacked Bank Cards (Finance)

    private var stackedCreditCards: some View {
        ZStack {
            // Back emerald card
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.45, green: 0.92, blue: 0.55), Color(red: 0.14, green: 0.68, blue: 0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 32)
                .overlay {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(.white.opacity(0.35), lineWidth: 0.75)
                }
                .rotationEffect(.degrees(-9))
                .offset(x: -4, y: -7)

            // Front brushed silver card
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white, Color(white: 0.82), Color(white: 0.70)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 52, height: 33)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color(white: 0.22))
                        .frame(height: 6)
                        .padding(.top, 6)
                }
                .overlay(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 1.0, green: 0.88, blue: 0.44), Color(red: 0.86, green: 0.62, blue: 0.14)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 11, height: 8)
                        .padding(5)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(.white.opacity(0.65), lineWidth: 0.75)
                }
                .rotationEffect(.degrees(5))
                .offset(x: 4, y: 5)
        }
    }

    // MARK: - 10. 3D Red Mid-Century Armchair (Lifestyle)

    private var redArmchair: some View {
        ZStack(alignment: .bottom) {
            // 4 wooden tapered legs
            HStack(spacing: 28) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color(red: 0.48, green: 0.28, blue: 0.14))
                    .frame(width: 4.5, height: 18)
                    .rotationEffect(.degrees(8))

                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color(red: 0.40, green: 0.22, blue: 0.10))
                    .frame(width: 4.5, height: 18)
                    .rotationEffect(.degrees(-8))
            }
            .offset(y: -2)

            // Backrest cushion
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.96, green: 0.30, blue: 0.28), Color(red: 0.72, green: 0.14, blue: 0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 42, height: 34)
                .overlay {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(.white.opacity(0.22), lineWidth: 0.75)
                }
                .offset(y: -22)

            // Seat cushion + side armrests
            ZStack {
                HStack(spacing: 34) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color(red: 0.86, green: 0.22, blue: 0.22))
                        .frame(width: 9, height: 22)

                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color(red: 0.76, green: 0.16, blue: 0.18))
                        .frame(width: 9, height: 22)
                }
                .offset(y: -4)

                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.38, blue: 0.34), Color(red: 0.80, green: 0.18, blue: 0.18)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 44, height: 14)
                    .offset(y: 4)
            }
            .offset(y: -14)
        }
        .frame(width: 58, height: 58)
    }

    // MARK: - 11. 3D Comic Action Starburst (Action Games)

    private var comicStarburst: some View {
        ZStack {
            ComicBurstShape(points: 10, innerRatio: 0.44)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.44, blue: 0.16), Color(red: 0.88, green: 0.14, blue: 0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    ComicBurstShape(points: 10, innerRatio: 0.44)
                        .stroke(Color(white: 0.15), lineWidth: 1.5)
                }
                .frame(width: 58, height: 58)

            ComicBurstShape(points: 10, innerRatio: 0.48)
                .fill(
                    LinearGradient(
                        colors: [.white, Color(red: 1.0, green: 0.92, blue: 0.36)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 36, height: 36)
                .rotationEffect(.degrees(14))

            Circle()
                .fill(.white)
                .frame(width: 12, height: 12)
        }
        .rotationEffect(.degrees(-8))
    }

    // MARK: - 12. 3D Glossy Question Marks (Trivia Games)

    private var glossyQuestionMarks: some View {
        HStack(spacing: -2) {
            ZStack {
                Text("¿")
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.82, green: 0.56, blue: 0.04))
                    .offset(x: 1, y: 2)

                Text("¿")
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color(red: 1.0, green: 0.88, blue: 0.24)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .rotationEffect(.degrees(-14))
            .offset(y: -4)

            ZStack {
                Text("?")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.68, green: 0.10, blue: 0.08))
                    .offset(x: 1, y: 2)

                Text("?")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.44, blue: 0.26), Color(red: 0.90, green: 0.14, blue: 0.14)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .rotationEffect(.degrees(12))
            .offset(y: 4)
        }
    }

    // MARK: - 13. 3D Silver Cutlery & Blue Glass (Food & Drink)

    private var cutleryAndGlass: some View {
        HStack(spacing: 4) {
            Image(systemName: "fork.knife")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color(white: 0.78), Color(white: 0.60)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .rotationEffect(.degrees(-8))

            // Translucent ribbed blue water glass
            ZStack(alignment: .bottom) {
                UnevenRoundedRectangle(
                    topLeadingRadius: 4,
                    bottomLeadingRadius: 8,
                    bottomTrailingRadius: 8,
                    topTrailingRadius: 4,
                    style: .continuous
                )
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.34, green: 0.84, blue: 0.98), Color(red: 0.08, green: 0.48, blue: 0.82)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 24, height: 36)
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(.white.opacity(0.55))
                        .frame(width: 20, height: 4)
                        .padding(.top, 2.5)
                }
                .overlay {
                    HStack(spacing: 4) {
                        Capsule().fill(.white.opacity(0.28)).frame(width: 2, height: 24)
                        Capsule().fill(.white.opacity(0.22)).frame(width: 2, height: 24)
                        Capsule().fill(.white.opacity(0.14)).frame(width: 2, height: 24)
                    }
                    .offset(y: 2)
                }
            }
            .rotationEffect(.degrees(9))
        }
    }

    // MARK: - 14. 3D Folded Newspaper (News)

    private var foldedNewspaper: some View {
        ZStack {
            // Back folded sheet
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color(white: 0.82))
                .frame(width: 44, height: 50)
                .rotationEffect(.degrees(-6))
                .offset(x: -4, y: 2)

            // Front crisp newspaper sheet
            VStack(alignment: .leading, spacing: 4) {
                // Masthead
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color(white: 0.22))
                    .frame(height: 6)

                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [Color(uiColor: .systemCyan), Color(uiColor: .systemBlue)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 15, height: 15)

                    VStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 1).fill(Color(white: 0.55)).frame(height: 2.5)
                        RoundedRectangle(cornerRadius: 1).fill(Color(white: 0.65)).frame(height: 2.5)
                        RoundedRectangle(cornerRadius: 1).fill(Color(white: 0.65)).frame(height: 2.5)
                    }
                }

                VStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 1).fill(Color(white: 0.62)).frame(height: 2.5)
                    RoundedRectangle(cornerRadius: 1).fill(Color(white: 0.68)).frame(height: 2.5)
                    RoundedRectangle(cornerRadius: 1).fill(Color(white: 0.72)).frame(width: 24, height: 2.5)
                }
            }
            .padding(6)
            .frame(width: 44, height: 52)
            .background(
                LinearGradient(
                    colors: [.white, Color(white: 0.92)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(.white.opacity(0.7), lineWidth: 0.75)
            }
            .rotationEffect(.degrees(5))
        }
    }

    // MARK: - 15. 3D Extruded Blue Puzzle Piece (Puzzle Games)

    private var extrudedPuzzlePiece: some View {
        ZStack {
            Image(systemName: "puzzlepiece.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(Color(red: 0.08, green: 0.24, blue: 0.64))
                .offset(x: 1.5, y: 3.5)

            Image(systemName: "puzzlepiece.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.30, green: 0.66, blue: 1.0), Color(red: 0.12, green: 0.38, blue: 0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .rotationEffect(.degrees(-8))
    }

    // MARK: - 16. 3D Viking Horned Helmet (Role-Playing Games)

    private var vikingHelmet: some View {
        ZStack {
            // Ivory curved horns
            HStack(spacing: 24) {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.white, Color(red: 0.86, green: 0.82, blue: 0.74)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 11, height: 28)
                    .rotationEffect(.degrees(-38))
                    .offset(y: -11)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.white, Color(red: 0.82, green: 0.78, blue: 0.70)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 11, height: 28)
                    .rotationEffect(.degrees(38))
                    .offset(y: -11)
            }

            // Brushed metallic steel dome
            UnevenRoundedRectangle(
                topLeadingRadius: 22,
                bottomLeadingRadius: 6,
                bottomTrailingRadius: 6,
                topTrailingRadius: 22,
                style: .continuous
            )
            .fill(
                LinearGradient(
                    colors: [Color(white: 0.76), Color(white: 0.36), Color(white: 0.22)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 42, height: 35)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.86, blue: 0.42), Color(red: 0.76, green: 0.52, blue: 0.14)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 6.5)
            }
            .overlay {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.88, blue: 0.46), Color(red: 0.80, green: 0.54, blue: 0.14)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 5)
            }
            .overlay(alignment: .topLeading) {
                Ellipse()
                    .fill(.white.opacity(0.32))
                    .frame(width: 14, height: 7)
                    .rotationEffect(.degrees(-24))
                    .padding(.top, 5)
                    .padding(.leading, 6)
            }
            .offset(y: 4)
        }
    }

    // MARK: - 17. 3D Black Graduation Cap (Education)

    private var graduationCap: some View {
        ZStack {
            // Rounded skullcap base
            UnevenRoundedRectangle(
                topLeadingRadius: 4,
                bottomLeadingRadius: 16,
                bottomTrailingRadius: 16,
                topTrailingRadius: 4,
                style: .continuous
            )
            .fill(
                LinearGradient(
                    colors: [Color(white: 0.28), Color(white: 0.12)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 32, height: 18)
            .offset(y: 11)

            // Isometric mortarboard top
            DiamondShape()
                .fill(Color(white: 0.08))
                .frame(width: 58, height: 30)
                .offset(y: -1)

            DiamondShape()
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.34), Color(white: 0.14)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    DiamondShape()
                        .stroke(.white.opacity(0.18), lineWidth: 0.75)
                }
                .frame(width: 58, height: 30)
                .offset(y: -3)

            // Golden button + draped tassel
            Circle()
                .fill(Color(red: 1.0, green: 0.84, blue: 0.28))
                .frame(width: 5, height: 5)
                .offset(y: -3)

            Path { path in
                path.move(to: CGPoint(x: 36, y: 31))
                path.addQuadCurve(to: CGPoint(x: 56, y: 42), control: CGPoint(x: 52, y: 32))
                path.addLine(to: CGPoint(x: 56, y: 50))
            }
            .stroke(Color(red: 1.0, green: 0.82, blue: 0.24), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .rotationEffect(.degrees(-5))
    }

    // MARK: - 18. 3D Crossword Tiles (Word Games)

    private var crosswordTiles: some View {
        VStack(spacing: 3) {
            HStack(spacing: 3) {
                Color.clear.frame(width: 15, height: 15)
                beveledTile(top: Color(white: 0.26), side: Color(white: 0.14), label: "")
                Color.clear.frame(width: 15, height: 15)
            }
            HStack(spacing: 3) {
                beveledTile(top: Color(red: 0.56, green: 0.36, blue: 0.22), side: Color(red: 0.38, green: 0.22, blue: 0.12), label: "")
                beveledTile(top: Color(red: 0.98, green: 0.92, blue: 0.78), side: Color(red: 0.78, green: 0.68, blue: 0.52), label: ":)", darkText: true)
                beveledTile(top: Color(red: 0.78, green: 0.72, blue: 0.64), side: Color(red: 0.58, green: 0.52, blue: 0.44), label: "")
            }
            HStack(spacing: 3) {
                Color.clear.frame(width: 15, height: 15)
                beveledTile(top: Color(white: 0.24), side: Color(white: 0.12), label: "")
                Color.clear.frame(width: 15, height: 15)
            }
        }
        .rotationEffect(.degrees(5))
    }

    private func beveledTile(top: Color, side: Color, label: String, darkText: Bool = false) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                .fill(side)
                .frame(width: 16, height: 16)
                .offset(y: 2)

            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                .fill(top)
                .frame(width: 16, height: 16)
                .overlay {
                    if !label.isEmpty {
                        Text(label)
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(darkText ? Color(white: 0.18) : .white)
                    }
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                        .strokeBorder(.white.opacity(0.32), lineWidth: 0.5)
                }
        }
    }

    // MARK: - 19. 3D Launching Blue Rocket (Casual Games)

    private var launchingBlueRocket: some View {
        ZStack {
            // Glowing thruster exhaust plume
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.white, Color(red: 1.0, green: 0.86, blue: 0.28), Color(red: 1.0, green: 0.46, blue: 0.10).opacity(0)],
                        center: .top,
                        startRadius: 2,
                        endRadius: 20
                    )
                )
                .frame(width: 18, height: 28)
                .offset(y: 20)

            // Side fins
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color(red: 0.14, green: 0.26, blue: 0.68))
                    .frame(width: 10, height: 16)
                    .rotationEffect(.degrees(22))

                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color(red: 0.10, green: 0.20, blue: 0.56))
                    .frame(width: 10, height: 16)
                    .rotationEffect(.degrees(-22))
            }
            .offset(y: 8)

            // Sculpted cobalt fuselage
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.34, green: 0.64, blue: 1.0), Color(red: 0.14, green: 0.32, blue: 0.82)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 22, height: 42)
                .overlay {
                    Capsule()
                        .strokeBorder(.white.opacity(0.32), lineWidth: 0.75)
                }
                .offset(y: -4)

            // Glass porthole window
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.white, Color(red: 0.64, green: 0.90, blue: 1.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 10, height: 10)
                .overlay {
                    Circle()
                        .strokeBorder(Color(red: 0.10, green: 0.24, blue: 0.62), lineWidth: 1.5)
                }
                .offset(y: -8)
        }
    }

    // MARK: - 20. 3D Brown Leather Briefcase (Business)

    private var leatherBriefcase: some View {
        VStack(spacing: -2) {
            // Curved leather handle
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .stroke(Color(red: 0.42, green: 0.22, blue: 0.10), lineWidth: 4)
                .frame(width: 20, height: 11)

            // Main leather body
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.64, green: 0.36, blue: 0.18), Color(red: 0.44, green: 0.22, blue: 0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 54, height: 38)

                // Top stitched flap
                UnevenRoundedRectangle(
                    topLeadingRadius: 8,
                    bottomLeadingRadius: 10,
                    bottomTrailingRadius: 10,
                    topTrailingRadius: 8,
                    style: .continuous
                )
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.74, green: 0.44, blue: 0.24), Color(red: 0.54, green: 0.28, blue: 0.14)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 54, height: 19)
                .shadow(color: .black.opacity(0.24), radius: 2, y: 2)

                // Twin brass clasps
                HStack(spacing: 22) {
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 1.0, green: 0.88, blue: 0.46), Color(red: 0.80, green: 0.56, blue: 0.16)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 6, height: 7)

                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 1.0, green: 0.88, blue: 0.46), Color(red: 0.80, green: 0.56, blue: 0.16)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 6, height: 7)
                }
                .offset(y: 15)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(.white.opacity(0.2), lineWidth: 0.75)
            }
        }
        .rotationEffect(.degrees(3))
    }
}

// MARK: - Supporting Pure-SwiftUI Shapes

private struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

private struct ComicBurstShape: Shape {
    let points: Int
    let innerRatio: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * innerRatio
        var path = Path()

        let totalVertices = points * 2
        for index in 0..<totalVertices {
            let angle = (Double(index) * .pi / Double(points)) - (.pi / 2)
            let radius = index.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Previews

#Preview("All 20 Cohesive 3D SwiftUI Artworks") {
    ScrollView {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: 10
        ) {
            ForEach(ExploreCategoryArtwork.allCases, id: \.self) { item in
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(
                        colors: [Color(uiColor: .systemBlue).opacity(0.68), Color(uiColor: .systemBlue).opacity(0.92)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    ExploreCategoryArtworkView(artwork: item)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(.top, 8)
                        .padding(.trailing, 10)

                    Text(item.rawValue)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(10)
                }
                .frame(height: 112)
                .hairlineSquircle(14)
            }
        }
        .padding()
    }
    .background(AppStoreColors.background)
}
