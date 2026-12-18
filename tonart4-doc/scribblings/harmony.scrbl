#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open)

@(def ev = make_tonart_eval())

@title(~tag: "harmony"){Harmony}

The forms in this chapter are provided by @rhombusmodname(tonart4).

@section(~tag: "chords"){Chords}

@doc(
  art.object 'chord $pitch $accidental [$quality ...]'
){

 A chord, given by its root and one or more qualities. One
 @rhombus(quality, ~var) says what kind of third the chord has:

 @itemlist(

  @item{@rhombus(major, ~datum) or @rhombus(M, ~datum): a major third.}

  @item{@rhombus(minor, ~datum) or @rhombus(m, ~datum): a minor third.}

  @item{@rhombus(diminished, ~datum) or @rhombus(dim, ~datum): a minor
   third, and a diminished fifth instead of a perfect one.}

  @item{@rhombus(sus, ~datum): no third.}

 )

 Others add a note:

 @itemlist(

  @item{@rhombus(7): a minor seventh.}

  @item{@rhombus((M 7), ~datum): a major seventh.}

  @item{@rhombus(4): a perfect fourth.}

 )

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [interval 0 1]: chord c 0 [M]
              at [interval 1 2]: chord c 0 [m 7]
              at [interval 2 3]: chord c 0 [M (M 7)]
              at [interval 3 4]: chord c 0 [sus 4]
              chord_to_notes 4)
)

}

@doc(
  art.rewriter 'chords $chord_spec ...'
  grammar chord_spec
  | [$pitch $quality ...]
  | [$pitch $accidental $quality ...]
){

 Produces a @rhombus(seq, ~at facade/af) of
 @rhombus(chord, ~at facade/af)s, ready for
 @rhombus(apply_rhythm, ~at facade/af).

}

@doc(
  art.rewriter 'chord_to_notes $octave'
){

 Replaces each @rhombus(chord, ~at facade/af) with its notes, from the
 root in the given @rhombus(octave) upward. Each note also receives an
 @rhombus(index, ~at facade/af), counting up from 0 for the root.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              chords [d m] [g M] [c M]
              rhythm 1 1 2
              apply_rhythm
              chord_to_notes 4)
)

}

@section(~tag: "holes"){Filling in a Rhythm}

These forms separate when something happens from what happens. A
@rhombus(hole, ~at facade/af) stands for something that happens at its
interval, to be decided later.

@doc(
  art.object 'hole'
){

 An empty slot in time.

}

@doc(
  art.rewriter 'rhythm_to_holes'
){

 Replaces each @rhombus(rhythm, ~at facade/af) with a
 @rhombus(hole, ~at facade/af) for each of its durations, one after
 another from the start of the rhythm's own interval.

}

@doc(
  art.rewriter 'fill_holes $head_id'
){

 Puts a copy of the forms named @rhombus(head_id) into each
 @rhombus(hole, ~at facade/af): the ones whose intervals span the whole
 hole. The holes and the original forms are deleted.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [interval 0 4]: chord c 0 [M]
              at [interval 4 8]: chord f 0 [M]
              at [interval 0 4]: rhythm 1.5 1.5 1
              at [interval 4 8]: rhythm 1 1 2
              rhythm_to_holes
              fill_holes chord
              chord_to_notes 4)
)

}

@section(~tag: "keys"){Keys and Scale Degrees}

@doc(
  art.object 'key $pitch $accidental $mode'
){

 A key. The @rhombus(mode) is @rhombus(major, ~datum) (or
 @rhombus(ionian, ~datum) or @rhombus(M, ~datum)),
 @rhombus(minor, ~datum) (or @rhombus(aeolian, ~datum) or
 @rhombus(m, ~datum)), @rhombus(dorian, ~datum),
 @rhombus(phrygian, ~datum), @rhombus(lydian, ~datum),
 @rhombus(mixolydian, ~datum), or @rhombus(locrian, ~datum).

 A key affects the conversions below. It does not add a key signature to
 a score.

}

@doc(
  art.object 'degree $number $accidental $octave'
){

 A note described by its place in a key, where degree 1 is the tonic.
 The @rhombus(octave) is the octave of the tonic that the
 @rhombus(number) counts up from, so in A minor,
 @rhombus(degree 1 0 4, ~datum) is the A above middle C and
 @rhombus(degree 3 0 4, ~datum) is the C above that. Numbers below 1 and
 above 7 continue into the neighboring octaves.

}

@doc(
  art.rewriter 'degree_to_note'
  art.rewriter 'note_to_degree'
){

 Replaces each @rhombus(degree, ~at facade/af) with a
 @rhombus(note, ~at facade/af), or the reverse, using the innermost
 @rhombus(key, ~at facade/af) that surrounds it. If there is none, an
 exception is raised. Converting a note to a degree and back in the same
 key produces the same note with the same spelling.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              key g 0 major
              consecutive [1, note g 0 4] [1, note b 0 4] [1, note f 0 5]
              note_to_degree)
)

}

@close_eval(ev)
