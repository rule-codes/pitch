extension Pitch {
    public struct Name: Hashable, Sendable {
        public let letter: Letter
        public let alteration: Integer

        @inlinable
        public init(_ letter: Letter) {
            self.letter = letter
            alteration = .zero
        }

        @inlinable
        public init(_ letter: Letter, alteration: Integer) {
            self.letter = letter
            self.alteration = alteration
        }
    }
}

extension Pitch.Name {
    @inlinable
    public var sharp: Self { Self(letter, alteration: alteration + .one) }

    @inlinable
    public var flat: Self { Self(letter, alteration: alteration - .one) }

    @inlinable
    public var `class`: Pitch.Class { letter.class.transposed(by: alteration) }
}
