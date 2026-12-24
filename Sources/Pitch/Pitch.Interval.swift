extension Pitch {
    public struct Interval: Hashable, Sendable {
        @usableFromInline
        let steps: Int
        public let semitones: Int

        @usableFromInline
        init(steps: Int, semitones: Int) {
            self.steps = steps
            self.semitones = semitones
        }

        init(_ steps: Int, _ semitones: Int) {
            self.init(steps: steps, semitones: semitones)
        }
    }
}

extension Pitch.Interval {
    @inlinable
    public init(_ quality: Quality, _ number: some BinaryInteger) throws(Error) {
        let number = Int(number)
        guard number > 0 || number < -1 else { throw .number }
        let steps = abs(number) - 1
        guard let excess = quality.excess(perfect: Self.perfect(at: steps)) else { throw .quality }
        let rising = Self(steps: steps, semitones: Pitch.Letter.semitones(at: steps) + excess)
        self = number < 0 ? -rising : rising
    }

    @inlinable
    public var number: Int { steps < 0 ? steps - 1 : steps + 1 }

    @inlinable
    public var quality: Quality {
        let rising = steps < 0 ? -self : self
        return Quality(
            excess: rising.semitones - Pitch.Letter.semitones(at: rising.steps),
            perfect: Self.perfect(at: rising.steps)
        )
    }

    @inlinable
    public var inversion: Self {
        guard steps >= 0 else { return -(-self).inversion }
        let letters = Pitch.Letter.allCases.count
        let octaves = max(1, (steps + letters - 1) / letters)
        return Self(steps: octaves * letters - steps, semitones: octaves * 12 - semitones)
    }

    @inlinable
    public static prefix func - (interval: Self) -> Self {
        Self(steps: -interval.steps, semitones: -interval.semitones)
    }

    @usableFromInline
    static func perfect(at steps: Int) -> Bool {
        switch Pitch.Letter.placed(at: steps).letter {
        case .c, .f, .g: true
        case .d, .e, .a, .b: false
        }
    }
}
