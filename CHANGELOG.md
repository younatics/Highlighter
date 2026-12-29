# Updates
## [v2.2.0](https://github.com/younatics/Highlighter/releases/tag/2.2.0)
* Add `highlight(texts:normal:highlight:)` on `Highlightable` and on containers: every occurrence of every word is highlighted, and matches that overlap become one run (#8)
* CocoaPods packaging is removed; install with Swift Package Manager (2.1.1 is the last version on CocoaPods trunk)

## [v2.1.2](https://github.com/younatics/Highlighter/releases/tag/2.1.2)
* Fix text with several matches showing the wrong occurrence: each match now keeps its own casing and position (#13, #14)

## [v2.1.1](https://github.com/younatics/Highlighter/releases/tag/2.1.1)
* A query that matches nothing (or an empty query) now resets the text to the normal attributes instead of leaving the previous highlight on screen

## [v2.1.0](https://github.com/younatics/Highlighter/releases/tag/2.1.0)
* Raise the minimum deployment target to iOS 15.0 (Xcode 26/27 no longer build for iOS 13/14)

## [v2.0.0](https://github.com/younatics/Highlighter/releases/tag/2.0.0)
* Update to Swift 6 and iOS 13
* Fix Swift Package Manager support
* Add unit tests

## [v1.4.0](https://github.com/younatics/Highlighter/releases/tag/1.4.0)
* Update to Swift 5

## [v1.3.0](https://github.com/younatics/Highlighter/releases/tag/1.3.0)
* Update to Swift 4.2

## [v1.2.0](https://github.com/younatics/Highlighter/releases/tag/1.2.0)
* Update to Swift 4

## [v1.1.0](https://github.com/younatics/Highlighter/releases/tag/1.1.0)
* Add normal attribute

## [v1.0.0](https://github.com/younatics/Highlighter/releases/tag/1.0.0)
* Published
