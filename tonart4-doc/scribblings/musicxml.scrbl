#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open
      tonart4/musicxml:
        open
        except: voice time_sig)

@(def ev = make_tonart_eval())

@title(~tag: "musicxml"){Importing Scores}

@docmodule(tonart4/musicxml)

The @rhombusmodname(tonart4/musicxml) library reads MusicXML, a file
format that most notation programs can export. It also lets a score
carry Tonart forms as text: lyrics and staff text in the score can
become part of the program.

@doc(
  art.rewriter 'load_musicxml $path [$voice_id, ...]'
  art.rewriter 'musicxml_to_tonart'
){

 The @rhombus(load_musicxml, ~at facade/af) rewriter reads an
 uncompressed MusicXML file. The @rhombus(path) is a string, and a
 relative path is relative to the file that contains the program. The
 @rhombus(voice_id)s name the parts of the score, in order; parts
 without a name are left out. The result is a direct representation of
 the file, which @rhombus(musicxml_to_tonart, ~at facade/af) converts to
 @rhombus(note, ~at facade/af)s and
 @rhombus(music_rest, ~at facade/af)s in a
 @rhombus(music, ~at facade/af).

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              load_musicxml "sample.musicxml" [melody]
              musicxml_to_tonart)
)

 The converted notes are inside a @rhombus(music, ~at facade/af), so
 rewriters for them belong in a
 @rhombus(rewrite_in_music, ~at facade/af):

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              load_musicxml "sample.musicxml" [melody]
              musicxml_to_tonart
              rewrite_in_music: transpose 2)
)

 Chords and tied notes are supported, and tied notes become a single
 note. Each part is read as one line of music: a part that uses
 MusicXML's @tt{backup} or @tt{forward} elements to write several lines
 on a staff is not read correctly.

}

@section(~tag: "directions"){Directions}

@doc(
  art.object 'direction $text'
  art.rewriter 'interpret_directions'
){

 A @rhombus(direction, ~at facade/af) is text from a score, placed at an
 @rhombus(instant, ~at facade/af). The
 @rhombus(musicxml_to_tonart, ~at facade/af) rewriter produces one for
 each piece of staff text, and one for each lyric, with text that
 describes a @rhombus(lyric, ~at facade/af) form.

 The @rhombus(interpret_directions, ~at facade/af) rewriter parses the
 text of each direction as Tonart forms and puts the forms in its place.
 The text may have parentheses around each form. A direction that does
 not start with the name of an art form, such as an ordinary tempo
 marking, is left as it is.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              load_musicxml "sample.musicxml" [melody]
              musicxml_to_tonart
              interpret_directions)
)

}

@doc(
  art.object 'set ($form)'
  art.object 'reset'
  art.rewriter 'do_set'
){

 Staff text has a place in a score but no length. A
 @rhombus(set, ~at facade/af) says that @rhombus(form) holds from that
 point on. The @rhombus(do_set, ~at facade/af) rewriter gives each one's
 @rhombus(form) an @rhombus(interval, ~at facade/af) that lasts until
 the next @rhombus(reset, ~at facade/af), or until the end of the music
 if there is none.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [interval 0 8]: note c 0 4
              at [instant 0]: direction "set (name theme)"
              at [instant 4]: direction "reset"
              interpret_directions
              do_set)
)

}

@close_eval(ev)
