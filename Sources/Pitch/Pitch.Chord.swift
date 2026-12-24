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
        distinct.reserveCapacity(intervals.underestimatedCount + 1)
        distinct.append(Pitch.Interval(steps: 0, semitones: 0))
        for interval in intervals {
            guard interval.semitones >= 0 && interval.number > 0 else { throw .interval }
            distinct.append(interval)
        }
        distinct.sort { ($0.semitones, $0.number) < ($1.semitones, $1.number) }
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

    public func inverted(by times: some BinaryInteger) -> Self {
        let count = intervals.count
        let (_, remainder) = ((inversion ?? 0) + Int(times % .init(count))).quotientAndRemainder(dividingBy: count)
        let position = remainder < 0 ? remainder + count : remainder
        let base = Pitch.Written(root, octave: 0)
        return Self(root: root, intervals: intervals, bass: base.transposed(by: intervals[position]).name)
    }

    public func pitches(from octave: some BinaryInteger) -> [Pitch.Written] {
        let base = Pitch.Written(root, octave: octave)
        guard let inversion else {
            let low = Pitch.Written(bass, octave: octave)
            let lowest = base.transposed(by: intervals[0])
            let lift = lowest.raised(above: low).octave - lowest.octave
            var tones: [Pitch.Written] = []
            tones.reserveCapacity(intervals.count + 1)
            tones.append(low)
            tones.append(contentsOf: intervals.lazy.map { base.transposed(by: $0).shifted(by: lift) })
            return tones
        }
        var tones = intervals.map { base.transposed(by: $0) }
        let top = tones.index(before: tones.endIndex)
        for _ in 0..<inversion {
            for index in 0..<top {
                tones.swapAt(index, index + 1)
            }
            tones[top] = tones[top].raised(above: tones[top - 1])
        }
        let lift = base.octave - tones[0].octave
        for index in tones.indices {
            tones[index] = tones[index].shifted(by: lift)
        }
        return tones
    }

    @inlinable
    public static func matching(_ pitches: some Swift.Sequence<Pitch.Written>) -> [Self] {
        var heard = InlineArray<4, Pitch.Written?>(repeating: nil)
        var count = 0
        for pitch in pitches {
            var index = 0
            while index < count, heard[index]?.name != pitch.name {
                index += 1
            }
            if index == count {
                guard count < heard.count else { return [] }
                count += 1
            }
            if heard[index].map({ pitch.pitch < $0.pitch }) ?? true {
                heard[index] = pitch
            }
        }
        for index in heard.indices.prefix(count).dropFirst() {
            var place = index
            while place > 0, let upper = heard[place], let lower = heard[place - 1], upper.pitch < lower.pitch {
                heard.swapAt(place, place - 1)
                place -= 1
            }
        }
        guard let bass = heard[0]?.name else { return [] }
        var found: [Self] = []
        for index in 0..<count {
            guard let root = heard[index]?.name else { continue }
            for kind in Kind.allCases {
                let chord = Self(root, kind, bass: bass)
                guard chord.sounds(heard, count: count) else { continue }
                if found.isEmpty {
                    found.reserveCapacity(heard.count)
                }
                found.append(chord)
            }
        }
        return found
    }

    @usableFromInline
    func sounds(_ heard: InlineArray<4, Pitch.Written?>, count: Int) -> Bool {
        let base = Pitch.Written(root, octave: 0)
        var sounded = 0
        for interval in intervals {
            let name = base.transposed(by: interval).name
            var index = 0
            while index < count, heard[index]?.name != name {
                index += 1
            }
            guard index < count else { return false }
            sounded |= 1 << index
        }
        return sounded == (1 << count) - 1
    }
}
