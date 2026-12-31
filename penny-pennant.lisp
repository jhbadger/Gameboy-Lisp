;;;; penny-pennant.lisp -- Penny Pennant, for the Game Boy Color.
;;;;
;;;; Baseball, inspired by Baseball Stars on the NES.  Penny has bought a ball club for one penny.  Win games, take the ticket money, train and hire
;;;; players, and win the pennant; or play a single game between any two of eight clubs.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "penny-pennant.lisp") (gb:write-rom "penny-pennant.gbc")
;;;;
;;;; What to look at: duel.lisp has the pitcher against the batter, play.lisp the nine fielders and the runners, and teams.lisp everybody's numbers.

(in-package :gb-user)

(defgame penny-pennant :title "PENNY PENNANT" :size 256 :color :only)

(defparameter *pennant-folder* "penny-pennant/" "Where the other files are.")
(dolist (file '("pen" "figures" "grounds" "faces" "teams" "music" "engine" "state" "duel" "play" "game" "league" "main" "words"))
  (load (concatenate 'string *pennant-folder* file ".lisp")))
