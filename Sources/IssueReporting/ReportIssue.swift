@_transparent
public func reportIssue(
    _ message: @autoclosure () -> String? = nil,
    severity: IssueSeverity = .error,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column
) {
    guard !IssueReporters.current.isEmpty else { return }
    let (fileID, filePath, line, column) = (
        IssueContext.current?.fileID ?? fileID,
        IssueContext.current?.filePath ?? filePath,
        IssueContext.current?.line ?? line,
        IssueContext.current?.column ?? column
    )
    if let observer = FailureObserver.current {
        observer.withLock { $0 += 1 }
        for reporter in IssueReporters.current {
            reporter.expectIssue(
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
    } else {
        for reporter in IssueReporters.current {
            reporter.reportIssue(
                message(),
                severity: severity,
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
    }
}

@_transparent
public func reportIssue(
    _ error: any Swift.Error,
    _ message: @autoclosure () -> String? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column
) {
    guard !IssueReporters.current.isEmpty else { return }
    let (fileID, filePath, line, column) = (
        IssueContext.current?.fileID ?? fileID,
        IssueContext.current?.filePath ?? filePath,
        IssueContext.current?.line ?? line,
        IssueContext.current?.column ?? column
    )
    if let observer = FailureObserver.current {
        observer.withLock { $0 += 1 }
        for reporter in IssueReporters.current {
            reporter.expectIssue(
                error,
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
    } else {
        for reporter in IssueReporters.current {
            reporter.reportIssue(
                error,
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
    }
}
