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
        switch self {
        case .ionian: Spelled.ionian
        case .dorian: Spelled.dorian
        case .phrygian: Spelled.phrygian
        case .lydian: Spelled.lydian
        case .mixolydian: Spelled.mixolydian
        case .aeolian: Spelled.aeolian
        case .locrian: Spelled.locrian
        case .minor(.harmonic): Spelled.harmonicMinor
        case .minor(.melodic): Spelled.melodicMinor
        case .pentatonic(.major): Spelled.majorPentatonic
        case .pentatonic(.minor): Spelled.minorPentatonic
        case .blues: Spelled.blues
        case .whole: Spelled.whole
        case .chromatic: Spelled.chromatic
        }
    }
}

extension Pitch.Scale.Kind {
    fileprivate enum Spelled {}
}

extension Pitch.Scale.Kind.Spelled {
    static let ionian: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 11)]
    static let dorian: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 10)]
    static let phrygian: [Pitch.Interval] = [.init(0, 0), .init(1, 1), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 8), .init(6, 10)]
    static let lydian: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 6), .init(4, 7), .init(5, 9), .init(6, 11)]
    static let mixolydian: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 10)]
    static let aeolian: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 8), .init(6, 10)]
    static let locrian: [Pitch.Interval] = [.init(0, 0), .init(1, 1), .init(2, 3), .init(3, 5), .init(4, 6), .init(5, 8), .init(6, 10)]
    static let harmonicMinor: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 8), .init(6, 11)]
    static let melodicMinor: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 11)]
    static let majorPentatonic: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 4), .init(4, 7), .init(5, 9)]
    static let minorPentatonic: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(3, 5), .init(4, 7), .init(6, 10)]
    static let blues: [Pitch.Interval] = [.init(0, 0), .init(2, 3), .init(3, 5), .init(4, 6), .init(4, 7), .init(6, 10)]
    static let whole: [Pitch.Interval] = [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 6), .init(4, 8), .init(5, 10)]
    static let chromatic: [Pitch.Interval] = [
        .init(0, 0), .init(0, 1), .init(1, 2), .init(1, 3), .init(2, 4), .init(3, 5), .init(3, 6), .init(4, 7), .init(4, 8), .init(5, 9), .init(5, 10), .init(6, 11),
    ]
}
