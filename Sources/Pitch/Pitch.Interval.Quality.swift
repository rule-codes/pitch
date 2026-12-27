extension Pitch.Interval {
    public enum Quality: Hashable, Sendable {
        case diminished(Integer)
        case minor
        case perfect
        case major
        case augmented(Integer)
    }
}

extension Pitch.Interval.Quality {
    @inlinable
    init(excess: Integer, perfect: Bool) {
        self =
            switch (excess.isNegative, perfect) {
            case (false, _) where !excess.isZero: .augmented(excess)
            case (false, true): .perfect
            case (false, false): .major
            case (true, true): .diminished(-excess)
            case (true, false): excess == -.one ? .minor : .diminished(-excess - .one)
            }
    }

    @inlinable
    func excess(perfect: Bool) -> Integer? {
        switch (self, perfect) {
        case (.augmented(let times), _) where times > .zero: times
        case (.perfect, true), (.major, false): .zero
        case (.minor, false): -.one
        case (.diminished(let times), true) where times > .zero: -times
        case (.diminished(let times), false) where times > .zero: -times - .one
        default: nil
        }
    }
}
