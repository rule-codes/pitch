#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Pitch
    import Testing

    extension Allocations {
        @Test
        func `Pitch, class, scale and tuning`() throws {
            let pitch = Pitch(.e, octave: 4)
            let other = Pitch(.a, octave: 3)
            let classes: [Pitch.Class] = [.g, .c, .e, .c]
            let scale = try Pitch.Scale(classes)
            let tuning = try Pitch.Tuning(other, at: Frequency.hertz(432))
            Self.record("Pitch.init(_:octave:)", expected: 0) { Benchmark.consume(Pitch(.e, octave: 4)) }
            Self.record("Pitch.init(semitones:)", expected: 0) { Benchmark.consume(Pitch(semitones: 61)) }
            Self.record("Pitch.semitones", expected: 0) { Benchmark.consume(pitch.semitones) }
            Self.record("Pitch.transposed(by:)", expected: 0) { Benchmark.consume(pitch.transposed(by: -14)) }
            Self.record("Pitch.<(_:_:)", expected: 0) { Benchmark.consume(other < pitch) }
            Self.record("Pitch.frequency(in:)", expected: 0) { Benchmark.consume(pitch.frequency(in: tuning)) }
            Self.record("Pitch.Class.init(_:)", expected: 0) { Benchmark.consume(Pitch.Class(-3)) }
            Self.record("Pitch.Class.transposed(by:)", expected: 0) { Benchmark.consume(Pitch.Class.b.transposed(by: 5)) }
            Self.record("Pitch.Scale.init(_:)", expected: 1) {
                do {
                    Benchmark.consume(try Pitch.Scale(classes))
                } catch {}
            }
            Self.record("Pitch.Scale.pitch(at:from:)", expected: 0) { Benchmark.consume(scale.pitch(at: -4, from: 4)) }
            Self.record("Pitch.Scale.contains(_:)", expected: 0) { Benchmark.consume(scale.contains(.e)) }
            Self.record("Pitch.Tuning.init(_:at:)", expected: 0) {
                do {
                    Benchmark.consume(try Pitch.Tuning(other, at: Frequency.hertz(432)))
                } catch {}
            }
            Self.record("Pitch.Tuning.ratio(semitones:)", expected: 0) { Benchmark.consume(Pitch.Tuning.ratio(semitones: 7)) }
        }
    }
#endif
