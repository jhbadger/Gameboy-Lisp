;;;; meidomon.lisp -- Meidomon, a game of collecting for the Game Boy Color.
;;;;
;;;; Meidomon are small spirits of the household, who look like maids with the ears, wings or tails of something else.  They light fires, do
;;;; the laundry and dust the stairs, and nothing makes them prouder than a good battle.  From Teacup City the player explores the meadow,
;;;; the wood, the lake, the mountain and the garden where it is always night, wins four crests, and climbs to the top of the Grand Manor.
;;;;
;;;; Arrows walk, and B runs; A talks and looks; START is the menu, where one can save.  In a battle A chooses and B goes back.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "meidomon.lisp") (gb:write-rom "meidomon.gbc")
;;;;
;;;; What to look at: maids.lisp draws all forty meidomon, from in front and from behind, with one function; places.lisp lays out the world;
;;;; rules.lisp is every number of the game; story.lisp is everything that is said, and who stands where; battle.lisp is the battle itself.

(in-package :gb-user)

(defgame meidomon :title "MEIDOMON" :size 256 :color :only)

(defparameter *meidomon-folder* "meidomon/" "Where the other files are.")
(dolist (file '("pen" "maids" "people" "places" "rules" "story" "pictures" "music" "engine" "battle" "world" "menus" "main"))
  (load (concatenate 'string *meidomon-folder* file ".lisp")))
