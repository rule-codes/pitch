public import Frequency
public import Numeric

extension Pitch {
    public struct Tuning: Hashable, Sendable {
        public let reference: Pitch
        public let frequency: Frequency.Value<Double>

        @inlinable
        public init(_ reference: Pitch, at frequency: Frequency.Value<Double>) throws(Error) {
            guard frequency.underlying > 0, frequency.underlying.isFinite else { throw .frequency }
            self.reference = reference
            self.frequency = frequency
        }
    }
}

extension Pitch.Tuning {
    private init(reference: Pitch, frequency: Frequency.Value<Double>) {
        self.reference = reference
        self.frequency = frequency
    }

    public static let standard = Self(reference: Pitch(.a, octave: 4), frequency: Frequency.hertz(440))
}

extension Pitch.Tuning {
    @inlinable
    public static func ratio(semitones: Integer) -> Double {
        Double.math.pow(2, semitones.approximation / 12)
    }
}

extension Pitch {
    @inlinable
    public func frequency(in tuning: Tuning = .standard) -> Frequency.Value<Double> {
        tuning.frequency * Tuning.ratio(semitones: semitones - tuning.reference.semitones)
    }
}

extension Pitch.Tuning {
    @inlinable
    public func nearest(to frequency: Frequency.Value<Double>) throws(Error) -> (pitch: Pitch, cents: Double) {
        let octaves = Double.math.log2(frequency.underlying) - Double.math.log2(self.frequency.underlying)
        let distance = octaves * 12
        let semitones = (distance + 0.5).rounded(.down)
        guard let steps = Integer(towardZero: semitones) else { throw .frequency }
        return (reference.transposed(by: steps), (distance - semitones) * 100)
    }
}
