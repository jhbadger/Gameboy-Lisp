;;;; falling-tide.lisp -- Falling Tide, a year on Smith Island for the Game Boy Color, in the manner of the farming games of 1996 and after.
;;;;
;;;; It follows Snow Depth at Twinbrook, the book by Violet G. Smith.  Tamsin, Tim and their triplets (Dale, Bea and Morwenna) have moved to the house on
;;;; Smith Island where Tamsin grew up: to farm it, to fish and crab around it, and to bake.  At the end of the year the island votes on whether to stay.
;;;;
;;;; Arrows walk; A talks, picks and looks; B uses what is in hand, and SELECT changes it; START has the bag and the tide book.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "falling-tide.lisp") (gb:write-rom "falling-tide.gbc")
;;;;
;;;; What to look at: places.lisp has the maps as letters; things.lisp is all there is to grow, catch, bake and buy, with its prices; story.lisp is
;;;; everything that is said, and who stands where and when; farm.lisp and trades.lisp are the rules.

(in-package :gb-user)

(defgame falling-tide :title "FALLING TIDE" :size 256 :color :only)

(defparameter *tide-folder* "falling-tide/" "Where the other files are.")
(dolist (file '("pen" "people" "things" "places" "story" "pictures" "music" "engine" "world" "farm" "trades" "main"))
  (load (concatenate 'string *tide-folder* file ".lisp")))
