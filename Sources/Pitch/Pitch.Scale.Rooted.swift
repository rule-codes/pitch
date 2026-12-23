extension Pitch.Scale {
    public struct Rooted: Hashable, Sendable {
        public let root: Pitch.Name
        public let intervals: [Pitch.Interval]

        public init(_ root: Pitch.Name, _ kind: Kind) {
            self.root = root
            self.intervals = kind.intervals
        }
    }
}

extension Pitch.Scale.Rooted {
    public var names: [Pitch.Name] {
        let base = Pitch.Written(root, octave: 0)
        return intervals.map { base.transposed(by: $0).name }
    }

    public var scale: Pitch.Scale {
        do throws(Pitch.Scale.Error) {
            return try Pitch.Scale(names.map(\.class))
        } catch {
            preconditionFailure()
        }
    }

    public func pitch(at degree: some BinaryInteger, from octave: some BinaryInteger) -> Pitch.Written {
        let (up, remainder) = Int(degree).quotientAndRemainder(dividingBy: intervals.count)
        let below = remainder < 0
        let base = Pitch.Written(root, octave: Int(octave) + (below ? up - 1 : up))
        return base.transposed(by: intervals[below ? remainder + intervals.count : remainder])
    }

    public func chord(at degree: some BinaryInteger) -> Pitch.Chord {
        chord(at: degree, size: 3)
    }

    public func chord(at degree: some BinaryInteger, size: some BinaryInteger) -> Pitch.Chord {
        let degree = Int(degree)
        let bottom = pitch(at: degree, from: 0)
        let above = (1..<max(2, Int(size))).map { bottom.interval(to: pitch(at: degree + $0 * 2, from: 0)) }
        return Pitch.Chord(
            root: bottom.name,
            intervals: [Pitch.Interval(steps: 0, semitones: 0)] + above,
            bass: bottom.name
        )
    }
}
