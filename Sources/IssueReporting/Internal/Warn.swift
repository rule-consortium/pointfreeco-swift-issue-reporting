#if os(Linux) || os(Android)
    @unsafe @preconcurrency import Foundation
#else
    import Foundation
#endif

#if canImport(WinSDK)
    import WinSDK
#endif

@usableFromInline
func printError(_ message: String) {
    unsafe fputs("\(message)\n", stderr)
}
