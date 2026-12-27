# pitch

Use this package when you need musical pitch as a value: which note a sound is, which notes a scale holds, and how many cycles a second a note is.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/pitch", branch: "main")`
- `.product(name: "Pitch", package: "pitch")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Pitch` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Pitch

- `Pitch` (struct)
- `Pitch.Chord` (struct)
- `Pitch.Chord.Error` (enum)
- `Pitch.Chord.Kind` (enum)
- `Pitch.Chord.Kind.Seventh` (enum)
- `Pitch.Chord.Kind.Sixth` (enum)
- `Pitch.Chord.Kind.Suspension` (enum)
- `Pitch.Class` (struct)
- `Pitch.Interval` (struct)
- `Pitch.Interval.Error` (enum)
- `Pitch.Interval.Quality` (enum)
- `Pitch.Letter` (enum)
- `Pitch.Name` (struct)
- `Pitch.Scale` (struct)
- `Pitch.Scale.Error` (enum)
- `Pitch.Scale.Kind` (enum)
- `Pitch.Scale.Kind.Minor` (enum)
- `Pitch.Scale.Kind.Pentatonic` (enum)
- `Pitch.Scale.Rooted` (struct)
- `Pitch.Tuning` (struct)
- `Pitch.Tuning.Error` (enum)
- `Pitch.Written` (struct)
