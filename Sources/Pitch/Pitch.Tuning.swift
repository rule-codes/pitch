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
    public static let standard: Self = {
        do throws(Error) {
            return try Self(Pitch(.a, octave: 4), at: Frequency.hertz(440))
        } catch {
            preconditionFailure()
        }
    }()
}

extension Pitch.Tuning {
    @inlinable
    public static func ratio(semitones: some BinaryInteger) -> Double {
        Double.math.pow(2, Double(semitones) / 12)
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
        guard frequency.underlying > 0, frequency.underlying.isFinite else { throw .frequency }
        let octaves = Double.math.log2(frequency.underlying) - Double.math.log2(self.frequency.underlying)
        let distance = octaves * 12
        let semitones = (distance + 0.5).rounded(.down)
        return (reference.transposed(by: Int(semitones)), (distance - semitones) * 100)
    }
}
