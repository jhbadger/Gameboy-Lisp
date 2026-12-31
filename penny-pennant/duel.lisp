;;;; duel.lisp -- the pitcher against the batter, seen from behind the plate.
;;;;
;;;; A pitch takes from about 33 to 75 frames.  Where it crosses the plate decides about strikes, and when and where the bat meets it decides
;;;; what becomes of it: early goes to the batter's own side, late to the other, and the closer to the middle of the bat the harder.

(in-package :gb-user)

(defconst +plate-y+ 102) (defconst +hand-y+ 40)
(defram batter u8) (defram pitcher u8)          ; numbers of players
(defram bats u8) (defram fields u8)             ; the side at bat, and the other
(defram balls u8) (defram strikes u8) (defram outs u8)
(defram on-base (array u8 4))                   ; who is on first, second and third, 255 nobody; 0 isn't used
(defram batter-cut (array u8 240)) (defram pitcher-cut (array u8 192)) (defram catcher-cut (array u8 96))

;;; ---- the two lines below the game ------------------------------------------------------------------------------------------------------------------------------

(defram flash-t u8)                             ; for how long there is a message
(defroutine lamps ((on u8) (n u8)) (dotimes (i n) (put (if (< i on) lamp-on lamp-off))))
(defroutine draw-count ()
  (when (= flash-t 0)
    (setf ink 0) (at-window 0 1) (put 66) (lamps balls 3) (put 32) (put 83) (lamps strikes 2) (put 32) (put 79) (lamps outs 2)
    (put 32) (put 32) (put 32)
    (put (if (/= (aref on-base 3) 255) base-on base-off)) (put (if (/= (aref on-base 2) 255) base-on base-off)) (put (if (/= (aref on-base 1) 255) base-on base-off)) (put-blank 2)))
(defroutine draw-score ()
  (setf ink 0) (at-window 0 0)
  (setf ink (if (= bats 0) 1 0)) (put-short (aref club-of 0)) (put 32) (put-number (aref score 0) 2)
  (setf ink 0) (put-blank 2) (put (if (= half 0) top-half bottom-half)) (put-number inning 2) (put-blank 3)
  (setf ink (if (= bats 1) 1 0)) (put-short (aref club-of 1)) (put 32) (put-number (aref score 1) 2) (setf ink 0))
(defroutine draw-hud () (draw-score) (setf flash-t 0) (draw-count))
(defroutine flash-message ((n u16))
  (setf ink 1) (at-window 0 1) (let ((k (put-row message-words n 20))) (put-blank (- 20 k))) (setf ink 0 flash-t 80))
(defroutine hud-tick () (when (> flash-t 0) (decf flash-t) (when (= flash-t 0) (draw-count))))

;;; ---- pictures ------------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine kit-of ((side u8)) (:returns u8) (let ((c (aref club-of side))) (if (= c 0) (+ 8 club-color) c)))
(defroutine kits-on ()
  "The colors of both sides: palettes 0 to 2 for those in the field, 3 to 5 for those at bat, 6 for the ball."
  (dotimes (i 24)
    (setf (aref palette-data (+ 64 i)) (aref kits (kit-of fields) (if (= fields 1) i (+ 24 i))))
    (setf (aref palette-data (+ 88 i)) (aref kits (kit-of bats) (if (= bats 1) i (+ 24 i)))))
  (copy-from bit-colors 0 (+ (:%address palette-data) 112) 8)
  (show-palettes))
