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
        let above: [(steps: Int, semitones: Int)] =
            switch self {
            case .major: [(2, 4), (4, 7)]
            case .minor: [(2, 3), (4, 7)]
            case .diminished: [(2, 3), (4, 6)]
            case .augmented: [(2, 4), (4, 8)]
            case .sixth(.major): [(2, 4), (4, 7), (5, 9)]
            case .sixth(.minor): [(2, 3), (4, 7), (5, 9)]
            case .seventh(.major): [(2, 4), (4, 7), (6, 11)]
            case .seventh(.dominant): [(2, 4), (4, 7), (6, 10)]
            case .seventh(.minor): [(2, 3), (4, 7), (6, 10)]
            case .seventh(.half): [(2, 3), (4, 6), (6, 10)]
            case .seventh(.diminished): [(2, 3), (4, 6), (6, 9)]
            case .suspended(.second): [(1, 2), (4, 7)]
            case .suspended(.fourth): [(3, 5), (4, 7)]
            }
        return ([(0, 0)] + above).map { Pitch.Interval(steps: $0.steps, semitones: $0.semitones) }
    }
}
