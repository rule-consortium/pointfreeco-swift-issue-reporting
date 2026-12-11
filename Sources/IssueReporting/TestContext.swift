@frozen public enum TestContext: Equatable, Sendable {
    case swiftTesting(Testing?)

    case xcTest

    public static var current: Self? {
        guard isTesting else { return nil }
        guard let currentTest = _currentTest() else {
            return .xcTest
        }
        return .swiftTesting(Testing(id: currentTest.id, traits: currentTest.traits))
    }

    public var isSwiftTesting: Bool {
        guard case .swiftTesting = self
        else { return false }
        return true
    }

    @frozen public struct Testing: Equatable, Sendable {
        public let test: Test

        @frozen public struct Test: Equatable, Hashable, Identifiable, Sendable {
            public let id: ID
            public let traits: [any Sendable]

            @frozen public struct ID: Equatable, Hashable, @unchecked Sendable {
                public let rawValue: AnyHashable
            }

            public static func == (lhs: Self, rhs: Self) -> Bool {
                lhs.id == rhs.id
            }

            public func hash(into hasher: inout Hasher) {
                hasher.combine(id)
            }
        }
    }
}

extension TestContext.Testing {
    fileprivate init(id: AnyHashable, traits: [any Sendable]) {
        self.init(test: Test(id: Test.ID(rawValue: id), traits: traits))
    }
}
