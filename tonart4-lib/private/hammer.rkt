#lang racket/base

;; quantum hammer -- turn a played (recorded) take into READABLE notation.
;;
;; A recording quantized only to a 16th grid still reads as nonsense: the
;; player's beat drifts against the metronome (so everything sits on the "and",
;; or slips a 16th every few bars), chords are ragged (members a 16th apart, or
;; released at different times), stabs come out as 16th notes followed by rests,
;; legato overlaps tangle into extra voices, and MIDI spelling gives E#s and B#s.
;; The hammer fixes each in turn:
;;
;;  1. clean       -- a pitch re-struck while still held (same voice) becomes
;;                    two notes back to back; exact duplicates merge.
;;  2. beat track  -- find the beat the player actually played: a dynamic
;;                    program over candidate beat times (1/12-beat grid) that
;;                    maximizes onset strength on beats while penalizing tempo
;;                    change, (log ibi)^2 (Ellis 2007).  Strength favours chords,
;;                    long notes and bass notes over short upper stabs, so a few
;;                    syncopations don't drag the beat, but a sustained phase
;;                    shift or a 16th slip does.
;;  3. warp        -- map those beats onto whole beats (each to the integer
;;                    nearest where it was played, one consistent offset), time
;;                    in between linearly.  The take now sits ON the grid.
;;  4. simplify    -- per beat, choose the coarsest grid (quarter / eighth /
;;                    16th) whose snapping error is worth it, and snap onsets.
;;  5. chords      -- notes of a voice that now share an onset are a chord; their
;;                    written ends are unified (a note held a beat or more past
;;                    the next attack stays held -- a real second line).
;;  6. durations   -- written length to the next attack when the gap is small
;;                    (stabs become eighths/quarters, legato overlaps are
;;                    clipped), else a plain value (eighth, quarter, dotted
;;                    quarter, half ...) and an honest rest.
;;  7. spelling    -- estimate the key (Krumhansl-Schmuckler) and spell black
;;                    keys as flats in flat keys, sharps otherwise.
;;
;; Times are in beats (quarter notes).  `hammer` takes notes as
;; (vector id start end midi voice-key) and returns
;;   (values (listof (vector id start end letter accidental octave)) warp)
;; where dropped (merged) ids are absent and `warp` maps an original time to
;; the hammered timeline (for anything else in scope that must stay aligned).

(require racket/list racket/math)
(provide hammer track-beats onset-clusters clean nt make-warp)

;; --- tuning --------------------------------------------------------------
(define RES 1/12)            ; beat-candidate grid (covers 16ths and triplets)
(define SIGMA 0.05)          ; onset smear when scoring a candidate beat
(define MIN-IBI 0.75)        ; allowed beat-to-beat interval (beats)
(define MAX-IBI 1.34)
(define ALPHA 30.0)          ; tempo-change penalty weight: a 16th slip (ibi 1.25)
                             ; costs ~1.5, about one solid onset -- so the beat
                             ; only bends where several onsets agree
