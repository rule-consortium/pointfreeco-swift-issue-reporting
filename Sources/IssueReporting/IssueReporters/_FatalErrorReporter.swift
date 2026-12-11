extension IssueReporter where Self == _FatalErrorReporter {
    public static var fatalError: Self { Self() }
}

@frozen public struct _FatalErrorReporter: IssueReporter {
}

extension _FatalErrorReporter {
    public func reportIssue(
        _ message: @autoclosure () -> String?,
        severity: IssueSeverity,
        fileID: StaticString,
        filePath: StaticString,
        line: UInt,
        column: UInt
    ) {
        var message = message() ?? ""
        if message.isEmpty {
            message = "Issue reported"
        }
        Swift.fatalError(message, file: filePath, line: line)
    }
}
