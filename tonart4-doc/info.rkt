#lang info

(define collection "tonart4")

(define version "0.1")

(define deps
  '("base"))
(define build-deps
  '("facade-doc"
    "facade-lib"
    "pict-lib"
    "rhombus"
    "rhombus-lib"
    "rhombus-pict-lib"
    "rhombus-scribble-lib"
    "tonart4-lib"))

(define scribblings
  '(("scribblings/tonart4.scrbl" (multi-page) ("Rhombus Libraries"))))

(define pkg-desc "documentation part of \"tonart4\" -- music for facade, in Rhombus")

(define license 'MIT)
