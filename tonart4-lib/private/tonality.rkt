#lang racket/base

;; chord spelling, ported from tonart3's common-practice/tonality.rkt

(require racket/list
         racket/match)
(provide distance-above-c generate-chord)

(define line '(c d e f g a b))
(define fifths '(f c g d a e b))

(define (position who pitch ls)
  (or (index-of ls pitch)
      (raise-argument-error who "a pitch letter, 'a through 'g" pitch)))

(define (distance-above-c pitch) (position 'distance-above-c pitch line))

;; stepping `num` letters up from `pitch` gives P1 M2 M3 A4 P5 M6 M7, sharpened
;; when the new letter comes earlier in the circle of fifths; `type` then
;; adjusts from there
(define (transpose-by-interval pitch accidental num type)
  (define pitch* (list-ref line (modulo (+ (distance-above-c pitch) (sub1 num)) 7)))
  (define wrapped?
    (< (position 'transpose-by-interval pitch* fifths)
       (position 'transpose-by-interval pitch fifths)))
  (define num* (add1 (modulo (sub1 num) 7)))
  (list pitch*
        (+ accidental
           (if wrapped? 1 0)
           (match type
             ['perfect (if (= num* 4) -1 0)]
             ['major 0]
             ['minor -1]
             ['diminished (if (memv num* '(1 5)) -1 -2)]))))

(define (guide-tones modifiers)
  (define (mod? x) (member x modifiers))
  (append
   (cond
     [(mod? 'sus) '()]
     [(or (mod? 'major) (mod? 'M)) '((3 . major))]
     [(or (mod? 'minor) (mod? 'm) (mod? 'diminished) (mod? 'dim)) '((3 . minor))]
     [else (error 'chord "expected one of major, minor, diminished, or sus among the qualities\n  qualities: ~a"
                  modifiers)])
   (cond
     [(mod? 7) '((7 . minor))]
     [(mod? '(M 7)) '((7 . major))]
     [else '()])
   (if (mod? 4) '((4 . perfect)) '())))

;; -> (list (list pitch accidental) ...), from the root up
(define (generate-chord pitch accidental modifiers)
  (define all
    (sort (append `((1 . perfect)
                    (5 . ,(if (or (member 'diminished modifiers) (member 'dim modifiers))
                             'diminished
                             'perfect)))
                  (guide-tones modifiers))
          < #:key car))
  (for/list ([t (in-list all)])
    (transpose-by-interval pitch accidental (car t) (cdr t))))
