#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open
      tonart4/rsound open
      tonart4/strudel open)

@(def ev = make_tonart_eval())

@title(~tag: "notes"){Notes and Music}

The forms in this chapter are provided by @rhombusmodname(tonart4).

@section(~tag: "note-objects"){Notes, Tones, and Rests}

@doc(
  art.object 'note $pitch $accidental $octave'
){

 A note. The @rhombus(pitch) is a letter from @rhombus(a, ~datum) to
 @rhombus(g, ~datum), the @rhombus(accidental) is a number of semitones
 to raise it by, and the @rhombus(octave) is a number, where octave 4
 starts at middle C.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              consecutive [1, note a 0 4] [1, note b -1 4] [2, note c 1 5])
)

}

@doc(
  art.object 'music_rest'
){

 A rest. Gaps between notes are shown as rests without it, so a
 @rhombus(music_rest, ~at facade/af) is needed only to make a passage
 last longer than its notes.

}

@doc(
  art.object 'tone $frequency'
  art.object 'midi $number'
){

 A tone with a @rhombus(frequency) in Hertz, or a note given by its MIDI
 @rhombus(number), where middle C is 60.

}

@doc(
  art.rewriter 'tones $frequency ...'
){

 Produces a @rhombus(tone, ~at facade/af) for each
 @rhombus(frequency), each lasting one unit of time.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump: tones 440 660 880)
)

}

@section(~tag: "voices"){Voices}

@doc(
  art.coordinate 'voice $id ...'
){

 Says which part a form belongs to. Merging two voices takes their
 union. A form is within a voice when the form's @rhombus(id)s include
 all of the voice's.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              at [voice alto]:
                consecutive [2, note e 0 4] [2, note f 0 4]
              at [voice bass]:
                consecutive [2, note c 0 3] [2, note f 0 2])
)

}

@section(~tag: "conversion"){Converting and Transposing}

Each of these rewriters replaces the notes in the context so far that
are within its own coordinates. The new forms keep the coordinates of
the old ones.

@doc(
  art.rewriter 'note_to_tone'
  art.rewriter 'note_to_midi'
){

 Replaces each @rhombus(note, ~at facade/af) with a
 @rhombus(tone, ~at facade/af) or with a @rhombus(midi, ~at facade/af).
 Frequencies are in twelve-tone equal temperament, with A above middle C
 at 440 Hz.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [interval 0 1]: note a 0 4
              at [interval 1 2]: note c 0 5
              note_to_tone)
    println(realize dump:
              at [interval 0 1]: note a 0 4
              at [interval 1 2]: note c 0 5
              note_to_midi)
)

}

@doc(
  art.rewriter 'transpose $semitones'
){

 Moves each @rhombus(note, ~at facade/af) by @rhombus(semitones), which
 can be negative. The results are always spelled with sharps.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              consecutive [1, note c 0 4] [1, note e 0 4] [2, note g 0 4]
              transpose 3)
)

}

@doc(
  ~meta
  fun note_freq(form :: Syntax) :: Real
){

 Returns the frequency of a @rhombus(note, ~at facade/af) form.

}

@section(~tag: "music"){Holding Music}

@doc(
  art.embedding 'music:
                   $form
                   ...'
){

 Holds a passage of music as a unit. The @rhombus(form)s are rewritten
 in a context of their own, so a rewriter outside the
 @rhombus(music, ~at facade/af) does not see its notes. Realizers that
 come with Tonart look inside it.

}

@doc(
  art.rewriter 'rewrite_in_music:
                  $form
                  ...'
){

 Runs the @rhombus(form)s inside each @rhombus(music, ~at facade/af) in
 the context so far that is within the coordinates of the
 @rhombus(rewrite_in_music, ~at facade/af) form, as if they appeared at
 the end of its body.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              music:
                consecutive [2, note c 0 4] [2, note d 0 4]
              rewrite_in_music: transpose 7)
)

}

