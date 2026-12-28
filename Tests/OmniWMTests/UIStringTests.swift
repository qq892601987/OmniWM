// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

@testable import OmniWM
import XCTest

final class UIStringTests: XCTestCase {
    func testInterpolationBuildsAStableKeyAndPlainArguments() {
        let text: UIString = "Process \(12345) of \("Safari") at 50%"
        XCTAssertEqual(text.key, "Process {1} of {2} at 50%")
        XCTAssertEqual(text.arguments, ["12345", "Safari"])
        XCTAssertEqual(text.source, "Process 12345 of Safari at 50%")
    }

    func testTranslationsMayReorderArguments() {
        XCTAssertEqual(UIString.fill("{2}：{1}", with: ["a", "b"]), "b：a")
    }

    func testArgumentsAndLiteralBracesAreNotExpanded() {
        XCTAssertEqual(UIString.fill("{{ {1} {{{2}}} {3} {", with: ["{2}", "x"]), "{{ {2} {{x}} {3} {")
    }

    func testMissingTranslationsFallBackToTheSourceText() {
        XCTAssertEqual(String(ui: "Clear", context: "missing"), "Clear")
        XCTAssertEqual(UIString.source { String(ui: "No \("translation")") }, "No translation")
    }
}
