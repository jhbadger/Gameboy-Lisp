;;;; pins-and-kneads.lisp -- Pins & Kneads, a pinball construction set for the Game Boy Color.
;;;;
;;;; Kana and her friends from Hand-Me-Downs sew, and Tamsin and hers from Snow Depth at Twinbrook bake.  Between them they have a pinball machine
;;;; that came in pieces.  There are eight tables to play, and a workshop in which everything on them can be moved, and new ones made: walls are
;;;; polygons, whose corners are pulled, hammered in and snipped off, and parts come out of a bin, as in Bill Budge's Pinball Construction Set of 1983,
;;;; to which this is a bow.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "pins-and-kneads.lisp") (gb:write-rom "pins-and-kneads.gbc")
;;;;
;;;; What to look at: tables.lisp has the ready-made tables, parts.lisp what the bin holds, ball.lisp how a ball moves, walls.lisp how polygons become
;;;; tiles while the game runs, workshop.lisp the tools.

(in-package :gb-user)

(defgame pins-and-kneads :title "PINS AND KNEADS" :size 1024 :color :only)

(defparameter *kit-folder* "pins-and-kneads/" "Where the other files are.")
(dolist (file '("pen" "people" "parts" "scenes" "tables" "story" "engine" "music" "walls" "ball" "play" "workshop" "main"))
  (load (concatenate 'string *kit-folder* file ".lisp")))
