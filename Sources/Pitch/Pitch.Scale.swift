extension Pitch {
    public struct Scale: Hashable, Sendable {
        public let root: Name
        public let intervals: [Interval]

        @usableFromInline
        init(root: Name, intervals: [Interval]) {
            self.root = root
            self.intervals = intervals
        }
    }
}

extension Pitch.Scale {
    public init(_ root: Pitch.Name, _ kind: Kind) {
        self.init(root: root, intervals: kind.intervals)
    }

    @inlinable
    public init(_ root: Pitch.Name, intervals: some Swift.Sequence<Pitch.Interval>) throws(Error) {
        var distinct: [Pitch.Interval] = []
        let count = intervals.underestimatedCount
        distinct.reserveCapacity(max(count, count &+ 1))
        distinct.append(Pitch.Interval(steps: .zero, semitones: .zero))
        for interval in intervals {
            guard !interval.semitones.isNegative && !interval.steps.isNegative else { throw .interval }
            guard interval.semitones < 12 && interval.steps < 7 else { throw .interval }
            distinct.append(interval)
        }
        distinct.sort { ($0.semitones, $0.steps) < ($1.semitones, $1.steps) }
        var previous: Pitch.Interval?
        distinct.removeAll { interval in
            defer { previous = interval }
            return interval == previous
        }
        guard distinct.count > 1 else { throw .empty }
        self.init(root: root, intervals: distinct)
    }
}

extension Pitch.Scale {
    public var names: [Pitch.Name] {
        let base = Pitch.Written(root, octave: 0)
        return intervals.map { base.transposed(by: $0).name }
    }

    public var classes: [Pitch.Class] {
        let tonic = root.class
        var classes = intervals.map { tonic.transposed(by: $0.semitones) }
        classes.sort()
        var previous: Pitch.Class?
        classes.removeAll { found in
            defer { previous = found }
            return found == previous
        }
        return classes
    }

    public func contains(_ class: Pitch.Class) -> Bool {
        let tonic = root.class
        return intervals.contains { tonic.transposed(by: $0.semitones) == `class` }
    }

    public func pitch(at degree: Integer, from octave: Integer) -> Pitch.Written {
        let (interval, octaves) = intervals.round(to: degree)
        return Pitch.Written(root, octave: octave + octaves).transposed(by: interval)
    }

    public func chord(at degree: Integer) -> Pitch.Chord {
        stacked(at: degree, size: 3)
    }

    public func chord(at degree: Integer, size: UInt8) throws(Pitch.Chord.Error) -> Pitch.Chord {
        guard size > 1 else { throw .size }
        return stacked(at: degree, size: size)
    }

    private func stacked(at degree: Integer, size: UInt8) -> Pitch.Chord {
        let bottom = pitch(at: degree, from: 0)
        let intervals = (0..<size).map { bottom.interval(to: pitch(at: degree + Integer($0) * 2, from: 0)) }
        return Pitch.Chord(root: bottom.name, intervals: intervals, bass: bottom.name)
    }
}
