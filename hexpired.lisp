;;;; hexpired.lisp -- Hexpired, a comedy to point at for the Game Boy Color, in the manner of Shadowgate, Uninvited and Deja Vu.
;;;;
;;;; Philomena Botch is thirty-four, and her learner's licence as a witch runs out at midnight.  She needs a paw print, a potion and a gold coin, and
;;;; then she must pass the exam.  There are fourteen endings.  In eleven of them she becomes something else.
;;;;
;;;; Arrows move the hand, A does it, B goes to the verbs, SELECT goes on to the next thing, START asks the cat.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "hexpired.lisp") (gb:write-rom "hexpired.gbc")
;;;;
;;;; What to look at: story.lisp is the whole game as one list, works.lisp plays it while the game is built, and changes.lisp and endings.lisp draw what
;;;; becomes of Philomena.

(in-package :gb-user)

(defgame hexpired :title "HEXPIRED" :size 1024 :color :only)

(defparameter *hexpired-folder* "hexpired/" "Where the other files are.")
(dolist (file '("pen" "art" "rooms" "changes" "endings" "story" "works" "music" "engine" "main"))
  (load (concatenate 'string *hexpired-folder* file ".lisp")))
