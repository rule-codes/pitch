extension Pitch {
    public struct Class: Hashable, Sendable {
        public let semitones: Int

        @inlinable
        public init(_ semitones: some BinaryInteger) {
            let remainder = Int(semitones % 12)
            self.semitones = remainder < 0 ? remainder + 12 : remainder
        }
    }
}

extension Pitch.Class {
    @inlinable
    public static var c: Self { Self(0) }
    @inlinable
    public static var d: Self { Self(2) }
    @inlinable
    public static var e: Self { Self(4) }
    @inlinable
    public static var f: Self { Self(5) }
    @inlinable
    public static var g: Self { Self(7) }
    @inlinable
    public static var a: Self { Self(9) }
    @inlinable
    public static var b: Self { Self(11) }

    @inlinable
    public var sharp: Self { transposed(by: 1) }

    @inlinable
    public func transposed(by semitones: some BinaryInteger) -> Self {
        Self(self.semitones + Int(semitones % 12))
    }
}

extension Pitch.Class: Comparable {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.semitones < rhs.semitones }
}

extension Pitch.Class: CaseIterable {
    public static let allCases: [Self] = (0..<12).map(Self.init)
}
