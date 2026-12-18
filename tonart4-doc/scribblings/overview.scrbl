#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open
      tonart4/rsound open
      tonart4/strudel open)

@(def ev = make_tonart_eval())
@(def facade_doc = ModulePath 'lib("facade/scribblings/facade.scrbl")')

@title(~tag: "overview"){Overview}

This chapter builds a small piece, a round, to introduce the main parts
of Tonart.

@section(~tag: "overview-notes"){Notes}

A program that uses Tonart starts like this:

@rhombusblock(
  #,(@tt{@"#"lang rhombus/and_meta})
  import:
    tonart4 open
    tonart4/lilypond open
)

A @rhombus(note, ~at facade/af) has a pitch, an accidental, and an
octave. Facade's @rhombus(interval, ~at facade/af) coordinate places it
in time, measured in quarter notes:

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [interval 0 1]: note c 0 4
              at [interval 1 2]: note e -1 4
              at [interval 2 4]: note f 1 4)
)

An accidental is a number of semitones: 0 for a natural note, 1 for a
sharp, and -1 for a flat. Octave 4 starts at middle C.

Any of facade's forms can place notes, such as
@rhombus(consecutive, ~at facade/af), which takes a duration for each
form. Using @rhombus(define_art) to name a program makes it available as
a part of other programs:

@examples(
  ~eval: ev
  ~defn:
    define_art phrase:
      consecutive [1, note c 0 4] [1, note d 0 4] [1, note e 0 4] [1, note c 0 4]
    define_art answer:
      consecutive [1, note e 0 4] [1, note f 0 4] [2, note g 0 4]
    define_art tune:
      at [interval 0 4]: phrase
      at [interval 4 8]: phrase
      at [interval 8 12]: answer
      at [interval 12 16]: answer
  ~repl:
    engrave(realize music_lilypond: tune)
)

@section(~tag: "overview-voices"){Voices}

The @rhombus(voice, ~at facade/af) coordinate says which part a form
belongs to. A score has a staff for each voice. In a round, each voice
sings the same tune, starting later than the one before:

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [voice first]:
                tune
              at [voice second, interval 8 24]:
                tune)
)

A @tech(~doc: facade_doc){rewriter} affects the forms that are within its own coordinates, so a program can
change one voice and leave the others alone:

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [voice first]:
                phrase
              at [voice second]:
                phrase
                transpose -12)
)

@section(~tag: "overview-keys"){Keys}

A @rhombus(degree, ~at facade/af) is a note described by its place in
the surrounding @rhombus(key, ~at facade/af). The
@rhombus(degree_to_note, ~at facade/af) rewriter works out the pitches,
so changing the key changes the piece. In the minor mode, this tune is
the one in the third movement of Mahler's first symphony:

@examples(
  ~eval: ev
  ~defn:
    define_art tune_degrees:
      consecutive [1, degree 1 0 4] [1, degree 2 0 4] [1, degree 3 0 4] [1, degree 1 0 4]
  ~repl:
    engrave(realize music_lilypond:
              key c 0 major
              tune_degrees
              degree_to_note)
    engrave(realize music_lilypond:
              key d 0 minor
              tune_degrees
              degree_to_note)
)

@section(~tag: "overview-chords"){Chords and Rhythm}

Chords, too, are forms to transform. This program gives four chords a
rhythm, and then replaces each chord with its notes:

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              chords [c M] [a m] [f M] [g M]
              rhythm 3 1 2 2
              apply_rhythm
              chord_to_notes 3)
)

@section(~tag: "overview-realizing"){Scores and Sound}

A program does not commit to a result. The
@rhombusmodname(tonart4/lilypond) library realizes notes as a score,
@rhombusmodname(tonart4/strudel) realizes them as a program for the
Strudel live-coding environment, and @rhombusmodname(tonart4/rsound)
realizes tones as a sound that Racket can play. The @rhombus(note_to_tone, ~at facade/af) rewriter turns notes
into tones, and facade's @rhombus(dump, ~at facade/af) realizer is a way to
see the forms themselves:

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              phrase
              note_to_tone)
)

Music can also come from a notation program, by way of a MusicXML file;
see @secref("musicxml").

@close_eval(ev)
