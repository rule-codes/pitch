extension Pitch {
    public struct Scale: Hashable, Sendable {
        public let classes: [Class]

        @inlinable
        public init(_ classes: some Swift.Sequence<Class>) throws(Error) {
            var distinct = Array(classes)
            guard !distinct.isEmpty else { throw .empty }
            distinct.sort()
            var previous: Class?
            distinct.removeAll { found in
                defer { previous = found }
                return found == previous
            }
            self.classes = distinct
        }

        init(sorted classes: [Class]) {
            self.classes = classes
        }
    }
}

extension Pitch.Scale {
    @inlinable
    public func pitch(at degree: Integer, from octave: Integer) -> Pitch {
        let (`class`, octaves) = classes.round(to: degree)
        return Pitch(`class`, octave: octave + octaves)
    }

    @inlinable
    public func contains(_ class: Pitch.Class) -> Bool {
        classes.contains(`class`)
    }
}
