# tonart4

A language for music in Rhombus, built with
[facade](https://github.com/jagen31/facade).

A piece is a program of notes, chords, keys, and other musical forms,
placed in time and in voices. Rewriters transform it, and realizers turn
it into a score or a sound. Tonart4 is the fourth version of Tonart; the
third, tonart3, is a Racket library.

```
#lang rhombus/and_meta
import:
  tonart4 open
  tonart4/lilypond open

define_art tune:
  consecutive [1, degree 1 0 4] [1, degree 2 0 4] [1, degree 3 0 4] [1, degree 1 0 4]

def score:
  realize music_lilypond:
    key d 0 minor
    at [voice first]: tune
    at [voice second, interval 4 8]: tune
    degree_to_note

lilypond_png(score, "/tmp", "round")
```

It can also import MusicXML, play music through
[rsound](https://docs.racket-lang.org/rsound/), and write music as a
program for [Strudel](https://strudel.cc). Making images of scores
requires [LilyPond](https://lilypond.org).

## Documentation

The manual, *Tonart: Music in Rhombus*, is at
<https://docs.racket-lang.org/tonart4/>. To read it locally, install the
package and run `raco docs tonart4`.

## Installing

```
raco pkg install tonart4
```

To work on a checkout instead:

```
raco pkg install --link tonart4-lib/ tonart4-doc/ tonart4/
raco test tonart4-lib/tests
```

The repository holds three packages: `tonart4-lib` (the library),
`tonart4-doc` (the manual), and `tonart4`, which installs both.

The scores in the manual are pictures in
`tonart4-doc/scribblings/scores`, named by a hash of their source.
Building the manual engraves any that are missing, which needs LilyPond,
so commit new ones after changing an example.

## License

MIT; see [LICENSE.md](LICENSE.md).
