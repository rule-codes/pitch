import Pitch
import Testing

private let letters = Pitch.Letter.allCases

private let roots: [Pitch.Name] = letters.flatMap { letter in
    (-1...1).map { Pitch.Name(letter, alteration: Integer($0)) }
}

private func steps(_ kind: Pitch.Scale.Kind) -> [Int] {
    switch kind {
    case .ionian, .dorian, .phrygian, .lydian, .mixolydian, .aeolian, .locrian, .minor: [0, 1, 2, 3, 4, 5, 6]
    case .pentatonic(.major): [0, 1, 2, 4, 5]
    case .pentatonic(.minor): [0, 2, 3, 4, 6]
    case .blues: [0, 2, 3, 4, 4, 6]
    case .whole: [0, 1, 2, 3, 4, 5]
    case .chromatic: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6]
    }
}

private func semitones(_ kind: Pitch.Scale.Kind) -> [Int] {
    switch kind {
    case .ionian: [0, 2, 4, 5, 7, 9, 11]
    case .dorian: [0, 2, 3, 5, 7, 9, 10]
    case .phrygian: [0, 1, 3, 5, 7, 8, 10]
    case .lydian: [0, 2, 4, 6, 7, 9, 11]
    case .mixolydian: [0, 2, 4, 5, 7, 9, 10]
    case .aeolian: [0, 2, 3, 5, 7, 8, 10]
    case .locrian: [0, 1, 3, 5, 6, 8, 10]
    case .minor(.harmonic): [0, 2, 3, 5, 7, 8, 11]
    case .minor(.melodic): [0, 2, 3, 5, 7, 9, 11]
    case .pentatonic(.major): [0, 2, 4, 7, 9]
    case .pentatonic(.minor): [0, 3, 5, 7, 10]
    case .blues: [0, 3, 5, 6, 7, 10]
    case .whole: [0, 2, 4, 6, 8, 10]
    case .chromatic: Array(0..<12)
    }
}

@Suite
struct `Pitch.Scale.Rooted Tests` {
    @Test(arguments: Pitch.Scale.Kind.allCases)
    func `Every scale on every root has the right letters and sounds`(kind: Pitch.Scale.Kind) {
        for root in roots {
            let scale = Pitch.Scale.Rooted(root, kind)
            let names = scale.names
            #expect(names.first == root)
            #expect(names.map { ($0.letter.rawValue - root.letter.rawValue + 7) % 7 } == steps(kind))
            #expect(names.map { ($0.class.semitones - root.class.semitones + 12) % 12 } == semitones(kind))
            #expect(scale.scale.classes.count == names.count)
            #expect(names.allSatisfy { scale.scale.contains($0.class) })
        }
    }

    @Test
    func `Seven sharps and seven flats spell their keys`() {
        let sharp = Pitch.Scale.Rooted(Pitch.Name(.c).sharp, .ionian).names
        #expect(sharp == letters.map { Pitch.Name($0).sharp })
        let flat = Pitch.Scale.Rooted(Pitch.Name(.c).flat, .ionian).names
        #expect(flat == letters.map { Pitch.Name($0).flat })
    }

    @Test
    func `Degrees run over octaves`() {
        let scale = Pitch.Scale.Rooted(Pitch.Name(.b), .ionian)
        #expect(scale.pitch(at: 0, from: 3) == Pitch.Written(Pitch.Name(.b), octave: 3))
        #expect(scale.pitch(at: 7, from: 3) == Pitch.Written(Pitch.Name(.b), octave: 4))
        #expect(scale.pitch(at: -7, from: 3) == Pitch.Written(Pitch.Name(.b), octave: 2))
        #expect(scale.pitch(at: 1, from: 3) == Pitch.Written(Pitch.Name(.c).sharp, octave: 4))
    }

    @Test
    func `The chord on each degree of a major scale`() {
        let scale = Pitch.Scale.Rooted(Pitch.Name(.c), .ionian)
        let triads = (0..<7).map { scale.chord(at: Integer($0)).kind }
        #expect(triads == [.major, .minor, .minor, .major, .major, .minor, .diminished])
        let sevenths = (0..<7).map { scale.chord(at: Integer($0), size: 4).kind }
        #expect(
            sevenths == [
                .seventh(.major), .seventh(.minor), .seventh(.minor), .seventh(.major),
                .seventh(.dominant), .seventh(.minor), .seventh(.half),
            ]
        )
        #expect((0..<7).map { scale.chord(at: Integer($0)).root } == scale.names)
    }

    @Test
    func `A rooted scale as a scale has its classes in order up from C`() {
        #expect(Pitch.Scale.Rooted(Pitch.Name(.g), .ionian).scale.classes == [.c, .d, .e, .f.sharp, .g, .a, .b])
    }

    @Test
    func `A degree below the root and an octave of any size name a pitch`() {
        let scale = Pitch.Scale.Rooted(Pitch.Name(.c), .pentatonic(.major))
        #expect(scale.pitch(at: -1, from: 4) == Pitch.Written(Pitch.Name(.a), octave: 3))
        let size = Integer(Int.max)
        #expect(scale.pitch(at: size * 5 + 1, from: size) == Pitch.Written(Pitch.Name(.d), octave: size * 2))
        #expect(scale.chord(at: size * 5) == scale.chord(at: 0))
    }

    @Test
    func `A chord on a degree has as many tones as its size, and no fewer than two`() {
        let scale = Pitch.Scale.Rooted(Pitch.Name(.c), .ionian)
        #expect([0, 1, 2, 3, 255].map { scale.chord(at: 1, size: $0).names.count } == [2, 2, 2, 3, 255])
    }
}
