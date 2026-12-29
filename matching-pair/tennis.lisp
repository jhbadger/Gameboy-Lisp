;;;; tennis.lisp -- the match: the ball, the players, what the others think, the score, and practice with Ren.
;;;;
;;;; On the court X goes from left to right, 0 in the middle and 56 at the side lines, and Y from the far base line at -88 over the net at 0
;;;; to the near one at 88.  Places and speeds are in 64ths of that.  Players 0 and 1 are near, 2 and 3 far; 1 and 3 only play doubles.

(in-package :gb-user)

(defgbmacro px-of (v) `(ash ,v -6))
(defgbmacro fine (v) `(* (i16 ,v) 64))
(defgbmacro near-p (a) `(< ,a 2))

(defram bx i16) (defram by i16) (defram bz i16) (defram vx i16) (defram vy i16) (defram vz i16)
(defram curve i16) (defram spring u8)           ; how it bends in the air, and what is left after a bounce, in 64ths
(defram ball-on bool) (defram bounces u8) (defram hitter u8) (defram served bool) ; SERVED until somebody returns it
(defram box-side i8)                            ; which half of the service court is meant
(defram hot u8)                                 ; 1 after a smash, 2 after a star shot
(defram ended u8)                               ; 0 the point goes on, 1 near has won it, 2 far
(defram landed bool)                            ; for practice: the ball came down on the far side just now

(defram ax (array i16 4)) (defram ay (array i16 4)) (defram goal-x (array i16 4)) (defram goal-y (array i16 4)) ; the goals are whole
(defram playing (array u8 4)) (defram figure (array u8 4))
(defram skill (array u8 4 5))
(defram charge (array u8 4)) (defram armed (array u8 4)) ; 0 no, 1 topspin, 2 slice, 3 lob, 4 drop
(defram pose (array u8 4)) (defram pose-left (array u8 4)) (defram turned (array u8 4))
(defram seen (array u8 4))                      ; the frame that is loaded
(defram waiting (array u8 4))                   ; frames until somebody notices
(defram dazed (array u8 4))
(defram star (array u8 2))                      ; to 96
(defram receiver u8) (defram ren-stays bool)
(defram foe-wrong u8) (defram foe-home u8) (defram foe-slice u8) (defram foe-lob u8) (defram foe-drop u8) (defram foe-star u8)
(defram doubles bool) (defram drill u8)         ; 0 a match, 1 a long rally, 2 marks to hit
(defram mark-x i8) (defram mark-y i8) (defram drill-score u8) (defram drill-misses u8)
(defram points (array u8 2)) (defram games (array u8 2)) (defram games-wanted u8) (defram serving u8)
(defram crunch bool) (defram slip bool) (defram foe-name u8)
(defram clock u8)

;;; ---- drawing -------------------------------------------------------------------------------------------------------------------------------------

(defram sprite-at u8)
(defroutine sprite ((x u8) (y u8) (tile u8) (flags u8))
  (when (< sprite-at 160)
    (setf (aref oam sprite-at) y (aref oam (+ sprite-at 1)) x (aref oam (+ sprite-at 2)) tile (aref oam (+ sprite-at 3)) flags)
    (incf sprite-at 4)))
(defroutine screen-x ((x i16) (y i16)) (:returns i16)
  "The column of a place on the court, both whole."
  (+ 80 (ash (* x (i16 (aref scale-of-y (u8 (+ y 128))))) -7)))
(defroutine limited ((v i16) (most i16)) (:returns i16) (if (> v most) most (if (< v (- most)) (- most) v)))

(defroutine draw-ball ()
  (let* ((y (limited (px-of by) 120)) (x (screen-x (px-of bx) y)) (row (aref row-of-y (u8 (+ y 128))))
         (up (ash (* (px-of bz) (i16 (aref scale-of-y (u8 (+ y 128))))) -7)))
    (when (and (> x 0) (< x 160))
      (when (< up (i16 row)) (sprite (u8 (+ x 4)) (u8 (- (+ (i16 row) 9) up)) (if (and (= hot 2) (logtest clock 2)) spark-tile ball-tile) 7))
      (sprite (u8 (+ x 4)) (+ row 11) shadow-tile 7)))
  (when (= drill 2) (sprite (u8 (+ (screen-x mark-x mark-y) 4)) (+ (aref row-of-y (u8 (+ (i16 mark-y) 128))) 12) mark-tile 7)))

(defdata sprite-dx u8 '(0 8 16 0 8 16 4 12 4 12) :near t)
(defdata sprite-dy u8 '(0 0 0 16 16 16 0 0 16 16) :near t)
(defdata actor-tiles u8 '(144 164 184 0) :near t)
(defdata actor-colors (array u8 4 2) '(0 1 0 4 2 3 5 6) :near t)
(defroutine draw-actor ((a u8))
  (let* ((y (px-of (aref ay a))) (x (- (screen-x (px-of (aref ax a)) y) 4)) (row (- (aref row-of-y (u8 (+ y 128))) 15))
         (flip (= (aref turned a) 1)) (tile (aref actor-tiles a)) (mask (aref court-masks (aref figure a) (aref seen a))))
    (unless (and (> (aref dazed a) 0) (logtest clock 4))
      (dotimes (i 10)
        (when (logtest mask 1)
          (let ((dx (aref sprite-dx i)))
            (sprite (u8 (+ x (i16 (if flip (- 16 dx) dx)))) (+ row (aref sprite-dy i)) tile
                    (logior (aref actor-colors a (if (< i 6) 0 1)) (if flip #x20 0)))))
        (setf mask (ash mask -1))
        (incf tile 2)))))

(defram loading (array u8 4))                   ; the frame that waits in SPACE, plus 1
(defroutine choose-frame ((a u8))
  (let ((p (aref pose a)))
    (when (and (/= p (aref seen a)) (= (aref loading a) 0))
      (setf (aref loading a) (+ p 1))
      (fetch (+ +first-court-figure+ (aref figure a)) (* (u16 p) 320) (+ buffer (* (u16 a) 320)) 320))))
(defroutine load-frames ()
  "What there is time for before the next frame begins."
  (dotimes (a 4)
    (when (and (/= (aref loading a) 0) (>= rly 144) (<= rly 150))
      (transfer (+ buffer (* (u16 a) 320)) (+ #x8000 (* (u16 (aref actor-tiles a)) 16)) 20 0)
      (setf (aref seen a) (- (aref loading a) 1) (aref loading a) 0))))
(defroutine draw-court ()
  (incf clock)
  (dotimes (a 4)
    (when (= (aref playing a) 1)
      (if (> (aref pose-left a) 0) (decf (aref pose-left a)))
      (choose-frame a)))
  (setf sprite-at 0)
  (when ball-on (draw-ball))
  (dotimes (a 4) (when (= (aref playing a) 1) (draw-actor a)))
  (while (< sprite-at 160) (setf (aref oam sprite-at) 0) (incf sprite-at 4))
  (wait-frame)
  (load-frames))
(defgbmacro set-pose (a name frames) `(setf (aref pose ,a) (pose-code ,name) (aref pose-left ,a) ,frames))
(defgbmacro pose-code (name) (pose-number name))

