extension Pitch.Interval.Quality {
    public struct Times: Hashable, Sendable {
        public let count: Integer

        @usableFromInline
        init(unchecked count: Integer) {
            self.count = count
        }
    }
}

extension Pitch.Interval.Quality.Times {
    @inlinable
    public init(_ count: Integer) throws(Pitch.Interval.Error) {
        guard count > .zero else { throw .count }
        self.init(unchecked: count)
    }

    @inlinable
    public static var once: Self { Self(unchecked: .one) }

    @inlinable
    public static var twice: Self { Self(unchecked: 2) }
}
