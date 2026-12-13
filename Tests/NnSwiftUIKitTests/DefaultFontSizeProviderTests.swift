#if os(macOS)
import Testing
import SwiftUI
@testable import NnSwiftUIKit

struct DefaultFontSizeProviderTests {
    @Test(arguments: [
        (Font.TextStyle.largeTitle, CGFloat(26)),
        (.title, 22),
        (.title2, 17),
        (.title3, 15),
        (.headline, 13),
        (.body, 13),
        (.callout, 12),
        (.subheadline, 11),
        (.footnote, 10),
        (.caption, 10),
        (.caption2, 10)
    ])
    func `Each text style uses its standard macOS point size`(style: Font.TextStyle, expectedSize: CGFloat) {
        let sut = makeSUT()

        #expect(sut.makeFontSize(style, screenSize: .zero) == expectedSize)
    }

    @Test
    func `Screen size does not change the font size on macOS`() {
        let sut = makeSUT()

        let smallScreenSize = sut.makeFontSize(.body, screenSize: .zero)
        let largeScreenSize = sut.makeFontSize(.body, screenSize: CGSize(width: 5000, height: 3000))

        #expect(smallScreenSize == largeScreenSize)
    }

    @Test
    func `Legacy scaling does not change the font size on macOS`() {
        let sut = makeSUT(useLegacyScaling: true)

        #expect(sut.makeFontSize(.body, screenSize: .zero) == 13)
    }

    @Test
    func `Custom fonts use the provider's size for the style`() {
        let sut = makeSUT()
        let fontName = "CustomFont"

        #expect(sut.makeFont(.title, fontName: fontName, screenSize: .zero) == Font.custom(fontName, size: 22))
    }
}


// MARK: - SUT
private extension DefaultFontSizeProviderTests {
    func makeSUT(useLegacyScaling: Bool = false) -> DefaultFontSizeProvider {
        return DefaultFontSizeProvider(useLegacyScaling: useLegacyScaling)
    }
}
#endif
