extension Pitch {
    public enum Letter: Int, Hashable, Sendable {
        case c, d, e, f, g, a, b
    }
}

extension Pitch.Letter: CaseIterable {
    public static let allCases: [Self] = [.c, .d, .e, .f, .g, .a, .b]
}

extension Pitch.Letter {
    @inlinable
    public var `class`: Pitch.Class {
        switch self {
        case .c: .c
        case .d: .d
        case .e: .e
        case .f: .f
        case .g: .g
        case .a: .a
        case .b: .b
        }
    }
}

extension Pitch.Letter {
    @inlinable
    public func transposed(by steps: Integer) -> Self {
        Self.placed(at: Integer(rawValue) + steps).letter
    }
}

extension Pitch.Letter {
    @inlinable
    static func placed(at steps: Integer) -> (letter: Self, octave: Integer) {
        let (letter, octave) = allCases.round(to: steps)
        return (letter, octave)
    }

    @inlinable
    static func semitones(at steps: Integer) -> Integer {
        let (letter, octave) = placed(at: steps)
        return Pitch(letter.class, octave: octave).semitones
    }
}
