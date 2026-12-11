#if os(WASI)
    public let isTesting = false
#else
    import Foundation

    public let isTesting = ProcessInfo.processInfo.isTesting

    extension ProcessInfo {
        fileprivate var isTesting: Bool {
            if environment.keys.contains("XCTestBundlePath") { return true }
            if environment.keys.contains("XCTestBundleInjectPath") { return true }
            if environment.keys.contains("XCTestConfigurationFilePath") { return true }
            if environment.keys.contains("XCTestSessionIdentifier") { return true }
            if environment.keys.contains("BAZEL_TEST") { return true }

            return arguments.contains { argument in
                let path = URL(fileURLWithPath: argument)
                return path.lastPathComponent == "swiftpm-testing-helper"
                    || path.lastPathComponent.hasSuffix("-test-runner")
                    || argument == "--testing-library"
                    || path.lastPathComponent == "xctest"
                    || path.pathExtension == "xctest"
            }
        }
    }
#endif
