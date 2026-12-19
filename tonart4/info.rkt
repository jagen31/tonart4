#lang info

(define collection 'multi)

(define version "0.1")

(define deps
  '("tonart4-lib"
    "tonart4-doc"))
(define build-deps '())

(define implies '("tonart4-lib"
                  "tonart4-doc"))

(define pkg-desc "Music for facade, in Rhombus -- the metapackage")

(define license 'MIT)
