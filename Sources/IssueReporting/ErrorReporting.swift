@_transparent
public func withErrorReporting<R>(
    _ message: @autoclosure () -> String? = nil,
    to reporters: [any IssueReporter]? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column,
    catching body: () throws -> R
) -> R? {
    guard let reporters else {
        do {
            return try body()
        } catch is CancellationError {
        } catch {
            reportIssue(
                error,
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
        return nil
    }
    return withIssueReporters(reporters) {
        do {
            return try body()
        } catch is CancellationError {
        } catch {
            reportIssue(
                error,
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
        return nil
    }
}

@_transparent
public func withErrorReporting<R>(
    _ message: @autoclosure () -> String? = nil,
    to reporters: [any IssueReporter]? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column,
    catching body: () throws -> R?
) -> R? {
    (withErrorReporting(
        message(),
        to: reporters,
        fileID: fileID,
        filePath: filePath,
        line: line,
        column: column,
        catching: body
    ) as R??).flatMap { $0 }
}

@_transparent
public func withErrorReporting<R>(
    _ message: @autoclosure () -> String? = nil,
    to reporters: [any IssueReporter]? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column,
    catching body: () async throws -> sending R
) async -> R? {
    guard let reporters else {
        do {
            return try await body()
        } catch is CancellationError {
        } catch {
            reportIssue(
                error,
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
        return nil
    }
    return await withIssueReporters(reporters) {
        do {
            return try await body()
        } catch is CancellationError {
        } catch {
            reportIssue(
                error,
                message(),
                fileID: fileID,
                filePath: filePath,
                line: line,
                column: column
            )
        }
        return nil
    }
}

@_transparent
public func withErrorReporting<R>(
    _ message: @autoclosure () -> String? = nil,
    to reporters: [any IssueReporter]? = nil,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column,
    catching body: () async throws -> sending R?
) async -> R? {
    (await withErrorReporting(
        message(),
        to: reporters,
        fileID: fileID,
        filePath: filePath,
        line: line,
        column: column,
        catching: body
    ) as R??).flatMap { $0 }
}
