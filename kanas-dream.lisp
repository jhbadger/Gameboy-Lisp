;;;; kanas-dream.lisp -- Kana's Dream, an adventure for the Game Boy Color, in the manner of the island adventure of 1993.
;;;;
;;;; Kana, from Hand-Me-Downs, has fallen asleep over her sewing.  The island of Counterpane lies on top of her like a quilt, and she can only wake
;;;; when its clock has all its bells again.  Six houses, sixteen things to use and to wear, and matching underwear, which matters.
;;;;
;;;; Arrows walk; A talks, opens and lifts, and otherwise A and B use what is on them; START opens the wardrobe, SELECT the map.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "kanas-dream.lisp") (gb:write-rom "kanas-dream.gbc")
;;;;
;;;; What to look at: world.lisp has the maps as letters, and walks through them; things.lisp draws what there is to wear and to fight; story.lisp is
;;;; everything that is said; play.lisp is the game itself.

(in-package :gb-user)

(defgame kanas-dream :title "KANAS DREAM" :size 256 :color :only)

(defparameter *dream-folder* "kanas-dream/" "Where the other files are.")
(dolist (file '("pen" "people" "things" "places" "story" "world" "pictures" "music" "engine" "play" "main"))
  (load (concatenate 'string *dream-folder* file ".lisp")))
