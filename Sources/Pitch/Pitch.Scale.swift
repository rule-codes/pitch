extension Pitch {
    public struct Scale: Hashable, Sendable {
        public let classes: [Class]

        @inlinable
        public init(_ classes: some Swift.Sequence<Class>) throws(Error) {
            let distinct = Set(classes).sorted()
            guard !distinct.isEmpty else { throw .empty }
            self.classes = distinct
        }
    }
}

extension Pitch.Scale {
    @inlinable
    public func pitch(at degree: some BinaryInteger, from octave: some BinaryInteger) -> Pitch {
        let octave = Int(octave)
        let (up, remainder) = Int(degree).quotientAndRemainder(dividingBy: classes.count)
        let below = remainder < 0
        return Pitch(classes[below ? remainder + classes.count : remainder], octave: octave + (below ? up - 1 : up))
    }

    @inlinable
    public func contains(_ class: Pitch.Class) -> Bool {
        classes.contains(`class`)
    }
}
