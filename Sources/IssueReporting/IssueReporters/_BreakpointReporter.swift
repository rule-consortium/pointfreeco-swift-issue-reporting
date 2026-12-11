#if canImport(Darwin)
    import Darwin

    extension IssueReporter where Self == _BreakpointReporter {
        public static var breakpoint: Self { Self() }
    }

    @frozen public struct _BreakpointReporter: IssueReporter {
    }

    extension _BreakpointReporter {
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
            printError("\(fileID):\(line): \(message)")
            guard isDebuggerAttached else { return }
            printError(
                """

                Caught debug breakpoint. Type "continue" ("c") to resume execution.
                """
            )
            raise(SIGTRAP)
        }

        var isDebuggerAttached: Bool {
            var name: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
            var info: kinfo_proc = unsafe kinfo_proc()
            var info_size = unsafe MemoryLayout<kinfo_proc>.size

            return name.withUnsafeMutableBytes {
                unsafe $0.bindMemory(to: Int32.self).baseAddress
                    .map {
                        unsafe sysctl($0, 4, &info, &info_size, nil, 0) != -1 && info.kp_proc.p_flag & P_TRACED != 0
                    }
                    ?? false
            }
        }
    }
#endif
