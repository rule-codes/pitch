extension Pitch {
    public struct Name: Hashable, Sendable {
        public let letter: Letter
        public let alteration: Int

        @inlinable
        public init(_ letter: Letter) {
            self.letter = letter
            alteration = 0
        }

        @inlinable
        public init(_ letter: Letter, alteration: some BinaryInteger) {
            self.letter = letter
            self.alteration = Int(alteration)
        }
    }
}

extension Pitch.Name {
    @inlinable
    public var sharp: Self { Self(letter, alteration: alteration + 1) }

    @inlinable
    public var flat: Self { Self(letter, alteration: alteration - 1) }

    @inlinable
    public var `class`: Pitch.Class { letter.class.transposed(by: alteration) }
}
