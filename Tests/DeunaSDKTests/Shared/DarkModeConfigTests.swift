import XCTest
import UIKit
@testable import DeunaSDK

final class DarkModeConfigTests: XCTestCase {
    private func rgb(_ color: UIColor?) -> [Int]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return [Int(round(r * 255)), Int(round(g * 255)), Int(round(b * 255))]
    }

    func testValidHex() {
        XCTAssertEqual(rgb(DarkModeConfig.parseHexColor("#112233")), [0x11, 0x22, 0x33])
    }

    func testLowercaseHex() {
        XCTAssertEqual(rgb(DarkModeConfig.parseHexColor("#aabbcc")), [0xAA, 0xBB, 0xCC])
    }

    func testWhitespaceIsTrimmed() {
        XCTAssertEqual(rgb(DarkModeConfig.parseHexColor("  #0A0B0C \n")), [0x0A, 0x0B, 0x0C])
    }

    func testRejectsInvalid() {
        XCTAssertNil(DarkModeConfig.parseHexColor("112233"))      // no '#'
        XCTAssertNil(DarkModeConfig.parseHexColor("#112233FF"))   // alpha
        XCTAssertNil(DarkModeConfig.parseHexColor("#123"))        // shorthand
        XCTAssertNil(DarkModeConfig.parseHexColor(""))
        XCTAssertNil(DarkModeConfig.parseHexColor("   "))
        XCTAssertNil(DarkModeConfig.parseHexColor("#"))
        XCTAssertNil(DarkModeConfig.parseHexColor("#GGHHII"))
        XCTAssertNil(DarkModeConfig.parseHexColor("garbage"))
        XCTAssertNil(DarkModeConfig.parseHexColor("##12345"))
        XCTAssertNil(DarkModeConfig.parseHexColor("#12 456"))
        XCTAssertNil(DarkModeConfig.parseHexColor(nil))
    }

    func testResolveUsesConfigColor() {
        let config = DarkModeConfig(backgroundColor: "#102030")
        XCTAssertEqual(rgb(DarkModeConfig.resolveDarkBackgroundColor(config)), [0x10, 0x20, 0x30])
    }

    func testResolveFallsBackToDefault() {
        let defaultRgb = rgb(ThemeMode.darkBackgroundColor)
        XCTAssertEqual(defaultRgb, [0x30, 0x2E, 0x33])
        XCTAssertEqual(rgb(DarkModeConfig.resolveDarkBackgroundColor(nil)), defaultRgb)
        XCTAssertEqual(rgb(DarkModeConfig.resolveDarkBackgroundColor(DarkModeConfig())), defaultRgb)
        XCTAssertEqual(rgb(DarkModeConfig.resolveDarkBackgroundColor(DarkModeConfig(backgroundColor: "#12"))), defaultRgb)
    }

    func testSdkInitKeepsConfig() {
        let sdk = DeunaSDK(environment: .sandbox, publicApiKey: "k", darkModeConfig: DarkModeConfig(backgroundColor: "#000000"))
        XCTAssertEqual(sdk.configuration.darkModeConfig?.backgroundColor, "#000000")
        XCTAssertNil(DeunaSDK(environment: .sandbox, publicApiKey: "k").configuration.darkModeConfig)
    }
}
