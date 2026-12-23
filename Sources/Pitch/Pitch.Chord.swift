extension Pitch {
    public struct Chord: Hashable, Sendable {
        public let root: Name
        public let intervals: [Interval]
        public let bass: Name

        @usableFromInline
        init(root: Name, intervals: [Interval], bass: Name) {
            self.root = root
            self.intervals = intervals
            self.bass = bass
        }
    }
}

extension Pitch.Chord {
    public init(_ root: Pitch.Name, _ kind: Kind, bass: Pitch.Name? = nil) {
        self.init(root: root, intervals: kind.intervals, bass: bass ?? root)
    }

    public init(_ root: Pitch.Name, intervals: some Swift.Sequence<Pitch.Interval>, bass: Pitch.Name? = nil) throws(Error) {
        var above = Array(intervals)
        guard above.allSatisfy({ $0.semitones >= 0 && $0.number > 0 }) else { throw .interval }
        above.append(Pitch.Interval(steps: 0, semitones: 0))
        above.sort { ($0.semitones, $0.number) < ($1.semitones, $1.number) }
        var distinct: [Pitch.Interval] = []
        for interval in above where distinct.last != interval {
            distinct.append(interval)
        }
        guard distinct.count > 1 else { throw .interval }
        self.init(root: root, intervals: distinct, bass: bass ?? root)
    }

    public var names: [Pitch.Name] {
        let base = Pitch.Written(root, octave: 0)
        return intervals.map { base.transposed(by: $0).name }
    }

    public var kind: Kind? {
        Kind.allCases.first { $0.intervals == intervals }
    }

    public var inversion: Int? {
        names.firstIndex(of: bass)
    }

    public func inverted(by times: some BinaryInteger) -> Self {
        let names = names
        let (_, remainder) = ((inversion ?? 0) + Int(times % .init(names.count))).quotientAndRemainder(dividingBy: names.count)
        let position = remainder < 0 ? remainder + names.count : remainder
        return Self(root: root, intervals: intervals, bass: names[position])
    }

    public func pitches(from octave: some BinaryInteger) -> [Pitch.Written] {
        let base = Pitch.Written(root, octave: octave)
        var tones = intervals.map { base.transposed(by: $0) }
        guard let inversion else {
            let low = Pitch.Written(bass, octave: octave)
            let lift = tones[0].raised(above: low).octave - tones[0].octave
            return [low] + tones.map { $0.shifted(by: lift) }
        }
        for _ in 0..<inversion {
            let lowest = tones.removeFirst()
            tones.append(tones.last.map { lowest.raised(above: $0) } ?? lowest)
        }
        let lift = base.octave - tones[0].octave
        return tones.map { $0.shifted(by: lift) }
    }

    public static func matching(_ pitches: some Swift.Sequence<Pitch.Written>) -> [Self] {
        let sounded = Array(pitches)
        guard let bass = sounded.min(by: { $0.pitch < $1.pitch })?.name else { return [] }
        let wanted = Set(sounded.map(\.name))
        var roots: [Pitch.Name] = []
        for pitch in sounded.sorted(by: { $0.pitch < $1.pitch }) where !roots.contains(pitch.name) {
            roots.append(pitch.name)
        }
        var found: [Self] = []
        for root in roots {
            for kind in Kind.allCases {
                let chord = Self(root, kind, bass: bass)
                if Set(chord.names) == wanted {
                    found.append(chord)
                }
            }
        }
        return found
    }
}
