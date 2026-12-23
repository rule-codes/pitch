extension Pitch.Scale {
    public enum Kind: Hashable, Sendable {
        case ionian
        case dorian
        case phrygian
        case lydian
        case mixolydian
        case aeolian
        case locrian
        case minor(Minor)
        case pentatonic(Pentatonic)
        case blues
        case whole
        case chromatic
    }
}

extension Pitch.Scale.Kind: CaseIterable {
    public static let allCases: [Self] =
        [.ionian, .dorian, .phrygian, .lydian, .mixolydian, .aeolian, .locrian]
        + Minor.allCases.map(Self.minor)
        + Pentatonic.allCases.map(Self.pentatonic)
        + [.blues, .whole, .chromatic]

    public var intervals: [Pitch.Interval] {
        let above: [(steps: Int, semitones: Int)] =
            switch self {
            case .ionian: [(1, 2), (2, 4), (3, 5), (4, 7), (5, 9), (6, 11)]
            case .dorian: [(1, 2), (2, 3), (3, 5), (4, 7), (5, 9), (6, 10)]
            case .phrygian: [(1, 1), (2, 3), (3, 5), (4, 7), (5, 8), (6, 10)]
            case .lydian: [(1, 2), (2, 4), (3, 6), (4, 7), (5, 9), (6, 11)]
            case .mixolydian: [(1, 2), (2, 4), (3, 5), (4, 7), (5, 9), (6, 10)]
            case .aeolian: [(1, 2), (2, 3), (3, 5), (4, 7), (5, 8), (6, 10)]
            case .locrian: [(1, 1), (2, 3), (3, 5), (4, 6), (5, 8), (6, 10)]
            case .minor(.harmonic): [(1, 2), (2, 3), (3, 5), (4, 7), (5, 8), (6, 11)]
            case .minor(.melodic): [(1, 2), (2, 3), (3, 5), (4, 7), (5, 9), (6, 11)]
            case .pentatonic(.major): [(1, 2), (2, 4), (4, 7), (5, 9)]
            case .pentatonic(.minor): [(2, 3), (3, 5), (4, 7), (6, 10)]
            case .blues: [(2, 3), (3, 5), (4, 6), (4, 7), (6, 10)]
            case .whole: [(1, 2), (2, 4), (3, 6), (4, 8), (5, 10)]

            case .chromatic:
                [(0, 1), (1, 2), (1, 3), (2, 4), (3, 5), (3, 6), (4, 7), (4, 8), (5, 9), (5, 10), (6, 11)]
            }
        return ([(0, 0)] + above).map { Pitch.Interval(steps: $0.steps, semitones: $0.semitones) }
    }
}
