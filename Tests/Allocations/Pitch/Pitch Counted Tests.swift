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

        @Test
        func `Note names, written pitches, intervals and the nearest pitch`() throws {
            let name = Pitch.Name(.b, alteration: 1)
            let written = Pitch.Written(name, octave: 3)
            let other = Pitch.Written(Pitch.Name(.e, alteration: -1), octave: 5)
            let interval = try Pitch.Interval(.minor, 10)
            Self.record("Pitch.Letter.class", expected: 0) { Benchmark.consume(Pitch.Letter.g.class) }
            Self.record("Pitch.Letter.transposed(by:)", expected: 0) { Benchmark.consume(Pitch.Letter.g.transposed(by: -9)) }
            Self.record("Pitch.Name.init(_:)", expected: 0) { Benchmark.consume(Pitch.Name(.b)) }
            Self.record("Pitch.Name.init(_:alteration:)", expected: 0) { Benchmark.consume(Pitch.Name(.b, alteration: 1)) }
            Self.record("Pitch.Name.sharp", expected: 0) { Benchmark.consume(name.sharp) }
            Self.record("Pitch.Name.flat", expected: 0) { Benchmark.consume(name.flat) }
            Self.record("Pitch.Name.class", expected: 0) { Benchmark.consume(name.class) }
            Self.record("Pitch.Written.init(_:octave:)", expected: 0) { Benchmark.consume(Pitch.Written(name, octave: 3)) }
            Self.record("Pitch.Written.pitch", expected: 0) { Benchmark.consume(written.pitch) }
            Self.record("Pitch.Written.interval(to:)", expected: 0) { Benchmark.consume(written.interval(to: other)) }
            Self.record("Pitch.Written.transposed(by:)", expected: 0) { Benchmark.consume(written.transposed(by: interval)) }
            Self.record("Pitch.Interval.init(_:_:)", expected: 0) {
                do {
                    Benchmark.consume(try Pitch.Interval(.minor, 10))
                } catch {}
            }
            Self.record("Pitch.Interval.number", expected: 0) { Benchmark.consume(interval.number) }
            Self.record("Pitch.Interval.quality", expected: 0) { Benchmark.consume(interval.quality) }
            Self.record("Pitch.Interval.inversion", expected: 0) { Benchmark.consume(interval.inversion) }
            Self.record("Pitch.Interval.prefix -(_:)", expected: 0) { Benchmark.consume(-interval) }
            Self.record("Pitch.Tuning.nearest(to:)", expected: 0) {
                do {
                    let nearest = try Pitch.Tuning.standard.nearest(to: Frequency.hertz(261))
                    Benchmark.consume(nearest.pitch)
                    Benchmark.consume(nearest.cents)
                } catch {}
            }
        }

        @Test
        func `Chords and rooted scales`() throws {
            let scale = Pitch.Scale.Rooted(Pitch.Name(.c), .ionian)
            let intervals = [try Pitch.Interval(.perfect, 5), try Pitch.Interval(.major, 3)]
            let sounded = [Pitch.Name(.c), Pitch.Name(.e), Pitch.Name(.g)].map { Pitch.Written($0, octave: 4) }
            Self.record("Pitch.Chord.init(_:intervals:bass:)", expected: 1) {
                do {
                    Benchmark.consume(try Pitch.Chord(Pitch.Name(.c), intervals: intervals))
                } catch {}
            }
            Self.record("Pitch.Chord.matching(_:)", expected: 1) { Benchmark.consume(Pitch.Chord.matching(sounded)) }
            Self.record("Pitch.Scale.Rooted.scale", expected: 1) { Benchmark.consume(scale.scale) }
            Self.record("Pitch.Scale.Rooted.chord(at:)", expected: 1) { Benchmark.consume(scale.chord(at: 1)) }
            Self.record("Pitch.Scale.Rooted.chord(at:size:)", expected: 1) { Benchmark.consume(scale.chord(at: 4, size: 4)) }
        }
    }
#endif
