;;;; places.lisp -- the road, and the eight places it goes through.
;;;;
;;;; The map of the background is 32 by 32 tiles, and has three things on top of each other: a horizon of 72 rows, which is as wide as the map and
;;;; goes round; the road in perspective, 88 rows; and the same road once more with other colors.  While the console draws a line, road.lisp tells it
;;;; which row of the map to take and how far to push it sideways, and so the road bends, climbs, and comes closer in stripes.

(in-package :gb-user)

;;; ---- the road: ground, kerb, road and the line in the middle are colors 0 to 3 ---------------------------------------------------------------------

(progn
  (new-canvas 256 88 0)
  (loop for d from 1 to 88
        do (dotimes (i 256)
             (let ((x (abs (- i 127.5))))
               (cond ((< x (max 0.6 (/ d 34.0))) (ink-dot i (1- d) 3))
                     ((< x d) (ink-dot i (1- d) 2))
                     ((< x (+ (* d 1.15) 0.6)) (ink-dot i (1- d) 1))))))
  (let ((known (make-hash-table :test #'equal)) (tiles nil) (n 0) (cells nil) (turns nil))
    (loop for y below 88 by 8
          do (loop for x below 256 by 8
                   do (let* ((bytes (tile-bytes x y '(0 1 2 3))) (found (gethash bytes known)))
                        (unless found
                          (setq found (cons n 0)) (push bytes tiles) (incf n)
                          (let ((b (flipped-tile bytes t nil))) (unless (gethash b known) (setf (gethash b known) (cons (car found) #x20))))
                          (setf (gethash bytes known) found))
                        (push (car found) cells) (push (cdr found) turns))))
    (when (> n 96) (error "The road has ~D tiles" n))
    (format t "~&the road: ~D tiles~%" n)
    (defconst +road-tiles+ n)
    ;; the numbers of the tiles, their attributes in the first colors and in the second, and the tiles
    (asset 'road (append (reverse cells) (loop for f in (reverse turns) collect (logior 8 1 f)) (loop for f in (reverse turns) collect (logior 8 2 f)) (flat (reverse tiles))))))

;;; ---- the horizon ------------------------------------------------------------------------------------------------------------------------------------

(defun around (c x y w h) "A box that goes round the back." (dotimes (j h) (dotimes (i w) (ink-dot (mod (+ x i) 256) (+ y j) c))))
(defun puff (c cx cy rx ry)
  "An ellipse that goes round the back."
  (loop for y from (floor (- cy ry)) to (ceiling (+ cy ry))
        do (loop for x from (floor (- cx rx)) to (ceiling (+ cx rx)) do (when (<= (+ (expt (/ (- x cx) (float rx)) 2) (expt (/ (- y cy) (float ry)) 2)) 1.0) (ink-dot (mod x 256) y c)))))
(defun ridge (c base high waves &optional (steps 1))
  "Hills all the way round: WAVES are (how many of them, how high, where)."
  (dotimes (x 256)
    (let ((h (+ high (loop for (n a p) in waves sum (* a (sin (+ p (/ (* 2 pi n x) 256.0))))))))
      (around c x (* steps (round (- base h) steps)) 1 (max 0 (- 72 (* steps (round (- base h) steps))))))))
(defun cloud (x y w &optional (c #xF8F8F8) (low #xD0E0F8))
  (puff low x (+ y 1) w 3) (puff c (- x (floor w 3)) (- y 2) (/ w 2) 4) (puff c (+ x (floor w 4)) (- y 3) (/ w 2.4) 5) (puff c x y w 3))
(defun tree-line (top low trunk y)
  (loop for x from 0 below 256 by 16 for h in '(0 3 1 4 2 0 3 1 2 4 0 2 3 1 4 1)
        do (around trunk (+ x 7) (- y 4) 2 8) (puff low (+ x 8) (- y 8 h) 8 6) (puff top (+ x 7) (- y 10 h) 6 4)))
(defun houses (y wall roof light &key (dark *ink*) (every 32) signs)
  (loop for x from 0 below 256 by every for n from 0 for h = (nth (mod n 8) '(20 28 16 24 32 18 26 22))
        do (around wall x (- y h) (- every 2) h) (around roof x (- y h) (- every 2) 3) (around dark (+ x every -2) (- y h -2) 2 (- h 2))
           (loop for j from (- y h -7) below (- y 8) by 8 do (loop for i from 4 below (- every 8) by 8 do (around (if (= (mod (+ (* i 3) (* j 5) n) 7) 0) dark light) (+ x i) j 4 4)))
           (when signs (around (nth (mod n (length signs)) signs) (+ x 3) (- y 9) (- every 8) 3))))

(defparameter *places*
  ;; name, ground (two), kerb (two), road (two), line, and what draws the horizon
  (list
   (list 'avenue '("#90D860" "#80C850" "#F06890" "#F8F8F8" "#A0A0A8" "#9898A0" "#F8F8F8")
         (lambda ()
           (blend 0 60 #x70B8F8 #xD0E8F8) (cloud 40 20 18) (cloud 150 28 22) (cloud 220 14 14)
           (around #x589848 0 60 256 10) (around #xE0C8A0 96 40 44 28) (around #xC06848 94 38 48 3) (loop for x from 100 below 138 by 8 do (around #x5878A0 x 46 4 5) (around #x5878A0 x 56 4 5)) (around #xE0C8A0 112 22 12 18) (around #xC06848 110 20 16 3) (puff #xF8F8F8 118 30 4 4) (around *ink* 118 27 1 4)
           (tree-line #xF8C8D8 #xF098B8 #x906048 68) (around #x70B048 0 68 256 4)))
   (list 'river '("#A0D068" "#90C058" "#4878C0" "#F8F8F8" "#D8C090" "#D0B888" "#F8F8F8")
         (lambda ()
           (blend 0 50 #x60C0F0 #xE0F0E8) (cloud 80 16 20) (cloud 200 22 16)
           (ridge #x90B8D0 58 16 '((2 6 0) (5 3 1))) (ridge #x60A070 60 8 '((3 4 2) (7 2 1)))
           (around #x4090D8 0 58 256 14) (loop for y from 60 below 70 by 3 for k from 0 do (loop for x from (* 9 k) below 256 by 32 do (around #xB0E0F8 x y 10 1)))
           (around #xD05040 150 50 70 3) (loop for x from 152 below 220 by 11 do (around #xD05040 x 50 2 12)) (loop for i below 70 do (around #xD05040 (+ 150 i) (round (- 50 (* 10 (sin (/ (* pi i) 70))))) 1 2))
           (around #x80B850 0 69 256 3)))
   (list 'shops '("#C89878" "#B88868" "#F8C840" "#A83848" "#706078" "#685870" "#F8E8B0")
         (lambda () (blend 0 60 #x583880 #xD86068 #xF8B860) (puff #xF8E8A0 60 44 9 9) (houses 70 #x886078 #x583858 #xF8E080 :dark #x382848 :signs '(#x48C8C0 #xF85878 #xF8F8F0)) (around #x584058 0 70 256 2)))
   (list 'arcade '("#281860" "#381878" "#F040B8" "#40E0F0" "#101028" "#181838" "#F8F040")
         (lambda ()
           (blend 0 72 #x080818 #x381060 #x9828A0) (setq *seed* 5) (dotimes (i 50) (around #xF8F8F8 (chance 256) (chance 44) 1 1))
           (loop for r from 15 downto 1 do (when (or (< r 8) (= 0 (mod r 3)) (> r 13)) (puff (if (> r 7) #xF85090 #xF8E060) 70 46 r r))) (loop for y from 46 below 62 by 4 do (around #x681878 54 y 33 1))
           (loop for x from 128 below 256 by 16 for h in '(20 34 14 28 40 18 30 24) do (around #x080818 x (- 70 h) 15 h) (around #x40E0F0 x (- 70 h) 15 1) (loop for y from (- 74 h) below 68 by 5 do (around (if (oddp (+ x y (floor y 2))) #xF040B8 #x40E0F0) (+ x 3) y 3 2) (around #xF8E060 (+ x 9) y 3 2)))
           (loop for x from 0 below 128 by 8 do (around #xF040B8 x 64 1 8)) (around #xF040B8 0 64 128 1) (around #x40E0F0 0 70 256 2)))
   (list 'laundry '("#C8E058" "#B8D048" "#F8A030" "#F8F8F8" "#C8A078" "#C09870" "#F8F0D8")
         (lambda ()
           (blend 0 60 #x50A8F0 #xC8F0F8) (cloud 30 14 20) (cloud 110 24 14) (cloud 190 12 24)
           (ridge #x98D078 64 14 '((2 6 1) (3 3 0))) (ridge #x70B858 66 5 '((4 3 2)))
           (loop for x from 4 below 256 by 64 do (around #x886040 x 40 2 28) (dotimes (i 62) (around #xF8F8F8 (+ x i) (round (+ 41 (* 3 (sin (/ (* pi i) 62))))) 1 1))
             (loop for (dx c w h) in '((8 #xF85878 9 10) (20 #xF8F8F8 12 14) (35 #x4870E0 8 8) (46 #xF8D040 10 12)) do (around c (+ x dx) 44 w h) (around *ink* (+ x dx 1) 43 1 2) (around *ink* (+ x dx w -2) 43 1 2)))))
   (list 'alley '("#707888" "#687080" "#C04848" "#B0B8C8" "#484858" "#404050" "#98A8C0")
         (lambda ()
           (blend 0 60 #x485068 #x8898A8) (cloud 60 12 30 #x687488 #x586478) (cloud 170 18 34 #x687488 #x586478) (houses 70 #x805850 #x503840 #xF8D880 :dark #x302838 :every 64)
           (setq *seed* 3) (dotimes (i 60) (let ((x (chance 256)) (y (chance 40))) (around #xB8C8D8 x y 1 4))) (around #x383848 0 70 256 2)))
   (list 'lanterns '("#305848" "#284C40" "#F88830" "#F8E0A0" "#504868" "#484060" "#F8D880")
         (lambda ()
           (blend 0 60 #x101038 #x282860 #x504080) (setq *seed* 9) (dotimes (i 60) (around #xF8F8D8 (chance 256) (chance 40) 1 1)) (puff #xF8F0C0 48 20 10 10) (puff #x181840 44 17 8 8)
           (ridge #x181838 62 10 '((3 4 0) (5 2 2))) (around #x203070 0 58 256 12)
           (loop for x from 6 below 256 by 21 for h in '(4 18 30 10 24 2 34 14 26 6 20 12) do (around #xF89838 x (- 56 h) 6 7) (around #xF8E890 (+ x 2) (- 58 h) 2 4) (around #xF89838 (+ x 1) 63 4 1) (around #xC86030 (+ x 2) 66 3 1)) (around #x203828 0 70 256 2)))
   (list 'capsule '("#F0D8F8" "#E0C8F0" "#58C8D8" "#F8F080" "#F898C0" "#F088B0" "#F8F8F8")
         (lambda ()
           (blend 0 72 #x9878E0 #xF0A8D8 #xF8E8D0)
           (loop for (x y r c) in '((20 52 15 #xF05878) (58 40 12 #x48B8E0) (92 56 14 #xF8C840) (130 44 17 #x58C878) (170 58 13 #xF08838) (204 42 15 #xA868E0) (238 56 12 #x48B8E0))
                 do (puff *ink* x y (+ r 1) (+ r 1)) (puff #xF8F8F8 x y r r) (loop for j from 0 to r do (let ((w (floor (sqrt (- (* r r) (* j j)))))) (around c (- x w) (+ y j) (1+ (* 2 w)) 1))) (around *ink* (- x r) y (* 2 r) 1) (puff #xF8F8F8 (- x (floor r 3)) (- y (floor r 2)) 2 2))
           (around #xC098D8 0 70 256 2)))))
(defun place (name) (or (position name *places* :key #'car :test #'same) (error "There is no place ~S" name)))

(defun tinted (c by) "BY is how much of each of red, green and blue stays, and how much is added." (loop with v = 0 for part in (rgb-list c) for (k plus) in by do (setq v (+ (* 256 v) (max 0 (min 255 (round (+ (* k part) plus)))))) finally (return v)))
(defparameter *lights* '((day nil) (dusk ((1.0 10) (0.72 0) (0.7 20))) (night ((0.6 6) (0.62 8) (0.8 36))) (snow ((0.8 40) (0.8 44) (0.75 64)))) "The same place at another time.")
(defparameter *sky-first* 144)
(defparameter *horizons* nil)
(defun most-used-first (heaps palettes)
  "The last one is lent to whoever speaks in front of the road."
  (let ((used (mapcar (lambda (p) (cons 0 p)) palettes))) (dolist (h heaps) (incf (car (nth (best-palette h palettes) used)))) (mapcar #'cdr (sort used #'> :key #'car))))
(loop for (name colors draw) in *places*
      do (new-canvas 256 72 0)
         (funcall draw)
         (push (copy-seq *canvas*) *horizons*)
         (let* ((palettes (most-used-first (picture-heaps 256 72) (some-palettes (different-heaps (picture-heaps 256 72)) 4))) (known (make-hash-table :test #'equal)) (tiles nil) (n 0) (cells nil) (attributes nil))
           (loop for y below 72 by 8
                 do (loop for x below 256 by 8
                          do (let* ((p (best-palette (tile-heap x y) palettes)) (bytes (tile-bytes x y (nth p palettes))) (found (gethash bytes known)))
                               (unless found
                                 ;; when there is no more room, the tile that is most like it will have to do
                                 (if (= n (- 256 *sky-first*))
                                     (let ((least nil)) (loop for b being the hash-keys of known using (hash-value v) do (let ((d (loop for i in b for j in bytes sum (logcount (logxor i j))))) (when (or (null least) (< d least)) (setq least d found v)))))
                                     (progn (setq found (cons (+ n *sky-first*) 0)) (push bytes tiles) (incf n)
                                            (loop for (across down flags) in '((t t #x60) (t nil #x20) (nil t #x40)) do (let ((b (flipped-tile bytes across down))) (unless (gethash b known) (setf (gethash b known) (cons (car found) flags)))))
                                            (setf (gethash bytes known) found))))
                               (push (car found) cells) (push (logior (+ p 3) (cdr found)) attributes))))
           (format t "~&~A: ~D tiles~%" name n)
           (destructuring-bind (g1 g2 k1 k2 r1 r2 l) (mapcar #'color-of colors)
             (asset (list 'horizon name) (append (nreverse cells) (nreverse attributes) (flat (nreverse tiles)) (loop repeat (* 16 (- 112 n)) collect 0)))
             (dolist (light *lights*)
               (flet ((lit (c) (if (and (second light) (not (and (same name 'lanterns) (same (first light) 'snow)))) (tinted c (second light)) c))) ; the lanterns shine on snow as they do on grass
                 (asset (list 'colors name (first light)) (palette-bytes (mapcar (lambda (p) (mapcar #'lit p)) (append (if (same (first light) 'snow) (list (list (if (same name 'lanterns) #x98A8D8 #xF0F8F8) k1 r1 l) (list (if (same name 'lanterns) #x8090C8 #xC8D8E8) k2 r2 r2)) (list (list g1 k1 r1 l) (list g2 k2 r2 r2))) palettes)))))))))
(setq *horizons* (nreverse *horizons*))
(defun horizon-sheet () (let ((sheet (make-array (* 256 74 8) :initial-element 0))) (loop for h in *horizons* for n from 0 do (dotimes (y 72) (dotimes (x 256) (setf (aref sheet (+ x (* 256 (+ y (* 74 n))))) (aref h (+ x (* 256 y))))))) (setq *canvas* sheet *wide* 256 *high* (* 74 8))))
