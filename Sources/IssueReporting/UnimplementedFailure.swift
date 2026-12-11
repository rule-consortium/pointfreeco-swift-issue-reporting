#if hasFeature(NonisolatedNonsendingByDefault)
    public typealias _UnimplementedAsyncClosure<each Argument, Result> =
        @concurrent @Sendable (repeat each Argument) async -> sending Result
    public typealias _UnimplementedAsyncThrowingClosure<each Argument, Result> =
        @concurrent @Sendable (repeat each Argument) async throws -> sending Result
#else
    public typealias _UnimplementedAsyncClosure<each Argument, Result> =
        @Sendable (repeat each Argument) async -> sending Result
    public typealias _UnimplementedAsyncThrowingClosure<each Argument, Result> =
        @Sendable (repeat each Argument) async throws -> sending Result
#endif

#if hasFeature(NonisolatedNonsendingByDefault)
    public typealias _UnimplementedAsyncTypedThrowingClosure<
        each Argument,
        Failure: Swift.Error,
        Result
    > =
        @concurrent @Sendable (repeat each Argument) async throws(Failure) -> sending Result
#else
    public typealias _UnimplementedAsyncTypedThrowingClosure<
        each Argument,
        Failure: Swift.Error,
        Result
    > =
        @Sendable (repeat each Argument) async throws(Failure) -> sending Result
#endif

public func unimplemented<each Argument, Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    placeholder: @autoclosure @escaping @Sendable () -> sending Result = (),
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> @Sendable (repeat each Argument) -> sending Result {
    return { (argument: repeat each Argument) in
        _fail(
            description(),
            (repeat each argument),
            fileID: fileID,
            filePath: filePath,
            function: function,
            line: line,
            column: column
        )
        return placeholder()
    }
}

public func unimplemented<each Argument, Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> @Sendable (repeat each Argument) throws -> sending Result {
    return { (argument: repeat each Argument) in
        let description = description()
        _fail(
            description,
            (repeat each argument),
            fileID: fileID,
            filePath: filePath,
            function: function,
            line: line,
            column: column
        )
        throw UnimplementedFailure(description: description)
    }
}

public func unimplemented<each Argument, Failure: Swift.Error, Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    throwing failure: @autoclosure @escaping @Sendable () -> Failure,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> @Sendable (repeat each Argument) throws(Failure) -> sending Result {
    return { (argument: repeat each Argument) throws(Failure) in
        let description = description()
        _fail(
            description,
            (repeat each argument),
            fileID: fileID,
            filePath: filePath,
            function: function,
            line: line,
            column: column
        )
        throw failure()
    }
}

public func unimplemented<each Argument, Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    placeholder: @autoclosure @escaping @Sendable () -> sending Result = (),
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> _UnimplementedAsyncClosure<repeat each Argument, Result> {
    return { (argument: repeat each Argument) in
        _fail(
            description(),
            (repeat each argument),
            fileID: fileID,
            filePath: filePath,
            function: function,
            line: line,
            column: column
        )
        return placeholder()
    }
}

public func unimplemented<each Argument, Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> _UnimplementedAsyncThrowingClosure<repeat each Argument, Result> {
    return { (argument: repeat each Argument) in
        let description = description()
        _fail(
            description,
            (repeat each argument),
            fileID: fileID,
            filePath: filePath,
            function: function,
            line: line,
            column: column
        )
        throw UnimplementedFailure(description: description)
    }
}

public func unimplemented<each Argument, Failure: Swift.Error, Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    throwing failure: @autoclosure @escaping @Sendable () -> Failure,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> _UnimplementedAsyncTypedThrowingClosure<repeat each Argument, Failure, Result> {
    return { (argument: repeat each Argument) async throws(Failure) in
        let description = description()
        _fail(
            description,
            (repeat each argument),
            fileID: fileID,
            filePath: filePath,
            function: function,
            line: line,
            column: column
        )
        throw failure()
    }
}

@_disfavoredOverload
public func unimplemented<Result>(
    _ description: @autoclosure @escaping @Sendable () -> String = "",
    placeholder: @autoclosure @escaping @Sendable () -> sending Result = (),
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    function: StaticString = #function,
    line: UInt = #line,
    column: UInt = #column
) -> Result {
    _fail(
        description(),
        nil,
        fileID: fileID,
        filePath: filePath,
        function: function,
        line: line,
        column: column
    )
    return placeholder()
}

@frozen public struct UnimplementedFailure: Swift.Error {
    public let description: String

    public init(description: String) {
        self.description = description
    }
}

package func _fail(
    _ description: String,
    _ parameters: Any?,
    fileID: StaticString,
    filePath: StaticString,
    function: StaticString,
    line: UInt,
    column: UInt
) {
    var debugDescription = """
         …

          Defined in '\(function)' at:
            \(fileID):\(line)
        """
    if let parameters {
        var parametersDescription = ""
        debugPrint(parameters, terminator: "", to: &parametersDescription)
        debugDescription.append(
            """


              Invoked with:
                \(parametersDescription)
            """
        )
    }
    reportIssue(
        """
        Unimplemented\(description.isEmpty ? "" : ": \(description)")\(debugDescription)
        """,
        fileID: fileID,
        filePath: filePath,
        line: line,
        column: column
    )
}
