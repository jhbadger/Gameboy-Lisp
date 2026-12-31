;;;; grounds.lisp -- the ballpark from above, the view from behind the plate, and the title.

(in-package :gb-user)

;;; ---- the shape of the park ------------------------------------------------------------------------------------------------------------------------------------------
;;; It is 256 by 256 pixels, so the console holds all of it at once.  The plate is at 128, 224, and it is 40 pixels across and 40 down to each base.

(defparameter *bases* '((128 224) (168 184) (128 144) (88 184) (128 224)))
(defun fence-far (turn) "How far the fence is from the plate, TURN radians from the middle." (- 192 (* 24 (expt (/ (abs turn) (/ pi 4)) 2))))
(defparameter *fence*                           ; for each x the row of the foot of the fence
  (loop for x below 256
        collect (let ((dx (abs (- x 128))))
                  (loop for y from 20 to 223
                        do (let ((turn (atan (float dx) (float (- 224 y))))) (when (or (> turn (/ pi 4)) (<= (sqrt (float (+ (* dx dx) (* (- 224 y) (- 224 y))))) (fence-far turn))) (return y)))))))
;; outside the foul lines the fence runs on straight
(let ((corner (loop for x from 128 for y in (nthcdr 128 *fence*) when (>= (- x 128) (- 224 y)) return (cons x y))))
  (defparameter *corner* corner)
  (setq *fence* (loop for y in *fence* for x from 0 collect (if (>= (abs (- x 128)) (- (car corner) 128)) (cdr corner) y))))

(defun fair-p (x y) (<= (abs (- x 128)) (- 224 y)))
(defun draw-park ()
  (let ((g1 #x60B848) (g2 #x50A840) (dirt #xD89858) (dirt-2 #xC08040) (white #xF8F8F8) (wall #x205830) (rail #xF0D050) (seat #x384878) (seat-2 #x283058))
    (new-canvas 256 256 g1)
    (loop for y from 0 below 256 by 32 do (box g2 0 y 256 16))
    ;; the infield
    (dotimes (y 256) (dotimes (x 256) (let ((dx (- x 128)) (dy (- y 186))) (when (and (<= (+ (* dx dx) (* dy dy)) (* 58 58)) (<= (abs dx) (+ 6 (- 224 y)))) (ink-dot x y dirt)))))
    (loop for y from 152 to 216 do (loop for x from 80 to 176 do (when (<= (+ (abs (- x 128)) (abs (- y 184))) 31) (ink-dot x y (if (= (mod (floor y 16) 2) 0) g2 g1)))))
    (oval dirt 128 186 7 5) (oval dirt 128 224 14 11)
    (dotimes (i 90) (let ((x (+ 70 (chance 116))) (y (+ 128 (chance 100)))) (when (eql (at x y) dirt) (ink-dot x y dirt-2))))
    ;; the lines
    (loop for i from 6 to (- (car *corner*) 128) do (box white (+ 128 i) (- 224 i) 1 1) (box white (- 128 i) (- 224 i) 1 1))
    (loop for (x y) in (butlast (rest *bases*)) do (poly white x (- y 3) (+ x 3) y x (+ y 3) (- x 3) y))
    (poly white 125 222 131 222 131 225 128 228 125 225) (box white 125 185 6 2)
    (rim white 116 218 7 12) (rim white 133 218 7 12)
    ;; the fence and the people behind it
    (dotimes (x 256)
      (let ((y (nth x *fence*)))
        (box dirt x (- y 0) 1 5) (box wall x (- y 8) 1 8) (box rail x (- y 9) 1 1) (box seat x 0 1 (- y 9))))
    (loop for y from 0 below 256 by 4 do (loop for x from 0 below 256 by 4 do (when (eql (at x y) seat) (when (and (eql (at (+ x 3) (+ y 3)) seat)) (let ((n (mod (+ (* 3 (floor (mod x 16) 4)) (* 5 (floor (mod y 16) 4)) (floor (* (mod x 16) (mod y 16)) 24)) 5))) (box (nth n (list seat-2 #xF8D0A8 #xF07048 seat-2 #xF8F8F0)) x y 3 2) (box seat-2 x (+ y 2) 3 1))))))
    ;; the stands behind the plate
    (dotimes (y 256) (dotimes (x 256) (when (> (- y 224) (- 82 (* 0.8 (abs (- x 128))))) (ink-dot x y (cond ((> (- y 224) (- 90 (* 0.8 (abs (- x 128))))) (if (= (mod (+ x y) 4) 0) #xF8D0A8 seat)) (t wall))))))))
(draw-park)
(make-ground 'park)

;;; ---- from behind the plate: 160 by 128 of it show ----------------------------------------------------------------------------------------------------------------------------

(defun draw-plate-view ()
  (let ((g1 #x60B848) (g2 #x50A840) (dirt #xD89858) (white #xF8F8F8) (wall #x205830) (seat #x384878) (seat-2 #x283058))
    (new-canvas 256 144 g1)
    (box #x182048 0 0 256 8)
    (loop for y from 8 below 24 by 4 do (box seat 0 y 256 4) (loop for x from 0 below 256 by 4 do (let ((n (mod (+ (floor (mod x 32) 4) (* 3 (floor y 4)) (floor (* (floor (mod x 32) 4) (floor y 4)) 3)) 5))) (box (nth n (list seat-2 #xF8D0A8 #xF07048 seat #xF8F8F0)) x y 3 2) (box seat-2 x (+ y 2) 3 1))))
    (box #xF0D050 0 24 256 1) (box wall 0 25 256 7)
    (box g2 0 32 256 6) (box g2 0 72 256 10)
    ;; dirt round the infield, the mound, and round the plate
    (poly dirt 0 42 160 42 160 58 116 52 80 50 44 52 0 58) (oval dirt 80 53 15 5)
    (oval dirt 80 108 62 24) (box dirt 18 108 124 36)
    (box white 77 51 7 2)
    (line white 40 87 0 61) (line white 119 87 159 61)
    (rim white 44 88 22 34) (rim white 94 88 22 34)
    (poly white 73 100 87 100 87 104 80 108 73 104)
    (loop for y from 0 below 144 do (loop for x from 160 below 256 do (ink-dot x y (at (mod x 8) y))))))
(draw-plate-view)
(make-ground 'plate)

;;; ---- the title --------------------------------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *big-letters*
  '((#\P "1110" "1001" "1001" "1110" "1000" "1000" "1000") (#\E "1111" "1000" "1000" "1110" "1000" "1000" "1111") (#\N "1001" "1101" "1101" "1011" "1011" "1001" "1001")
    (#\Y "1001" "1001" "1001" "0111" "0001" "0001" "1110") (#\A "0110" "1001" "1001" "1111" "1001" "1001" "1001") (#\T "1111" "0110" "0110" "0110" "0110" "0110" "0110")))
(defun big-word (c text x y w h slant)
  (loop for ch across text for i from 0
        do (loop for row in (cdr (assoc ch *big-letters*)) for j from 0
                 do (loop for b across row for k from 0 do (when (char= b #\1) (box c (+ x (* i (* 5 w)) (* k w) (- (floor (* j h slant)))) (+ y (* j h) (- (floor (* i 2)))) w h))))))
(defun title-word (text x y w h)
  (loop for (dx dy) in '((-2 0) (2 0) (0 -2) (0 2) (-1 -1) (1 1) (-1 1) (1 -1) (2 3) (3 4)) do (big-word #x182048 text (+ x dx) (+ y dy) w h 0.25))
  (big-word #xF8F8F0 text x y w h 0.25))
(defun draw-title ()
  (new-canvas 256 144 #x182048)
  (blend 0 96 #x284088 #x4870B0 #xF0A070)
  (dotimes (x 160) (let ((h (+ 6 (floor (* 5 (sin (/ x 9.0))))))) (box #x203058 x (- 92 h) 1 h)))
  (loop for x in '(6 134) do (box #x203058 (+ x 8) 40 3 50) (box #x182048 x 34 20 10) (loop for i below 3 do (box #xF8F0A0 (+ x 2 (* i 6)) 36 4 2) (box #xF8F0A0 (+ x 2 (* i 6)) 40 4 2)))
  (box #x50A840 0 92 256 52) (loop for y from 92 below 144 by 16 do (box #x60B848 0 y 256 8))
  (poly #xD89858 80 96 160 144 0 144)
  (oval #x182048 80 92 21) (oval #xF0A838 80 92 19) (oval #xF8D050 79 91 16) (rim #xF0A838 68 80 23 23)
  (loop for r in '("..#####.." ".#..#..#." "#...#...." "#...#...." ".#######." "....#...#" "....#...#" ".#..#..#." "..#####..") for j from 0 do (loop for c across r for i from 0 do (when (char= c #\#) (box #xA86018 (+ 71 (* i 2)) (+ 83 (* j 2)) 2 2))))
  (title-word "PENNY" 32 18 4 4) (title-word "PENNANT" 14 50 4 4)
  (box #x182048 0 120 160 24)
  (loop for x from 160 below 256 do (dotimes (y 144) (ink-dot x y (at (mod x 8) y)))))
(draw-title)
(make-ground 'title)
