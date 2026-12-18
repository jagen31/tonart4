#lang racket/base
;; Named Strudel patches for `patch "name"` (tonart4/strudel).
;; Each is the Strudel chain that replaces a note's `.s(instrument)`.  The
;; music's volume/pan/unison/detune and any strudel_suffix still apply after
;; it, so a suffix like `.room(2)` overrides the patch's own room.
;; Loudness is balanced with `postgain`, never `gain` (that's `volume`'s).
(provide strudel-patches patch-chain patch-names)

(define strudel-patches
  '(;; --- keys -------------------------------------------------------
    ("dx_ep"        . ".s(\"sine\").fm(3).fmh(1).fmdecay(0.4).fmsustain(0.1).decay(1.5).sustain(0.3).release(0.4).room(0.3)")
    ("bell"         . ".s(\"sine\").fm(6).fmh(3.5).fmdecay(2).fmsustain(0).decay(3).sustain(0).release(2).room(0.5)")
    ;; --- pads / beds ------------------------------------------------
    ("warm_pad"     . ".s(\"supersaw\").unison(5).detune(0.2).attack(0.8).release(2).lpf(1200).lpq(2).room(0.7).roomsize(6).postgain(0.6)")
    ("glass_pad"    . ".s(\"triangle\").attack(1).release(3).vib(4).vibmod(0.1).hpf(300).room(0.8).roomsize(8).delay(0.3).delaytime(0.5).delayfeedback(0.4)")
    ("dark_drone"   . ".s(\"sawtooth\").lpf(400).lpq(6).attack(2).release(4).vib(0.2).vibmod(0.15).room(0.9).roomsize(10).postgain(0.7)")
    ("breath"       . ".s(\"pink\").hpf(400).lpf(1500).attack(0.5).release(1.5).room(0.6).postgain(0.5)")
    ("wind"         . ".s(\"brown\").lpf(800).attack(2).release(3).room(0.8).postgain(0.6)")
    ;; --- leads --------------------------------------------------------
    ("supersaw_lead" . ".s(\"supersaw\").unison(7).detune(0.3).lpf(4000).delay(0.3).delaytime(0.375).delayfeedback(0.35).room(0.3).postgain(0.6)")
    ("square_lead"  . ".s(\"square\").lpf(2500).lpq(4).vib(5).vibmod(0.15).delay(0.25).delaytime(0.25).room(0.2).postgain(0.7)")
    ("chip"         . ".s(\"pulse\").pw(0.25).crush(8).decay(0.15).sustain(0.6).release(0.05).postgain(0.6)")
    ("talking"      . ".s(\"sawtooth\").vowel(\"<a e i o>\").lpf(3000).room(0.3).postgain(0.7)")
    ;; --- plucks -------------------------------------------------------
    ("pluck"        . ".s(\"sawtooth\").lpf(600).lpenv(4).lpdecay(0.15).lpsustain(0).decay(0.3).sustain(0).release(0.2).room(0.3).postgain(0.8)")
    ;; --- bass ---------------------------------------------------------
    ("sub_bass"     . ".s(\"sine\").attack(0.01).release(0.2)")
    ("fm_bass"      . ".s(\"sine\").fm(2).fmh(1).fmdecay(0.2).fmsustain(0).decay(0.4).sustain(0.5)")
    ("acid"         . ".s(\"sawtooth\").lpf(300).lpq(15).lpenv(5).lpdecay(0.2).lpsustain(0.1).shape(0.4).postgain(0.6)")
    ("reese"        . ".s(\"supersaw\").unison(3).detune(0.15).lpf(500).shape(0.3).postgain(0.6)")
    ;; distorted detuned saws, filter snaps open on each note then settles
    ("big_bass"     . ".s(\"supersaw\").unison(5).detune(0.25).lpf(300).lpq(4).lpenv(4).lpdecay(0.25).lpsustain(0.3).shape(0.6).postgain(0.5)")
    ;; filter wobbling twice a cycle (tempo-synced LFO), resonant and driven
    ("growl"        . ".s(\"sawtooth\").lpf(600).lfo({ sync: 2, depth: 1.5 }).lpq(8).shape(0.5).postgain(0.6)")
    ;; sine boom: pitch drops an octave into the note, saturated, long tail
    ("808"          . ".s(\"sine\").penv(12).pattack(0).pdecay(0.08).psustain(0).decay(1).sustain(0.3).release(0.3).shape(0.4)")))

(define (patch-names) (map car strudel-patches))

;; name -> chain, or an error that lists every patch
(define (patch-chain name)
  (cond
    [(assoc name strudel-patches) => cdr]
    [else (error 'patch "unknown patch ~s; known: ~a" name
                 (apply string-append
                        (for/list ([n (patch-names)]) (string-append " " n))))]))