;;; ---- the board at the top ----------------------------------------------------------------------------------------------------------------------------

(deftexts calls " 0" "15" "30" "40" "AD")
(defroutine draw-stars ()
  (dotimes (t2 2)
    (dotimes (i 4)
      (let ((n (* i 24)) (s (aref star t2))) (letter-at (+ i (if (= t2 0) 3 16)) 1 (+ meter-tile (if (>= s (+ n 24)) 2 (if (>= s (+ n 12)) 1 0))))))))
(defroutine call-of ((team u8)) (:returns u8)
  (let ((p (aref points team)) (q (aref points (- 1 team))))
    (if (and (>= p 3) (>= q 3)) (if (> p q) 4 3) (min p 3))))
(defroutine draw-board ()
  "Names and games, and below them the points and the stars."
  (at-screen 0 0) (put-text speaker-names 0) (put-blank 2)
  (when (= drill 0)
    (put (+ 48 (aref games 0)))
    (at-screen 0 1) (put-text calls (call-of 0)) (put 32)
    (at-screen 13 0) (put-text match-names foe-name) (while (/= (logand pen-at 31) 19) (put 32)) (put (+ 48 (aref games 1)))
    (at-screen 13 1) (put-text calls (call-of 1)) (put 32))
  (when (/= drill 0)
    (at-screen 4 0) (put-number drill-score 3) (at-screen 0 1) (put-blank 3)
    (at-screen 13 0) (put-blank 4) (dotimes (i 3) (put (if (< i drill-misses) 88 46))) (at-screen 13 1) (put-blank 3))
  (draw-stars))

