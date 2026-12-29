@testable import KeyboardViews
import XCTest

final class KeyboardLayoutTests: XCTestCase {
    func test_phoneVerticalHeightUsesContainerWidth() {
        let context = KeyboardLayoutContext(
            containerWidth: 390,
            orientation: .vertical,
            idiom: .phone
        )

        XCTAssertEqual(
            Design.keyboardHeight(context: context),
            51 / 74 * 390,
            accuracy: 0.001
        )
    }

    func test_padVerticalHeightUsesPadRatio() {
        let context = KeyboardLayoutContext(
            containerWidth: 768,
            orientation: .vertical,
            idiom: .pad
        )

        XCTAssertEqual(
            Design.keyboardHeight(context: context),
            15 / 31 * 768,
            accuracy: 0.001
        )
    }

    func test_narrowPadUsesPhoneVerticalRatio() {
        let context = KeyboardLayoutContext(
            containerWidth: 320,
            orientation: .horizontal,
            idiom: .pad
        )

        XCTAssertEqual(
            Design.keyboardHeight(context: context),
            51 / 74 * 320,
            accuracy: 0.001
        )
    }

    @MainActor func test_barAndKeysFillTheKeyboardWithoutExtraPadding() {
        for (idiom, orientation, width, divisor) in [
            (KeyboardLayoutIdiom.phone, KeyboardOrientation.vertical, CGFloat(390), CGFloat(8)),
            (.phone, .horizontal, 844, 18),
            (.pad, .vertical, 768, 12),
            (.pad, .horizontal, 1_024, 22),
            (.pad, .horizontal, 320, 8),
        ] {
            let context = KeyboardLayoutContext(containerWidth: width, orientation: orientation, idiom: idiom)
            let height = Design.keyboardHeight(context: context)
            let bar = Design.keyboardBarHeight(interfaceHeight: height, context: context)
            let tab = TabDependentDesign(width: 10, height: 4, interfaceSize: CGSize(width: width, height: height), layoutContext: context)
            XCTAssertEqual(bar, width / divisor, accuracy: 0.001)
            XCTAssertEqual(tab.keysHeight + bar, height, accuracy: 0.001)
        }
    }

    func test_onlyLegacyDefaultHeightLosesBarPadding() {
        var setting = OneHandedModeSetting()
        let oldSize = CGSize(width: 390, height: 282)
        let newSize = CGSize(width: 390, height: 270)
        setting.setIfFirst(orientation: .vertical, size: oldSize, position: .zero)
        setting.setIfFirst(orientation: .vertical, size: newSize, position: .zero)
        XCTAssertEqual(setting.heightItem(orientation: .vertical).height, newSize.height)

        setting.set(orientation: .vertical, size: oldSize, position: .zero, bottomOffset: 10)
        setting.setUserHasOverwrittenKeyboardHeightSetting(orientation: .vertical)
        setting.setIfFirst(orientation: .vertical, size: newSize, position: .zero)
        XCTAssertEqual(setting.heightItem(orientation: .vertical).height, oldSize.height)
        XCTAssertEqual(setting.bottomOffset(orientation: .vertical), 10)
    }

    func test_upsideComponentHeightUsesSameContext() {
        let context = KeyboardLayoutContext(
            containerWidth: 600,
            orientation: .horizontal,
            idiom: .pad
        )
        let baseHeight = Design.keyboardHeight(context: context)
        let expandedHeight = Design.keyboardHeight(
            context: context,
            upsideComponent: .supplementaryCandidates
        )

        XCTAssertEqual(
            Design.upsideComponentHeight(.supplementaryCandidates, context: context),
            expandedHeight - baseHeight,
            accuracy: 0.001
        )
    }
}
