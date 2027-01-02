extension Pitch {
    public struct Class: Hashable, Sendable {
        public let semitones: Int

        @usableFromInline
        init(within semitones: Int) {
            self.semitones = semitones
        }
    }
}

extension Pitch.Class {
    @inlinable
    public init(_ semitones: Integer) {
        self = Self.allCases.round(to: semitones).element
    }

    @inlinable
    public static var c: Self { Self(within: 0) }
    @inlinable
    public static var d: Self { Self(within: 2) }
    @inlinable
    public static var e: Self { Self(within: 4) }
    @inlinable
    public static var f: Self { Self(within: 5) }
    @inlinable
    public static var g: Self { Self(within: 7) }
    @inlinable
    public static var a: Self { Self(within: 9) }
    @inlinable
    public static var b: Self { Self(within: 11) }

    @inlinable
    public var sharp: Self { transposed(by: .one) }

    @inlinable
    public var flat: Self { transposed(by: -.one) }

    @inlinable
    public func transposed(by semitones: Integer) -> Self {
        Self(Integer(self.semitones) + semitones)
    }
}

extension Pitch.Class: Comparable {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.semitones < rhs.semitones }
}

extension Pitch.Class: CaseIterable {
    public static let allCases: [Self] = (0..<12).map(Self.init(within:))
}
