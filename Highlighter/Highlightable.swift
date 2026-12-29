//
//  Highlightable.swift
//  Highlighter
//
//  Created by Ian Keen on 2017-05-16.
//  Copyright © 2017 SeungyounYi. All rights reserved.
//

import Foundation

@MainActor
public protocol Highlightable: AnyObject {
    var textValue: String? { get }
    var attributedTextValue: NSAttributedString? { get set }

    func highlight(text: String, normal normalAttributes: [NSAttributedString.Key : Any]?, highlight highlightAttributes: [NSAttributedString.Key : Any]?)
    func highlight(texts: [String], normal normalAttributes: [NSAttributedString.Key : Any]?, highlight highlightAttributes: [NSAttributedString.Key : Any]?)
}

extension Highlightable {
    public func highlight(text: String, normal normalAttributes: [NSAttributedString.Key : Any]?, highlight highlightAttributes: [NSAttributedString.Key : Any]?) {
        highlight(texts: [text], normal: normalAttributes, highlight: highlightAttributes)
    }

    /// Highlights every occurrence of every word. Matches that overlap or touch become one highlighted run.
    public func highlight(texts: [String], normal normalAttributes: [NSAttributedString.Key : Any]?, highlight highlightAttributes: [NSAttributedString.Key : Any]?) {
        guard let inputText = self.textValue else { return }

        var highlightRanges: [Range<String.Index>] = []
        for range in texts.flatMap({ inputText.ranges(of: $0) }).sorted(by: { $0.lowerBound < $1.lowerBound }) {
            if let last = highlightRanges.last, range.lowerBound <= last.upperBound {
                highlightRanges[highlightRanges.count - 1] = last.lowerBound..<max(last.upperBound, range.upperBound)
            } else {
                highlightRanges.append(range)
            }
        }

        guard !highlightRanges.isEmpty else {
            // Nothing matches (or the query is empty): show the text with the normal attributes
            // instead of leaving the previous query's highlight on screen.
            self.attributedTextValue = NSAttributedString(string: inputText, attributes: normalAttributes)
            return
        }

        self.attributedTextValue = NSAttributedString.highlight(
            ranges: highlightRanges,
            at: texts.joined(separator: " "),
            in: inputText,
            normal: normalAttributes,
            highlight: highlightAttributes
        )
    }
}
