#lang racket/base

;; Pictures of the scores in the manual.  Engraving needs LilyPond, which the
;; machine that builds the documentation may not have, so the pictures are kept
;; in scores/, named by a hash of their source.  A score without a picture is
;; engraved (which needs LilyPond) and added.

(require file/sha1
         racket/file
         racket/runtime-path
         (only-in pict bitmap scale)
         tonart4/private/engrave-par)

(provide engrave)

(define-runtime-path scores "scores")

(define (engrave source)
  (define name (sha1 (open-input-string source)))
  (define picture (build-path scores (string-append name ".png")))
  (unless (file-exists? picture)
    (define dir (make-temporary-directory))
    (define cropped (car (engrave-all-cropped (list (list source (path->string dir) "score")))))
    (unless (file-exists? cropped)
      (error 'engrave "no picture for this score, and LilyPond did not make one:\n~a" source))
    (make-directory* scores)
    (copy-file cropped picture)
    (delete-directory/files dir))
  (scale (bitmap picture) 0.55))
