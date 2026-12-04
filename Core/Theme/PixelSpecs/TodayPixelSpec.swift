import SwiftUI

/// Locked pixel-perfect design specifications for the Today (`Hôm nay`) screen,
/// calibrated 1:1 against the native iOS App Store reference.
enum TodayPixelSpec {
    // MARK: - Grid & Spacing

    static let horizontalPadding: CGFloat = 20
    static let headerTopPadding: CGFloat = 5.8
    static let headerBottomPadding: CGFloat = 12
    static let cardSpacing: CGFloat = 20
    static let bottomSafePadding: CGFloat = 28

    // MARK: - Header & Avatar

    static let pageTitleFontSize: CGFloat = 34
    static let pageTitleTracking: CGFloat = -0.4
    static let pastDayTitleFontSize: CGFloat = 28
    static let avatarSize: CGFloat = 33
    static let avatarSymbolSize: CGFloat = 16
    /// Keeps the avatar centre where the original has it after the title moved up 2.2pt.
    static let avatarYOffset: CGFloat = 2.2
    static let dateLabelFontSize: CGFloat = 20

    // MARK: - Hero Card Dimensions & Proportions

    static let heroCardHeight: CGFloat = 465
    static let heroImageScale: CGFloat = 1.12
    static let cardCornerRadius: CGFloat = 22

    // MARK: - Editorial Typography & Inner Padding

    static let cardInnerHorizontalPadding: CGFloat = 18
    static let cardTextBottomPadding: CGFloat = 16
    static let cardTextSpacing: CGFloat = 6
    static let cardEyebrowFontSize: CGFloat = 12.5
    static let cardEyebrowTracking: CGFloat = 0.4
    static let cardTitleFontSize: CGFloat = 29
    static let cardTitleLineSpacing: CGFloat = -2
    static let cardSubtitleFontSize: CGFloat = 14.5

    // MARK: - App of the Day Edge-to-Edge Footer

    static let footerHeight: CGFloat = 76
    static let footerHorizontalPadding: CGFloat = 16
    static let footerIconSize: CGFloat = 48
    static let footerAppTitleFontSize: CGFloat = 15
    static let footerAppSubtitleFontSize: CGFloat = 13
    static let footerOverlayDarkOpacity: Double = 0.28

    // MARK: - On-Dark GetButton

    static let onDarkGetButtonMinWidth: CGFloat = 74
    static let onDarkGetButtonMaxWidth: CGFloat = 80
    static let onDarkGetButtonHeight: CGFloat = 30
    static let onDarkGetButtonFontSize: CGFloat = 15
    static let onDarkGetButtonFillOpacity: Double = 0.26
    static let iapCaptionFontSize: CGFloat = 9
    static let iapCaptionTopSpacing: CGFloat = 3

    // MARK: - Compact Ad Spotlight Card (Card 2)

    static let compactAdHeight: CGFloat = 186
    static let compactAdIconSize: CGFloat = 76
    static let compactAdHorizontalPadding: CGFloat = 16
    static let compactAdBottomPadding: CGFloat = 14
    static let compactAdCollageRotation: Double = -12
    static let compactAdCollageBlur: CGFloat = 2

    // MARK: - Apple Geometry & Elevation

    static let appleIconSquircleFactor: CGFloat = 0.2237
    static let shadowLightOpacity: Double = 0.16
    static let shadowDarkOpacity: Double = 0.32
    static let shadowRadius: CGFloat = 16
    static let shadowY: CGFloat = 8

    /// Returns an exact 1-physical-pixel hairline (`0.33pt` on `@3x`, `0.5pt` on `@2x`).
    static func hairlineWidth(for displayScale: CGFloat) -> CGFloat {
        1.0 / max(displayScale, 1.0)
    }
}
