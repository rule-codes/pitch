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
    public static let c = Self(0)
    public static let d = Self(2)
    public static let e = Self(4)
    public static let f = Self(5)
    public static let g = Self(7)
    public static let a = Self(9)
    public static let b = Self(11)

    @inlinable
    public var sharp: Self { transposed(by: 1) }

    @available(*, deprecated, renamed: "c.sharp")
    public static var cSharp: Self { c.sharp }
    @available(*, deprecated, renamed: "d.sharp")
    public static var dSharp: Self { d.sharp }
    @available(*, deprecated, renamed: "f.sharp")
    public static var fSharp: Self { f.sharp }
    @available(*, deprecated, renamed: "g.sharp")
    public static var gSharp: Self { g.sharp }
    @available(*, deprecated, renamed: "a.sharp")
    public static var aSharp: Self { a.sharp }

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
