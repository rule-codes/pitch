extension Pitch {
    public enum Letter: Int, Hashable, Sendable, CaseIterable {
        case c, d, e, f, g, a, b
    }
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
    public func transposed(by steps: some BinaryInteger) -> Self {
        Self.placed(at: rawValue + Int(steps % .init(Self.count))).letter
    }
}

extension Pitch.Letter {
    @inlinable
    static var count: Int { 7 }

    @inlinable
    static func placed(at steps: Int) -> (letter: Self, octave: Int) {
        let (octave, remainder) = steps.quotientAndRemainder(dividingBy: count)
        guard let letter = Self(rawValue: remainder < 0 ? remainder + count : remainder) else { preconditionFailure() }
        return (letter, remainder < 0 ? octave - 1 : octave)
    }

    @inlinable
    static func semitones(at steps: Int) -> Int {
        let (letter, octave) = placed(at: steps)
        return Pitch(letter.class, octave: octave).semitones
    }
}
