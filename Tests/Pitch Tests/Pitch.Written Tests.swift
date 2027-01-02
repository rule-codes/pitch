import Pitch
import Testing

@Suite
struct `Pitch.Written Tests` {
    static let names = Pitch.Letter.allCases.flatMap { letter in
        (-2...2).map { Pitch.Name(letter, alteration: Integer($0)) }
    }

    static let intervals: [Pitch.Interval] = (1...16).flatMap { number in
        let qualities: [Pitch.Interval.Quality] = [
            .diminished(.twice), .diminished(.once), .minor, .perfect, .major, .augmented(.once), .augmented(.twice),
        ]
        return qualities.compactMap { quality in
            do throws(Pitch.Interval.Error) {
                return try Pitch.Interval(quality, Integer(number))
            } catch {
                return nil
            }
        }
    }

    @Test
    func `A name sounds as the class of its letter moved by its alteration`() {
        #expect(Pitch.Letter.allCases.map(\.class) == [.c, .d, .e, .f, .g, .a, .b])
        #expect(Pitch.Name(.c).sharp.class == Pitch.Name(.d).flat.class)
        #expect(Pitch.Name(.c).sharp != Pitch.Name(.d).flat)
        #expect(Pitch.Name(.f).sharp.sharp == Pitch.Name(.f, alteration: 2))
        #expect(Pitch.Name(.c, alteration: -13).class == .b)
    }

    @Test(arguments: Pitch.Letter.allCases)
    func `Seven steps lead a letter back to itself, and steps up and down undo each other`(letter: Pitch.Letter) {
        #expect(letter.transposed(by: 7) == letter)
        #expect(letter.transposed(by: -128) == letter.transposed(by: 5))
        for steps in -15...15 {
            let written = Pitch.Letter.allCases[((letter.rawValue + steps) % 7 + 7) % 7]
            #expect(letter.transposed(by: Integer(steps)) == written)
            #expect(letter.transposed(by: Integer(steps)).transposed(by: Integer(-steps)) == letter)
        }
    }

    @Test
    func `The octave belongs to the letter, so B sharp sounds in the next octave and C flat in the one below`() {
        #expect(Pitch.Written(Pitch.Name(.b).sharp, octave: 3).pitch == Pitch(.c, octave: 4))
        #expect(Pitch.Written(Pitch.Name(.c).flat, octave: 4).pitch == Pitch(.b, octave: 3))
        #expect(Pitch.Written(Pitch.Name(.b).sharp, octave: -1).pitch == Pitch(.c, octave: 0))
        #expect(Pitch.Written(Pitch.Name(.c).flat, octave: 0).pitch == Pitch(.b, octave: -1))
        #expect(Pitch.Written(Pitch.Name(.b).sharp, octave: 3) != Pitch.Written(Pitch.Name(.c), octave: 4))
    }

    @Test(arguments: names)
    func `Transposing by an interval and measuring gives the interval back, up and down`(name: Pitch.Name) {
        #expect(Self.intervals.count == 7 * 5 + 9 * 6)
        for octave in -1...1 {
            let from = Pitch.Written(name, octave: Integer(octave))
            for interval in Self.intervals {
                for directed in [interval, -interval] {
                    let to = from.transposed(by: directed)
                    #expect(from.interval(to: to) == directed)
                    #expect(to.interval(to: from) == -directed)
                    #expect(to.transposed(by: -directed) == from)
                    #expect(to.pitch.semitones - from.pitch.semitones == directed.semitones)
                }
            }
        }
    }

    @Test(arguments: names)
    func `The interval between two written pitches leads from the one to the other`(name: Pitch.Name) {
        let from = Pitch.Written(name, octave: 4)
        for other in Self.names {
            for octave in 2...6 {
                let to = Pitch.Written(other, octave: Integer(octave))
                #expect(from.transposed(by: from.interval(to: to)) == to)
            }
        }
    }

    @Test
    func `Twelve fifths up from F flat spell the circle of fifths and end on E`() throws {
        let fifth = try Pitch.Interval(.perfect, 5)
        var written = Pitch.Written(Pitch.Name(.f).flat, octave: 0)
        let first = written
        var names = [written.name]
        for _ in 0..<12 {
            written = written.transposed(by: fifth)
            names.append(written.name)
        }
        let flats: [Pitch.Letter] = [.f, .c, .g, .d, .a, .e, .b]
        let naturals: [Pitch.Letter] = [.f, .c, .g, .d, .a, .e]
        #expect(names == flats.map { Pitch.Name($0).flat } + naturals.map { Pitch.Name($0) })
        #expect(written.name.class == first.name.class)
        #expect(written.pitch.semitones - first.pitch.semitones == 84)
    }

    @Test(arguments: [Integer(Int.max), Integer(Int.min)])
    func `An octave, an alteration and an interval of any size transpose and measure exactly`(size: Integer) throws {
        let name = Pitch.Name(.b, alteration: size)
        #expect(name.sharp.alteration == size + 1 && name.flat.alteration == size - 1)
        #expect(Pitch.Letter.b.transposed(by: size * 7 + 1) == .c)
        let from = Pitch.Written(name, octave: size)
        #expect(from.pitch.semitones == size * 13 + 11)
        let interval = from.interval(to: Pitch.Written(Pitch.Name(.c), octave: -size))
        #expect(interval.semitones == -size * 25 - 11)
        #expect(from.transposed(by: interval) == Pitch.Written(Pitch.Name(.c), octave: -size))
    }
}
