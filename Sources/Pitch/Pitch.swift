public struct Pitch: Hashable, Sendable {
    public let `class`: Class
    public let octave: Int

    @inlinable
    public init(_ class: Class, octave: some BinaryInteger) {
        self.class = `class`
        self.octave = Int(octave)
    }
}

extension Pitch {
    @inlinable
    public var semitones: Int { octave * 12 + `class`.semitones }

    @inlinable
    public init(semitones: some BinaryInteger) {
        let (octave, remainder) = Int(semitones).quotientAndRemainder(dividingBy: 12)
        self.init(Class(remainder), octave: remainder < 0 ? octave - 1 : octave)
    }

    @inlinable
    public func transposed(by semitones: some BinaryInteger) -> Self {
        Self(semitones: self.semitones + Int(semitones))
    }

    @available(*, deprecated, message: "rewrite: semitones.advanced(by: -($0).semitones)")
    @inlinable
    public func semitones(from other: Self) -> Int {
        semitones.advanced(by: -other.semitones)
    }
}

extension Pitch: Comparable {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.semitones < rhs.semitones }
}
