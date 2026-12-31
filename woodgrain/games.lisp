;;;; games.lisp -- the ten games, the scores that are there to be beaten, and the short messages.

(in-package :gb-user)

;; what the files call it, its title, three scores to begin with, and the tune
(defparameter *games*
  '((jungle  "ZIPPER JUNGLE"   (("KAN" 24000) ("KIK" 12000) ("BEA" 5000)) jungle)
    (tanks   "BISCUIT TANKS"   (("REN" 9000)  ("KEN" 5000)  ("DAL" 2000)) battle)
    (floors  "FIVE FLOORS UP"  (("NAT" 20000) ("AYA" 10000) ("YUI" 4000)) battle)
    (prix    "LANTERN PRIX"    (("AYA" 30000) ("NAT" 18000) ("TIM" 9000)) road)
    (ginger  "GINGERBREAD WAR" (("TAM" 9000)  ("FER" 5000)  ("MRS" 2000)) kitchen)
    (snowed  "SNOWED UNDER"    (("TIM" 12000) ("SAR" 6000)  ("DAL" 3000)) snow)
    (moths   "MOTHS!"          (("MIK" 4000)  ("KAN" 2000)  ("PON" 800))  nothing)
    (joust   "GULL JOUST"      (("KER" 12000) ("FER" 6000)  ("MOR" 3000)) sea)
    (wool    "WOOL RUSH"       (("FER" 3000)  ("REN" 1500)  ("BEA" 600))  hoedown)
    (berserk "BUTTON BERSERK"  (("KEN" 5000)  ("MOR" 2500)  ("MIK" 1000)) robots)))
(defun game-number (name) (or (position name *games* :key #'car :test (lambda (a b) (string= (string a) (string b)))) (error "There is no game ~S" name)))

(defparameter *messages*
  '((nobody "") (press-start "PRESS START") (hint "A PLAY   SELECT HOW") (best "BEST") (over "GAME OVER") (yours "YOUR SCORE") (new-best "A NEW BEST!") (among "ONE OF THE BEST!") (again "A  PLAY AGAIN") (leave "B  BACK TO THE SHELF")
    (letters-3 "YOUR INITIALS") (letters-how "UP DOWN CHANGE, A OK") (paused "PAUSE SEL:END") (extra "EXTRA LIFE!") (ready "READY?") (go "GO!") (perfect "PERFECT!") (time-up "TIME'S UP!")
    ;; the games
    (treasure "TREASURE!") (all-found "ALL 32 FOUND!") (ouch "OUCH!")
    (you-win "YOU WIN!") (you-lose "YOU LOSE!") (draw "A DRAW!")
    (floor "FLOOR") (floor-clear "FLOOR CLEARED") (rescued "REN IS FREE!")
    (qualify "QUALIFY!") (grid "GRID BONUS") (lap "LAP") (course-clear "COURSE CLEAR!") (more-time "MORE TIME!") (gear-low "LOW") (gear-high "HIGH")
    (round "ROUND") (crumbs "ONE IS CRUMBS") (last-one "LAST ONE UP!") (yours-gone "YOU'RE CRUMBS")
    (found "FOUND!") (dark "LIGHTS OUT!") (no-power "NO MORE POWER") (level "LEVEL")
    (wave "WAVE") (wave-clear "ALL GONE!") (landed "IN THE CLOSET") (luna "LUNA MOTH!")
    (egg "HATCHING!") (survive "NOBODY FELL!") (pelican "PELICAN!")
    (escaped "ONE GOT AWAY!") (faster "FASTER!")
    (room "ROOM") (intruder "INTRUDER!") (button-up "BUTTON UP!") (coward "RUNNING, HUH?") (all-robots "ALL SWEPT UP!") (hello-button "HELLO! HELLO!")))
