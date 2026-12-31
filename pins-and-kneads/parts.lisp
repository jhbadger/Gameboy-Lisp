;;;; parts.lisp -- what the bin holds: parts of the table, shapes for walls and tools; and the floors.
;;;;
;;;; A part is drawn with two palettes, CHERRY (ink, red, white) and LEMON (ink, blue, gold), and its first color is the floor.  A part of the kinds
;;;; that a ball bounces off is solid wherever it is drawn.  All tiles of all parts are always in the second bank of video memory, from tile 160 on;
;;;; the tiles before those are walls, which the game makes itself.

(in-package :gb-user)

(defparameter *w* #xF8F8F8) (defparameter *red* #xE03850) (defparameter *gold* #xF8C830) (defparameter *blue* #x3878D8)
(defparameter *cherry* (list nil *ink* *red* *w*)) (defparameter *lemon* (list nil *ink* *blue* *gold*))

;;; ---- letters of three by five, also for the side of a table ----------------------------------------------------------------------------------------
(defparameter *small-letters*
  '((#\A "###" "#.#" "###" "#.#" "#.#") (#\B "##." "#.#" "##." "#.#" "##.") (#\C "###" "#.." "#.." "#.." "###") (#\D "##." "#.#" "#.#" "#.#" "##.") (#\E "###" "#.." "##." "#.." "###") (#\F "###" "#.." "##." "#.." "#..")
    (#\G "###" "#.." "#.#" "#.#" "###") (#\H "#.#" "#.#" "###" "#.#" "#.#") (#\I "###" ".#." ".#." ".#." "###") (#\J "..#" "..#" "..#" "#.#" "###") (#\K "#.#" "#.#" "##." "#.#" "#.#") (#\L "#.." "#.." "#.." "#.." "###") (#\M "#.#" "###" "###" "#.#" "#.#")
    (#\N "##." "#.#" "#.#" "#.#" "#.#") (#\O "###" "#.#" "#.#" "#.#" "###") (#\P "###" "#.#" "###" "#.." "#..") (#\Q "###" "#.#" "#.#" "###" "..#") (#\R "##." "#.#" "##." "#.#" "#.#") (#\S "###" "#.." "###" "..#" "###") (#\T "###" ".#." ".#." ".#." ".#.")
    (#\U "#.#" "#.#" "#.#" "#.#" "###") (#\V "#.#" "#.#" "#.#" "#.#" ".#.") (#\W "#.#" "#.#" "###" "###" "#.#") (#\X "#.#" "#.#" ".#." "#.#" "#.#") (#\Y "#.#" "#.#" ".#." ".#." ".#.") (#\Z "###" "..#" ".#." "#.." "###")
    (#\0 "###" "#.#" "#.#" "#.#" "###") (#\1 ".#." "##." ".#." ".#." "###") (#\2 "###" "..#" "###" "#.." "###") (#\3 "###" "..#" ".##" "..#" "###") (#\4 "#.#" "#.#" "###" "..#" "..#") (#\5 "###" "#.." "###" "..#" "###")
    (#\6 "###" "#.." "###" "#.#" "###") (#\7 "###" "..#" ".#." ".#." ".#.") (#\8 "###" "#.#" "###" "#.#" "###") (#\9 "###" "#.#" "###" "..#" "###")
    (#\' ".#." ".#." "..." "..." "...") (#\- "..." "..." "###" "..." "...") (#\: "..." ".#." "..." ".#." "...") (#\. "..." "..." "..." "..." ".#.") (#\, "..." "..." "..." ".#." "#..") (#\+ "..." ".#." "###" ".#." "...") (#\? "##." "..#" ".#." "..." ".#.") (#\! ".#." ".#." ".#." "..." ".#.")
    (#\< "..#" ".#." "#.." ".#." "..#") (#\> "#.." ".#." "..#" ".#." "#..") (#\/ "..#" "..#" ".#." "#.." "#..") (#\= "..." "###" "..." "###" "...") (#\* "#.#" ".#." "###" ".#." "#.#") (#\& ".#." "#.#" ".#." "#.#" ".##") (#\Space "..." "..." "..." "..." "...")))
(defun small-rows (ch) (cdr (or (assoc ch *small-letters*) (error "No small ~S" ch))))
(defun small-width (text &optional (k 1)) (* k (1- (* 4 (length text)))))
(defun small-word (c text x y &optional (k 1) (j k))
  (loop for ch across text for rows = (small-rows ch)
        do (loop for row in rows for r from 0 do (loop for p across row for i from 0 do (when (char= p #\#) (box c (+ x (* k i)) (+ y (* j r)) k j))))
           (incf x (* k 4))))
(defun middle-word (c text middle y &optional (k 1) (j k)) (small-word c text (- middle (floor (small-width text k) 2)) y k j))
(defun rimmed-word (c rim text x y &optional (k 1) (j k)) (loop for (dx dy) in '((-1 0) (1 0) (0 -1) (0 1) (1 1)) do (small-word rim text (+ x dx) (+ y dy) k j)) (small-word c text x y k j))
;; characters 32 to 95, five rows each, in the lower four bits
(defdata narrow-letters u8
  (loop for code from 32 below 96
        append (let ((l (assoc (code-char code) *small-letters*))) (loop for r below 5 collect (if l (loop for p across (nth r (cdr l)) for v in '(4 2 1) sum (if (char= p #\#) v 0)) 0))))
  :near t)

;;; ---- the pictures of parts ---------------------------------------------------------------------------------------------------------------------------
;;; Each is a function that draws on a canvas of the part's size; S is what state the part is in, 0 at first.

(defun ko (c cx cy rx &optional (ry rx)) (oval *ink* cx cy rx ry) (oval c cx cy (- rx 1) (- ry 1)))
(defun draw-launcher (s)
  (box *ink* 0 0 4 16) (box *red* 1 0 2 16)
  (let ((y (+ 4 (* 2 s)))) (loop for j from (+ y 3) below 16 do (let ((k (mod (floor (* (- j y) 6) (- 14 y)) 2))) (if (= k 0) (box *w* 6 j 8 1) (box *ink* 6 j 8 1)))) (box *ink* 4 y 12 3) (box *red* 5 (1+ y) 10 1)))
(defun draw-button (s &optional (m 11.5) (r 11.8))
  (let ((a (if (= s 0) *red* *w*)) (b (if (= s 0) *w* *red*)) (k (/ r 11.8)))
    (ko a m m r) (oval *ink* m m (* k 8.4)) (oval a m m (* k 7.6))
    (loop for (dx dy) in '((-1 -1) (1 -1) (-1 1) (1 1)) do (oval b (+ m (* k 3 dx)) (+ m (* k 3 dy)) (* k 1.7)))
    (unless (< k 1) (box b 6 4 4 1) (box b 4 6 1 3))))
(defun draw-pie (s &optional (m 11.5) (r 11.8))
  (let ((k (/ r 11.8)))
    (ko *gold* m m r) (oval *ink* m m (* k 8.6)) (oval *blue* m m (* k 7.8))
    (dolist (d (if (< k 1) '(0) '(-4 0 4))) (loop for i from (- (floor (* k 8))) to (floor (* k 8)) do (dolist (p (list (cons (+ m i) (+ m d)) (cons (+ m d) (+ m i))))
                                (when (<= (+ (expt (- (car p) m) 2) (expt (- (cdr p) m) 2)) (expt (* k 7.8) 2)) (ink-dot (floor (car p)) (floor (cdr p)) *gold*)))))
    (when (= s 1) (oval *gold* m m (* k 5)) (oval *ink* m m (* k 2)))))
(defun draw-thimble (s) (ko (if (= s 0) *w* *red*) 7.5 7.5 7.8) (loop for (x y) in '((4 4) (8 3) (11 6) (3 8) (7 7) (11 10) (5 11) (9 12)) do (box *ink* x y 1 1)) (oval (if (= s 0) *red* *w*) 7.5 7.5 2.4))
(defun draw-kicker (s left)
  (flet ((p (c &rest pts) (apply #'poly c (loop for (x y) on pts by #'cddr append (list (if left x (- 15 x)) y)))))
    (p *ink* 0 0 3 0 15 20 15 23 0 16) (p (if (= s 0) *blue* *gold*) 1 2 2 1 14 20 14 21 1 15)
    (flet ((d (x y) (box (if (= s 0) *gold* *blue*) (if left x (- 14 x)) y 2 2))) (d 3 6) (d 6 11) (d 9 16))))
(defun draw-target (s up)                       ; a pin cushion
  (let ((c (if (= s 0) *red* *w*)) (d (if (= s 0) *w* *red*)))
    (if up (progn (box *ink* 1 0 6 16) (box c 2 1 4 14) (dolist (y '(3 7 11)) (box d 3 y 2 2)))
        (progn (box *ink* 0 1 16 6) (box c 1 2 14 4) (dolist (x '(3 7 11)) (box d x 3 2 2))))))
(defun draw-drop (s up)                         ; a slice of cake; when it is down only the plate is left
  (if up
      (if (= s 0) (progn (box *ink* 1 0 6 16) (box *gold* 2 1 4 14) (dolist (y '(4 8 12)) (box *blue* 2 y 4 1))) (loop for y from 0 below 16 by 3 do (box *ink* 3 y 2 1)))
      (if (= s 0) (progn (box *ink* 0 1 16 6) (box *gold* 1 2 14 4) (dolist (x '(4 8 12)) (box *blue* x 2 1 4))) (loop for x from 0 below 16 by 3 do (box *ink* x 3 1 2)))))
(defun draw-star (s) (ko (if (= s 0) *blue* *gold*) 3.5 3.5 4) (when (= s 1) (box *ink* 3 3 2 2)))
(defun draw-spinner (s) (box *ink* 0 0 1 8) (box *ink* 15 0 1 8) (if (= s 0) (progn (box *ink* 1 1 14 6) (box *w* 2 2 12 4) (box *red* 5 2 6 4)) (progn (box *ink* 1 3 14 2) (box *red* 2 3 12 1))))
(defun draw-catcher (s) (ko *w* 7.5 7.5 7.8) (oval *red* 7.5 7.5 5.6) (oval *ink* 7.5 7.5 4.6) (when (= s 1) (oval *w* 7.5 7.5 3)))
(defun draw-slot (s) (declare (ignore s)) (ko *gold* 7.5 7.5 7.8) (oval *ink* 7.5 7.5 5) (box *blue* 5 5 2 2) (box *blue* 9 5 2 2) (box *blue* 7 9 2 2) (box *gold* 7 7 2 2))
(defun draw-chute (s) (declare (ignore s)) (oval *ink* 7.5 7.5 7.8) (oval *blue* 7.5 7.5 6.8) (oval *ink* 7.5 8.5 5.6 5) (loop for (x y) in '((4 5) (7 4) (10 5)) do (box *gold* x y 1 2)))
(defun draw-magnet (s) (declare (ignore s)) (oval *ink* 7.5 6.5 7 6.8) (oval *red* 7.5 6.5 6 5.8) (oval *ink* 7.5 6.5 3.4 3.4) (oval nil 7.5 6.5 2.4 2.4) (box *ink* 0 7 16 9) (box *red* 1 7 5 5) (box *red* 10 7 5 5) (box *w* 1 12 5 3) (box *w* 10 12 5 3) (box nil 7 7 2 9))
(defun draw-fan (s way)                         ; a steam iron, more or less: it blows
  (declare (ignore s))
  (flet ((p (c &rest pts) (apply #'poly c (loop for (x y) on pts by #'cddr append (case way (0 (list x y)) (1 (list y x)) (t (list (- 15 y) x)))))))
    (dolist (d '(0 6)) (p *ink* 0 (+ d 7) 7.5 d 15 (+ d 7) 15 (+ d 9) 11 (+ d 9) 7.5 (+ d 5) 4 (+ d 9) 0 (+ d 9)) (p *gold* 2 (+ d 7) 7.5 (+ d 2) 13 (+ d 7) 11 (+ d 7) 7.5 (+ d 4) 4 (+ d 7)))))
(defun draw-gate (s way)
  (declare (ignore s))
  (case way (0 (line *ink* 0 6 15 0 2) (line *red* 1 6 14 1)) (1 (box *ink* 1 0 3 16) (box *red* 2 1 1 14) (box *red* 5 7 2 2) (box *ink* 4 7 1 2)) (t (box *ink* 4 0 3 16) (box *red* 5 1 1 14) (box *red* 1 7 2 2) (box *ink* 3 7 1 2))))
(defun draw-pin (s) (declare (ignore s)) (ko *red* 3.5 3.5 3.4) (box *w* 2 2 2 1))
(defun draw-spring (s) (let ((y (if (= s 0) 0 2))) (box *ink* 0 y 16 3) (box *gold* 1 (1+ y) 14 1) (loop for x from 1 below 15 by 3 do (box *blue* x (+ y 3) 2 (- 5 y)))))
(defun draw-stand (s) (oval *ink* 7.5 7.5 7.9) (oval (if (= s 0) *w* *red*) 7.5 7.5 6.9))

;; name, tiles across and down, states, is it solid, words for the bin, picture
(defparameter *plain-parts*
  `((launcher 2 2 4 t   "LAUNCHER" ""      draw-launcher)
    (flip-l   3 2 1 nil "FLIPPER"  "LEFT"  nil)
    (flip-r   3 2 1 nil "FLIPPER"  "RIGHT" nil)
    (kick-l   2 3 2 t   "KICKER"   "LEFT"  draw-kicker t)
    (kick-r   2 3 2 t   "KICKER"   "RIGHT" draw-kicker nil)
    (button   3 3 2 t   "BUTTON"   "BUMPER" draw-button)
    (pie      3 3 2 t   "PIE"      "BUMPER" draw-pie)
    (thimble  2 2 2 t   "THIMBLE"  "BUMPER" draw-thimble)
    (target-v 1 2 2 t   "PIN"      "CUSHION" draw-target t)
    (target-h 2 1 2 t   "PIN"      "CUSHION" draw-target nil)
    (drop-v   1 2 2 t   "CAKE"     "DROPS"  draw-drop t)
    (drop-h   2 1 2 t   "CAKE"     "DROPS"  draw-drop nil)
    (star     1 1 2 nil "ROLLOVER" "LAMP"   draw-star)
    (spinner  2 1 2 nil "SPINNER"  ""       draw-spinner)
    (catcher  2 2 2 nil "CATCHER:" "3 BALLS" draw-catcher)
    (slot     2 2 1 nil "CAPSULE"  "SLOT"   draw-slot)
    (chute    2 2 1 nil "LAUNDRY"  "CHUTE"  draw-chute)
    (magnet   2 2 1 nil "MAGNET"   ""       draw-magnet)
    (fan-u    2 2 1 nil "STEAM"    "UP"     draw-fan 0)
    (fan-l    2 2 1 nil "STEAM"    "LEFT"   draw-fan 1)
    (fan-r    2 2 1 nil "STEAM"    "RIGHT"  draw-fan 2)
    (gate-u   2 1 1 t   "ONE WAY"  "UP"     draw-gate 0)
    (gate-l   1 2 1 t   "ONE WAY"  "LEFT"   draw-gate 1)
    (gate-r   1 2 1 t   "ONE WAY"  "RIGHT"  draw-gate 2)
    (pin      1 1 1 t   "PIN"      ""       draw-pin)
    (spring   2 1 2 t   "SPRING"   ""       draw-spring)))
(defparameter *parts* (append *plain-parts* (loop for (name label) in *friends* collect (list name 2 2 2 t label "" 'draw-stand))))
(defparameter *shapes*                          ; corners in steps of 4 pixels
  '((block    "WALL"    "BLOCK"   0 0 4 0 4 4 0 4)
    (post     "WALL"    "POST"    0 0 1 0 1 6 0 6)
    (rail-l   "RAIL"    "LEFT"    0 0 1 0 1 6 4 9 4 10 0 8)
    (rail-r   "RAIL"    "RIGHT"   3 0 4 0 4 8 0 10 0 9 3 6)
    (corner-l "CORNER"  "LEFT"    0 0 6 0 3 1 1 3 0 6)
    (corner-r "CORNER"  "RIGHT"   0 0 6 0 6 6 5 3 3 1)
    (gem      "WALL"    "GEM"     2 0 4 2 4 4 2 6 0 4 0 2)
    (arch     "WALL"    "ARCH"    0 4 1 1 4 0 7 1 8 4 7 4 6 2 4 1 2 2 1 4)))
(defun part-number* (name) "1 is the first." (1+ (or (position name *parts* :key #'car :test #'same) (error "There is no part ~S" name))))
(defconst +types+ (length *parts*)) (defconst +plain+ (length *plain-parts*)) (defconst +shapes+ (length *shapes*))

(defparameter *part-tiles* (make-hash-table :test #'equal)) (defparameter *part-tile-list* nil) (defparameter *part-tile-count* 0)
(defparameter *masks* nil) (defparameter *gate-tiles* nil) ; what is solid of a tile is known by a number of its own; (number which-gate mask ...)
(defun part-tile (bytes)
  "The number of a tile with these pixels, and how it must be turned."
  (loop for (across down flags) in '((nil nil 0) (t nil #x20) (nil t #x40) (t t #x60))
        do (let ((n (gethash (flipped-tile bytes across down) *part-tiles*))) (when n (return-from part-tile (list n flags)))))
  (push bytes *part-tile-list*) (incf *part-tile-count*) (setf (gethash bytes *part-tiles*) (+ 159 *part-tile-count*))
  (list (+ 159 *part-tile-count*) 0))
(defun mask-number (mask gate)
  (cond ((every #'zerop mask) 0)
        (t (let* ((key (cons gate mask)) (at (position key *masks* :test #'equal)))
             (unless at (setq at (length *masks*) *masks* (append *masks* (list key))) (when gate (push (list* (+ 160 at) gate mask) *gate-tiles*)))
             (+ 160 at)))))
(defun solid-mask (x y) (loop for j below 8 collect (let ((m 0)) (dotimes (i 8 m) (setq m (+ m m (if (at (+ x i) (+ y j)) 1 0)))))))
(defparameter *part-art*                        ; for each part a list of (tile attribute solid) for each tile of each state
  (loop for (name w h states solid nil nil draw . more) in *parts*
        collect
        (when draw
          (loop for s below states
                append
                (let ((masks nil) (cells nil) (gate (position name '(gate-u gate-l gate-r) :test #'same)))
                  ;; what is solid never changes, so it is that of the first picture
                  (new-canvas (* 8 w) (* 8 h)) (if (same name 'launcher) (progn (box *ink* 0 0 4 16) (box *ink* 0 4 16 12)) (apply draw 0 more))
                  (setq masks (loop for y below h append (loop for x below w collect (if solid (solid-mask (* 8 x) (* 8 y)) (loop repeat 8 collect 0)))))
                  (new-canvas (* 8 w) (* 8 h)) (apply draw s more)
                  (dotimes (y h) (dotimes (x w)
                    (let* ((heap (tile-heap (* 8 x) (* 8 y))) (p (if (and heap (< (loss heap (cdr *lemon*)) (loss heap (cdr *cherry*)))) 1 0)) (mask (nth (+ x (* w y)) masks))
                           (tile (part-tile (tile-bytes (* 8 x) (* 8 y) (if (= p 1) *lemon* *cherry*)))))
                      (push (list (first tile) (+ 12 p (second tile)) (mask-number mask gate)) cells))))
                  (nreverse cells))))))
(when (or (> *part-tile-count* 96) (> (length *masks*) 96)) (error "The parts need ~D tiles, and there is room for 96" *part-tile-count*))
(format t "~&~D tiles for parts~%" *part-tile-count*)
(defconst +part-tiles+ *part-tile-count*)
(asset 'part-tiles (flat (reverse *part-tile-list*))) (asset 'part-masks (loop for m in *masks* append (cdr m)))
(defconst +part-masks+ (length *masks*))
(defdata type-w u8 (cons 0 (mapcar #'second *parts*)) :near t) (defdata type-h u8 (cons 0 (mapcar #'third *parts*)) :near t)
(defdata type-art u16 (cons 0 (running *part-art*)) :near t)
(defdata type-drawn bool (cons nil (mapcar (lambda (a) (and a t)) *part-art*)))
(defdata art-tile u8 (loop for a in *part-art* append (mapcar #'first a))) (defdata art-attr u8 (loop for a in *part-art* append (mapcar #'second a))) (defdata art-solid u8 (loop for a in *part-art* append (mapcar #'third a)))
(defconst +gate-tiles+ (length *gate-tiles*))
(defdata gate-tile u8 (mapcar #'first *gate-tiles*) :near t) (defdata gate-way u8 (mapcar #'second *gate-tiles*) :near t) (defdata gate-mask u8 (loop for g in *gate-tiles* append (cddr g)) :near t)

;;; ---- pictures of 16 by 16 for the bin --------------------------------------------------------------------------------------------------------------------
;;; Numbers 0 to 5 are the tools, then come the parts and then the shapes.  64 bytes of tiles and 4 attributes each.

(defparameter *cream* #xF8F4E8)
(defparameter *tools*
  (list (list "HAND" "MOVE" (lambda () (stamp 1 1 (list #\# *ink* #\+ *w* #\- *red*) "...##........." "..#++#........" "..#++#........" "..#++###......" "..#++#++###..." "..#++#++#++##." "###++#++#++#+#" "#++#++++++++#+" "#+++++++++++++" ".#++++++++++++" "..#++++++++++#" "...#--------#." "...#--------#." "...##########.")))
        (list "ARROW" "PULL" (lambda () (poly *ink* 1 0 13 9 8 10 11 15 8 16 5 11 1 14) (poly *gold* 2 3 10 9 6 9 9 14 8 14 5 9 2 11)))
        (list "HAMMER" "ADD" (lambda () (line *ink* 7 7 12 14 3) (line *gold* 8 8 12 13 1) (poly *ink* 0 5 9 0 13 5 4 10) (poly *blue* 2 5 9 2 11 5 4 8)))
        (list "SCISSORS" "SNIP" (lambda () (line *ink* 3 0 10 11 2) (line *ink* 12 0 5 11 2) (ko *red* 4 12.5 3) (ko *red* 11 12.5 3) (box *w* 4 12 1 2) (box *w* 11 12 1 2)))
        (list "BRUSH" "PAINT" (lambda () (line *ink* 13 0 7 7 3) (line *gold* 14 1 8 7 1) (poly *ink* 5 6 10 10 6 15 0 16 2 9) (poly *blue* 5 8 8 10 5 13 2 14 3 10)))
        (list "WIRES" "A TO D" (lambda () (path *ink* 1 1 13 1 4 7 4 7 11 13 11 13 2) (path *red* 1 2 13 2 5 6 5 6 12 14 12 14 2) (box *ink* 0 12 4 4) (box *w* 1 13 2 2) (box *ink* 12 0 4 4) (box *w* 13 1 2 2)))))
(defconst +tools+ (length *tools*))
(defun flip-line (c x0 y0 x1 y1 r0 r1) (loop for i from 0 to 24 do (let ((q (/ i 24.0))) (oval c (+ x0 (* q (- x1 x0))) (+ y0 (* q (- y1 y0))) (+ r0 (* q (- r1 r0)))))))
(defun half-size (w h draw)
  "A picture of another size on 16 by 16."
  (let ((c (drawn w h (funcall draw)))) (new-canvas 16 16) (let ((s (max w h))) (dotimes (y 16) (dotimes (x 16) (let ((i (floor (* (+ x 0.5) s) 16)) (j (floor (* (+ y 0.5) s) 16))) (when (and (< i w) (< j h)) (ink-dot (+ x (floor (* 8 (- s w)) s)) (+ y (floor (* 8 (- s h)) s)) (aref c (+ i (* w j)))))))))))
(defun icon-of-part (p)
  (destructuring-bind (name w h states solid l1 l2 draw . more) p
    (declare (ignore states solid l1 l2))
    (new-canvas 16 16)
    (cond ((same name 'flip-l) (flip-line *ink* 3 5 13 11 3.4 2.4) (flip-line *gold* 3 5 13 11 2.2 1.2)) ((same name 'flip-r) (flip-line *ink* 12 5 2 11 3.4 2.4) (flip-line *gold* 12 5 2 11 2.2 1.2))
          ((same name 'button) (draw-button 0 7.5 7.9)) ((same name 'pie) (draw-pie 0 7.5 7.9))
          ((and (= w 2) (= h 2)) (apply draw 0 more))
          ((= h 3) (half-size 16 24 (lambda () (apply draw 0 more))))
          (t (let ((c (drawn (* 8 w) (* 8 h) (apply draw 0 more)))) (dotimes (y (* 8 h)) (dotimes (x (* 8 w)) (ink-dot (+ x (* 4 (- 2 w))) (+ y (* 4 (- 2 h))) (aref c (+ x (* 8 w y)))))))))))
(defun icon-bytes (first-palette palettes)
  (let ((which nil)) (append (loop for (x y) in '((0 0) (8 0) (0 8) (8 8)) append (let* ((h (tile-heap x y)) (n (if h (best-palette h (mapcar (lambda (p) (remove nil p)) palettes)) 0))) (push (+ n first-palette) which) (tile-bytes x y (nth n palettes)))) (nreverse which))))
(defparameter *bin*                             ; which numbers are on which page: shapes, then parts
  (append (loop for i from (1+ (length *parts*)) repeat (length *shapes*) collect i) (loop for i from 1 to (length *parts*) collect i)))
(defconst +bin+ (length *bin*)) (defconst +pages+ (ceiling (length *bin*) 8))
(defdata bin-entry u8 *bin*)
(defparameter *page-palettes*                   ; for the heads of the friends on each page
  (loop for page below (ceiling (length *bin*) 8)
        collect (let* ((from (* page 8)) (to (min (length *bin*) (+ from 8)))
                       (heaps (loop for i in (subseq *bin* from to)
                                    when (< (length *plain-parts*) i (1+ (length *parts*)))
                                      append (progn (bobble (first (nth (1- i) *parts*)) nil) (dotimes (k 256) (unless (aref *canvas* k) (setf (aref *canvas* k) *cream*))) (picture-heaps 16 16)))))
                  (if heaps (some-palettes heaps 2) (list (list *cream* *w* *red* *ink*) (list *cream* *w* *red* *ink*))))))
(asset 'page-colors (loop for p in *page-palettes* append (palette-bytes p)))
(asset 'icons
  (append
   (loop for (nil nil draw) in *tools* append (progn (new-canvas 16 16) (funcall draw) (icon-bytes 4 (list *cherry* *lemon*))))
   (loop for p in *parts* for i from 1
         append (if (> i (length *plain-parts*))
                    (progn (bobble (car p) nil) (dotimes (k 256) (unless (aref *canvas* k) (setf (aref *canvas* k) *cream*))) (icon-bytes 6 (nth (floor (position i *bin*) 8) *page-palettes*)))
                    (progn (icon-of-part p) (icon-bytes 4 (list *cherry* *lemon*)))))
   (loop for (nil nil nil . pts) in *shapes*
         append (progn (new-canvas 16 16) (let* ((k (min 4 (/ 15 (max 1 (loop for (nil y) on pts by #'cddr maximize y) (loop for (x) on pts by #'cddr maximize x))))) (q (mapcar (lambda (v) (round (* k v))) pts))) (apply #'poly *ink* q) (loop for (x0 y0 x1 y1) on (append q (subseq q 0 2)) by #'cddr while y1 do (line *ink* (min 15 x0) (min 15 y0) (min 15 x1) (min 15 y1)))
                                              (let ((old (copy-seq *canvas*))) (loop for y from 1 below 15 do (loop for x from 1 below 15 do (when (and (aref old (+ x (* 16 y))) (aref old (+ x -1 (* 16 y))) (aref old (+ x 1 (* 16 y))) (aref old (+ x -16 (* 16 y))) (aref old (+ x 16 (* 16 y)))) (ink-dot x y *blue*))))))
                        (icon-bytes 4 (list *cherry* *lemon*))))))
(defparameter *bin-words* (append (loop for (a b) in *tools* collect (list a b)) (loop for p in *parts* for i from 1 collect (if (> i (length *plain-parts*)) (let ((f (nth (- i 1 (length *plain-parts*)) *friends*))) (list (second f) (format nil "~A ~A" (fourth f) (fifth f)))) (list (nth 5 p) (nth 6 p)))) (loop for (nil a b) in *shapes* collect (list a b))))
(defdata bin-words (array u8 #.(length *bin-words*) 24)
  (loop for (a b) in *bin-words*
        append (let ((friend (position a *friends* :key #'second :test #'string=))) (flet ((eight (s) (append (map 'list #'char-code s) (loop repeat (- 8 (length s)) collect 32)))) (append (eight a) (if friend (append (eight (fourth (nth friend *friends*))) (eight (fifth (nth friend *friends*)))) (append (eight b) (eight ""))))))))
(defdata shape-start u16 (running (mapcar #'cdddr *shapes*))) (defdata shape-count u8 (mapcar (lambda (s) (floor (length (cdddr s)) 2)) *shapes*)) (defdata shape-points u8 (loop for s in *shapes* append (cdddr s)))

;;; ---- sprites ----------------------------------------------------------------------------------------------------------------------------------------------
;;; 8 by 16 each.  The flipper has five pictures of 24 by 32 with its axle at 4, 16; empty sprites are left out.

(defparameter *flip-long* 18)
(defparameter *flip-angles* '(26 13 0 -13 -26))
(defparameter *shapes-of-sprites* nil) (defparameter *sprite-count* 0) (defparameter *sprite-bytes* nil)
(defun add-sprites (name canvas wide high palette)
  (push (cons name *sprite-count*) *shapes-of-sprites*)
  (let ((b (sprite-tiles canvas wide high palette))) (incf *sprite-count* (floor (length b) 16)) (setq *sprite-bytes* (append *sprite-bytes* b))))
(defun shape-tile (name) (cdr (or (assoc name *shapes-of-sprites* :test #'equal) (error "No sprite ~S" name))))
(add-sprites 'ball (drawn 8 16 (oval 1 3.5 3.5 4) (oval 2 3.5 3.5 3) (oval 3 3 3 1.8) (box 2 3 3 2 2) (box 3 2 1 3 2)) 8 16 '(nil 1 2 3))
(defparameter *flip-pieces*                     ; for each angle: (tile x y) for its sprites
  (loop for a in *flip-angles*
        collect (let ((c (drawn 24 32 (let* ((r (/ (* a 3.14159) 180)) (x (+ 4 (* *flip-long* (cos r)))) (y (+ 16 (* *flip-long* (sin r))))) (flip-line 1 4 16 x y 3.9 2.9) (flip-line 2 4 16 x y 2.8 1.8) (oval 3 4 16 1.6)))))
                  (loop for y in '(0 16) append (loop for x in '(0 8 16)
                                                      when (loop for j below 16 thereis (loop for i below 8 thereis (aref c (+ x i (* 24 (+ y j))))))
                                                        collect (let ((n *sprite-count*)) (add-sprites (list 'flip a x y) (drawn 8 16 (dotimes (j 16) (dotimes (i 8) (ink-dot i j (aref c (+ x i (* 24 (+ y j)))))))) 8 16 '(nil 1 2 3)) (list n x y)))))))
(add-sprites 'hand (drawn 16 16 (stamp 0 0 '(#\# 1 #\+ 3 #\- 2) ".##............." "#++#............" "#+++#..........." ".#+++#.........." "..#+++###......." "...#+++++##....." "...#+++++++#...." "..##++++++++#..." ".#++++++++++#..." ".#++++++++++#..." "..##++++++++#..." "....#++++++--#.." ".....##++++---#." ".......##+---#.." ".........#--#..." "..........##....")) 16 16 '(nil 1 2 3))
(add-sprites 'corner (drawn 8 16 (box 1 0 0 6 3) (box 1 0 0 3 6) (box 2 1 1 4 1) (box 2 1 1 1 4)) 8 16 '(nil 1 2 3))
(add-sprites 'dot (drawn 8 16 (box 1 1 1 5 5) (box 2 2 2 3 3)) 8 16 '(nil 1 2 3))
(loop for l in '("A" "B" "C" "D") do (add-sprites (list 'wire l) (drawn 8 16 (box 1 0 0 7 7) (box 3 1 1 5 5) (box 3 0 0 0 0) (small-word 1 l 2 1)) 8 16 '(nil 1 2 3)))
(add-sprites 'spark (drawn 8 16 (stamp 0 0 '(#\- 2 #\# 3) "...-...." "...-...." "..-#-..." "--###--." "..-#-..." "...-...." "...-....")) 8 16 '(nil 1 2 3))
(when (> *sprite-count* 116) (error "Too many sprites: ~D tiles" *sprite-count*))
(defconst +ghost+ 124) (defconst +sprite-tiles+ *sprite-count*) ; the last four tiles are for what is in the hand
(asset 'sprites *sprite-bytes*)
(defdata flip-first u8 (running *flip-pieces*) :near t) (defdata flip-count u8 (mapcar #'length *flip-pieces*) :near t)
(defdata flip-tile u8 (loop for p in *flip-pieces* append (mapcar #'first p)) :near t) (defdata flip-x u8 (loop for p in *flip-pieces* append (mapcar #'second p)) :near t) (defdata flip-y u8 (loop for p in *flip-pieces* append (mapcar #'third p)) :near t)

;;; ---- floors ------------------------------------------------------------------------------------------------------------------------------------------------
;;; Colors of a table: the floor, its pattern, and three paints for walls, each with its edge.

(defparameter *themes*
  '(("SEWING BOX" #xF8E0E0 #xF0C0CC #xC85080 #x4868B0 #x58A078)
    ("BAKERY"     #xF8E8C0 #xF0D090 #xA86038 #xC84850 #x708038)
    ("LANTERNS"   #x303060 #x404880 #xE07838 #x9850A8 #x3888A8)
    ("SNOW"       #xD0E4F8 #xF8F8F8 #x4878B8 #x7888A0 #xA06850)
    ("ARCADE"     #x202840 #x284860 #x30A890 #xB04888 #x6858C8)
    ("MEADOW"     #xC8E8A0 #xA8D888 #x488848 #xB87840 #xD06888)
    ("SEASIDE"    #xF0E8D0 #xE0D0A8 #x3090A8 #xD87048 #x486888)
    ("MIDNIGHT"   #x281838 #x402858 #xA83858 #x5058A8 #x907030)))
(defparameter *patterns* '("PLAIN" "DOTS" "CHECKS" "STRIPES" "GINGHAM" "FLAKES" "WAVES" "STARS"))
(defparameter *emblems* '("NONE" "BUTTON" "CAKE" "CAPSULE" "FLAKE" "HEART" "MOON" "CAT"))
(asset 'themes (loop for (nil floor pattern . walls) in *themes* append (palette-bytes (append (mapcar (lambda (w) (list floor pattern w (if (< (brightness floor) 1000) (shade w 1.6) (shade w 0.4)))) walls) (list (list floor *ink* *red* *w*) (list floor *ink* *blue* *gold*))))))
(defdata theme-words (array u8 8 12) (loop for (n) in *themes* append (padded n 12)))
(defdata pattern-words (array u8 8 12) (loop for n in *patterns* append (padded n 12)))
(defdata emblem-words (array u8 8 12) (loop for n in *emblems* append (padded n 12)))
(asset 'patterns
  (loop for k below 8
        append (progn (new-canvas 16 16)
                 (dotimes (y 16) (dotimes (x 16)
                   (when (case k (1 (or (and (= x 3) (= y 3)) (and (= x 11) (= y 11)))) (2 (= (mod (+ (floor x 8) (floor y 8)) 2) 0)) (3 (< (mod (+ x y) 8) 2)) (4 (or (and (< x 8) (< y 8)) (and (or (< x 8) (< y 8)) (= (mod (+ x y) 2) 0)))) (6 (= (mod (+ y (round (* 2 (sin (* x 0.3927))))) 8) 3)) (t nil)) (ink-dot x y 1))))
                 (when (= k 5) (dolist (p '((4 4) (12 12))) (box 1 (- (first p) 2) (second p) 5 1) (box 1 (first p) (- (second p) 2) 1 5) (ink-dot (1- (first p)) (1- (second p)) 1) (ink-dot (1+ (first p)) (1+ (second p)) 1)))
                 (when (= k 7) (box 1 3 1 1 5) (box 1 1 3 5 1) (box 1 11 10 1 1) (box 1 13 4 1 1))
                 (loop for (x y) in '((0 0) (8 0) (0 8) (8 8)) append (tile-bytes x y '(nil 1))))))
(defun draw-emblem (k)
  (new-canvas 48 48)
  (case k
    (1 (oval 1 23.5 23.5 23) (oval nil 23.5 23.5 18) (oval 1 23.5 23.5 16) (loop for (x y) in '((17 17) (30 17) (17 30) (30 30)) do (oval nil x y 3)))
    (2 (poly 1 2 18 44 8 46 18) (dolist (y '(20 28 36)) (box 1 2 y 44 6)) (oval 1 30 6 4) (box nil 2 25 44 1) (box 1 0 44 48 3))
    (3 (oval 1 23.5 23.5 22) (box nil 0 22 48 4) (oval nil 23.5 35 14 8) (oval nil 15 12 4 5) )
    (4 (dotimes (i 6) (let* ((a (* i 1.0472)) (c (cos a)) (s (sin a))) (line 1 23 23 (round (+ 23 (* 21 c))) (round (+ 23 (* 21 s))) 3) (dolist (d '(0.6 -0.6)) (line 1 (round (+ 23 (* 12 c))) (round (+ 23 (* 12 s))) (round (+ 23 (* 12 c) (* 9 (cos (+ a d))))) (round (+ 23 (* 12 s) (* 9 (sin (+ a d))))) 2)))))
    (5 (oval 1 13 15 12) (oval 1 34 15 12) (poly 1 2 19 45 19 24 46) (path nil 2 0 22 14 22 18 12 24 34 28 22 47 22))
    (6 (oval 1 23 23.5 22) (oval nil 33 18 18) (poly 1 36 10 38 16 44 16 39 20 41 26 36 22 31 26 33 20 28 16 34 16))
    (7 (oval 1 23.5 28 20 17) (poly 1 4 26 6 2 22 14) (poly 1 43 26 41 2 25 14) (oval nil 16 26 3 4) (oval nil 31 26 3 4) (poly nil 21 33 26 33 23.5 36) (path nil 1 23 36 18 39) (path nil 1 23 36 29 39))))
(asset 'emblems (loop for k below 8 append (progn (draw-emblem k) (loop for y from 0 below 48 by 8 append (loop for x from 0 below 48 by 8 append (tile-bytes x y '(nil 1)))))))

(defun parts-sheet (file)
  (let ((sheet (make-array (* 320 200) :initial-element #xD0E4F8)) (x 2) (y 2))
    (flet ((put-in (c w h) (when (> (+ x w) 318) (setq x 2) (incf y 26)) (dotimes (j h) (dotimes (i w) (let ((q (aref c (+ i (* w j))))) (when (and q (< (+ y j) 200)) (setf (aref sheet (+ x i (* 320 (+ y j)))) (case q (1 *ink*) (2 *gold*) (3 *w*) (t q))))))) (incf x (+ w 3))))
      (loop for (nil w h states nil nil nil draw . more) in *plain-parts* do (when draw (dotimes (s states) (put-in (drawn (* 8 w) (* 8 h) (apply draw s more)) (* 8 w) (* 8 h)))))
      (dolist (p *parts*) (icon-of-part p) (when (find p *plain-parts*) (put-in *canvas* 16 16)))
      (loop for (nil nil d) in *tools* do (put-in (drawn 16 16 (funcall d)) 16 16))
      (loop for k from 1 below 8 do (when (> x 260) (setq x 2) (incf y 50)) (draw-emblem k) (let ((c *canvas*)) (when (= k 1) (setq x 2) (incf y 24)) (put-in c 48 48) (when (> x 260) (setq x 2) (incf y 24)))))
    (setq *canvas* sheet *wide* 320 *high* 200) (save-ppm file)))
