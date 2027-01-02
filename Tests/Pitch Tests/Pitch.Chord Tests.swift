import Pitch
import Testing

private let roots: [Pitch.Name] = Pitch.Letter.allCases.flatMap { letter in
    (-1...1).map { Pitch.Name(letter, alteration: Integer($0)) }
}

@Suite
struct `Pitch.Chord Tests` {
    @Test(arguments: Pitch.Chord.Kind.allCases)
    func `Inversions come back to the root position and each is recognised`(kind: Pitch.Chord.Kind) throws {
        for root in roots {
            let chord = Pitch.Chord(root, kind)
            let count = chord.names.count
            let whole = Integer(count)
            #expect(chord.inversion == 0)
            #expect(chord.kind == kind)
            #expect(chord.inverted(by: whole) == chord)
            #expect(chord.inverted(by: -whole) == chord)
            for turn in 0..<count {
                let inverted = try #require(chord.inverted(by: Integer(turn)))
                #expect(inverted.inversion == turn)
                #expect(inverted.inverted(by: Integer(count - turn)) == chord)
                let pitches = inverted.pitches(from: 4)
                #expect(pitches.map(\.name) == Array(chord.names[turn...] + chord.names[..<turn]))
                #expect(pitches[0].octave == 4)
                #expect(zip(pitches, pitches.dropFirst()).allSatisfy { $0.pitch < $1.pitch })
                #expect(Pitch.Chord.matching(pitches).contains(inverted))
            }
        }
    }

    @Test
    func `Another note in the bass lies below the chord`() {
        let chord = Pitch.Chord(Pitch.Name(.c), .major, bass: Pitch.Name(.d))
        #expect(chord.inversion == nil)
        let pitches = chord.pitches(from: 3)
        #expect(pitches.map(\.name) == [.d, .c, .e, .g].map(Pitch.Name.init))
        #expect(pitches.map(\.octave) == [3, 4, 4, 4])
    }

    @Test
    func `A note heard twice counts at its lowest octave`() {
        let notes: [(Pitch.Letter, Integer)] = [(.e, 4), (.g, 4), (.c, 5), (.c, 3), (.g, 6)]
        let heard = notes.map { letter, octave in
            Pitch.Written(Pitch.Name(letter), octave: octave)
        }
        #expect(Pitch.Chord.matching(heard) == [Pitch.Chord(Pitch.Name(.c), .major)])
    }

    @Test
    func `Two chords can share their pitches`() {
        let notes = [.c, .e, .g, .a].map { Pitch.Written(Pitch.Name($0), octave: 4) }
        let sixth = Pitch.Chord.matching(notes)
        #expect(
            sixth == [
                Pitch.Chord(Pitch.Name(.c), .sixth(.major)),
                Pitch.Chord(Pitch.Name(.a), .seventh(.minor), bass: Pitch.Name(.c)),
            ]
        )
        let open = [.c, .d, .g].map { Pitch.Written(Pitch.Name($0), octave: 4) }
        #expect(
            Pitch.Chord.matching(open) == [
                Pitch.Chord(Pitch.Name(.c), .suspended(.second)),
                Pitch.Chord(Pitch.Name(.g), .suspended(.fourth), bass: Pitch.Name(.c)),
            ]
        )
        #expect(Pitch.Chord.matching([]).isEmpty)
    }

    @Test
    func `A chord from intervals keeps them in order and refuses a falling one and fewer than two tones`() throws {
        let third = try Pitch.Interval(.major, 3)
        let fifth = try Pitch.Interval(.perfect, 5)
        let chord = try Pitch.Chord(Pitch.Name(.c), intervals: [fifth, third, third])
        #expect(chord == Pitch.Chord(Pitch.Name(.c), .major))
        #expect(throws: Pitch.Chord.Error.interval) {
            try Pitch.Chord(Pitch.Name(.c), intervals: [-third])
        }
        #expect(throws: Pitch.Chord.Error.size) {
            try Pitch.Chord(Pitch.Name(.c), intervals: [Pitch.Interval]())
        }
        #expect(throws: Pitch.Chord.Error.size) {
            try Pitch.Chord(Pitch.Name(.c), intervals: [Pitch.Interval(.perfect, 1)])
        }
    }

    @Test
    func `A chord names its tones up from the root`() {
        #expect(Pitch.Chord(Pitch.Name(.d), .major).names == [Pitch.Name(.d), Pitch.Name(.f).sharp, Pitch.Name(.a)])
    }

    @Test(arguments: [Pitch.Name(.d), Pitch.Name(.f).flat])
    func `A chord over a bass that is no chord tone has no inversion to turn`(bass: Pitch.Name) {
        let chord = Pitch.Chord(Pitch.Name(.c), .major, bass: bass)
        #expect(chord.inversion == nil)
        for times in [0, 1, -1] as [Integer] {
            #expect(chord.inverted(by: times) == nil)
        }
    }

    @Test
    func `A chord turns by any number of times`() throws {
        let chord = Pitch.Chord(Pitch.Name(.c), .major)
        #expect(chord.inverted(by: -1)?.bass == Pitch.Name(.g))
        #expect(chord.inverted(by: Integer(Int.max) * 3 + 2)?.bass == Pitch.Name(.g))
    }

    @Test
    func `Five names are no chord, and nor are three with one left over`() {
        func written(_ letters: Pitch.Letter...) -> [Pitch.Written] {
            letters.map { Pitch.Written(Pitch.Name($0), octave: 4) }
        }
        #expect(Pitch.Chord.matching(written(.c, .e, .g, .b, .d)).isEmpty)
        #expect(Pitch.Chord.matching(written(.c, .e, .g, .f)).isEmpty)
        #expect(Pitch.Chord.matching(written(.c, .e)).isEmpty)
        #expect(Pitch.Chord.matching(written(.b, .g, .e, .c)) == [Pitch.Chord(Pitch.Name(.c), .seventh(.major))])
    }

    @Test(arguments: [Integer(Int.max), Integer(Int.min)])
    func `A chord sounds from an octave of any number`(octave: Integer) throws {
        let turned = try #require(Pitch.Chord(Pitch.Name(.c), .major).inverted(by: 1)).pitches(from: octave)
        #expect(turned.map(\.octave) == [octave, octave, octave + 1])
        let over = Pitch.Chord(Pitch.Name(.c), .major, bass: Pitch.Name(.d)).pitches(from: octave)
        #expect(over.map(\.octave) == [octave, octave + 1, octave + 1, octave + 1])
    }
}
