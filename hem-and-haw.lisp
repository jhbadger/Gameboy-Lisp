;;;; hem-and-haw.lisp -- Hem & Haw, a comedy in which two sisters fight side by side, for the Game Boy Color, in the manner of the superstar brothers
;;;; of 2003.
;;;;
;;;; Mika, from Hand-Me-Downs, has bought a label maker, and whatever it labels becomes what the label says.  Somebody has stolen it, and it was a
;;;; shop dummy that Mika had labeled BARONESS.  And who has eaten the pudding?
;;;;
;;;; Arrows walk.  A is Kana and B is Mika, always: each of them hops, talks, chooses and jumps out of the way with her own button.  SELECT changes
;;;; who goes first, START shows what they have.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "hem-and-haw.lisp") (gb:write-rom "hem-and-haw.gbc")
;;;;
;;;; What to look at: world.lisp has the maps as letters, and walks through them; story.lisp is everything that is said; foes.lisp draws the foes and
;;;; says what they do; battle.lisp is where the buttons matter.

(in-package :gb-user)

(defgame hem-and-haw :title "HEM AND HAW" :size 2048 :color :only)

(defparameter *hem-folder* "hem-and-haw/" "Where the other files are.")
(dolist (file '("pen" "people" "foes" "things" "places" "world" "story" "pictures" "music" "engine" "rules" "walk" "battle" "menus" "main"))
  (load (concatenate 'string *hem-folder* file ".lisp")))