;;; ---- the ball ----------------------------------------------------------------------------------------------------------------------------------------

(defroutine launch ((x i16) (y i16) (time u8))
  "Send the ball to a place, in so many frames.  Something falls 3/64 more in each frame."
  (let ((n (i16 time)))
    (setf vx (truncate (- (fine x) bx) n) vy (truncate (- (fine y) by) n) vz (- (* 3 (- n 1)) (truncate bz n)))))
(defroutine clear-net ((x i16) (y i16) (time u8))
  "LAUNCH, slower if it has to be, so that the ball goes over the net."
  (loop
    (launch x y time)
    (let* ((n (truncate (- by) vy)) (z (- (+ bz (* vz n)) (* 3 (* n (- n 1))))))
      (when (or (> z 800) (> time 100)) (return)))
    (incf time 4)))

(defroutine move-ball ()
  (let ((old by))
    (incf vx curve)
    (incf bx vx) (incf by vy) (incf bz vz) (decf vz 6)
    (when (and (/= (< old 0) (< by 0)) (< bz 480) (< (abs (px-of bx)) 66))
      ;; into the net
      (setf by old vx 0 vy (- (ash vy -3)) curve 0)
      (noise #x57 2)
      (when (= ended 0) (bar (message net)) (fault-or-lost)))
    (when (< bz 0)
      (setf bz 0 vz (ash (* (- vz) (i16 spring)) -6) vx (ash (* vx 52) -6) vy (ash (* vy 52) -6) curve 0)
      (noise #x31 1)
      (incf bounces)
      (when (= ended 0) (judge)))
    (when (and (= ended 0) (> (abs (px-of by)) 134)) (if (= bounces 0) (progn (bar (message out)) (fault-or-lost)) (win-point (near-p hitter))))))
(defroutine win-point ((near bool)) (when (= ended 0) (setf ended (if near 1 2))))
(defram faults u8) (defram again bool)
(defroutine fault-or-lost ()
  "Whoever hit it has hit it wrong."
  (if (and served (= faults 0))
      (progn (setf again t ended 3) (bar (message fault)))
      (progn (when served (bar (message double))) (win-point (not (near-p hitter))))))
(defroutine judge ()
  "The ball has touched the ground."
  (let ((x (px-of bx)) (y (px-of by)))
    (if (> bounces 1)
        (win-point (near-p hitter))
        (let ((good (and (/= (near-p hitter) (> y 0)) (<= (abs x) 58) (<= (abs y) 90))))
          (when (and served good) (setf good (and (<= (abs y) 47) (> (* x (i16 box-side)) -3))))
          (if good
              (setf landed t)
              (progn (bar (message out)) (fault-or-lost)))))))

;;; ---- where to go -------------------------------------------------------------------------------------------------------------------------------------

(defroutine go-home ((a u8))
  (setf (aref goal-x a) (if doubles (if (logtest a 1) (i16 28) (i16 -28)) (i16 0))
        (aref goal-y a) (if (near-p a) (if (= a 1) (i16 72) (i16 88)) (- (i16 foe-home)))))
(defroutine plan ()
  "Somebody has hit the ball: who takes it on the other side, and where?"
  (let* ((first (if (near-p hitter) 2 0)) (depth (abs (+ (px-of by) (ash (* vy (i16 (plan-frames))) -6))))
         (y (min 104 (if (< depth 34) (+ depth 8) (+ depth 22)))) (n i16 0) (x i16 0))
    (when (= first 2) (setf y (- y)))
    (setf n (truncate (- (fine y) by) vy))
    (setf x (limited (px-of (+ bx (* vx n))) 84))
    (dotimes (a 4) (go-home a))
    (setf receiver first ren-stays nil)
    (when doubles
      (when (< (abs (- x (px-of (aref ax (+ first 1))))) (abs (- x (px-of (aref ax first))))) (incf receiver)))
    (setf (aref goal-x receiver) x (aref goal-y receiver) y)
    ;; Kana's goal is where she drifts to while she winds up
    (when (= first 0) (setf (aref goal-x 0) x (aref goal-y 0) y))
    (setf (aref waiting receiver) (if (= hot 2) 14 (- 16 (aref skill receiver 1)))
          (aref charge receiver) 0)))
(defroutine plan-frames () (:returns u8)
  "How long until the ball comes down."
  (let ((n u8 0) (z bz) (v vz)) (while (and (>= z 0) (< n 120)) (incf z v) (decf v 6) (incf n)) n))

(defroutine nearer ((from i16) (to i16) (most i16)) (:returns i16)
  (if (< (abs (- to from)) most) to (if (< from to) (+ from most) (- from most))))
(defroutine run-to-goal ((a u8) (speed i16)) (:returns bool)
  "True if somebody is there."
  (let ((x (nearer (aref ax a) (fine (aref goal-x a)) speed)) (y (nearer (aref ay a) (fine (aref goal-y a)) speed)))
    (if (and (= x (aref ax a)) (= y (aref ay a)))
        (progn (stand a) t)
        (progn (stride-on a (< x (aref ax a))) (setf (aref ax a) x (aref ay a) y) nil))))
(defroutine stand ((a u8)) (when (= (aref pose-left a) 0) (setf (aref pose a) (pose-code ready) (aref turned a) 0)))
(defroutine stride-on ((a u8) (left bool))
  (when (= (aref pose-left a) 0) (setf (aref pose a) (if (logtest clock 8) (pose-code run-1) (pose-code run-2)) (aref turned a) (if left 1 0))))
(defroutine speed-of ((a u8)) (:returns i16) (i16 (+ (if (near-p a) 76 58) (* (aref skill a 1) (if (near-p a) 6 7)))))

;;; ---- hitting it ---------------------------------------------------------------------------------------------------------------------------------------

(defroutine fill-star ((team u8) (n u8)) (setf (aref star team) (min 96 (+ (aref star team) n))) (draw-stars))
(defroutine swing ((a u8) (kind u8) (dx i16) (dy i16))
  "KIND is 1 topspin, 2 slice, 3 lob, 4 drop."
  (let* ((team (if (near-p a) 0 1)) (power (aref skill a 0)) (control (aref skill a 2)) (spin (aref skill a 3)) (long (aref charge a))
         (x (+ (* dx (+ 34 (i16 control))) (- (i16 (random-below (- 22 control))) (i16 (ash (- 22 control) -1))))) (y i16 66)
         (time (- 52 (+ power (ash long -1)))))
    (setf hot 0 curve 0 spring (+ 46 spin) served nil hitter a bounces 0)
    (case kind
      (1 (setf y (+ 66 (* dy 14))))
      (2 (setf time (- 64 (ash power -1)) y (+ 62 (* dy 14)) spring (- 30 spin)))
      (3 (setf time 88 y 76 spring 44))
      (t (setf time 64 y 20 spring 20)))
    (cond ((and (= (aref star team) 96) (>= long 20) (< kind 3))
           ;; a star shot
           (setf (aref star team) 0 hot 2 time 25 y 72)
           (case (if (= a 0) star-kind (if (= a 1) 1 foe-star))
             (0 (setf time 20))
             (1 (setf curve (if (> x 0) (i16 -5) (i16 5))) (setf x (+ x (if (> x 0) (i16 34) (i16 -34)))))
             (2 (dotimes (i 2) (setf (aref dazed (+ i (if (= team 0) 2 0))) 50)))
             (t (setf spring 6)))
           (bar (message star)) (noise #x22 6) (tone 36 5))
          ((and (> bz 1500) (/= kind 3))
           (setf hot 1 time (- 34 power) y 64 spring 52)
           (noise #x33 4))
          (t (tone (+ 24 (ash long -2)) 2)))
    ;; somebody else goes wrong now and then
    (when (/= a 0)
      (let ((wrong (if (= a 1) 6 (+ foe-wrong (if (< long 5) 24 0)))))
        (when (and (= drill 0) (< (random-byte) wrong)) (if (= (logand clock 1) 0) (setf y 106) (setf slip t)))))
    (setf x (if (= curve 0) (limited x 54) x))
    (when (= team 0) (setf y (- y)))
    (if slip (launch x (if (= team 0) (i16 -20) (i16 20)) 18) (clear-net x y (max time 20)))
    (setf slip nil)
    (fill-star team (+ 4 (ash long -2) (aref skill a 4)))
    (setf (aref turned a) (if (< bx (aref ax a)) 1 0) (aref charge a) 0 (aref armed a) 0)
    (if (> bz 1300) (set-pose a smash 16) (set-pose a hit 16))
    (when (and (= drill 1) (= a 0)) (incf drill-score) (draw-board))
    (plan)))

(defroutine can-hit-p ((a u8)) (:returns bool)
  (let ((d (px-of (- by (aref ay a)))))
    (when (not (near-p a)) (setf d (- d)))
    (and (/= (near-p a) (near-p hitter)) (= ended 0) (< bounces 2) (or (not served) (= bounces 1))
         (>= d -3) (<= d 10) (< bz 3000) (<= (abs (px-of (- bx (aref ax a)))) 17))))

(defroutine foe-swing ((a u8))
  "How somebody who thinks for themselves plays it."
  (let* ((team u8 (if (near-p a) 2 0)) (x (px-of (aref ax team))) (dx i16 (if (> x 0) (i16 -1) (i16 1))) (r (random-byte)) (kind u8 1))
    (when (> (random-below 16) (+ 5 (aref skill a 2))) (setf dx (- (i16 (random-below 3)) 1)))
    (cond ((< r foe-slice) (setf kind 2)) ((< r (+ foe-slice foe-lob)) (setf kind 3)) ((< r (+ foe-slice foe-lob foe-drop)) (setf kind 4)))
    (when (or (> bz 1500) (= (aref star (if (near-p a) 0 1)) 96) (= a 1)) (setf kind 1))
    (when (= drill 1) (setf kind 1 dx (- (i16 (random-below 3)) 1))) 
    (swing a kind dx (- (i16 (random-below 3)) 1))))
(defroutine think ((a u8))
  (cond ((> (aref dazed a) 0) (decf (aref dazed a)))
        ((and (/= (near-p a) (near-p hitter)) (= a receiver) (= ended 0) (not (and (= a 1) ren-stays)))
         (if (> (aref waiting a) 0)
             (decf (aref waiting a))
             (when (run-to-goal a (speed-of a)) (when (< (aref charge a) 24) (incf (aref charge a))) (when (= (aref pose-left a) 0) (set-pose a back 0) (setf (aref turned a) (if (< bx (aref ax a)) 1 0)))))
         (when (can-hit-p a) (foe-swing a)))
        (t (when (and (= a 1) ren-stays) (go-home a))
           (when (< (aref waiting a) 200) (run-to-goal a 70)))))

(defroutine aim-x () (:returns i16) (if (held left) (i16 -1) (if (held right) (i16 1) (i16 0))))
(defroutine play-kana ()
  (when (> (aref dazed 0) 0) (decf (aref dazed 0)) (return-from play-kana))
  (let ((coming (and (not (near-p hitter)) (= ended 0))) (arm (aref armed 0)))
    (when (and coming (pressed a b))
      (setf (aref armed 0) (cond ((= arm 0) (if (pressed a) 1 2)) ((and (= arm 1) (pressed b)) 3) ((and (= arm 2) (pressed a)) 4) (t arm)))
      (when (= arm 0) (setf (aref charge 0) 0) (when (and doubles (= receiver 1)) (bar (message mine))) (setf ren-stays t)))
    (unless coming (setf (aref armed 0) 0))
    (if (/= (aref armed 0) 0)
        (progn
          (when (< (aref charge 0) 24) (incf (aref charge 0)) (when (= (aref charge 0) 24) (tone (if (= (aref star 0) 96) 36 30) 1)))
          (let ((x (nearer (aref ax 0) (fine (aref goal-x 0)) (ash (speed-of 0) -1)))) (setf (aref ax 0) x))
          (set-pose 0 back 0) (setf (aref turned 0) (if (< bx (aref ax 0)) 1 0))
          (when (can-hit-p 0) (swing 0 (aref armed 0) (aim-x) (if (held up) (i16 1) (if (held down) (i16 -1) (i16 0))))))
        (let ((speed (speed-of 0)) (moved nil))
          (when (held left) (decf (aref ax 0) speed) (setf moved t)) (when (held right) (incf (aref ax 0) speed) (setf moved t))
          (when (held up) (decf (aref ay 0) speed) (setf moved t)) (when (held down) (incf (aref ay 0) speed) (setf moved t))
          (setf (aref ax 0) (limited (aref ax 0) 5600))
          (when (< (aref ay 0) 640) (setf (aref ay 0) 640)) (when (> (aref ay 0) 6912) (setf (aref ay 0) 6912))
          (if moved (stride-on 0 (held left)) (stand 0))))))

(defroutine rally-frame ()
  (setf landed nil)
  (play-kana)
  (dotimes (a 4) (when (and (/= a 0) (= (aref playing a) 1)) (think a)))
  (when ball-on (move-ball))
  (draw-court))

;;; ---- serving ----------------------------------------------------------------------------------------------------------------------------------------------

(defroutine put-at ((a u8) (x i16) (y i16)) (setf (aref ax a) (fine x) (aref ay a) (fine y)))
(defroutine take-places ((near bool))
  "Everybody to where the point begins.  The server stands to the right of the middle, and next time to the left."
  (let ((side i16 (if (logtest (+ (aref points 0) (aref points 1)) 1) (i16 -1) (i16 1))) (other u8 (if near 2 0)))
    (unless near (setf side (- side)))
    (setf box-side (i8 (- side)))
    (dotimes (a 4)
      (go-home a)
      (setf (aref pose a) 0 (aref pose-left a) 0 (aref turned a) 0 (aref charge a) 0 (aref armed a) 0 (aref waiting a) 0 (aref dazed a) 0)
      (put-at a (aref goal-x a) (aref goal-y a)))
    (put-at serving (* side 14) (if near (i16 94) (i16 -92)))
    (when doubles
      (if near (put-at (logxor serving 1) (* side -28) 40) (put-at (logxor serving 1) (* side -28) -40))
      (when (/= serving other)
        ;; whoever stands on that side returns it
        (when (= (> (aref ax other) 0) (= box-side -1)) (incf other))))
    (put-at other (* (i16 box-side) 40) (if near (i16 -92) (i16 94)))
    (when doubles (put-at (logxor other 1) (* side 28) (if near (i16 -72) (i16 72))))))

(defroutine serve ()
  "Until the ball is on its way."
  (let ((near (near-p serving)) (human (= serving 0)) (hit nil) (wait u8 50) (sign i16 1) (good nil) (aim i16 0))
    (unless near (setf sign -1))
    (setf ended 0 again nil served t bounces 0 hitter serving hot 0 curve 0 ball-on t)
    (take-places near)
    (when (and human (= (aref games 0) 0) (= (aref points 0) 0)) (bar (message serve)))
    (while (not hit)
      ;; in the hand
      (setf vz 0 bz 700 bx (+ (aref ax serving) 300) by (- (aref ay serving) (* sign 64)))
      (set-pose serving ready 0)
      (loop
        (draw-court)
        (if human (when (pressed a b) (return)) (progn (decf wait) (when (= wait 0) (return)))))
      (set-pose serving toss 60)
      (setf vz 168)
      ;; in the air
      (loop
        (incf bz vz) (decf vz 6)
        (draw-court)
        (when (< bz 640) (setf wait 20) (return))
        (when (if human (pressed a b) (<= vz -6)) (setf hit t) (return))))
    (setf good (< (abs vz) 27))
    (set-pose serving smash 18)
    (let* ((power (aref skill serving 0)) (time (- (if good 38 46) (+ power (if (= power 0) 0 (ash power -2))))) (y i16 38))
      (setf aim (if human (aim-x) (- (i16 (random-below 3)) 1)))
      (setf spring (+ 46 (aref skill serving 3)))
      (when (and human (pressed b)) (incf time 8) (setf spring 28 curve (* aim -2)))
      ;; a serve that is hit too late goes into the net, and other people miss sometimes
      (when (< bz 1700) (setf y 8))
      (when (and (not human) (= drill 0) (= faults 0) (< (random-byte) (* foe-wrong 2))) (setf y 58))

      (when (/= drill 0) (setf y 40 time 56))
      (when near (setf y (- y)))
      (if (= (abs y) 8) (launch (* (i16 box-side) 26) y 26) (clear-net (+ (* (i16 box-side) 28) (* aim 18)) y (max time 24))))
    (tone (if good 34 28) 3) (noise #x43 2)
    (setf rwy 144)
    (plan)))

;;; ---- points and games -----------------------------------------------------------------------------------------------------------------------------------------

(defroutine lend ((n i8))
  "Everything Kana does becomes better, or as it was."
  (dotimes (k 5) (setf (aref skill 0 k) (u8 (+ (i8 (aref total k)) n)))))
(defroutine celebrate ((near bool))
  (dotimes (a 4) (when (= (aref playing a) 1) (if (= (near-p a) near) (set-pose a win 60) (set-pose a lose 60))))
  (dotimes (i 50) (when ball-on (move-ball)) (draw-court)))

(defroutine play-point ()
  "ENDED says who has won it."
  (setf faults 0 crunch nil)
  (let ((p (aref points 0)) (q (aref points 1))) (when (or (and (>= p 3) (> p q)) (and (>= q 3) (> q p)) (and (>= p 3) (= p q))) (setf crunch t)))
  (lend (if (and crunch calm) (i8 2) (i8 0)))
  (when (and crunch calm) (bar (message match)) (setf (aref star 0) (max (aref star 0) 48)))
  (draw-board)
  (loop
    (serve)
    (while (= ended 0)
      (rally-frame)
      (when (and (= drill 2) landed (near-p hitter)) (try-mark)))
    (if again (progn (incf faults) (dotimes (i 40) (move-ball) (draw-court))) (return)))
  (noise #x64 5)
  (celebrate (= ended 1))
  (setf rwy 144))
(defroutine try-mark ()
  (when (and (< (abs (- (px-of bx) (i16 mark-x))) 17) (< (abs (- (px-of by) (i16 mark-y))) 19))
    (incf drill-score 3) (jingle) (draw-board) (new-mark)))
(defroutine new-mark () (setf mark-x (- (i8 (random-below 72)) 36) mark-y (- -30 (i8 (random-below 44)))))

(defroutine next-server () (setf serving (if doubles (case serving (0 2) (2 1) (1 3) (t 0)) (if (= serving 0) 2 0))))
(defroutine play-games () (:returns bool)
  "True if near has won."
  (loop
    (play-point)
    (let ((team u8 (if (= ended 1) 0 1)))
      (incf (aref points team))
      (when (and (>= (aref points team) 4) (>= (aref points team) (+ (aref points (- 1 team)) 2)))
        (setf (aref points 0) 0 (aref points 1) 0)
        (incf (aref games team)) (next-server)
        (draw-board)
        (when (= (aref games team) games-wanted) (return-from play-games (= team 0)))
        (bar (message game)) (jingle) (dotimes (i 30) (draw-court)) (setf rwy 144))
      ;; long games end, too
      (when (and (= (aref points 0) (aref points 1)) (> (aref points 0) 3)) (setf (aref points 0) 3 (aref points 1) 3)))))

(defroutine begin-court ((court u8))
  (fade-out)
  (setf in-town nil)
  (show-picture (aref court-asset court))
  (try-worn) (tally) (lend 0)
  (kana-palettes)
  ;; the ball: ink, yellow, white
  (ink 15 1) (put-color 15 2 #xDF #x1B) (put-color 15 3 #xFF #x7F)
  (setf (aref figure 0) (kana-figure) ball-on nil hitter 0 (aref star 0) (if (= snack 1) 60 (* (aref total 4) 4)) (aref star 1) 0)
  ;; what she has eaten
  (when (= snack 2) (incf (aref total 0) 3)) (when (= snack 3) (incf (aref total 1) 3))
  (setf snack 0)
  (dotimes (a 4) (setf (aref seen a) 255 (aref loading a) 0 (aref playing a) 0 (aref points (logand a 1)) 0 (aref games (logand a 1)) 0))
  (setf (aref playing 0) 1 (aref playing 2) 1 doubles nil drill 0))
(defroutine lights-up ()
  (dotimes (a 4) (when (= (aref playing a) 1) (setf (aref pose a) 0) (choose-frame a)))
  (setf serving 0) (take-places t)
  (dotimes (i 4) (wait-frame) (load-frames))
  (draw-board) (draw-court)
  (fade-in))

(defroutine play-match ((m u8))
  (begin-court (aref match-table m 2))
  (setf games-wanted (aref match-table m 3) foe-name m)
  (setf foe-star (aref match-table m 11) foe-wrong (aref match-table m 17) foe-home (aref match-table m 18) foe-slice (aref match-table m 19) foe-lob (aref match-table m 20) foe-drop (aref match-table m 21))
  (dotimes (k 5) (let ((v (aref match-table m (+ 12 k)))) (setf (aref skill 2 k) v (aref skill 3 k) v (aref skill 1 k) (if (< k 3) 7 5))))
  (setf (aref figure 2) (aref match-table m 0) (aref figure 3) (aref match-table m 1) (aref figure 1) 2)
  (person-palettes (aref match-people m 0) 2 3)
  (when (/= (aref figure 3) 255)
    (setf doubles t (aref playing 1) 1 (aref playing 3) 1)
    (person-palettes (aref match-people m 1) 5 6)
    (person-palettes 1 7 4)
    (ink 15 1) (put-color 15 2 #xDF #x1B) (put-color 15 3 #xFF #x7F))
  (start-song (if doubles 5 4))
  (lights-up)
  (let ((won (play-games)) (first (= chapter (aref match-table m 4))))
    (start-song 0)
    (bar (if won (message win) (message lose)))
    (if won (jingle) (beep-off))
    (frames 90)
    (let ((prize (+ (u16 (aref match-table m 8)) (* (u16 (aref match-table m 9)) 256))) (learned (aref match-table m 10)))
      (when (not first) (when (/= m (match-code pon)) (setf prize (ash prize -1))))
      (unless won (setf prize 50 learned (ash learned -1)))
      (reward prize learned))
    (setf script-after (aref match-table m (if won (if (or first (= m (match-code pon))) 5 7) 6))))
  (enter-area)
  (talk-to-again script-after))
(defram script-after u8)
(defgbmacro match-code (name) (match-number name))
(defroutine talk-to-again ((n u8))
  "After a match.  Scripts that follow one don't begin another."
  (run-script n)
  (unless in-town (unless finished (fade-out) (enter-area))))

(defroutine play-drill ((kind u8))
  "Practice with Ren, until three misses."
  (begin-court (court-code campus))
  (setf drill (+ kind 1) drill-score 0 drill-misses 0 serving 2 foe-wrong 0 foe-home 88 foe-star 0 foe-slice 40 foe-lob 24 foe-drop 0 (aref figure 2) 3)
  (dotimes (k 5) (setf (aref skill 2 k) (case k (0 0) (4 0) (t 8))))
  (person-palettes 1 2 3)
  (new-mark)
  (start-song 4)
  (lights-up)
  (while (and (< drill-misses 3) (< drill-score 60))
    (setf serving 2)
    (play-point)
    (if (= ended 2) (incf drill-misses) (incf drill-score))
    (draw-board))
  (setf drill 0)
  (bar (message misses)) (frames 60)
  (reward (* (u16 drill-score) 8) (+ 6 drill-score))
  (enter-area)
  (talk-to-again (if (= chapter 1) (script ren-taught) (script drill-done))))
(defgbmacro court-code (name) (court-number name))

(defroutine reward ((prize u16) (learned u8))
  "What a match is good for: money, and experience, and with enough of it another point for one of the five."
  (fade-out) (blank-page)
  (at-screen 2 2) (say (message prize)) (at-screen 13 2) (put-number prize 5) (put 89)
  (at-screen 2 4) (say (message exp)) (at-screen 13 4) (put-number learned 5)
  (earn prize) (incf experience learned)
  (fade-in) (jingle)
  (while (and (>= experience (+ 30 (* (u16 level) 12))) (< level 40))
    (decf experience (+ 30 (* (u16 level) 12)))
    (incf level)
    (at-screen 1 7) (say (message level))
    (let ((k u8 0) (busy t))
      (while busy
        (dotimes (i 5) (at-screen 3 (+ 9 i)) (put (if (= i k) pointer 32)) (put 32) (put-text stat-names i) (at-screen 13 (+ 9 i)) (put-number (aref trained i) 3))
        (wait-frame)
        (when (pressed up) (setf k (if (= k 0) 4 (- k 1))) (beep-move)) (when (pressed down) (setf k (if (= k 4) 0 (+ k 1))) (beep-move))
        (when (pressed a) (if (< (aref trained k) 9) (progn (incf (aref trained k)) (jingle) (setf busy nil)) (beep-off))))
      (dotimes (i 5) (at-screen 13 (+ 9 i)) (put-number (aref trained i) 3))))
  (at-screen 18 16) (put more-tile)
  (wait-a) (fade-out))
