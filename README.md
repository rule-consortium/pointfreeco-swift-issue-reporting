# pointfreeco-swift-issue-reporting

The API of Point-Free's [swift-issue-reporting](https://github.com/pointfreeco/swift-issue-reporting) 2.1.2, over rule.codes. This package and the rule.codes packages it links are under AGPL 3.0 only (`LICENSE.md`); a commercial licence is sold at https://rule.codes.

Code that is written against Point-Free's library builds against this one by changing the package it names. The modules are still `IssueReporting` and `IssueReportingTestSupport`, and Point-Free's own tests pass against it.

| Point-Free's name | What gives it here |
|---|---|
| `IssueReportingTestSupport`: recording an issue in Swift Testing (what `reportIssue` does in a Swift test) | `Test.Apple.Recorder` of rule.codes' [test](https://github.com/rule-codes/test) |
| Finding the test frameworks' functions at run time, on Apple platforms | `Loader.Symbol.lookup` of rule.codes' [kernel](https://github.com/rule-codes/kernel) |
| `reportIssue`, `withErrorReporting`, `withIssueContext`, `withExpectedIssue`, `unimplemented`, `IssueReporter` and its reporters, `TestContext` | Point-Free's code: rule.codes has no runtime issue reporting outside tests |
| Recording an error in Swift Testing, and everything in XCTest | Point-Free's code |
| Finding the test frameworks' functions on Linux, Android and Windows | Point-Free's code: rule.codes' loader does not open a library by name on every platform |

```swift
.package(url: "https://github.com/rule-forks/pointfreeco-swift-issue-reporting", branch: "main")

.product(name: "IssueReporting", package: "pointfreeco-swift-issue-reporting")
```

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## What differs from Point-Free's package

`IssueReportingTestSupport` is a static library here; Point-Free's is a dynamic one. With a dynamic one, SwiftPM's default build system builds the rule.codes packages beneath it as dynamic libraries too, and those do not link ([rule-codes/toolchain-issues#98](https://github.com/rule-codes/toolchain-issues/issues/98)). It becomes dynamic again when that is fixed.

## License

The names, documentation and the code marked above as Point-Free's are Point-Free's, under the MIT licence in `LICENSE`. This package's own code is under AGPL 3.0 only, in `LICENSE.md`.
