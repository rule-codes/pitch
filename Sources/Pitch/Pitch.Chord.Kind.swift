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
        case .major: Spelled.major
        case .minor: Spelled.minor
        case .diminished: Spelled.diminished
        case .augmented: Spelled.augmented
        case .sixth(.major): Spelled.majorSixth
        case .sixth(.minor): Spelled.minorSixth
        case .seventh(.major): Spelled.majorSeventh
        case .seventh(.dominant): Spelled.dominantSeventh
        case .seventh(.minor): Spelled.minorSeventh
        case .seventh(.halfDiminished): Spelled.halfDiminished
        case .seventh(.diminished): Spelled.diminishedSeventh
        case .suspended(.second): Spelled.suspendedSecond
        case .suspended(.fourth): Spelled.suspendedFourth
        }
    }
}

extension Pitch.Chord.Kind {
    @usableFromInline
    static let largest: Int = allCases.reduce(0) { max($0, $1.intervals.count) }
}

extension Pitch.Chord.Kind {
    fileprivate enum Spelled {}
}

extension Pitch.Chord.Kind.Spelled {
    static let major: [Pitch.Interval] = [.init(0, 0), .init(2, 4), .init(4, 7)]
    static let minor: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(4, 7)]
    static let diminished: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(4, 6)]
    static let augmented: [Pitch.Interval] = [.init(0, 0), .init(2, 4), .init(4, 8)]
    static let majorSixth: [Pitch.Interval] = [.init(0, 0), .init(2, 4), .init(4, 7), .init(5, 9)]
    static let minorSixth: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(4, 7), .init(5, 9)]
    static let majorSeventh: [Pitch.Interval] = [.init(0, 0), .init(2, 4), .init(4, 7), .init(6, 11)]
    static let dominantSeventh: [Pitch.Interval] = [.init(0, 0), .init(2, 4), .init(4, 7), .init(6, 10)]
    static let minorSeventh: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(4, 7), .init(6, 10)]
    static let halfDiminished: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(4, 6), .init(6, 10)]
    static let diminishedSeventh: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(4, 6), .init(6, 9)]
    static let suspendedSecond: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(4, 7)]
    static let suspendedFourth: [Pitch.Interval] = [.init(0, 0), .init(3, 5), .init(4, 7)]
}
