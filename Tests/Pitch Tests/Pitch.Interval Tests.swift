import Pitch
import Testing

@Suite
struct `Pitch.Interval Tests` {
    @Test
    func `The intervals within an octave have their known semitones`() throws {
        #expect(try [1, 4, 5, 8].map { try Pitch.Interval(.perfect, $0).semitones } == [0, 5, 7, 12])
        #expect(try [2, 3, 6, 7].map { try Pitch.Interval(.major, $0).semitones } == [2, 4, 9, 11])
        #expect(try [2, 3, 6, 7].map { try Pitch.Interval(.minor, $0).semitones } == [1, 3, 8, 10])
        #expect(try Pitch.Interval(.augmented(1), 4).semitones == 6)
        #expect(try Pitch.Interval(.diminished(1), 5).semitones == 6)
        #expect(try Pitch.Interval(.diminished(1), 7).semitones == 9)
        #expect(try Pitch.Interval(.major, 10).semitones == 16)
        #expect(try Pitch.Interval(.minor, -3).semitones == -3)
    }

    @Test(arguments: `Pitch.Written Tests`.intervals)
    func `An interval is made again from its quality and number, up and down`(interval: Pitch.Interval) throws {
        #expect(try Pitch.Interval(interval.quality, interval.number) == interval)
        let falling = -interval
        #expect(try Pitch.Interval(falling.quality, falling.number) == falling)
    }

    @Test(arguments: `Pitch.Written Tests`.intervals)
    func `An interval and its inversion make an octave, or the octaves that hold a wider one`(interval: Pitch.Interval) throws {
        let octaves = max(1, try (interval.number + 5).quotientAndRemainder(flooredBy: 7).quotient)
        let from = Pitch.Written(Pitch.Name(.c), octave: 0)
        #expect(from.transposed(by: interval).transposed(by: interval.inversion) == Pitch.Written(Pitch.Name(.c), octave: octaves))
        #expect(interval.number > 8 || interval.number + interval.inversion.number == 9)
        #expect(interval.number > 8 || interval.inversion.inversion == interval)
    }

    @Test
    func `An inversion swaps major and minor, augmented and diminished, and keeps perfect`() throws {
        #expect(try Pitch.Interval(.major, 3).inversion == Pitch.Interval(.minor, 6))
        #expect(try Pitch.Interval(.augmented(2), 4).inversion == Pitch.Interval(.diminished(2), 5))
        #expect(try Pitch.Interval(.perfect, 1).inversion == Pitch.Interval(.perfect, 8))
        #expect(try Pitch.Interval(.major, 10).inversion == Pitch.Interval(.minor, 6))
        #expect(try Pitch.Interval(.major, -3).inversion == Pitch.Interval(.minor, -6))
    }

    @Test
    func `A number that names no interval and a quality its number cannot have are refused`() {
        for number in [0, -1] as [Integer] {
            #expect(throws: Pitch.Interval.Error.number) { try Pitch.Interval(.perfect, number) }
        }
        for number in [1, 4, 5, 8, 11, -5] as [Integer] {
            #expect(throws: Pitch.Interval.Error.quality) { try Pitch.Interval(.major, number) }
            #expect(throws: Pitch.Interval.Error.quality) { try Pitch.Interval(.minor, number) }
        }
        for number in [2, 3, 6, 7, 9, -3] as [Integer] {
            #expect(throws: Pitch.Interval.Error.quality) { try Pitch.Interval(.perfect, number) }
        }
        for times in [0, -1] as [Integer] {
            #expect(throws: Pitch.Interval.Error.quality) { try Pitch.Interval(.augmented(times), 4) }
            #expect(throws: Pitch.Interval.Error.quality) { try Pitch.Interval(.diminished(times), 3) }
            #expect(throws: Pitch.Interval.Error.quality) { try Pitch.Interval(.diminished(times), 4) }
        }
    }

    @Test(arguments: [Integer(Int.max), Integer(Int.max) - 1, Integer(UInt64.max) * 49])
    func `An interval of any width has a number, a quality and an inversion`(size: Integer) throws {
        let octaves = try Pitch.Interval(.augmented(size), size * 7 + 1)
        #expect(octaves.semitones == size * 13)
        #expect(octaves.number == size * 7 + 1 && octaves.quality == .augmented(size))
        #expect((-octaves).number == -size * 7 - 1 && (-octaves).quality == .augmented(size))
        #expect(try octaves.inversion == Pitch.Interval(.diminished(size), 1))
        #expect(try Pitch.Interval(.diminished(size), 3).semitones == 3 - size)
        #expect(try Pitch.Interval(.minor, -size * 7 - 3).semitones == -size * 12 - 3)
    }
}
