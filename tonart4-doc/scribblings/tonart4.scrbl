#lang rhombus/scribble/manual

@(import:
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open)

@(def facade_doc = ModulePath 'lib("facade/scribblings/facade.scrbl")')

@title(~category: #'#{other-library}){Tonart: Music in Rhombus}

@docmodule(tonart4)

The @rhombusmodname(tonart4) library is a language for music, built with
@rhombusmodname(facade). A piece is a program of notes, chords, keys,
and other musical forms, placed in time and in voices. The program can
be transformed with rewriters---transposed, harmonized, laid out
according to a rhythm---and then realized as a score or as sound.

This manual assumes some familiarity with facade's programs,
coordinates, rewriters, and realizers, which are introduced in the
@secref(~doc: facade_doc, "overview") chapter of facade's manual.
The @rhombusmodname(tonart4) module also provides everything from
@rhombusmodname(facade), so a program needs to import only
@rhombusmodname(tonart4).

Tonart4 is the fourth version of Tonart. The third, tonart3, is a Racket
library.

Examples in this manual show scores with a function named
@rhombus(engrave, ~datum), which runs LilyPond on the source that
@rhombus(music_lilypond, ~at facade/af) produces and returns the result
as a picture. A program can use @rhombus(lilypond_png) in the same way.

This manual describes version 0.1 of @rhombusmodname(tonart4). Its
interface may change in later versions, and the forms in
@secref("organ") are the most likely to change.

@table_of_contents()

@include_section("overview.scrbl")
@include_section("notes.scrbl")
@include_section("harmony.scrbl")
@include_section("lilypond.scrbl")
@include_section("musicxml.scrbl")
@include_section("rsound.scrbl")
@include_section("strudel.scrbl")
@include_section("organ.scrbl")
