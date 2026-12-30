;;;; karts.lisp -- who drives, and everything that stands, lies or flies on a road, drawn once and made smaller for the distance.
;;;;
;;;; A driver has three colors: K ink, C the kart and what one wears, H hair.  From behind, that is all there is to see of anybody.
;;;; Everybody here is grown up; Kana and her friends are nineteen or older.

(in-package :gb-user)

;;; name, what the hair does, kart, hair, and from 1 to 5: how fast, how quickly there, how well it holds the road, how heavy
(defparameter *drivers*
  '((kana     long  "#F878A8" "#A06840" 3 3 4 2)
    (kenji    spiky "#60B050" "#705880" 2 5 3 3)
    (yui      bob   "#A078E0" "#4858A8" 2 4 5 1)
    (ren      band  "#4080E8" "#785040" 4 3 2 4)
    (natsuki  tail  "#28B8B0" "#F07830" 5 2 2 3)
    (aya      wavy  "#D82848" "#F8D058" 4 2 4 2)
    (mika     bun   "#F8A030" "#A85830" 3 4 3 3)
    (chouchou neat  "#E850C8" "#605070" 3 2 3 5)
    (kanzaki  blade "#686878" "#D8D8E8" 5 1 4 3)
    (pon      hat   "#A06838" "#F0D070" 2 5 2 5)))
