extension Pitch.Interval {
    public enum Error: Swift.Error, Hashable {
        case number
        case quality
        case count
    }
}
