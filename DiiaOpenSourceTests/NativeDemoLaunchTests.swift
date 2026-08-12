import XCTest
@testable import DiiaOpenSource

final class NativeDemoLaunchTests: XCTestCase {
    func testDemoModeIsEnabledWithoutLegacyArgument() {
        XCTAssertTrue(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource"]))
    }

    func testLegacyArgumentDisablesDemoMode() {
        XCTAssertFalse(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource", "-UseLegacyIOSFlow"]))
    }
}
