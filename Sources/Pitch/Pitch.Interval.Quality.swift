extension Pitch.Interval {
    public enum Quality: Hashable, Sendable {
        case diminished(Times)
        case minor
        case perfect
        case major
        case augmented(Times)
    }
}

extension Pitch.Interval.Quality {
    @inlinable
    init(excess: Integer, perfect: Bool) {
        self =
            switch (excess.isNegative, perfect) {
            case (false, _) where !excess.isZero: .augmented(Times(unchecked: excess))
            case (false, true): .perfect
            case (false, false): .major
            case (true, true): .diminished(Times(unchecked: -excess))
            case (true, false): excess == -.one ? .minor : .diminished(Times(unchecked: -excess - .one))
            }
    }

    @inlinable
    func excess(perfect: Bool) -> Integer? {
        switch (self, perfect) {
        case (.augmented(let times), _): times.count
        case (.perfect, true), (.major, false): .zero
        case (.minor, false): -.one
        case (.diminished(let times), true): -times.count
        case (.diminished(let times), false): -times.count - .one
        default: nil
        }
    }
}
