public struct Pitch: Hashable, Sendable {
    public let `class`: Class
    public let octave: Integer

    @inlinable
    public init(_ class: Class, octave: Integer) {
        self.class = `class`
        self.octave = octave
    }
}

extension Pitch {
    @inlinable
    public var semitones: Integer { octave * 12 + Integer(`class`.semitones) }

    @inlinable
    public init(semitones: Integer) {
        let (`class`, octave) = Class.allCases.round(to: semitones)
        self.init(`class`, octave: octave)
    }

    @inlinable
    public func transposed(by semitones: Integer) -> Self {
        let (`class`, octaves) = Class.allCases.round(to: Integer(self.class.semitones) + semitones)
        return Self(`class`, octave: octave + octaves)
    }
}

extension Pitch: Comparable {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.octave == rhs.octave ? lhs.class < rhs.class : lhs.octave < rhs.octave
    }
}
