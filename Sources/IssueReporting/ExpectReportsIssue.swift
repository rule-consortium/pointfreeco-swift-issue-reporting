@_transparent
public func expectReportsIssue(
    _ message: @autoclosure () -> String? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column,
    _ body: () throws -> Void,
    matching issueMatcher: (_ issue: ReportedIssue) -> Bool
) rethrows {
    let issueReporter = ExpectationIssueReporter()
    try withIssueReporters([issueReporter], operation: body)
    let issues = issueReporter.issues.withLock({ $0 })
    guard !issues.isEmpty else {
        let message = message() ?? ""
        reportIssue(
            "Expected issue to be reported\(message.isEmpty ? "" : ": \(message)")",
            fileID: fileID,
            filePath: filePath,
            line: line,
            column: column
        )
        return
    }
    for issue in issues {
        guard issueMatcher(issue) else {
            reportIssue(
                "Issue does not match: \(issue.description)",
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
            continue
        }
    }
}

@_transparent
public func expectReportsIssue(
    _ message: @autoclosure () -> String? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column,
    _ body: () async throws -> Void,
    matching issueMatcher: (_ issue: ReportedIssue) -> Bool
) async rethrows {
    let issueReporter = ExpectationIssueReporter()
    try await withIssueReporters([issueReporter], operation: body)
    let issues = issueReporter.issues.withLock({ $0 })
    guard !issues.isEmpty else {
        let message = message() ?? ""
        reportIssue(
            "Expected issue to be reported\(message.isEmpty ? "" : ": \(message)")",
            fileID: fileID,
            filePath: filePath,
            line: line,
            column: column
        )
        return
    }
    for issue in issues {
        guard issueMatcher(issue) else {
            reportIssue(
                "Issue does not match: ...\n\n\(issue.description))",
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
            continue
        }
    }
}

@frozen public struct ReportedIssue: Sendable {
    public var description: String

    public var error: (any Swift.Error)?

    public var severity: IssueSeverity

    public var fileID: StaticString

    public var filePath: StaticString

    public var line: UInt

    public var column: UInt
}

@usableFromInline final class ExpectationIssueReporter: IssueReporter {
    @usableFromInline let issues = LockIsolated<[ReportedIssue]>([])
    @usableFromInline init() {}
}

extension ExpectationIssueReporter {
    @usableFromInline func reportIssue(
        _ message: @autoclosure () -> String?,
        severity: IssueSeverity,
        fileID: StaticString,
        filePath: StaticString,
        line: UInt,
        column: UInt
    ) {
        let message = message() ?? ""
        issues.withLock {
            $0.append(
                ReportedIssue(
                    description: "Issue reported\(message.isEmpty ? "" : ": \(message)")",
                    severity: severity,
                    fileID: fileID,
                    filePath: filePath,
                    line: line,
                    column: column
                )
            )
        }
    }
}
