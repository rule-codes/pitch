extension Pitch.Interval {
    public enum Quality: Hashable, Sendable {
        case diminished(Int)
        case minor
        case perfect
        case major
        case augmented(Int)
    }
}

extension Pitch.Interval.Quality {
    @usableFromInline
    init(excess: Int, perfect: Bool) {
        self =
            switch (excess, perfect) {
            case (1..., _): .augmented(excess)
            case (0, true): .perfect
            case (0, false): .major
            case (-1, false): .minor
            case (_, true): .diminished(-excess)
            case (_, false): .diminished(-excess - 1)
            }
    }

    @usableFromInline
    func excess(perfect: Bool) -> Int? {
        switch (self, perfect) {
        case (.augmented(let times), _) where times > 0: times
        case (.perfect, true), (.major, false): 0
        case (.minor, false): -1
        case (.diminished(let times), true) where times > 0: -times
        case (.diminished(let times), false) where times > 0: -times - 1
        default: nil
        }
    }
}
