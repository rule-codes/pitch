extension Pitch.Chord {
    public enum Kind: Hashable, Sendable {
        case major
        case minor
        case diminished
        case augmented
        case sixth(Sixth)
        case seventh(Seventh)
        case suspended(Suspension)
    }
}

extension Pitch.Chord.Kind: CaseIterable {
    public static let allCases: [Self] =
        [.major, .minor, .diminished, .augmented]
        + Sixth.allCases.map(Self.sixth)
        + Seventh.allCases.map(Self.seventh)
        + Suspension.allCases.map(Self.suspended)

    public var intervals: [Pitch.Interval] {
        switch self {
        case .major: [.init(0, 0), .init(2, 4), .init(4, 7)]
        case .minor: [.init(0, 0), .init(2, 3), .init(4, 7)]
        case .diminished: [.init(0, 0), .init(2, 3), .init(4, 6)]
        case .augmented: [.init(0, 0), .init(2, 4), .init(4, 8)]
        case .sixth(.major): [.init(0, 0), .init(2, 4), .init(4, 7), .init(5, 9)]
        case .sixth(.minor): [.init(0, 0), .init(2, 3), .init(4, 7), .init(5, 9)]
        case .seventh(.major): [.init(0, 0), .init(2, 4), .init(4, 7), .init(6, 11)]
        case .seventh(.dominant): [.init(0, 0), .init(2, 4), .init(4, 7), .init(6, 10)]
        case .seventh(.minor): [.init(0, 0), .init(2, 3), .init(4, 7), .init(6, 10)]
        case .seventh(.half): [.init(0, 0), .init(2, 3), .init(4, 6), .init(6, 10)]
        case .seventh(.diminished): [.init(0, 0), .init(2, 3), .init(4, 6), .init(6, 9)]
        case .suspended(.second): [.init(0, 0), .init(1, 2), .init(4, 7)]
        case .suspended(.fourth): [.init(0, 0), .init(3, 5), .init(4, 7)]
        }
    }
}