(define GRID-COST (list (cons 1 0.0) (cons 1/2 0.6) (cons 1/4 1.5)))
(define SNAP-ERR-W 3.0)      ; cost per beat of snapping error (0.75 per 16th moved)
(define COLLIDE-COST 2.0)    ; two distinct onsets forced onto one grid point
(define NICE '(1/2 1 3/2 2 3 4 6 8 12 16))   ; written values for detached notes

(struct nt (id s e midi voice) #:mutable #:transparent)

;; --- 1. clean -------------------------------------------------------------
(define (clean notes)
  (define live (filter (lambda (n) (> (nt-e n) (nt-s n))) notes))
  (define by-key (group-by (lambda (n) (cons (nt-voice n) (nt-midi n))) live))
  (append*
   (for/list ([grp (in-list by-key)])
     (let loop ([ns (sort grp < #:key nt-s)] [acc '()])
       (cond
         [(null? ns) (reverse acc)]
         [(null? acc) (loop (cdr ns) (list (car ns)))]
         [else
          (define a (car acc)) (define b (car ns))
          (cond
            [(< (abs (- (nt-s b) (nt-s a))) 0.03)          ; duplicate: merge
             (set-nt-e! a (max (nt-e a) (nt-e b))) (loop (cdr ns) acc)]
            [(< (nt-s b) (nt-e a))                          ; re-struck while held
             (define held (nt-e a))
             (set-nt-e! a (nt-s b))
             (set-nt-e! b (max (nt-e b) held))
             (loop (cdr ns) (cons b acc))]
            [else (loop (cdr ns) (cons b acc))])])))))

;; --- 2. beat tracking ------------------------------------------------------
;; onset clusters across all voices: (list time weight)
(define (onset-clusters notes)
  (define sorted (sort notes < #:key nt-s))
  (define groups
    (let loop ([ns sorted] [cur '()] [acc '()])
      (cond
        [(null? ns) (reverse (if (null? cur) acc (cons (reverse cur) acc)))]
        [(or (null? cur) (< (- (nt-s (car ns)) (nt-s (car cur))) 0.03))
         (loop (cdr ns) (cons (car ns) cur) acc)]
        [else (loop (cdr ns) (list (car ns)) (cons (reverse cur) acc))])))
  (for/list ([g (in-list groups)])
    (define n (length g))
    (define maxdur (apply max (map (lambda (x) (- (nt-e x) (nt-s x))) g)))
    (define low (apply min (map nt-midi g)))
    (list (nt-s (car g))
          (* (+ 1 (* 0.3 (sub1 n)))
             (+ 1 (* 0.5 (min maxdur 2)))
             (if (< low 55) 1.3 1.0)))))

(define (track-beats clusters)
  (define first-on (apply min (map car clusters)))
  (define last-on (apply max (map car clusters)))
  (define T0 (- first-on 1.5))
  (define N (add1 (exact-ceiling (/ (- (+ last-on 1.5) T0) RES))))
  (define (t-of i) (+ T0 (* i RES)))
  (define strength
    (for/vector ([i (in-range N)])
      (define t (t-of i))
      (for/sum ([c (in-list clusters)])
        (define d (/ (- t (car c)) SIGMA))
        (if (> (abs d) 4) 0.0 (* (cadr c) (exp (* -0.5 d d)))))))
  (define lo (exact-ceiling (/ MIN-IBI RES)))
  (define hi (exact-floor (/ MAX-IBI RES)))
  (define score (make-vector N -inf.0))
  (define back (make-vector N #f))
  (for ([i (in-range N)])
    (define t (t-of i))
    (define start-ok? (and (<= t (+ first-on 0.01)) (>= t (- first-on MAX-IBI))))
    (define-values (best bj)
      (for/fold ([best (if start-ok? 0.0 -inf.0)] [bj #f])
                ([L (in-range lo (add1 hi))] #:when (>= (- i L) 0))
        (define j (- i L))
        (define lg (log (* L RES)))
        (define cand (- (vector-ref score j) (* ALPHA lg lg)))
        (if (> cand best) (values cand j) (values best bj))))
    (unless (= best -inf.0)
      (vector-set! score i (+ (vector-ref strength i) best))
      (vector-set! back i bj)))
  ;; the best chain ending within a beat after the last onset
  (define end-i
    (for/fold ([bi #f]) ([i (in-range N)])
      (define t (t-of i))
      (if (and (>= t (- last-on 0.01)) (<= t (+ last-on MAX-IBI))
               (> (vector-ref score i) -inf.0)
               (or (not bi) (> (vector-ref score i) (vector-ref score bi))))
          i bi)))
  (let loop ([i end-i] [acc '()])
    (if i (loop (vector-ref back i) (cons (t-of i) acc)) acc)))

;; --- 3. warp -----------------------------------------------------------------
;; beats b_k -> k + c.  ANCHORED AT THE START: the beat nearest the first onset
;; lands on the whole beat nearest where it was played (a dead tie -- a take
;; exactly on the "and" -- moves it earlier), so the take starts where it
;; started; any tempo drift is absorbed after it, not by shoving the start.
(define (make-warp beats first-on)
  (define bv (list->vector beats))
  (define K (vector-length bv))
  (define k* (argmin (lambda (k) (abs (- (vector-ref bv k) first-on))) (range K)))
  (define c (- (exact-ceiling (- (vector-ref bv k*) 0.5 1e-9)) k*))
  (define (B k) (+ k c))
  (lambda (t)
    (cond
      [(<= t (vector-ref bv 0)) (- (B 0) (- (vector-ref bv 0) t))]
      [(>= t (vector-ref bv (sub1 K))) (+ (B (sub1 K)) (- t (vector-ref bv (sub1 K))))]
      [else
       (let loop ([k 0])
         (define a (vector-ref bv k)) (define b (vector-ref bv (add1 k)))
         (if (< t b)
             (+ (B k) (/ (- t a) (- b a)))
             (loop (add1 k))))])))

;; --- 4. per-beat grid simplification ---------------------------------------
;; `items`: (list warped-onset warped-end voice) per note.  Onsets cluster (within
;; 0.03); each beat picks the grid (quarter / eighth / 16th) minimizing
;;   grid cost + snapping error + collisions,
;; where a COLLISION is two distinct onsets OF ONE VOICE forced onto one grid
;; point when the earlier one had already been RELEASED by the later one
;; (separate notes -- a real rhythm the merge would destroy).  Different voices
;; landing together is just alignment (a melody a 16th ahead of its bass).  If the earlier one is still held when
;; the later one strikes, it's a rolled / ragged chord and merging is the point
;; -- also across the beat line (a straggler a 16th before the downbeat chord).
;; Returns onset -> snapped (exact) onset.
(define (snap-onsets items)
  (define sorted (sort items < #:key car))
  ;; clusters: (vector rep-u (hash voice -> latest end))
  (define (add-end h it)
    (hash-set h (caddr it) (max (hash-ref h (caddr it) -inf.0) (cadr it))))
  (define clusters
    (let loop ([xs sorted] [acc '()])
      (cond
        [(null? xs) (reverse acc)]
        [(and (pair? acc) (< (- (caar xs) (vector-ref (car acc) 0)) 0.03))
         (define c (car acc))
         (loop (cdr xs) (cons (vector (vector-ref c 0) (add-end (vector-ref c 1) (car xs))) (cdr acc)))]
        [else (loop (cdr xs) (cons (vector (caar xs) (add-end (hash) (car xs))) acc))])))
  (define (beat-of c) (exact-floor (+ (vector-ref c 0) 1/8)))
  (define by-beat (group-by beat-of clusters))
  ;; some voice struck in both, already released by the later onset
  (define (released-by? early late)
    (for/or ([(v e) (in-hash (vector-ref early 1))])
      (and (hash-ref (vector-ref late 1) v #f) (<= e (+ (vector-ref late 0) 0.05)))))
  (define table (make-hash))
  (for ([grp (in-list by-beat)])
    (define B (beat-of (car grp)))
    ;; onsets right on the next beat line: they snap there under every grid
    (define anchors
      (for/list ([c clusters] #:when (and (= (beat-of c) (add1 B))
                                           (< (abs (- (vector-ref c 0) (add1 B))) 1/8)))
        c))
    (define (snap u g) (+ B (* g (exact-round (/ (- u B) g)))))
    (define (cost gc)
      (define g (car gc))
      (define snapped (map (lambda (c) (snap (vector-ref c 0) g)) grp))
      (+ (cdr gc)
         (for/sum ([c grp] [sv snapped]) (* SNAP-ERR-W (abs (- (vector-ref c 0) sv))))
         ;; within the beat
         (for*/sum ([i (in-range (length grp))] [j (in-range (add1 i) (length grp))]
                    #:when (= (list-ref snapped i) (list-ref snapped j)))
           (if (released-by? (list-ref grp i) (list-ref grp j)) COLLIDE-COST 0))
         ;; onto the next beat's downbeat
         (for*/sum ([(c sv) (in-parallel grp snapped)] #:when (= sv (add1 B)) [a anchors])
           (if (released-by? c a) COLLIDE-COST 0))))
    (define g (car (argmin cost GRID-COST)))
    (for ([c grp]) (hash-set! table (vector-ref c 0) (snap (vector-ref c 0) g))))
  (lambda (u)
    (define rep (argmin (lambda (c) (abs (- (vector-ref c 0) u))) clusters))
    (hash-ref table (vector-ref rep 0))))

;; --- 6. written lengths ----------------------------------------------------
(define (nearest-nice L)
  (cond
    [(> L 16) (max 1 (exact-round L))]
    [else (argmin (lambda (v) (abs (log (/ (max L 1/16) v)))) NICE)]))

;; --- 7. spelling -----------------------------------------------------------
;; Spell each SONORITY (the notes struck at an onset, plus those still held
;; through it) as all-sharps or all-flats, whichever spells more of its
;; intervals as proper thirds / fourths / fifths / sixths (F#-B-D#, not Gb-B-Eb);
;; held notes keep the spelling they got when struck.  Ties: a lone black key
;; leans sharp going up and flat going down; otherwise the estimated key decides
;; (Krumhansl-Schmuckler: flats in flat keys).
(define MAJOR '(6.35 2.23 3.48 2.33 4.38 4.09 2.52 5.19 2.39 3.66 2.29 2.88))
(define MINOR '(6.33 2.68 3.52 5.38 2.60 3.53 2.54 4.75 3.98 2.69 3.34 3.17))
(define (correlate xs ys)
  (define n (length xs))
  (define mx (/ (apply + xs) n)) (define my (/ (apply + ys) n))
  (define num (for/sum ([x xs] [y ys]) (* (- x mx) (- y my))))
  (define den (sqrt (* (for/sum ([x xs]) (sqr (- x mx))) (for/sum ([y ys]) (sqr (- y my))))))
  (if (zero? den) 0 (/ num den)))
(define (rotate xs k) (append (drop xs k) (take xs k)))
;; (list (cons midi duration) ...) -> #t when the estimated key is a flat key
(define (flat-key? md)
  (define hist (make-vector 12 0.0))
  (for ([x md])
    (define pc (modulo (car x) 12))
    (vector-set! hist pc (+ (vector-ref hist pc) (cdr x))))
  (define h (vector->list hist))
  (define-values (_ tonic mode)
    (for*/fold ([best -inf.0] [bt 0] [bm 'major])
               ([t (in-range 12)] [m '(major minor)])
      (define prof (rotate (if (eq? m 'major) MAJOR MINOR) (modulo (- 12 t) 12)))
      (define r (correlate h prof))
      (if (> r best) (values r t m) (values best bt bm))))
  (if (eq? mode 'major)
      (and (memv tonic '(5 10 3 8 1 6)) #t)        ; F Bb Eb Ab Db Gb
      (and (memv tonic '(2 7 0 5 10 3)) #t)))      ; d g c f bb eb
(define SHARP-NAMES '((c 0) (c 1) (d 0) (d 1) (e 0) (f 0) (f 1) (g 0) (g 1) (a 0) (a 1) (b 0)))
(define FLAT-NAMES  '((c 0) (d -1) (d 0) (e -1) (e 0) (f 0) (g -1) (g 0) (a -1) (a 0) (b -1) (b 0)))
(define LETTER-IX (hash 'c 0 'd 1 'e 2 'f 3 'g 4 'a 5 'b 6))
(define (spell midi flats?)
  (define nm (list-ref (if flats? FLAT-NAMES SHARP-NAMES) (modulo midi 12)))
  (list (car nm) (cadr nm) (sub1 (quotient midi 12))))
(define (black? midi) (and (memv (modulo midi 12) '(1 3 6 8 10)) #t))
;; letter steps a semitone interval should span (6: either 3 or 4)
(define EXPECT (vector '(0) '(1) '(1) '(2) '(2) '(3) '(3 4) '(4) '(5) '(5) '(6) '(6)))
;; how many pairs of `spelled` (list midi letter) are spelled as their interval
(define (spelling-score spelled)
  (for*/sum ([i (in-range (length spelled))] [j (in-range (add1 i) (length spelled))])
    (define a (list-ref spelled i)) (define b (list-ref spelled j))
    (define-values (lo hi) (if (<= (car a) (car b)) (values a b) (values b a)))
    (define semis (modulo (- (car hi) (car lo)) 12))
    (define steps (modulo (- (hash-ref LETTER-IX (cadr hi)) (hash-ref LETTER-IX (cadr lo))) 7))
    (if (memv steps (vector-ref EXPECT semis)) 1 0)))
;; placed: (listof (vector id s e midi voice)) -> hash id -> (list letter acc oct)
(define (spell-all placed)
  (define key-flats? (flat-key? (for/list ([p placed]) (cons (vector-ref p 3) (- (vector-ref p 2) (vector-ref p 1))))))
  (define out (make-hash))
  (define onsets (sort (remove-duplicates (map (lambda (p) (vector-ref p 1)) placed)) <))
  (for ([s onsets])
    (define struck (filter (lambda (p) (= (vector-ref p 1) s)) placed))
    (define held (filter (lambda (p) (and (< (vector-ref p 1) s) (> (vector-ref p 2) s))) placed))
    (define (try flats?)
      (append (for/list ([p struck]) (list (vector-ref p 3) (car (spell (vector-ref p 3) flats?))))
              (for/list ([p held]) (list (vector-ref p 3) (car (hash-ref out (vector-ref p 0)))))))
    (define sharp-score (spelling-score (try #f)))
    (define flat-score (spelling-score (try #t)))
    (define flats?
      (cond
        [(> flat-score sharp-score) #t]
        [(> sharp-score flat-score) #f]
        ;; a lone black key: direction to the next note in its voice
        [(and (= 1 (length struck)) (null? held) (black? (vector-ref (car struck) 3)))
         (define p (car struck))
         (define nxt (for/first ([q (sort placed < #:key (lambda (q) (vector-ref q 1)))]
                                 #:when (and (> (vector-ref q 1) s) (equal? (vector-ref q 4) (vector-ref p 4))))
                       (vector-ref q 3)))
         (cond [(not nxt) key-flats?] [(> nxt (vector-ref p 3)) #f] [(< nxt (vector-ref p 3)) #t] [else key-flats?])]
        [else key-flats?]))
    (for ([p struck]) (hash-set! out (vector-ref p 0) (spell (vector-ref p 3) flats?))))
  out)

;; --- the hammer ------------------------------------------------------------
(define (hammer notes-in)
  (define notes0
    (for/list ([v notes-in])
      (nt (vector-ref v 0) (exact->inexact (vector-ref v 1)) (exact->inexact (vector-ref v 2))
          (vector-ref v 3) (vector-ref v 4))))
  (define notes (clean notes0))
  (cond
    [(null? notes) (values '() (lambda (t) t))]
    [else
     (define beats (track-beats (onset-clusters notes)))
     (define first-on (apply min (map nt-s notes)))
     (define warp (if (>= (length beats) 2) (make-warp beats first-on) (lambda (t) t)))
     (define snap (snap-onsets (for/list ([n notes]) (list (warp (nt-s n)) (warp (nt-e n)) (nt-voice n)))))
     ;; warped + snapped onsets, warped ends
     (define placed
       (for/list ([n notes])
         (list n (snap (warp (nt-s n))) (warp (nt-e n)))))
     ;; per voice: dedup, written lengths, chord ends -> (vector id s e midi voice)
     (define written
       (append*
        (for/list ([vgrp (in-list (group-by (lambda (p) (nt-voice (car p))) placed))])
          ;; dedup: same pitch, same written onset -> one note (longest)
          (define dedup
            (for/list ([g (in-list (group-by (lambda (p) (cons (nt-midi (car p)) (cadr p))) vgrp))])
              (argmax caddr g)))
          (define onsets (sort (remove-duplicates (map cadr dedup)) <))
          (define (next-onset s) (for/first ([o onsets] #:when (> o s)) o))
          (define (group-at s) (filter (lambda (p) (= (cadr p) s)) dedup))
          (define ends
            (for/list ([p dedup])
              (define n (car p)) (define s (cadr p)) (define ew (caddr p))
              (define L (- ew s))
              (define N (next-onset s))
              ;; the next time this same pitch is struck (a held note must stop)
              (define same-next
                (for/first ([q (sort dedup < #:key cadr)]
                            #:when (and (> (cadr q) s) (= (nt-midi (car q)) (nt-midi n))))
                  (cadr q)))
              (define e
                (cond
                  [(not N) (+ s (nearest-nice L))]
                  [else
                   (define ioi (- N s))
                   (define in-next? (for/or ([q (group-at N)]) (= (nt-midi (car q)) (nt-midi n))))
                   (cond
                     ;; held well past the next attack: a real second line
                     [(and (> L (+ ioi 0.75)) (not in-next?))
                      (define r (if (>= L 2) (exact-round ew) (/ (exact-round (* 2 ew)) 2)))
                      (max N (if same-next (min r same-next) r))]
                     [(<= ioi 1) N]                       ; short gap: to the next attack
                     [(>= L (- ioi 0.5)) N]               ; nearly legato
                     [else
                      (define e1 (min N (+ s (nearest-nice L))))
                      (if (< (- N e1) 1/2) N e1)])]))
              (list p (max e (+ s 1/4)))))
          ;; unify chord ends: members not held past the next attack take the
          ;; group's most common end (ties -> the longest)
          (for/list ([pe ends])
            (define p (car pe)) (define s (cadr p)) (define e (cadr pe))
            (define N (next-onset s))
            (define held? (and N (> e N)))
            (define peers
              (for/list ([qe ends] #:when (and (= (cadr (car qe)) s)
                                                (not (and N (> (cadr qe) N)))))
                (cadr qe)))
            (define mode-e
              (if (null? peers) e
                  (car (argmax (lambda (g) (+ (length g) (* 0.001 (car g))))
                               (group-by values peers)))))
            (vector (nt-id (car p)) s (if held? e mode-e) (nt-midi (car p)) (nt-voice (car p)))))))
     (define spelled (spell-all written))
     (values
      (for/list ([w written])
        (define sp (hash-ref spelled (vector-ref w 0)))
        (vector (vector-ref w 0) (exact->inexact (vector-ref w 1)) (exact->inexact (vector-ref w 2))
                (car sp) (cadr sp) (caddr sp)))
      warp)]))