@doc(
  art.rewriter 'inline_music_seq'
){

 Replaces each @rhombus(seq, ~at facade/af) of
 @rhombus(music, ~at facade/af) forms with the contents of the
 @rhombus(music, ~at facade/af) forms, placed one after another. Each
 one lasts until the end of its last form.

@examples(
  ~eval: ev
  ~defn:
    define_art bar:
      consecutive [1, note c 0 4] [1, note e 0 4] [2, note g 0 4]
  ~repl:
    engrave(realize music_lilypond:
              seq:
                ix__:
                  music: bar
                  music:
                    bar
                    transpose 5
                  music: bar
              inline_music_seq)
)

}

@section(~tag: "markings"){Markings}

These objects describe the music around them. A marking applies to the
notes that are within its coordinates: a @rhombus(volume, ~at facade/af)
in a @rhombus(voice, ~at facade/af) applies to that voice, and one with
no coordinates applies to everything in the same context. Each realizer
reads the markings that make sense for it and ignores the others.

@doc(
  art.object 'time_sig $beats $unit'
){

 A time signature. Read by
 @rhombus(music_lilypond, ~at facade/af), which uses only the first one
 in a program.

@examples(
  ~eval: ev
  ~repl:
    engrave(realize music_lilypond:
              time_sig 3 4
              consecutive [1, note c 0 5] [1, note b 0 4] [1, note a 0 4] [3, note g 0 4])
)

}

@doc(
  art.object 'lyric $syllable'
){

 A syllable, as a string, to sing on one note. See
 @rhombus(lyrics, ~at facade/af).

}

@doc(
  art.object 'volume $level'
){

 A volume, where 1 is the default. Read by
 @rhombus(music_rsound, ~at facade/af) and
 @rhombus(music_strudel, ~at facade/af).

}

@doc(
  art.object 'tuning $id'
){

 A tuning. The only tuning so far is twelve-tone equal temperament,
 which is used whether or not a @rhombus(tuning, ~at facade/af) is
 present.

}

@doc(
  art.object 'tempo $bpm'
  art.object 'instrument $name'
  art.object 'pan $position'
  art.object 'unison $count'
  art.object 'detune $amount'
){

 A tempo in quarter notes per minute; a synthesizer or sample name, as a
 string; a stereo position from 0 to 1; and a number of voices to stack
 and the spread between them. Read by
 @rhombus(music_strudel, ~at facade/af).

}

@doc(
  art.object 'channel $number'
  art.object 'full_midi $number $velocity $channel'
){

 A MIDI channel and a complete MIDI message. These are for realizers in
 other libraries. The realizers that come with Tonart do not read them.

}

@section(~tag: "hammer"){Recorded Performances}

@doc(
  art.rewriter 'quantum_hammer'
){

 Turns the notes of a recorded performance into notation that can be
 read. It finds the beat that the player kept, moves the notes onto a
 grid that follows it, lines up the notes of ragged chords, chooses
 plain durations, and spells pitches for an estimated key. Other forms
 that have an @rhombus(interval, ~at facade/af) or an
 @rhombus(instant, ~at facade/af) move along with the notes.

 The beat is estimated from all of the notes that are within the
 rewriter's coordinates. When several voices were recorded together, use
 one @rhombus(quantum_hammer, ~at facade/af) for all of them, so that
 they stay together.

@examples(
  ~eval: ev
  ~defn:
    define_art take:
      at [interval 0.02 0.95]: note c 0 4
      at [interval 1.04 1.4]: note d 0 4
      at [interval 1.52 1.9]: note e 0 4
      at [interval 1.97 3.9]: note d 0 4
      at [interval 2.06 3.96]: note g 0 4
  ~repl:
    engrave(realize music_lilypond: take)
    engrave(realize music_lilypond:
              take
              quantum_hammer)
)

}

@close_eval(ev)
