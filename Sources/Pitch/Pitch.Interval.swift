extension Pitch {
    public struct Interval: Hashable, Sendable {
        @usableFromInline
        let steps: Integer
        public let semitones: Integer

        @usableFromInline
        init(steps: Integer, semitones: Integer) {
            self.steps = steps
            self.semitones = semitones
        }

        init(_ steps: Int, _ semitones: Int) {
            self.init(steps: Integer(steps), semitones: Integer(semitones))
        }
    }
}

extension Pitch.Interval {
    @inlinable
    public init(_ quality: Quality, _ number: Integer) throws(Error) {
        guard number > .zero || number < -.one else { throw .number }
        let steps = number.absolute - .one
        guard let excess = quality.excess(perfect: Self.perfect(at: steps)) else { throw .quality }
        let rising = Self(steps: steps, semitones: Pitch.Letter.semitones(at: steps) + excess)
        self = number.isNegative ? -rising : rising
    }

    @inlinable
    public var number: Integer { steps.isNegative ? steps - .one : steps + .one }

    @inlinable
    public var quality: Quality {
        let rising = steps.isNegative ? -self : self
        return Quality(
            excess: rising.semitones - Pitch.Letter.semitones(at: rising.steps),
            perfect: Self.perfect(at: rising.steps)
        )
    }

    @inlinable
    public var inversion: Self {
        guard !steps.isNegative else { return -(-self).inversion }
        let octaves = max(.one, Pitch.Letter.placed(at: steps + 6).octave)
        return Self(steps: octaves * 7 - steps, semitones: octaves * 12 - semitones)
    }

    @inlinable
    public static prefix func - (interval: Self) -> Self {
        Self(steps: -interval.steps, semitones: -interval.semitones)
    }

    @inlinable
    static func perfect(at steps: Integer) -> Bool {
        switch Pitch.Letter.placed(at: steps).letter {
        case .c, .f, .g: true
        case .d, .e, .a, .b: false
        }
    }
}
