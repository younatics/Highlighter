//
//  HighlighterTests.swift
//  HighlighterTests
//
//  Deterministic unit tests for Highlighter's matching and attribute logic, plus
//  an end-to-end check that a UILabel receives the highlight attributes. These
//  run headlessly on the simulator.
//

import XCTest
import UIKit
@testable import Highlighter

@MainActor
final class HighlighterTests: XCTestCase {

    func testRangesFindsAllOccurrences() {
        let ranges = "hello world hello".ranges(of: "hello")
        XCTAssertEqual(ranges.count, 2)
    }

    func testRangesIsCaseInsensitiveByDefault() {
        let ranges = "Hello HELLO hello".ranges(of: "hello")
        XCTAssertEqual(ranges.count, 3)
    }

    func testRangesEmptyWhenNoMatch() {
        XCTAssertTrue("abcdef".ranges(of: "zzz").isEmpty)
    }

    func testNSAttributedStringHighlightPreservesOriginalText() {
        let origin = "hello world hello"
        let ranges = origin.ranges(of: "hello")
        let result = NSAttributedString.highlight(
            ranges: ranges,
            at: "hello",
            in: origin,
            normal: [.foregroundColor: UIColor.black],
            highlight: [.foregroundColor: UIColor.red]
        )
        XCTAssertEqual(result.string, origin)
    }

    func testEachOccurrenceKeepsItsOwnTextAndPosition() {
        // Matching is case-insensitive, so every match must be rebuilt from its own range.
        let origin = "String string STRING end"
        let result = NSAttributedString.highlight(
            ranges: origin.ranges(of: "string"),
            at: "string",
            in: origin,
            normal: [.foregroundColor: UIColor.black],
            highlight: [.foregroundColor: UIColor.red]
        )
        XCTAssertEqual(result.string, origin)
        XCTAssertEqual(result.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .red)
        XCTAssertEqual(result.attribute(.foregroundColor, at: 6, effectiveRange: nil) as? UIColor, .black)
    }

    func testSeveralWordsAreHighlightedAndOverlapsMerge() {
        let normal: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.black]
        let highlight: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.red]
        func color(_ label: UILabel, _ index: Int) -> UIColor? {
            label.attributedTextValue?.attribute(.foregroundColor, at: index, effectiveRange: nil) as? UIColor
        }

        let label = UILabel()
        label.text = "red green blue"
        label.highlight(texts: ["blue", "red", "re"], normal: normal, highlight: highlight)
        XCTAssertEqual(label.attributedTextValue?.string, "red green blue")
        XCTAssertEqual(color(label, 0), .red)
        XCTAssertEqual(color(label, 4), .black)
        XCTAssertEqual(color(label, 5), .red, "the \"re\" inside \"green\"")
        XCTAssertEqual(color(label, 10), .red)

        label.text = "abcd!"
        label.highlight(texts: ["abc", "bcd"], normal: normal, highlight: highlight)
        XCTAssertEqual(label.attributedTextValue?.string, "abcd!")
        XCTAssertEqual(color(label, 3), .red)
        XCTAssertEqual(color(label, 4), .black)
    }

    func testNonMatchingOrEmptyQueryResetsToNormalAttributes() {
        let label = UILabel()
        label.text = "hello world"
        label.highlight(text: "hello", normal: [.foregroundColor: UIColor.black], highlight: [.foregroundColor: UIColor.red])
        XCTAssertEqual(label.attributedTextValue?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .red)

        // A query that no longer matches must not leave the earlier highlight on screen.
        label.highlight(text: "zzz", normal: [.foregroundColor: UIColor.black], highlight: [.foregroundColor: UIColor.red])
        XCTAssertEqual(label.attributedTextValue?.string, "hello world")
        XCTAssertEqual(label.attributedTextValue?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .black)

        label.highlight(text: "hello", normal: [.foregroundColor: UIColor.black], highlight: [.foregroundColor: UIColor.red])
        label.highlight(text: "", normal: [.foregroundColor: UIColor.black], highlight: [.foregroundColor: UIColor.red])
        XCTAssertEqual(label.attributedTextValue?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .black)
    }

    func testUILabelHighlightAppliesHighlightColorToMatches() {
        let label = UILabel()
        label.text = "hello world hello"
        label.highlight(
            text: "hello",
            normal: [.foregroundColor: UIColor.black],
            highlight: [.foregroundColor: UIColor.red]
        )

        let attributed = try? XCTUnwrap(label.attributedTextValue)
        XCTAssertEqual(attributed?.string, "hello world hello")

        // First run ("hello") should be highlighted red...
        let firstColor = attributed?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor
        XCTAssertEqual(firstColor, .red)
        // ...and the gap ("world") should stay the normal color.
        let gapColor = attributed?.attribute(.foregroundColor, at: 6, effectiveRange: nil) as? UIColor
        XCTAssertEqual(gapColor, .black)
    }

    func testUITextFieldConformsAndExposesText() {
        let field = UITextField()
        field.text = "searchable"
        XCTAssertEqual(field.textValue, "searchable")
    }
}
