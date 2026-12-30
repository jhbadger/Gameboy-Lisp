;;;; fast-fashion.lisp -- Fast Fashion, a kart race for the Game Boy Color, with the people of Hand-Me-Downs.
;;;;
;;;; A drives, B hops and drifts, UP or SELECT uses what is in the box, DOWN brakes, START stops for a moment.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "fast-fashion.lisp") (gb:write-rom "fast-fashion.gbc")
;;;;
;;;; What to look at: tracks.lisp has the sixteen tracks as short lists; road.lisp draws the road, line by line; race.lisp is the race itself, with every
;;;; number that matters; places.lisp and karts.lisp draw what there is to see.

(in-package :gb-user)

(defgame fast-fashion :title "FAST FASHION" :size 256 :color :only)

(defparameter *fashion-folder* "fast-fashion/" "Where the other files are.")
(dolist (file '("road" "pen" "karts" "faces" "things" "places" "tracks" "story" "pictures" "music" "engine" "race" "main"))
  (load (concatenate 'string *fashion-folder* file ".lisp")))
