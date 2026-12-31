;;;; woodgrain.lisp -- Woodgrain, ten small games for the Game Boy Color.
;;;;
;;;; Old Pon has found a machine from 1977 with a wooden front, and ten cartridges without labels.  Each game remembers one that people still like to play
;;;; on the Atari 2600: Pitfall!, Combat, Kung-Fu Master, Pole Position, Warlords, H.E.R.O., Space Invaders, Joust, Stampede and Berzerk.  Kana and her
;;;; friends from Hand-Me-Downs and Tamsin and hers from Snow Depth at Twinbrook play in them, all pictures are new, and so are the names, the rules in
;;;; detail, the music and the words.  Everything is for one player: the Game Boy plays the others.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "woodgrain.lisp") (gb:write-rom "woodgrain.gbc")
;;;;
;;;; What to look at: games.lisp has the list of games and the scores to beat, engine.lisp what they all share.  Each game has two files, art-NAME.lisp
;;;; for its pictures and NAME.lisp for its rules.

(in-package :gb-user)

(defgame woodgrain :title "WOODGRAIN" :size 1024 :color :only)

(defparameter *wood-folder* "woodgrain/" "Where the other files are.")
(defparameter *game-files* '("jungle" "tanks" "floors" "prix" "ginger" "snowed" "moths" "joust" "wool" "berserk"))
(flet ((wood (file) (load (concatenate 'string *wood-folder* file ".lisp"))))
  (mapc #'wood '("games" "pen" "people"))
  (dolist (g *game-files*) (wood (concatenate 'string "art-" g)))
  (mapc #'wood '("covers" "story" "engine" "music"))
  (mapc #'wood *game-files*)
  (wood "main"))
