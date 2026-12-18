#lang rhombus/scribble/manual

@(import:
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/strudel open)

@title(~tag: "strudel"){Strudel Forms}

@docmodule(tonart4/strudel)

The @rhombusmodname(tonart4/strudel) library provides forms that shape
how music is written as code for
@hyperlink("https://strudel.cc"){Strudel}, a live-coding environment. It
provides only the forms: the realizer that writes a Strudel program is
not part of Tonart yet.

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

 A pattern written directly in Strudel, as a string.

}
