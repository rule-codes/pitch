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
        let base = Pitch.Written(root, octave: 0)
        var classes = intervals.map { base.transposed(by: $0).name.class }
        classes.sort()
        return Pitch.Scale(sorted: classes)
    }

    public func pitch(at degree: Integer, from octave: Integer) -> Pitch.Written {
        let (interval, octaves) = intervals.round(to: degree)
        return Pitch.Written(root, octave: octave + octaves).transposed(by: interval)
    }

    public func chord(at degree: Integer) -> Pitch.Chord {
        chord(at: degree, size: 3)
    }

    public func chord(at degree: Integer, size: UInt8) -> Pitch.Chord {
        let bottom = pitch(at: degree, from: 0)
        let intervals = (0..<max(2, size)).map { bottom.interval(to: pitch(at: degree + Integer($0) * 2, from: 0)) }
        return Pitch.Chord(root: bottom.name, intervals: intervals, bass: bottom.name)
    }
}
