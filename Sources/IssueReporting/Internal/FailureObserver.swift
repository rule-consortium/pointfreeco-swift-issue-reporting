import Foundation

@usableFromInline
final class FailureObserver: @unchecked Sendable {

    private let lock = NSRecursiveLock()
    private var count = 0

    @usableFromInline
    init(count: Int = 0) {
        self.count = count
    }
}

extension FailureObserver {
    @TaskLocal public static var current: FailureObserver?

    @usableFromInline
    func withLock<R>(_ body: (inout Int) -> R) -> R {
        lock.lock()
        defer { lock.unlock() }
        return body(&count)
    }
}
