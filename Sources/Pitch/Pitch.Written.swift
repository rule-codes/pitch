extension Pitch {
    public struct Written: Hashable, Sendable {
        public let name: Name
        public let octave: Integer

        @inlinable
        public init(_ name: Name, octave: Integer) {
            self.name = name
            self.octave = octave
        }
    }
}

extension Pitch.Written {
    func shifted(by octaves: Integer) -> Self {
        Self(name, octave: octave + octaves)
    }

    func raised(above other: Self) -> Self {
        let raised = Self(name, octave: other.octave)
        return raised.pitch <= other.pitch ? raised.shifted(by: .one) : raised
    }

    @inlinable
    public var pitch: Pitch {
        Pitch(name.letter.class, octave: octave).transposed(by: name.alteration)
    }

    @inlinable
    var steps: Integer { octave * 7 + Integer(name.letter.rawValue) }

    @inlinable
    @inline(__always)
    public func interval(to other: Self) -> Pitch.Interval {
        Pitch.Interval(steps: other.steps - steps, semitones: other.pitch.semitones - pitch.semitones)
    }

    @inlinable
    public func transposed(by interval: Pitch.Interval) -> Self {
        let (letter, octaves) = Pitch.Letter.placed(at: Integer(name.letter.rawValue) + interval.steps)
        let moved = Integer(name.letter.class.semitones) - Integer(letter.class.semitones)
        let alteration = name.alteration + interval.semitones + moved - octaves * 12
        return Self(Pitch.Name(letter, alteration: alteration), octave: octave + octaves)
    }
}
