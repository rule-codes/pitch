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
        case .ionian: [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 11)]
        case .dorian: [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 10)]
        case .phrygian: [.init(0, 0), .init(1, 1), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 8), .init(6, 10)]
        case .lydian: [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 6), .init(4, 7), .init(5, 9), .init(6, 11)]
        case .mixolydian: [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 10)]
        case .aeolian: [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 8), .init(6, 10)]
        case .locrian: [.init(0, 0), .init(1, 1), .init(2, 3), .init(3, 5), .init(4, 6), .init(5, 8), .init(6, 10)]
        case .minor(.harmonic): [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 8), .init(6, 11)]
        case .minor(.melodic): [.init(0, 0), .init(1, 2), .init(2, 3), .init(3, 5), .init(4, 7), .init(5, 9), .init(6, 11)]
        case .pentatonic(.major): [.init(0, 0), .init(1, 2), .init(2, 4), .init(4, 7), .init(5, 9)]
        case .pentatonic(.minor): [.init(0, 0), .init(2, 3), .init(3, 5), .init(4, 7), .init(6, 10)]
        case .blues: [.init(0, 0), .init(2, 3), .init(3, 5), .init(4, 6), .init(4, 7), .init(6, 10)]
        case .whole: [.init(0, 0), .init(1, 2), .init(2, 4), .init(3, 6), .init(4, 8), .init(5, 10)]
        case .chromatic: [.init(0, 0), .init(0, 1), .init(1, 2), .init(1, 3), .init(2, 4), .init(3, 5), .init(3, 6), .init(4, 7), .init(4, 8), .init(5, 9), .init(5, 10), .init(6, 11)]
        }
    }
}
