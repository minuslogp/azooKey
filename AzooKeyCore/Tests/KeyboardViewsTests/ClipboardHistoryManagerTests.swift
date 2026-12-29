import Foundation
@testable import KeyboardViews
import XCTest

final class ClipboardHistoryManagerTests: XCTestCase {
    private final class Configuration: ClipboardHistoryManagerConfiguration {
        var enabled = false
        var maxCount = 50
        var directoryLookups = 0
        var saveDirectory: URL? {
            directoryLookups += 1
            return nil
        }
    }

    @MainActor func testDisabledHistorySkipsDiskAccessUntilEnabled() {
        let config = Configuration()
        var manager = ClipboardHistoryManager(config: config)
        manager.reload()
        XCTAssertEqual(config.directoryLookups, 0)
        config.enabled = true
        manager.reload()
        XCTAssertEqual(config.directoryLookups, 1)
    }
}
