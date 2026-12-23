import Pitch
import Testing

@Suite
struct `Pitch.Tuning Tests` {
    static let piano = Pitch(.a, octave: 0).semitones...Pitch(.c, octave: 8).semitones

    @Test(arguments: piano)
    func `The nearest pitch to a pitch's own frequency is that pitch, in any tuning`(semitones: Int) throws {
        let pitch = Pitch(semitones: semitones)
        for tuning in [Pitch.Tuning.standard, try Pitch.Tuning(Pitch(.c, octave: 4), at: Frequency.hertz(256))] {
            let nearest = try tuning.nearest(to: pitch.frequency(in: tuning))
            #expect(nearest.pitch == pitch)
            #expect(abs(nearest.cents) < 1e-9)
        }
    }

    @Test(arguments: piano)
    func `The nearest pitch changes at the halfway point, fifty cents from both`(semitones: Int) throws {
        let pitch = Pitch(semitones: semitones)
        let tuning = Pitch.Tuning.standard
        let halfway = pitch.frequency() * Pitch.Tuning.ratio(semitones: 1).squareRoot()
        let under = try tuning.nearest(to: halfway * (1 - 1e-9))
        let over = try tuning.nearest(to: halfway * (1 + 1e-9))
        #expect(under.pitch == pitch && abs(under.cents - 50) < 1e-5)
        #expect(over.pitch == pitch.transposed(by: 1) && abs(over.cents + 50) < 1e-5)
        #expect(abs(abs(try tuning.nearest(to: halfway).cents) - 50) < 1e-9)
    }

    @Test
    func `A frequency at the ends of the range has a nearest pitch, and one that is no tone is refused`() throws {
        let low = try Pitch.Tuning(Pitch(.a, octave: 4), at: Frequency.hertz(.leastNonzeroMagnitude))
        #expect(try low.nearest(to: Frequency.hertz(.greatestFiniteMagnitude)).pitch > Pitch(.a, octave: 2000))
        for hertz in [0, -440, .infinity, .nan] as [Double] {
            #expect(throws: Pitch.Tuning.Error.frequency) { try Pitch.Tuning.standard.nearest(to: Frequency.hertz(hertz)) }
        }
    }
}
