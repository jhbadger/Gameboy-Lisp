;;;; capsule-depths.lisp -- Capsule Depths, an action game for the Game Boy Color, in the manner of the dungeon games of 1989.
;;;;
;;;; A capsule machine has shaken two books together: Sakuragaoka in spring, from Hand-Me-Downs, and Twinbrook in the snow, from Snow Depth at
;;;; Twinbrook.  Two of twelve people go down into its six cellars.  Everybody has a thing they throw and two kinds of magic, which is
;;;; whatever they are good at: Kana changes her clothes, Tamsin bakes, Mrs. Pell says "Shhh!"
;;;;
;;;; Arrows walk; A throws, and while it is held one walks without turning; B is bold magic, SELECT gentle magic, START changes places.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "capsule-depths.lisp") (gb:write-rom "capsule-depths.gbc")
;;;;
;;;; What to look at: rules.lisp is every number of the game; creatures.lisp draws the monsters; places.lisp digs the dungeons and walks
;;;; through them; story.lisp is everything that is said; dungeon.lisp is the game itself.

(in-package :gb-user)

(defgame capsule-depths :title "CAPSULE DEPTHS" :size 256 :color :only)

(defparameter *capsule-folder* "capsule-depths/" "Where the other files are.")
(dolist (file '("pen" "heroes" "creatures" "places" "rules" "story" "pictures" "music" "engine" "dungeon" "main"))
  (load (concatenate 'string *capsule-folder* file ".lisp")))
