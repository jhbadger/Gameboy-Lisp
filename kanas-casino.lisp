;;;; kanas-casino.lisp -- Kana's Casino, for the Game Boy Color.
;;;;
;;;; Kana and her friends from Hand-Me-Downs need money for the university, and have opened a casino.  The player is a guest with 10,000 yen, looks
;;;; the way he or she likes, and wanders from the blackjack table to the slot machines.  Nothing is rigged, and nothing has to be: the house keeps
;;;; what a real one would.
;;;;
;;;; Arrows walk, A talks, plays and says yes, B goes back, START shows how the evening goes.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "kanas-casino.lisp") (gb:write-rom "kanas-casino.gbc")
;;;;
;;;; What to look at: odds.lisp has what everything pays, works out what the house keeps, and stops the build if that isn't what it should be;
;;;; tables.lisp has the rules of the six tables, slots.lisp and poker.lisp the machines.

(in-package :gb-user)

(defgame kanas-casino :title "KANAS CASINO" :size 1024 :color :only)

(defparameter *casino-folder* "kanas-casino/" "Where the other files are.")
(dolist (file '("pen" "people" "odds" "art" "scenes" "places" "story" "music" "engine" "walk" "tables" "slots" "poker" "main"))
  (load (concatenate 'string *casino-folder* file ".lisp")))
