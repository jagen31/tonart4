#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open)

@(def ev = make_tonart_eval())

@title(~tag: "lilypond"){Scores}

@docmodule(tonart4/lilypond)

The @rhombusmodname(tonart4/lilypond) library realizes music as a score
in the language of @hyperlink("https://lilypond.org"){LilyPond}, and can
run LilyPond to make an image. Making an image requires LilyPond to be
installed; producing source for it does not.

@doc(
  art.realizer 'music_lilypond'
){

 Produces a string of LilyPond source for the notes in a context,
 including those inside @rhombus(music, ~at facade/af) and other
 embeddings:

 @itemlist(

  @item{There is a staff for each @rhombus(voice, ~at facade/af), in the
   order in which they first appear, with a bass clef for a voice that is
   mostly below middle C and a treble clef otherwise.}

  @item{Intervals are in quarter notes. Durations are rounded to
   thirty-second notes, split at bar lines, and tied. Tuplets are not
   supported.}

  @item{Notes of a voice that share an interval form a chord, and notes
   that overlap in other ways are written as separate lines on the same
   staff.}

  @item{Gaps between notes are filled with rests.}

  @item{The first @rhombus(time_sig, ~at facade/af) sets the time
   signature. Without one, the time signature is 4/4.}

  @item{@rhombus(lyric, ~at facade/af),
   @rhombus(perf_text, ~at facade/af), and
   @rhombus(image, ~at facade/af) forms are added to the staves.}

 )

@examples(
  ~eval: ev
  ~repl:
    println(realize music_lilypond:
              at [interval 0 2]: note c 0 4
              at [interval 2 5]: note d 0 4)
    engrave(realize music_lilypond:
              at [interval 0 2]: note c 0 4
              at [interval 2 5]: note d 0 4)
)

}

@doc(
  fun lilypond_png(source :: String, dir :: String, name :: String)
    :: String
  fun lilypond_svg(source :: String, dir :: String, name :: String)
    :: String
){

 Writes @rhombus(source) to a file called @rhombus(name) in the
 directory @rhombus(dir), which must exist, and runs LilyPond to make an
 image of a page beside it. The result is the path of the image.

@rhombusblock(
  lilypond_png(realize music_lilypond:
                 at [interval 0 4]: note c 0 4,
               "/tmp", "one_note")
)

}

@section(~tag: "score-text"){Words and Images}

@doc(
  art.rewriter 'lyrics $syllable ...'
){

 Produces a @rhombus(lyric, ~at facade/af) for each
 @rhombus(syllable), a string. The syllables are sung on the notes of
 the voice that the lyrics belong to, one for each note. Two strings
 are special: @rhombus("--") draws a hyphen between the syllables of a
 word, and @rhombus("__") draws a line after a syllable that is held.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [voice solo]:
                consecutive [2, note c 0 4] [2, note d 0 4] [2, note e 0 4] [2, note c 0 4]
                lyrics "Frè" "--" "re" "Jac" "--" "ques")
)

}

@doc(
  art.object 'perf_text $text'
){

 A direction to the performer, drawn in bold above the top staff at the
 start of its interval.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              consecutive [2, note c 0 4] [2, note g 0 4]
              at [interval 2 4]: perf_text "slower")
)

}

@doc(
  art.object 'image $path'
){

 An image to draw above the staff of its voice at the start of its
 interval. The @rhombus(path) is a string that names a PNG or EPS file.

}

@section(~tag: "lilypond-helpers"){Building Other Realizers}

A realizer that uses scores as part of something larger can call these
meta-time functions.

@doc(
  ~meta
  fun notes_to_lilypond(events :: List.of(Syntax),
                        bar_length :: Real = 4,
                        start :: maybe(Real) = #false,
                        texts :: List.of(Syntax) = []) :: String
){

 Converts @rhombus(events), a list of @rhombus(note, ~at facade/af) and
 @rhombus(music_rest, ~at facade/af) forms, to LilyPond source for the
 contents of one staff. The @rhombus(bar_length) is in quarter notes. If
 the first event is later than @rhombus(start), the staff begins with a
 rest. The @rhombus(texts) are @rhombus(perf_text, ~at facade/af) forms.

}

@doc(
  ~meta
  fun notes_to_staves(events :: List.of(Syntax),
                      bar_length :: Real = 4,
                      images :: List.of(Syntax) = [],
                      time_signature :: maybe(String) = #false,
                      lyrics :: List.of(Syntax) = [],
                      texts :: List.of(Syntax) = []) :: String
  fun ly_document_staves(staves :: String) :: String
){

 The @rhombus(notes_to_staves) function converts @rhombus(events) to
 LilyPond source for a staff for each voice. The
 @rhombus(time_signature) is in LilyPond's notation, such as
 @rhombus("3/4"). The @rhombus(ly_document_staves) function makes
 staves into a complete document.

@examples(
  ~eval: ev
  ~defn:
    define_realizer waltz_score:
      fun (context):
        def notes = context_ref_all_nested(context, #'note)
        ly_document_staves(notes_to_staves(notes, 3, [], "3/4"))
  ~repl:
    engrave(realize waltz_score:
              consecutive [1, note c 0 4] [1, note e 0 4] [1, note g 0 4])
)

}

@doc(
  ~meta
  fun engrave_cropped(source :: String, dir :: String, name :: String,
                      format :: String) :: String
  fun engrave_cropped_all(jobs :: List.of(List)) :: List.of(String)
){

 Runs LilyPond during compilation to make an image that is trimmed to
 the music. The @rhombus(format) is @rhombus("png") or
 @rhombus("svg"), and the result is the path of the image. LilyPond does
 not run again when @rhombus(dir) already has an image of the same
 source. The @rhombus(engrave_cropped_all) function makes many PNG images
 at once, in parallel. Each of the @rhombus(jobs) is a list of a source,
 a directory, and a name.

}

@close_eval(ev)