(defdata bit-colors u8 (append (color-bytes '(255 255 255)) (apply #'color-bytes (mapcar #'rgb-list *bit-kit*))))
(defroutine skin-of ((who u8)) (:returns u8) (:near) (logand (ash (number-of who +look+) -1) 3))
(defroutine style-of ((who u8)) (:returns u8) (aref club-styles (aref club-of (ash who -4)) (logand (number-of who +look+) 1)))
(defroutine left-handed ((who u8)) (:returns bool) (logtest (number-of who +look+) 8))
(defroutine load-small ((side u8) (bank u8))
  (dotimes (k 2) (send-asset (+ (the-asset '(small cap)) (aref club-styles (aref club-of side) k)) 0 (+ #x8000 (* (u16 k) 576)) 36 bank)))
(defroutine load-batter ()
  (let ((a (+ (the-asset '(batter cap)) (* 2 (style-of batter))))) (fetch a 0 (:%address batter-cut) 240) (send-asset a 240 #x8000 128 1)))
(defroutine load-pitcher ()
  (let ((a (+ (the-asset '(pitcher cap)) (* 2 (style-of pitcher))))) (fetch a 0 (:%address pitcher-cut) 192) (send-asset a 192 #x8480 48 0)))
(defroutine draw-cut ((from u16) (x u8) (y u8) (tile u8) (attributes u8) (wide u8)) (:near)
  "A frame of a cut; WIDE is not 0 if it is turned round."
  (let ((n (peek from)))
    (incf from) (when (/= wide 0) (setf attributes (logior attributes #x20)))
    (dotimes (i n)
      (obj (if (= wide 0) (+ x (peek from)) (- (+ x wide -8) (peek from))) (+ y (peek (+ from 1))) (+ tile (peek (+ from 2))) attributes)
      (incf from 3))))
(defroutine draw-small ((x u8) (y u8) (frame u8) (flip bool) (figure u8) (attributes u8)) (:near)
  "Sixteen by sixteen pixels."
  (let ((tile (+ (* frame 4) (if (= figure 0) 0 36))))
    (if flip
        (progn (obj x y (+ tile 2) (logior attributes #x20)) (obj (+ x 8) y tile (logior attributes #x20)))
        (progn (obj x y tile attributes) (obj (+ x 8) y (+ tile 2) attributes)))))

(defram bat-x u8) (defram bat-pose u8) (defram arm-x u8) (defram arm-pose u8) (defram mitt u8)
(defram ball-x i16) (defram ball-y i16) (defram ball-vx i16) (defram ball-vy i16) (defram ball-on bool)
(defgbmacro px (v) `(hi (u16 (ash ,v 2))))
(defdata stand-x u8 '(112 92 32 52) :near t) (defdata stand-y u8 '(30 22 30 22) :near t) (defdata stand-who u8 '(1 2 3 4) :near t)
(defroutine draw-duel ()
  (setf oam-at 0)
  (when ball-on
    (let ((y (px ball-y))) (obj (- (px ball-x) 4) (- y 4) (cond ((< y 60) (bit-of ball-1)) ((< y 84) (bit-of ball-2)) (t (bit-of ball-3))) 6)))
  (let ((left (left-handed batter)))
    (draw-cut (+ (:%address batter-cut) (* (u16 bat-pose) 48)) (- bat-x (if left 32 16)) 70 0 (+ 11 (skin-of batter)) (if left 48 0)))
  (draw-cut (+ (:%address pitcher-cut) (* (u16 arm-pose) 48)) (- arm-x 15) 23 72 (skin-of pitcher) (if (left-handed pitcher) 32 0))
  (draw-cut (+ (:%address catcher-cut) (if (= arm-pose 0) 0 48)) (- mitt 16) 106 160 (skin-of (aref at-place (* fields 16))) 0)
  (dotimes (i 4)
    (let ((who (aref at-place (+ (* fields 16) (aref stand-who i))))) (draw-small (+ (aref stand-x i) 0) (aref stand-y i) 0 (> i 1) (logand (number-of who +look+) 1) (skin-of who))))
  (rest-of-sprites))

(defroutine put-names ()
  (setf ink 0) (at-ground 0 0) (put-blank 20) (at-ground 0 0)
  (put-player batter) (put 32) (put-number (aref g-h batter) 1) (put 45) (put-number (aref g-ab batter) 1)
  (setf ink 1) (at-ground 12 0) (put-player pitcher) (setf ink 0)) ; in gold
(defram batter-shown u8) (defram pitcher-shown u8)
(defroutine open-duel ()
  "The view from behind the plate, if it isn't there already."
  (when (/= scene 1)
    (dark) (setf scroll-x 0 scroll-y 0) (open-ground (the-asset '(ground plate)))
    (kits-on) (load-small fields 0)
    (fetch (the-asset 'catcher) 0 (:%address catcher-cut) 96) (send-asset (the-asset 'catcher) 96 #x8A00 28 0)
    (send-asset (the-asset 'bits) 0 #x8E00 16 0)
    (setf batter-shown 255 pitcher-shown 255 scene 1)
    (draw-hud) (window-to 128))
  (when (/= pitcher pitcher-shown) (load-pitcher) (setf pitcher-shown pitcher))
  (when (/= batter batter-shown) (hide-sprites) (load-batter) (setf batter-shown batter) (put-names))
  (setf ball-on nil bat-pose 0 arm-pose 0 arm-x 80 mitt 80 bat-x (if (left-handed batter) 106 54))
  (draw-count) (draw-duel) (bright))

;;; ---- the pitch -----------------------------------------------------------------------------------------------------------------------------------------------------------

(defconst +ball+ 0) (defconst +called+ 1) (defconst +missed+ 2) (defconst +foul+ 3) (defconst +hit+ 4) (defconst +hurt+ 5) (defconst +change+ 6)
(defram swing-t u8) (defram bunting bool) (defram stealing bool)
(defram com-aim u8) (defram com-turn u8) (defram com-kind u8) (defram com-swing u8) (defram com-spot u8) (defram com-thinks bool) (defram com-nerve u8)
(defram b-angle i16) (defram b-speed u8) (defram b-lift u8) ; what the bat makes of the ball
(defram bend i16) (defram most-bend i16)            ; how a pitch turns, and at most, in parts of 512
(defroutine weary ((who u8)) (:returns u8)
  "0 while a pitcher is fresh, up to 6."
  (let ((most (+ 34 (* 5 (number-of who +sta+))))) (if (<= (aref pitched who) most) 0 (min 6 (+ 1 (ash (- (aref pitched who) most) -3))))))
(defroutine nerves ((spread u8)) (:returns i16) "From -SPREAD to SPREAD." (- (i16 (roll (+ spread spread 1))) (i16 spread)))

(defroutine plan-pitch ()
  "Where the computer's pitcher wants the ball, and how."
  (let ((wide u8 17) (aim i16 0))
    (cond ((= balls 3) (setf wide 11)) ((= strikes 2) (setf wide 18)))
    (setf com-turn (roll 3) com-kind (case (roll 8) ((0 1 2) 1) ((3 4) 2) (t 0)))
    (setf aim (+ 80 (nerves wide) (nerves (+ 1 (ash (- 15 (number-of pitcher +ctl+)) -2) (weary pitcher)))))
    (let ((far (i16 (+ 4 (ash (number-of pitcher +crv+) -1) (ash (number-of pitcher +crv+) -3))))) (case com-turn (1 (setf aim (+ aim far))) (2 (setf aim (- aim far)))))
    (setf com-aim (u8 (max 62 (min 98 aim))))))
(defroutine throw ((kind u8))
  "0 an ordinary one, 1 a fast one, 2 a slow one."
  (let ((v (+ 74 (* 2 (number-of pitcher +spd+)))) (tired-by (weary pitcher)))
    (case kind (1 (incf v 14)) (2 (decf v 22)))
    (decf v (* tired-by 3))
    (setf ball-x (* (i16 arm-x) 64) ball-y (* +hand-y+ 64) ball-vy (i16 v) ball-vx 0 ball-on t)
    (setf bend 12 most-bend (i16 (+ 56 (* 8 (number-of pitcher +crv+)))))
    (when (> tired-by 0) (setf most-bend (- most-bend (i16 (* 6 tired-by)))))
    (setf com-swing 255 com-thinks t com-nerve (+ 9 (roll 6)))
    (when (< (aref pitched pitcher) 250) (incf (aref pitched pitcher)))
    (noise #x33 2)))

(defroutine frames-to-plate () (:returns i16) (truncate (- (* +plate-y+ 64) ball-y) ball-vy))
(defroutine sweet () (:returns i16) "Where the middle of the bat goes." (if (left-handed batter) (- (i16 bat-x) 26) (+ (i16 bat-x) 26)))
(defroutine meets () (:returns bool)
  "The bat is over the plate.  Does it hit the ball, and how?"
  (let* ((early (frames-to-plate)) (off (- (i16 (px ball-x)) (sweet))) (far (u8 (abs off))) (late (u8 (abs early))) (con (number-of batter +con+)))
    (when bunting
      (when (> far (+ 9 (ash con -2))) (return-from meets nil))
      (setf b-angle (+ (nerves 13) (nerves 5)) b-speed (+ 44 (roll 26)) b-lift (if (> far 7) 100 14))
      (return-from meets t))
    (when (or (> late (+ 2 (ash con -2))) (> far (+ 7 (u8 (truncate con 3))))) (return-from meets nil))
    (setf b-angle (+ (* early 4) (nerves (if (<= late 1) 9 5))))
    (when (not (left-handed batter)) (setf b-angle (- b-angle)))
    (when (and (> (+ late (ash far -1)) 3) (logtest (chance-byte) 1)) (setf b-angle (if (> b-angle 0) 40 -40))) ; only a tip
    (let ((power (+ 103 (* 4 (number-of batter +pow+)) (roll 16) (if (> ball-vy 100) 7 0))) (lift (chance-byte)))
      (decf power (+ (* 4 far) (* 3 late)))
      (when (< (roll 40) (number-of batter +luk+)) (incf power 9))
      (when (and (aref human bats) (<= late 1) (<= far 3)) ; well timed by hand: harder, and seldom just a grounder
        (incf power 20) (when (and (< lift 104) (logtest (chance-byte) 1)) (setf lift 140)))
      (when (aref human bats) (cond ((held up) (setf lift (if (> lift 195) 255 (+ lift 60)))) ((held down) (setf lift (if (< lift 70) 0 (- lift 70))))))
      (cond ((< lift 104) (setf b-lift (+ 8 (roll 28)) b-speed (- power 10)))
            ((< lift 186) (setf b-lift (+ 54 (roll 34)) b-speed (+ power 24)))
            (t (setf b-lift (+ 106 (roll 73)) b-speed power)))
      (when (> far 7) (if (logtest lift 1) (setf b-speed (- b-speed (ash b-speed -2)) b-lift (+ 130 (roll 50))) (setf b-speed (- b-speed (ash b-speed -2)) b-lift 12))))
    t))

(defroutine think ()
  "The computer's batter looks at the ball, and makes up his, her or its mind."
  (let ((n (frames-to-plate)) (left (left-handed batter)))
    (when (and com-thinks (<= n (i16 com-nerve)))
      (setf com-thinks nil)
      (let* ((x (+ (i16 (px ball-x)) (truncate (* (truncate ball-vx 8) n) 64))) (off (u8 (abs (- x 80)))) (con (number-of batter +con+)) (want u8 0))
        (setf com-spot (u8 (max 40 (min 120 (if left (+ x 26) (- x 26))))))
        (setf want (if (<= off 9) (+ (if (= strikes 0) 95 150) (* con 3)) (if (> off 18) 4 (- 62 (* con 3)))))
        (when (= strikes 2) (setf want (if (<= off 11) 236 (+ want 24))))
        (when (and (= balls 3) (< strikes 2) (> off 7)) (setf want 20))
        (when (< (chance-byte) want)
          (let ((spread (- 7 (ash con -2))) (when-to i16 0))
            (setf when-to (+ (- n 5) (nerves spread)))
            (setf when-to (if (> ball-vy 104) (+ when-to (i16 (roll 3))) (if (< ball-vy 74) (- when-to (i16 (roll 3))) when-to)))
            (setf com-swing (u8 (max 0 when-to)))))))
    (unless com-thinks
      (when (= swing-t 0)
        (cond ((< bat-x com-spot) (incf bat-x)) ((> bat-x com-spot) (decf bat-x)))
        (when (/= com-swing 255) (if (= com-swing 0) (setf swing-t 1 com-swing 255) (decf com-swing)))))))

(defact move-batter ()
  "The arrows of whoever holds the console."
  (let ((left (left-handed batter)))
    (when (and (= swing-t 0) (logtest clock 1))
      (when (held left) (when (> bat-x (if left 98 42)) (decf bat-x)))
      (when (held right) (when (< bat-x (if left 118 62)) (incf bat-x))))
    (when (and (= swing-t 0) (pressed a)) (setf swing-t 1))
    (when (= swing-t 0) (setf bunting (held b)))
    (when (and (not stealing) (pressed select)) (when (or (/= (aref on-base 1) 255) (/= (aref on-base 2) 255)) (setf stealing t) (flash "THEY'RE OFF!") (tone 36 1)))))
(defroutine show-batter ()
  (setf bat-pose (if bunting 4 (case swing-t (0 0) ((1 2 3) 1) ((4 5 6 7) 2) (t 3)))))

(defroutine one-pitch () (:returns u8)
  "One pitch; what came of it."
  (let ((their-bat (aref human bats)) (my-arm (aref human fields)) (wait u8 0) (crossed nil) (strike nil) (result u8 255) (kind u8 0) (spin u8 0))
    (open-duel)
    (setf swing-t 0 bunting nil stealing nil)
    (plan-pitch) (setf wait (+ 35 (roll 40)))
    (unless their-bat
      (when (and (/= (aref on-base 1) 255) (= (aref on-base 2) 255) (< outs 2)) (setf stealing (< (chance-byte) (* 2 (number-of (aref on-base 1) +run+)))))
      (setf bunting (and (= strikes 0) (< (number-of batter +pow+) 6) (> (number-of batter +run+) 8) (< (roll 24) 2))))
    ;; before the pitch
    (loop
      (if my-arm
          (progn
            (when (logtest clock 1) (when (and (held left) (> arm-x 62)) (decf arm-x)) (when (and (held right) (< arm-x 98)) (incf arm-x)))
            (when (pressed a) (setf kind (if (held down) 1 (if (held up) 2 0))) (return)))
          (progn
            (when (logtest clock 1) (cond ((< arm-x com-aim) (incf arm-x)) ((> arm-x com-aim) (decf arm-x))))
            (when (> wait 0) (decf wait))
            (when (and (= wait 0) (= arm-x com-aim)) (setf kind com-kind) (return))))
      (when (and their-bat (not my-arm)) (move-batter) (when (/= swing-t 0) (setf swing-t 0)))
      (when (pressed start) (return-from one-pitch +change+))
      (show-batter) (draw-duel) (hud-tick) (next-frame))
    ;; winding up
    (setf arm-pose 1)
    (dotimes (i 26)
      (when (= i 20) (setf arm-pose 2))
      (when their-bat (move-batter))
      (show-batter) (draw-duel) (hud-tick) (next-frame))
    (setf arm-pose 3) (throw kind)
    (loop
      ;; the ball
      (setf spin 0)
      (if my-arm
          (progn (when (held left) (setf spin 1)) (when (held right) (setf spin 2)))
          (when (< (px ball-y) 88) (setf spin com-turn)))
      (case spin (1 (when (> ball-vx (- most-bend)) (decf ball-vx bend))) (2 (when (< ball-vx most-bend) (incf ball-vx bend))))
      (incf ball-x (ash ball-vx -3)) (incf ball-y ball-vy)
      (let ((x (px ball-x)) (y (px ball-y)))
        (cond ((and (logtest clock 1) (< mitt x) (< mitt 100)) (incf mitt)) ((and (logtest clock 1) (> mitt x) (> mitt 60)) (decf mitt)))
        ;; the bat
        (if their-bat (move-batter) (think))
        (when (and (> swing-t 0) (< swing-t 200)) (incf swing-t))
        (when (and (or (= swing-t 5) (and bunting (= swing-t 0) (>= y 98) (not crossed))))
          (when (meets) (setf result +hit+) (return)))
        (when (and (not crossed) (>= y +plate-y+))
          (setf crossed t strike (<= (u8 (+ (- x 80) 9)) 18))
          (when (and (= swing-t 0) (<= (u8 (+ (- x bat-x) 7)) 14)) (setf result +hurt+) (return)))
        (when (and (>= y 118) (or (= swing-t 0) (> swing-t 6))) (return)))
      (show-batter) (draw-duel) (hud-tick) (next-frame))
    (show-batter)
    (when (= result 255)
      (setf ball-on nil)
      (noise #x24 1)
      (setf result (cond ((or (> swing-t 0) bunting) +missed+) (strike +called+) (t +ball+))))
    (when (= result +hit+)
      (noise #x12 1) (tone 38 1)
      (setf bat-pose (if bunting 4 2)) (draw-duel) (frames 5)
      (when (or (> b-angle 17) (< b-angle -17)) (setf result +foul+) (fly-away)))
    result))
(defroutine fly-away ()
  "A foul that nobody will catch."
  (setf ball-vy -170 ball-vx 190) (when (< b-angle 0) (setf ball-vx -190))
  (dotimes (i 26) (incf ball-x ball-vx) (incf ball-y ball-vy) (when (or (> (px ball-y) 200) (< (px ball-x) 4) (> (px ball-x) 156)) (setf ball-on nil)) (when (= i 4) (setf bat-pose (if bunting 4 3))) (draw-duel) (next-frame)))
