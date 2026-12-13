import SwiftUI

/// A protocol that provides font sizing logic based on screen dimensions.
///
/// Conforming types can implement custom font size calculations for different text styles
/// and screen sizes. `DefaultFontSizeProvider` scales with screen size on iOS and uses
/// fixed point sizes per style on macOS and watchOS.
public protocol FontSizeProvider: Sendable {
    /// Creates a custom font with the specified style and font name.
    /// - Parameters:
    ///   - style: The text style for the font.
    ///   - fontName: The name of the custom font.
    ///   - screenSize: The size of the screen or container.
    /// - Returns: A custom `Font` object.
    func makeFont(_ style: Font.TextStyle, fontName: String, screenSize: CGSize) -> Font

    /// Calculates the appropriate font size for a given text style.
    /// - Parameters:
    ///   - style: The text style for which to determine the font size.
    ///   - screenSize: The size of the screen or container.
    /// - Returns: The font size as a `CGFloat`.
    func makeFontSize(_ style: Font.TextStyle, screenSize: CGSize) -> CGFloat
}

// MARK: - Default Implementation
public extension FontSizeProvider {
    func makeFont(_ style: Font.TextStyle, fontName: String, screenSize: CGSize) -> Font {
        return Font.custom(fontName, size: makeFontSize(style, screenSize: screenSize))
    }
}

// MARK: - Default Provider
/// Default implementation of `FontSizeProvider`.
///
/// Sizing depends on the platform:
/// - iOS: a percentage of the larger screen dimension, or of the screen height when
///   `useLegacyScaling` is `true`, so text scales across device sizes.
/// - macOS: fixed point sizes per text style, matching the standard macOS sizes.
///   `screenSize` and `useLegacyScaling` are ignored.
/// - watchOS: fixed point sizes per text style. `screenSize` and `useLegacyScaling` are ignored.
public struct DefaultFontSizeProvider: FontSizeProvider {
    public let useLegacyScaling: Bool

    public init(useLegacyScaling: Bool = false) {
        self.useLegacyScaling = useLegacyScaling
    }

    public func makeFontSize(_ style: Font.TextStyle, screenSize: CGSize) -> CGFloat {
        #if os(watchOS)
        return Self.watchSize(for: style)
        #elseif os(macOS)
        return Self.macSize(for: style)
        #else
        let base = useLegacyScaling ? screenSize.height : max(screenSize.width, screenSize.height)

        return base * (Self.screenPercent(for: style) * 0.01)
        #endif
    }
}


// MARK: - Size Tables
private extension DefaultFontSizeProvider {
    #if os(watchOS)
    static func watchSize(for style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle:
            return 28
        case .title:
            return 24
        case .title2:
            return 22
        case .title3:
            return 20
        case .headline:
            return 18
        case .subheadline:
            return 16
        case .body:
            return 15
        case .callout:
            return 14
        case .footnote:
            return 13
        case .caption:
            return 12
        case .caption2:
            return 11
        default:
            return 15
        }
    }
    #elseif os(macOS)
    static func macSize(for style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle:
            return 26
        case .title:
            return 22
        case .title2:
            return 17
        case .title3:
            return 15
        case .headline:
            return 13
        case .body:
            return 13
        case .callout:
            return 12
        case .subheadline:
            return 11
        case .footnote:
            return 10
        case .caption:
            return 10
        case .caption2:
            return 10
        default:
            return 13
        }
    }
    #else
    static func screenPercent(for style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle:
            return 6.8
        case .title:
            return 5.8
        case .title2:
            return 4.7
        case .title3:
            return 4.1
        case .headline:
            return 3.6
        case .subheadline:
            return 3.1
        case .body:
            return 2.6
        case .callout:
            return 2.35
        case .footnote:
            return 2.05
        case .caption:
            return 1.85
        case .caption2:
            return 1.65
        default:
            return 2.6
        }
    }
    #endif
}
