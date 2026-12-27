extension Swift::Array {
    @usableFromInline
    func round(to place: Integer) -> (element: Element, rounds: Integer) {
        do throws(Integer.Error) {
            let (rounds, index) = try place.quotientAndRemainder(flooredBy: UInt(bitPattern: count))
            return (self[Int(bitPattern: index)], rounds)
        } catch {
            preconditionFailure()
        }
    }
}
