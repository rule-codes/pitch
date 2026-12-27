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

    @inlinable
    public init(_ root: Pitch.Name, intervals: some Swift.Sequence<Pitch.Interval>, bass: Pitch.Name? = nil) throws(Error) {
        var distinct: [Pitch.Interval] = []
        let count = intervals.underestimatedCount
        distinct.reserveCapacity(max(count, count &+ 1))
        distinct.append(Pitch.Interval(steps: .zero, semitones: .zero))
        for interval in intervals {
            guard !interval.semitones.isNegative && !interval.steps.isNegative else { throw .interval }
            distinct.append(interval)
        }
        distinct.sort { ($0.semitones, $0.steps) < ($1.semitones, $1.steps) }
        var previous: Pitch.Interval?
        distinct.removeAll { interval in
            defer { previous = interval }
            return interval == previous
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
        let base = Pitch.Written(root, octave: 0)
        return intervals.firstIndex { base.transposed(by: $0).name == bass }
    }

    public func inverted(by times: Integer) -> Self {
        let base = Pitch.Written(root, octave: 0)
        let interval = intervals.round(to: Integer(inversion ?? 0) + times).element
        return Self(root: root, intervals: intervals, bass: base.transposed(by: interval).name)
    }

    public func pitches(from octave: Integer) -> [Pitch.Written] {
        let base = Pitch.Written(root, octave: octave)
        var top = Pitch.Written(bass, octave: octave)
        var tones: [Pitch.Written] = []
        tones.reserveCapacity(intervals.count + 1)
        for interval in intervals {
            let tone = base.transposed(by: interval)
            guard !tones.isEmpty || tone.name == bass else { continue }
            tones.append(tone)
            top = tone
        }
        guard let lowest = tones.first else {
            let raised = base.raised(above: top)
            tones.append(top)
            tones.append(contentsOf: intervals.lazy.map { raised.transposed(by: $0) })
            return tones
        }
        for interval in intervals {
            let tone = base.transposed(by: interval)
            guard tone.name != bass else { break }
            top = tone.raised(above: top)
            tones.append(top)
        }
        let lift = octave - lowest.octave
        for index in tones.indices {
            tones[index] = tones[index].shifted(by: lift)
        }
        return tones
    }

    @inlinable
    public static func matching(_ pitches: some Swift.Sequence<Pitch.Written>) -> [Self] {
        var heard = InlineArray<4, Pitch.Written?>(repeating: nil)
        hearing: for pitch in pitches {
            for index in heard.indices {
                guard let known = heard[index] else {
                    heard[index] = pitch
                    continue hearing
                }
                guard known.name == pitch.name else { continue }
                if pitch.pitch < known.pitch {
                    heard[index] = pitch
                }
                continue hearing
            }
            return []
        }
        for _ in heard.indices {
            for index in heard.indices where index > 0 {
                guard let upper = heard[index], let lower = heard[index - 1], upper.pitch < lower.pitch else { continue }
                heard.swapAt(index, index - 1)
            }
        }
        guard let bass = heard[0]?.name else { return [] }
        var found: [Self] = []
        for index in heard.indices {
            guard let root = heard[index]?.name else { break }
            for kind in Kind.allCases {
                let chord = Self(root, kind, bass: bass)
                guard chord.sounds(heard) else { continue }
                if found.isEmpty {
                    found.reserveCapacity(heard.count)
                }
                found.append(chord)
            }
        }
        return found
    }

    @usableFromInline
    func sounds(_ heard: InlineArray<4, Pitch.Written?>) -> Bool {
        let base = Pitch.Written(root, octave: 0)
        var silent = heard
        sounding: for interval in intervals {
            let name = base.transposed(by: interval).name
            for index in silent.indices where silent[index]?.name == name {
                silent[index] = nil
                continue sounding
            }
            return false
        }
        for index in silent.indices where silent[index] != nil { return false }
        return true
    }
}
