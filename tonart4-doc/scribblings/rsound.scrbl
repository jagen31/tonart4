#lang rhombus/scribble/manual

@(import:
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/rsound open)

@title(~tag: "rsound"){Sound}

@docmodule(tonart4/rsound)

The @rhombusmodname(tonart4/rsound) library realizes music as a sound,
using the @tt{rsound} package. It is separate from
@rhombusmodname(tonart4) so that only programs that need sound load an
audio library.

@doc(
  art.realizer 'music_rsound'
){

 Produces an @tt{rsound} that mixes the @rhombus(tone, ~at facade/af)s
 in a context, including those inside @rhombus(music, ~at facade/af) and
 other embeddings. Each tone is a sine wave that fades in and out over
 its interval, where times are in seconds, at the level of the
 innermost @rhombus(volume, ~at facade/af) that surrounds it. Only tones
 sound, so a program with notes needs
 @rhombus(note_to_tone, ~at facade/af):

@rhombusblock(
  #,(@tt{@"#"lang rhombus/and_meta})
  import:
    tonart4 open
    tonart4/rsound open

  def arpeggio:
    realize music_rsound:
      consecutive [1, note c 0 4] [1, note e 0 4] [1, note g 0 4]
      at [interval 0 1]: volume 2
      note_to_tone

  play(arpeggio)
)

}

@doc(
  fun play(sound)
){

 Starts to play @rhombus(sound), an @tt{rsound}, and returns
 immediately.

}

@doc(
  fun rs_render(specs :: List.of(List))
){

 Produces an @tt{rsound} from a list of tones, for realizers that work
 out the tones themselves. Each tone is a list of its frequency in
 Hertz, its level, its length in frames, and its start in frames, at
 44,100 frames per second.

}
