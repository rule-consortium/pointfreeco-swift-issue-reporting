#if canImport(os)
    public import Foundation
    public import os
#else
    import Foundation
#endif

extension IssueReporter where Self == _DefaultReporter {
    #if canImport(Darwin)
        @_transparent
    #endif
    public static var `default`: Self { Self() }
}

// SAFETY: `dso` is the address of a loaded image, which stays loaded for the life of the process.
@safe
public struct _DefaultReporter: IssueReporter {
    #if canImport(os)
        @usableFromInline let _dso: UncheckedSendable<UnsafeRawPointer>

        @usableFromInline var dso: UnsafeRawPointer {
            unsafe _dso.wrappedValue
        }

        init(dso: UnsafeRawPointer) {
            unsafe self._dso = UncheckedSendable(wrappedValue: dso)
        }

        @usableFromInline
        init() {
            let count = _dyld_image_count()
            for i in 0..<count {
                if let name = unsafe _dyld_get_image_name(i) {
                    let swiftString = unsafe String(cString: name)
                    if swiftString.hasSuffix("/SwiftUI") {
                        if let header = unsafe _dyld_get_image_header(i) {
                            unsafe self.init(dso: UnsafeRawPointer(header))
                            return
                        }
                    }
                }
            }
            unsafe self.init(dso: #dsohandle)
        }
    #endif
}

extension _DefaultReporter {

    @_transparent
    public func reportIssue(
        _ message: @autoclosure () -> String?,
        severity: IssueSeverity,
        fileID: StaticString,
        filePath: StaticString,
        line: UInt,
        column: UInt
    ) {
        guard !isTesting else {
            let message = message()
            #if compiler(>=6.3)
                switch TestContext.current {
                case .swiftTesting, nil:
                    _recordIssue(
                        message: message,
                        severity: severity,
                        fileID: "\(fileID)",
                        filePath: "\(filePath)",
                        line: Int(line),
                        column: Int(column)
                    )

                case .xcTest:
                    _XCTFail(
                        message.withAppHostWarningIfNeeded() ?? "",
                        file: filePath,
                        line: line
                    )
                }
            #else
                _recordIssue(
                    message: message,
                    severity: severity,
                    fileID: "\(fileID)",
                    filePath: "\(filePath)",
                    line: Int(line),
                    column: Int(column)
                )
                _XCTFail(
                    message.withAppHostWarningIfNeeded() ?? "",
                    file: filePath,
                    line: line
                )
            #endif
            return
        }
        runtimeWarn(message(), fileID: fileID, line: line)
    }

    @_transparent
    public func reportIssue(
        _ error: any Swift.Error,
        _ message: @autoclosure () -> String?,
        fileID: StaticString,
        filePath: StaticString,
        line: UInt,
        column: UInt
    ) {
        guard !isTesting else {
            let message = message()
            #if compiler(>=6.3)
                switch TestContext.current {
                case .swiftTesting, nil:
                    _recordError(
                        error: error,
                        message: message,
                        fileID: "\(fileID)",
                        filePath: "\(filePath)",
                        line: Int(line),
                        column: Int(column)
                    )

                case .xcTest:
                    _XCTFail(
                        "Caught error: \(error)\(message.map { ": \($0)" } ?? "")".withAppHostWarningIfNeeded(),
                        file: filePath,
                        line: line
                    )
                }
            #else
                _recordError(
                    error: error,
                    message: message,
                    fileID: "\(fileID)",
                    filePath: "\(filePath)",
                    line: Int(line),
                    column: Int(column)
                )
                _XCTFail(
                    "Caught error: \(error)\(message.map { ": \($0)" } ?? "")".withAppHostWarningIfNeeded(),
                    file: filePath,
                    line: line
                )
            #endif
            return
        }
        runtimeWarn(
            "Caught error: \(error)\(message().map { ": \($0)" } ?? "")",
            fileID: fileID,
            line: line
        )
    }

    public func expectIssue(
        _ message: @autoclosure () -> String?,
        fileID: StaticString,
        filePath: StaticString,
        line: UInt,
        column: UInt
    ) {
        #if canImport(os)
            let moduleName = String(
                Substring("\(fileID)".utf8.prefix(while: { $0 != UTF8.CodeUnit(ascii: "/") }))
            )
            var message = message() ?? ""
            if message.isEmpty {
                message = "Issue expected"
            }
            unsafe os_log(
                .info,
                log: OSLog(subsystem: "co.pointfree.expected-issues", category: moduleName),
                "%@",
                "\(isTesting ? "\(fileID):\(line): " : "")\(message)"
            )
        #else
            print("\(fileID):\(line): \(message() ?? "")")
        #endif
    }

    @_transparent
    @inlinable
    func runtimeWarn(
        _ message: @autoclosure () -> String?,
        fileID: StaticString,
        line: UInt
    ) {
        var message = message() ?? ""
        if message.isEmpty {
            message = "Issue reported"
        }
        #if canImport(os)
            guard ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1"
            else {
                print("🟣 \(fileID):\(line): \(message)")
                return
            }
            let moduleName = String(
                Substring("\(fileID)".utf8.prefix(while: { $0 != UTF8.CodeUnit(ascii: "/") }))
            )
            unsafe os_log(
                .fault,
                dso: dso,
                log: OSLog(subsystem: "com.apple.runtime-issues", category: moduleName),
                "%@",
                "\(isTesting ? "\(fileID):\(line): " : "")\(message)"
            )
        #else
            printError("\(fileID):\(line): \(message)")
        #endif
    }
}
