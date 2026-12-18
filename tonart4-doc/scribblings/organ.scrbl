#lang rhombus/scribble/manual

@(import:
    "tonart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/lilypond open)

@(def ev = make_tonart_eval())

@title(~tag: "organ"){Organs and Registrations (Experimental)}

The forms in this chapter are provided by @rhombusmodname(tonart4). They
describe music for a pipe organ that is played over MIDI: which
keyboard, or @deftech{manual}, plays each voice, and which stops sound.
They are experimental, and are more likely to change than the rest of
the library.

@section(~tag: "registrations"){Registrations}

An @deftech{organ} describes one instrument. A @deftech{registration} is
a plan for how a passage should sound, with manuals named for what they
play, such as a melody and a bass. Each organ implements the
registration with its own manuals and stops, so the same score can be
played on different organs.

@doc(
  defn.macro 'define_organ $organ_id:
                $manual_or_map
                ...'
  grammar manual_or_map
  | $name: $manual_id
  | $map_form
){

 Defines @rhombus(organ_id) as an organ. Placing it in a program makes
 it the organ for the registrations that are within the same
 coordinates. The @rhombus(map_form)s are
 @rhombus(manual_channel, ~at facade/af),
 @rhombus(stop_def, ~at facade/af), and
 @rhombus(piston_def, ~at facade/af) forms that describe its MIDI
 messages. A @rhombus(name) with a @rhombus(manual_id) is a default for
 registrations that do not say which manual to use for that name.

}

@doc(
  defn.macro 'define_registration $registration_id:
                $name
                ...'
  defn.macro 'implement_registration $registration_id for $organ_id:
                $manual_or_stop
                ...'
  grammar manual_or_stop
  | $name: $manual_id
  | $stop_form
){

 The @rhombus(define_registration) form defines
 @rhombus(registration_id) as a registration with the manuals
 @rhombus(name). The @rhombus(implement_registration) form says which of
 an organ's manuals to use for each @rhombus(name), and which
 @rhombus(stop, ~at facade/af)s and @rhombus(piston, ~at facade/af)s to
 use.

}

@doc(
  art.rewriter 'interpret_registration'
){

 Replaces each registration with the stops and pistons from its
 implementation for the surrounding organ, and changes each
 @rhombus(manual, ~at facade/af) within the registration's coordinates
 to the organ's own manual. An exception is raised if there is no organ,
 if the organ does not implement the registration, or if a manual has no
 counterpart on the organ.

@examples(
  ~eval: ev
  ~defn:
    define_organ chapel:
      manual_channel great 1
      manual_channel pedals 3
      stop_def great flute_8 11
    define_organ cathedral:
      manual_channel solo 4
      manual_channel pedals 5
      stop_def solo cornet 21
    define_registration hymn:
      melody
      bass
    implement_registration hymn for chapel:
      melody: great
      bass: pedals
      stop great flute_8
    implement_registration hymn for cathedral:
      melody: solo
      bass: pedals
      stop solo cornet
    define_art verse:
      at [interval 0 4]:
        hymn
        at [voice soprano]: manual melody
        at [voice bass]: manual bass
  ~repl:
    println(realize dump:
              chapel
              verse
              interpret_registration
              manual_to_channel)
    println(realize dump:
              cathedral
              verse
              interpret_registration
              manual_to_channel)
)

}

@section(~tag: "organ-midi"){Stops and Manuals as MIDI}

These forms are what registrations are made of. They can also be used
without registrations.

@doc(
  art.object 'manual_channel $manual_id $channel'
  art.object 'stop_def $manual_id $stop_id $number'
  art.object 'piston_def $piston_id $number'
){

 Describe an organ: the MIDI channel for the notes of a manual, and the
 MIDI note number that controls a stop or a piston.

}

@doc(
  art.object 'manual $manual_id'
  art.object 'stop $manual_id $stop_id'
  art.object 'piston $piston_id'
){

 Say what to play on: the manual for the notes that are within the
 form's coordinates, a stop to pull for the length of its interval, and
 a piston to press at the start of its interval.

}

@doc(
  art.rewriter 'registration_to_midi $maybe_channel'
  grammar maybe_channel
  | $channel
  | #,(@elem{@italic{nothing}})
){

 Replaces stops and pistons with @rhombus(full_midi, ~at facade/af)
 messages on the given @rhombus(channel), or on channel 8. A piston is a
 short pulse, and stops start slightly later, so a piston that cancels
 the previous stops does not cancel the new ones.

}

@doc(
  art.rewriter 'manual_to_channel'
){

 Replaces each @rhombus(manual, ~at facade/af) with a
 @rhombus(channel, ~at facade/af), according to the
 @rhombus(manual_channel, ~at facade/af) forms in the program. An
 exception is raised for a manual that has none.

}

@close_eval(ev)
