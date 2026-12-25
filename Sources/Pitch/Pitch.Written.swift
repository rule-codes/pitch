extension Pitch {
    public struct Written: Hashable, Sendable {
        public let name: Name
        public let octave: Int

        @inlinable
        public init(_ name: Name, octave: some BinaryInteger) {
            self.name = name
            self.octave = Int(octave)
        }
    }
}

extension Pitch.Written {
    func shifted(by octaves: Int) -> Self {
        Self(name, octave: octave + octaves)
    }

    func raised(above other: Self) -> Self {
        var raised = shifted(by: other.octave - octave)
        if raised.pitch <= other.pitch {
            raised = raised.shifted(by: 1)
        }
        return raised
    }

    @inlinable
    public var pitch: Pitch {
        Pitch(name.letter.class, octave: octave).transposed(by: name.alteration)
    }

    @inlinable
    var steps: Int { octave * Pitch.Letter.count + name.letter.rawValue }

    @inlinable
    @inline(__always)
    public func interval(to other: Self) -> Pitch.Interval {
        Pitch.Interval(steps: other.steps - steps, semitones: other.pitch.semitones - pitch.semitones)
    }

    @inlinable
    public func transposed(by interval: Pitch.Interval) -> Self {
        let steps = steps + interval.steps
        let (letter, octave) = Pitch.Letter.placed(at: steps)
        let alteration = pitch.semitones + interval.semitones - Pitch.Letter.semitones(at: steps)
        return Self(Pitch.Name(letter, alteration: alteration), octave: octave)
    }
}
