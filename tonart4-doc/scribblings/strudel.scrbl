#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/strudel open)

@(def ev = make_tonart_eval())

@title(~tag: "strudel"){Strudel}

@docmodule(tonart4/strudel)

The @rhombusmodname(tonart4/strudel) library realizes music as a program
for @hyperlink("https://strudel.cc"){Strudel}, a live-coding environment
that runs in a web browser. Paste the program into Strudel to play it
and to change it while it plays.

@doc(
  art.realizer 'music_strudel'
){

 Produces a string of Strudel code that plays the music in a context,
 including the music inside @rhombus(music, ~at facade/af) and other
 embeddings, and repeats it:

 @itemlist(

  @item{Each @rhombus(voice, ~at facade/af) becomes a pattern with a name
   of its own. One Strudel cycle is a quarter note.}

  @item{Both @rhombus(note, ~at facade/af)s and
   @rhombus(degree, ~at facade/af)s are played. A degree stays a degree
   in the result, with its @rhombus(key, ~at facade/af) defined at the
   top, so that changing the key in Strudel changes the music.}

  @item{The sound of a note comes from the innermost
   @rhombus(patch, ~at facade/af) or
   @rhombus(instrument, ~at facade/af) that surrounds it, or else it is
   a square wave. A @rhombus(volume, ~at facade/af),
   @rhombus(pan, ~at facade/af), @rhombus(unison, ~at facade/af), or
   @rhombus(detune, ~at facade/af) that surrounds it applies, too.}

  @item{A @rhombus(tempo, ~at facade/af) without an interval sets the
   tempo, which is otherwise 120. Tempos with intervals change it during
   the music.}

 )

@examples(
  ~eval: ev
  ~repl:
    println(realize music_strudel:
              tempo 90
              key d 0 minor
              at [voice melody]:
                consecutive [1, degree 1 0 4] [1, degree 3 0 4]
                patch "pluck"
              at [voice bass]:
                at [interval 0 2]: note d 0 2
                instrument "sawtooth"
                volume 0.5)
)

}

@doc(
  art.object 'patch $name'
){

 Chooses a named sound for the notes that are within its coordinates,
 as @rhombus(instrument, ~at facade/af) does for a plain synthesizer or
 sample. The names are @rhombus("dx_ep"), @rhombus("bell"),
 @rhombus("warm_pad"), @rhombus("glass_pad"), @rhombus("dark_drone"),
 @rhombus("breath"), @rhombus("wind"), @rhombus("supersaw_lead"),
 @rhombus("square_lead"), @rhombus("chip"), @rhombus("talking"),
 @rhombus("pluck"), @rhombus("sub_bass"), @rhombus("fm_bass"),
 @rhombus("acid"), @rhombus("reese"), @rhombus("big_bass"),
 @rhombus("growl"), and @rhombus("808").

}

@doc(
  art.object 'strudel_suffix $code'
){

 Adds Strudel @rhombus(code), a string such as @rhombus(".room(0.5)"),
 to the end of the pattern for the notes that are within its
 coordinates.

}

@doc(
  art.object 'strudel $code'
){

 A pattern written directly in Strudel, as a string. With an
 @rhombus(interval, ~at facade/af), the pattern starts at the beginning
 of the interval and is silent outside it.

@examples(
  ~eval: ev
  ~repl:
    println(realize music_strudel:
              at [interval 0 4]: note c 0 3
              at [interval 2 4]: strudel "s(\"bd*2\")")
)

}

@close_eval(ev)