(defun driver (name) (or (position name *drivers* :key #'car :test #'same) (error "Nobody called ~S drives" name)))
(defconst +drivers+ (length *drivers*))
(defun color-of (string) (parse-integer string :start 1 :radix 16))
(defparameter *ink* #x181028)
(defdata driver-colors (array u8 10 6) (loop for d in *drivers* append (color-bytes (rgb-list *ink*) (third d) (fourth d))) :near t)
(defdata driver-numbers (array u8 10 4) (loop for d in *drivers* append (nthcdr 4 d)) :near t)

;;; ---- karts, 32 by 32, the ground at the bottom ------------------------------------------------------------------------------------------------

(defun head (hair x y &optional (side 0))
  "The back of a head with its middle at X, Y; SIDE is how far it is turned to the right."
  (flet ((o (cx cy rx &optional (ry rx)) (oval 'k (+ x cx) (+ y cy) (+ rx 1) (+ ry 1)) (oval 'h (+ x cx) (+ y cy) rx ry)))
    (case (position hair '(long spiky bob band tail wavy bun neat blade hat) :test #'same)
      (0 (o 0 3 6 7) (o 0 0 6.4 6) (line 'k (- x 2) (+ y 4) (- x 2) (+ y 9)) (line 'k (+ x 3) (+ y 4) (+ x 3) (+ y 9))
         (let ((bx (- x 5 side)) (by (- y 5))) (incf by) (poly 'k (- bx 5) (- by 4) bx by (+ bx 5) (- by 4) (+ bx 5) (+ by 4) bx by (- bx 5) (+ by 4)) (poly 'c (- bx 4) (- by 2) bx by (- bx 4) (+ by 2)) (poly 'c (+ bx 4) (- by 2) bx by (+ bx 4) (+ by 2))))
      (1 (dolist (p '((-6 -5) (-2 -7) (3 -7) (7 -4) (-7 0) (7 1))) (poly 'k (+ x (first p) -2) (+ y (second p)) (+ x (first p) 2) (+ y (second p) -1) (+ x 3) y (- x 3) y))
         (o 0 0 6 5.6) (dolist (p '((-5 -4) (-2 -6) (3 -6) (6 -3))) (poly 'h (+ x (first p) -1) (+ y (second p)) (+ x (first p) 1) (+ y (second p)) (+ x 3) y (- x 3) y)))
      (2 (o 0 1 7 6.6) (box 'k (- x 7) (+ y 7) 15 1) (line 'k x (+ y 3) x (+ y 7)))
      (3 (o 0 0 6 6) (box 'c (- x 6) (- y 2) 13 2) (box 'k (- x 1) (- y 2) 3 5) (box 'c x (- y 1) 1 3))
      (4 (o 0 0 6 6) (o (+ 1 side) 5 2.4 6) (box 'c (- x 1 (- side)) (- y 2) 5 2) (line 'k (- x 5) (- y 1) (- x 2) (- y 1)))
      (5 (o -5 5 3 4) (o 5 5 3 4) (o 0 0 6.8 6.4) (o 0 6 5 4) (path 'k 1 (- x 3) (+ y 1) (- x 4) (+ y 5) (- x 2) (+ y 8)) (path 'k 1 (+ x 3) (+ y 1) (+ x 4) (+ y 5) (+ x 2) (+ y 8)))
      (6 (o 0 -4 3.6 3) (o 0 1 6 5.6) (box 'c (- x 3) (- y 3) 7 1))
      (7 (o -7 1 1 1.6) (o 7 1 1 1.6) (o 0 0 6.4 5.6) (box 'h (- x 3) (+ y 5) 7 2))
      (8 (o 0 0 6.4 6) (poly 'k (- x 8) (- y 1) (+ x 8) (- y 1) (+ x 9) (+ y 8) (- x 9) (+ y 8)) (poly 'h (- x 7) (- y 1) (+ x 7) (- y 1) (+ x 7) (+ y 7) (- x 7) (+ y 7)) (line 'k x (+ y 1) x (+ y 7)))
      (t (o -6 -5 2 2) (o 6 -5 2 2) (oval 'k x (+ y 3) 6 5) (oval 'c x (+ y 3) 5 4) (oval 'k x y 11 3.4) (oval 'h x y 10 2.4) (oval 'k x (- y 3) 6 4.6) (oval 'h x (- y 3) 5 3.6) (box 'c (- x 5) (- y 1) 11 1)))))

(defun wheel (x y w h) (box 'k x (+ y 1) w (- h 2)) (box 'k (+ x 1) y (- w 2) h) (box 'h (+ x (floor w 2) -1) (+ y 3) 1 2) (box 'h (+ x (floor w 2) -1) (+ y (- h 5)) 1 2))
(defun kart-behind (hair)
  (new-canvas 32 32)
  (box 'k 5 23 22 4)
  (poly 'k 9 13 22 13 25 23 6 23) (poly 'c 10 14 21 14 23 22 8 22) ; shoulders
  (head hair 15 8)
  (box 'k 6 20 20 9) (box 'c 7 21 18 6) (box 'k 9 23 14 1) (box 'k 7 27 18 1) ; the back of the kart
  (box 'k 10 25 5 5) (box 'k 17 25 5 5) (box 'h 11 26 3 2) (box 'h 18 26 3 2)
  (wheel 0 21 7 11) (wheel 25 21 7 11)
  *canvas*)
(defun kart-leaning (hair)
  "Round a bend to the right."
  (new-canvas 32 32)
  (box 'k 25 16 6 8) (box 'h 27 18 1 2)           ; a front wheel
  (poly 'k 7 20 24 14 29 19 28 26 8 29) (poly 'c 9 21 24 15 27 19 26 24 10 27)
  (poly 'k 9 13 22 12 25 22 8 24) (poly 'c 10 14 21 13 23 21 9 23)
  (head hair 16 8 2)
  (poly 'k 5 21 21 19 22 28 6 30) (poly 'c 6 22 20 20 21 25 7 27) (line 'k 8 24 19 22)
  (box 'k 8 26 5 4) (box 'h 9 27 3 2) (box 'k 15 25 5 4) (box 'h 16 26 3 2)
  (wheel 0 22 7 10) (wheel 20 20 7 11)
  *canvas*)
(defun kart-aside (hair)
  "Going to the right, as in a spin."
  (new-canvas 32 32)
  (poly 'k 1 20 12 19 20 21 31 23 31 28 1 28) (poly 'c 2 21 12 20 20 22 30 24 30 27 2 27) (line 'k 12 25 28 26) ; the kart
  (poly 'k 6 13 17 13 19 23 5 23) (poly 'c 7 14 16 14 18 22 6 22)
  (line 'k 16 17 23 18 2) (box 'k 23 15 2 7)        ; an arm, and the wheel
  (head hair 12 8 -3)
  (oval 'k 7 27 4.6) (oval 'h 7 27 1.4) (oval 'k 25 27 4.6) (oval 'h 25 27 1.4)
  *canvas*)
;; the face goes on top of that, in the colors of the small things, W being cream
(defun face-aside () (new-canvas 16 16) (oval 'k 5 8 5 5) (oval 'w 5 8 4 4) (box 'k 7 6 1 3) (box 'k 6 11 2 1) (box 'w 9 8 2 2) *canvas*)

;;; ---- smaller -----------------------------------------------------------------------------------------------------------------------------------

(defun shrunk (canvas from-w from-h w h &optional (width (* 8 (ceiling w 8))) (height (* 16 (ceiling h 16))))
  "CANVAS made W by H, in the middle of the bottom of a canvas that hardware sprites of 8 by 16 can make up."
  (let ((new (make-array (* width height) :initial-element nil)) (x0 (floor (- width w) 2)) (y0 (- height h)))
    (dotimes (j h)
      (dotimes (i w)
        (let ((counts nil) (n 0))
          (loop for y from (floor (* j from-h) h) below (max (1+ (floor (* j from-h) h)) (floor (* (1+ j) from-h) h))
                do (loop for x from (floor (* i from-w) w) below (max (1+ (floor (* i from-w) w)) (floor (* (1+ i) from-w) w))
                         do (let ((c (aref canvas (+ x (* from-w y))))) (incf n) (incf (getf counts (or c 'none) 0) (cond ((null c) 1.0) ((eq c 'k) 0.8) (t 1.25))))))
          (let ((best nil) (most 0)) (loop for (c v) on counts by #'cddr do (when (> v most) (setq best c most v)))
            (setf (aref new (+ x0 i (* width (+ y0 j)))) (if (eq best 'none) nil best))))))
    (setq *canvas* new *wide* width *high* height)
    new))
(defun layer-bytes (x y rows layer)
  "The tile at X, Y, or two of them, one above the other; what is in the canvas are names of the colors in LAYER."
  (loop for j below rows
        append (let ((low 0) (high 0))
                 (dotimes (i 8) (let* ((c (at (+ x i) (+ y j))) (n (if c (or (position c layer) 0) 0))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1)))))
                 (list low high))))
(defun sprite-bytes (layer)
  "The canvas as tiles for sprites of 8 by 16: column after column in each row of 16."
  (loop for y from 0 below *high* by 16 append (loop for x from 0 below *wide* by 8 append (layer-bytes x y 16 layer))))
(defparameter *kart-layer* '(nil k c h))
(defparameter *kart-sizes* '((32 32) (24 24) (16 16) (12 12) (8 8)))
;; For whoever is driven: behind, leaning, aside (16 tiles each), and small (12).  For the others: the five sizes, 16 + 12 + 4 + 4 + 2 = 38 tiles.
(loop for d in *drivers*
      do (let ((behind (copy-seq (kart-behind (second d)))) (small nil))
           (flet ((sized (size) (shrunk behind 32 32 (first size) (second size)) (sprite-bytes *kart-layer*)))
             (setq small (sized '(24 24)))
             (asset (list 'driven (first d)) (append (sized '(32 32)) (progn (kart-leaning (second d)) (sprite-bytes *kart-layer*)) (progn (kart-aside (second d)) (sprite-bytes *kart-layer*)) small))
             (asset (list 'other (first d)) (loop for s in *kart-sizes* append (sized s))))))

(defun sheet-of (canvases w h columns colors)
  "Canvases of W by H beside each other, for a look; COLORS makes a color of what is in canvas N."
  (let* ((rows (ceiling (length canvases) columns)) (wide (* columns (+ w 2))) (sheet (make-array (* wide rows (+ h 2)) :initial-element #x90B090)))
    (loop for c in canvases for n from 0
          do (dotimes (y h) (dotimes (x w) (let ((q (aref c (+ x (* w y))))) (when q (setf (aref sheet (+ (* (mod n columns) (+ w 2)) x (* wide (+ y (* (floor n columns) (+ h 2)))))) (funcall colors q n)))))))
    (setq *canvas* sheet *wide* wide *high* (* rows (+ h 2)))))
(defun kart-sheet ()
  (sheet-of (loop for d in *drivers*
                  append (let ((b (copy-seq (kart-behind (second d)))))
                           (list b (copy-seq (kart-leaning (second d))) (copy-seq (kart-aside (second d))) (shrunk b 32 32 24 24 32 32) (shrunk b 32 32 16 16 32 32) (shrunk b 32 32 12 12 32 32) (shrunk b 32 32 8 8 32 32))))
            32 32 14 (lambda (q n) (let ((d (nth (floor n 7) *drivers*))) (case q (k *ink*) (c (color-of (third d))) (t (color-of (fourth d))))))))
