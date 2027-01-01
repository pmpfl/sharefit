# Contributing

Bug reports with your Mac model and macOS version are very useful, because I can only test on a few machines.

To change the code you need Xcode, and for the checks:

    brew install swiftlint shellcheck gitleaks actionlint zizmor
    scripts/check.sh

The same checks run on every pull request. They cannot test real displays, so also run `swift run sharefit test`
if you change `Displays.swift`, `Support.swift` or the Objective-C wrapper.

- `Sources/SharefitCore`: the decisions, with no side effects. New behaviour goes here, with unit tests.
- `Sources/sharefit`: displays, processes and files.
- `Sources/VirtualDisplay`: wrapper for Apple's private classes.

To add a MacBook, put its default "looks like" size in `ScreenSize.swift`.

To release: change `version` in `main.swift`, merge it, then push a tag with the same number, such as `v0.2.0`.
