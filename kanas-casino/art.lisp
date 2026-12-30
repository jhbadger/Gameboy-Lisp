;;;; art.lisp -- small letters, symbols for the reels, cards, dice and chips.
;;;; A symbol is painted for 24 by 24 pixels, and can be painted larger: *K* is how much.

(in-package :gb-user)

(defparameter *w* #xF8F8F8) (defparameter *red* #xD83048) (defparameter *gold* #xF8C830) (defparameter *orange* #xF08030) (defparameter *green* #x48A848)
(defparameter *plum* #x9050C0) (defparameter *blue* #x3878D8) (defparameter *brown* #x985828) (defparameter *pink* #xF078A8) (defparameter *skin* #xF8D0A8) (defparameter *gray* #xA8A8B8)

(defun around (cx cy radius of place) "The middle of a place on a wheel, the first at the top, and so on with the clock."
  (let ((a (* 6.2831853 (/ place of)))) (list (+ cx (* radius (sin a))) (- cy (* radius (cos a))))))
(defun turn-of (x y of) "Which place is in the direction X, Y." (mod (round (* of (/ (atan x (- y)) 6.2831853))) of))

;;; ---- letters of three by five ---------------------------------------------------------------------------------------------------------------------
(defparameter *small-letters*
  '((#\A "###" "#.#" "###" "#.#" "#.#") (#\B "##." "#.#" "##." "#.#" "##.") (#\C "###" "#.." "#.." "#.." "###") (#\D "##." "#.#" "#.#" "#.#" "##.") (#\E "###" "#.." "##." "#.." "###") (#\F "###" "#.." "##." "#.." "#..")
    (#\G "###" "#.." "#.#" "#.#" "###") (#\H "#.#" "#.#" "###" "#.#" "#.#") (#\I "#" "#" "#" "#" "#") (#\J "..#" "..#" "..#" "#.#" "###") (#\K "#.#" "#.#" "##." "#.#" "#.#") (#\L "#.." "#.." "#.." "#.." "###") (#\M "#...#" "##.##" "#.#.#" "#...#" "#...#")
    (#\N "#..#" "##.#" "#.##" "#..#" "#..#") (#\O "###" "#.#" "#.#" "#.#" "###") (#\P "###" "#.#" "###" "#.." "#..") (#\Q "###" "#.#" "#.#" "###" "..#") (#\R "##." "#.#" "##." "#.#" "#.#") (#\S "###" "#.." "###" "..#" "###") (#\T "###" ".#." ".#." ".#." ".#.")
    (#\U "#.#" "#.#" "#.#" "#.#" "###") (#\V "#.#" "#.#" "#.#" "#.#" ".#.") (#\W "#...#" "#...#" "#.#.#" "##.##" "#...#") (#\X "#.#" "#.#" ".#." "#.#" "#.#") (#\Y "#.#" "#.#" ".#." ".#." ".#.") (#\Z "###" "..#" ".#." "#.." "###")
    (#\0 "###" "#.#" "#.#" "#.#" "###") (#\1 ".#." "##." ".#." ".#." "###") (#\2 "###" "..#" "###" "#.." "###") (#\3 "###" "..#" ".##" "..#" "###") (#\4 "#.#" "#.#" "###" "..#" "..#") (#\5 "###" "#.." "###" "..#" "###")
    (#\6 "###" "#.." "###" "#.#" "###") (#\7 "###" "..#" ".#." ".#." ".#.") (#\8 "###" "#.#" "###" "#.#" "###") (#\9 "###" "#.#" "###" "..#" "###")
    (#\' "#" "#" "." "." ".") (#\- "..." "..." "###" "..." "...") (#\: "." "#" "." "#" ".") (#\. "." "." "." "." "#") (#\+ "..." ".#." "###" ".#." "...") (#\? "##." "..#" ".#." "..." ".#.") (#\Space ".." ".." ".." ".." "..")))
(defun small-rows (ch) (cdr (or (assoc ch *small-letters*) (error "No small ~S" ch))))
(defun small-width (text &optional (k 1)) (* k (1- (loop for ch across text sum (1+ (length (car (small-rows ch))))))))
(defun small-word (c text x y &optional (k 1) (j k))
  (loop for ch across text for rows = (small-rows ch)
        do (loop for row in rows for r from 0 do (loop for p across row for i from 0 do (when (char= p #\#) (box c (+ x (* k i)) (+ y (* j r)) k j))))
           (incf x (* k (1+ (length (car rows)))))))
(defun middle-word (c text middle y &optional (k 1) (j k)) (small-word c text (- middle (floor (small-width text k) 2)) y k j))
(defun rimmed-word (c rim text x y &optional (k 1) (j k)) (loop for (dx dy) in '((-1 0) (1 0) (0 -1) (0 1) (1 1)) do (small-word rim text (+ x dx) (+ y dy) k j)) (small-word c text x y k j))

;;; ---- the symbols ------------------------------------------------------------------------------------------------------------------------------------
(defparameter *k* 1) (defparameter *ox* 0) (defparameter *oy* 0)
(defun so (c cx cy rx &optional (ry rx)) (oval c (+ *ox* (* *k* cx)) (+ *oy* (* *k* cy)) (* *k* rx) (* *k* ry)))
(defun sp (c &rest pts) (apply #'poly c (loop for (x y) on pts by #'cddr append (list (+ *ox* (* *k* x)) (+ *oy* (* *k* y))))))
(defun sl (c w &rest pts) (loop for (a b d e) on pts by #'cddr do (when e (line c (round (+ *ox* (* *k* a))) (round (+ *oy* (* *k* b))) (round (+ *ox* (* *k* d))) (round (+ *oy* (* *k* e))) (max 1 (round (* *k* w)))))))
(defun sb (c x y w h) (box c (round (+ *ox* (* *k* x))) (round (+ *oy* (* *k* y))) (round (* *k* w)) (round (* *k* h))))
(defun ko (c cx cy rx &optional (ry rx)) (so *ink* cx cy (+ rx 1) (+ ry 1)) (so c cx cy rx ry)) ; with a rim
(defun face-onto (name mood x y &optional (from-x 0) (from-y 0) (w 40) (h 40) keep)
  "Part of a face; unless KEEP, without what is behind it."
  (let* ((it (cdr (assoc (list name mood) *faces* :test (lambda (a b) (and (same (first a) (first b)) (same (second a) (second b))))))) (back (aref it 0)) (seen (make-hash-table)) (stack nil))
    (unless keep
      (dotimes (i 40) (dolist (p (list i (* 40 i) (+ 39 (* 40 i)))) (push p stack)))
      (loop while stack do (let ((p (pop stack))) (when (and (<= 0 p) (< p 1600) (not (gethash p seen)) (member (aref it p) (list back #xFFFFFF))) (setf (gethash p seen) t) (unless (= (mod p 40) 0) (push (1- p) stack)) (unless (= (mod p 40) 39) (push (1+ p) stack)) (push (- p 40) stack) (push (+ p 40) stack)))))
    (dotimes (j h) (dotimes (i w) (let ((p (+ from-x i (* 40 (+ from-y j))))) (unless (gethash p seen) (ink-dot (+ x i) (+ y j) (aref it p))))))))

(defparameter *symbols* nil)
(defmacro defsymbol (name &body body) `(push (cons ',name (lambda () ,@body)) *symbols*))
(defsymbol nothing)
(defsymbol cherry (sl *ink* 1 8 14 12 4 17 4) (sl *green* 1 17 14 13 4) (sp *green* 12 4 19 2 21 6 15 7) (ko *red* 7.5 16 4.6) (ko *red* 16.5 17 4.6) (sb *w* 5 14 2 2) (sb *w* 14 15 2 2))
(defsymbol lemon (ko *gold* 12 12.5 8.4 6.4) (sp *ink* 18 9 23 12 18 16) (sp *gold* 18 10 22 12.4 18 15) (so *gold* 12 12.5 8.4 6.4) (sl *orange* 1 6 16 12 18 17 16) (sb *w* 8 9 3 2))
(defsymbol orange (ko *orange* 12 13.5 8) (sp *ink* 11 6 17 1 20 4 15 8) (sp *green* 12 5.6 17 2 19 4 15 7) (sb *w* 7 9 3 2) (sb *ink* 11 6 2 2))
(defsymbol plum (ko *plum* 12 14 7 7.6) (sl *ink* 1 12 7 13 3) (sp *green* 13 5 19 2 20 5 15 7) (sb *w* 8 10 2 3))
(defsymbol grapes (dolist (p '((6 9) (12 9) (18 9) (9 14) (15 14) (12 19))) (ko *plum* (car p) (cadr p) 2.7)) (dolist (p '((6 9) (12 9) (18 9) (9 14) (15 14) (12 19))) (sb *w* (1- (car p)) (1- (cadr p)) 1 1)) (sl *green* 2 12 6 13 2 18 3))
(defsymbol melon (so *ink* 12 6 11 15) (so *green* 12 6 10 14) (so *w* 12 6 8.6 12) (so *red* 12 6 8 11) (sb *w* 0 0 24 5.4) (sb *ink* 1 5 22 1) (dolist (p '((8 9) (15 9) (11.6 12) (8 14) (15 14))) (sb *ink* (car p) (cadr p) 1 2)))
(defsymbol bell (ko *gold* 12 20 2.4) (sp *ink* 9 3 15 3 19 9 19 15 22 19 2 19 5 15 5 9) (sp *gold* 10 4 14 4 18 9 18 15 20 18 4 18 6 15 6 9) (sb *orange* 6 15 12 1) (sb *w* 8 7 2 5))
(defsymbol seven (sp *ink* 3 2 21 2 21 8 14 22 6 22 13 9 3 9) (sp *red* 4 3 20 3 20 8 13 21 8 21 15 8 4 8) (sb *gold* 5 4 13 1))
(defsymbol star (sp *ink* 12 0 15 8 23.4 9 17 14 20 23 12 18 4 23 7 14 0.6 9 9 8) (sp *gold* 12 3 14.4 9 21 10 16 14 18 21 12 17 6 21 8 14 3 10 9.6 9) (sb *orange* 11 12 2 2) (sb *w* 11 6 1 3))
(defsymbol pie (sp *ink* 1 11 23 11 19 21 5 21) (sp *gray* 3 13 21 13 18 20 6 20) (so *ink* 12 11 11.6 5.6) (so *orange* 12 11 10.6 4.6) (loop for x in '(5 10 15) do (sl *red* 2 x 8 (+ x 3) 14)) (sl *ink* 1 9 4 8 1) (sl *ink* 1 14 4 13 1))
(defsymbol leaf (sp *ink* 12 1 21 8 19 17 12 21 5 17 3 8) (sp *green* 12 2.6 19.6 8.4 18 16 12 19.6 6 16 4.4 8.4) (sl *ink* 1 12 6 12 23) (sl *ink* 1 12 14 8 10) (sl *ink* 1 12 14 16 10) (sb *w* 7 7 2 2))
(defsymbol coin (ko *gold* 12 12 9.4) (so *orange* 12 12 7) (so *gold* 12 12 6) (sb *ink* 9 9 6 6) (sb *w* 10 10 4 4) (sb *w* 5 7 2 2))
(defsymbol horseshoe (so *ink* 12 11 10.4 10.4) (so *blue* 12 11 9.4 9.4) (so *ink* 12 11 5.4 6) (so *w* 12 11 4.4 5) (sb *w* 8 12 9 11) (sb *ink* 7 12 1 10) (sb *ink* 16 12 1 10) (sb *w* 0 21 24 3) (sb *ink* 2 20 6 1.4) (sb *ink* 16 20 6 1.4) (dolist (p '((4 13) (18 13) (5 7) (17 7) (11 3))) (sb *gold* (car p) (cadr p) 2 2)))
(defun draw-tanuki () (dolist (x '(5 19)) (ko *brown* x 6 3)) (ko *brown* 12 13 9.6 8.6) (so *skin* 12 16.6 5.6 4.4) (dolist (x '(7.6 16.4)) (so *ink* x 12 3.2 2.6) (so *skin* x 11.6 1 1.2)) (so *ink* 12 15 1.8 1.2) (sl *ink* 1 9 18 11 19 13 19 15 18))
(defsymbol tanuki (draw-tanuki))
(defun draw-bar (y) (sb *ink* 0 y 24 7)
  (let ((x (round (+ *ox* (* *k* 12)))) (yy (round (+ *oy* (* *k* (+ y 1)))))) (if (> *k* 1) (small-word *w* "BAR" (- x 11) (1+ yy) 2 1) (small-word *w* "BAR" (- x 11) yy 2 1))))
(defsymbol bar-1 (draw-bar 8)) (defsymbol bar-2 (draw-bar 3) (draw-bar 13)) (defsymbol bar-3 (draw-bar 0) (draw-bar 8) (draw-bar 16))
(defsymbol button (ko *pink* 12 12 10) (so *ink* 12 12 7.6) (so *pink* 12 12 6.8) (dolist (p '((8.4 8.4) (13.4 8.4) (8.4 13.4) (13.4 13.4))) (sb *ink* (car p) (cadr p) 2.4 2.4)) (sb *w* 5 6 2 2))
(defsymbol basket (dolist (p `((7 8 ,*red*) (17 8 ,*red*) (12 7 ,*gold*))) (ko (third p) (first p) (second p) 3.6)) (sp *ink* 1 10 23 10 20 22 4 22) (sp *gold* 2.4 11 21.6 11 19 21 5 21) (loop for y in '(13 17) do (sb *ink* 4 y 16 1)) (loop for x in '(7 12 17) do (sb *ink* x 11 1 10)))
(defsymbol bowl (dolist (p `((8 7 ,*red*) (16 7 ,*red*))) (ko (third p) (first p) (second p) 3)) (sl *ink* 1 13 5 18 0) (so *ink* 12 10 11 11) (so *blue* 12 10 10 10) (sb *w* 0 0 24 10) (dolist (p '((7 8) (16 8) (12 6))) (ko *red* (first p) (second p) 3)) (sb *ink* 1 10 22 1) (sb *w* 5 13 2 2) (sb *ink* 8 20 8 3))
(defsymbol hat (so *ink* 12 17 11.6 4.4) (so *gold* 12 17 10.6 3.4) (sp *ink* 5 17 7 5 17 5 19 17) (sp *gold* 6 17 8 6 16 6 18 17) (sb *red* 6 13 12 3) (sl *orange* 1 10 7 10 12) (sl *orange* 1 14 7 14 12))
(defsymbol capsule (ko *w* 12 12 9.4) (loop for y from 0 below (round (* *k* 11)) do (loop for x from 0 below (round (* *k* 24)) do (when (eql (at (+ *ox* x) (+ *oy* y)) *w*) (when (<= (+ (expt (- (/ x *k*) 12) 2) (expt (- (/ y *k*) 12) 2)) 88) (ink-dot (+ *ox* x) (+ *oy* y) *red*))))) (sb *ink* 3 11 18 2) (sb *w* 7 5 3 2) (sb *gold* 10 14 4 4))
(defsymbol thread (sb *ink* 5 2 14 4) (sb *brown* 6 3 12 2) (sb *ink* 5 18 14 4) (sb *brown* 6 19 12 2) (sb *ink* 6 6 12 12) (sb *blue* 7 6 10 12) (loop for y in '(8 11 14) do (sl *ink* 1 7 (1+ y) 16 y)) (sl *blue* 1 17 16 21 14 22 20))
(defsymbol shoe (sp *ink* 2 6 9 6 12 11 22 13 22 20 1 20) (sp *red* 3 7 8 7 11 12 21 14 21 17 2 17) (sb *w* 2 17 19 2) (sl *w* 1 9 9 11 8) (sl *w* 1 11 12 13 10))
(defsymbol bow (sp *ink* 0 4 11 9 13 9 24 4 24 20 13 15 11 15 0 20) (sp *pink* 1.4 6 10 10 10 14 1.4 18) (sp *pink* 22.6 6 14 10 14 14 22.6 18) (ko *pink* 12 12 2.6 3) (sb *w* 4 9 2 2) (sb *w* 18 9 2 2))
(defsymbol comet (sl *blue* 3 1 2 13 12) (sl *blue* 2 8 1 14 8) (sl *blue* 2 1 9 8 14) (sp *ink* 15 6 17 12 23 14 18 17 18 23 14 19 8 21 11 15 7 10 13 11) (sp *gold* 15 9 16 13 20 14 17 16 17 20 14 17 11 18 13 15 10 12 14 12))
(defsymbol potion (sb *ink* 8 1 8 4) (sb *brown* 9 2 6 2) (sb *ink* 9 5 6 5) (sb *w* 10 5 4 5) (ko *red* 12 15 7 6.6) (so *w* 12 9 4 2.4) (sb *ink* 9 6 1 3) (sb *ink* 14 6 1 3) (sb *w* 8 12 2 3))
(defsymbol boot (sp *ink* 6 1 15 1 15 12 22 15 22 22 5 22) (sp *brown* 7 2 14 2 14 13 21 16 21 19 6 19) (sb *gold* 7 4 7 2) (sb *ink* 6 19 16 1) (sb *gold* 12 9 2 2))
(defsymbol shield (sp *ink* 2 2 22 2 22 12 12 23 2 12) (sp *blue* 3 3 21 3 21 11.6 12 21.4 3 11.6) (sb *w* 11 3 2 18) (sb *w* 3 8 18 2))
(defsymbol sword (sp *ink* 23 1 22 6 9 19 5 15 18 2) (sp *w* 22 2 21 6 9 17 7 15 18 3) (sl *gray* 1 20 4 9 15) (sl *ink* 3 4 11 12 19) (sl *gold* 1 5 12 12 19) (sl *ink* 3 2 21 6 17) (sl *gold* 1 3 21 6 18))
(defsymbol ring (so *ink* 12 15 8 8) (so *gold* 12 15 7 7) (so *ink* 12 15 5 5) (so *w* 12 15 4 4) (sp *ink* 12 0 18 4 12 10 6 4) (sp *red* 12 1.4 16.4 4 12 8.6 7.6 4) (sb *w* 10 3 2 1))
(defsymbol moon (ko *gold* 12 12 9.6) (so *ink* 16 9.6 8 8) (so *w* 17 9 8 8) (loop for y from 0 below (round (* *k* 24)) do (loop for x from 0 below (round (* *k* 24)) do (when (> (+ (expt (- (/ x *k*) 12) 2) (expt (- (/ y *k*) 12) 2)) 112) (ink-dot (+ *ox* x) (+ *oy* y) *w*)))) (sb *blue* 16 6 2 2) (sb *blue* 19 11 1 1) (sb *ink* 6 11 1 2) (sl *ink* 1 6 15 8 16))
(defsymbol crown (sp *ink* 1 4 7 10 12 1 17 10 23 4 21 21 3 21) (sp *gold* 2.6 7 7 12 12 4 17 12 21.4 7 20 17 4 17) (sb *red* 4 17 16 3) (sb *red* 11 11 2 3) (sb *w* 6 18 2 1) (sb *w* 16 18 2 1))
(defsymbol dragon (sp *ink* 3 1 8 5 14 3 21 8 23 14 21 18 13 18 12 23 4 23 2 12) (sp *green* 4 3 8 6 14 4 20 9 22 14 20 16 12 16 11 22 5 22 3 12) (so *gold* 13 9 2.4 2.4) (sb *ink* 13 8 1 3) (sb *ink* 20 11 1 1) (dolist (x '(14 17 20)) (sb *w* x 16 1 2)) (sl *gold* 1 5 13 9 13) (sl *gold* 1 5 17 9 17))
(defun draw-symbol (name size)
  "A canvas of SIZE by SIZE."
  (drawn size size
    (box *w* 0 0 size size)
    (if (member name '(kana mika ren aya) :test #'same)
        (progn (face-onto name (if (same name 'mika) 'laugh 'glad) 0 0 8 (if (same name 'mika) 7 5) 24 24 t))
        (let ((*k* (/ size 24)) (*ox* 0) (*oy* 0)) (funcall (cdr (or (assoc name *symbols* :test #'same) (error "No symbol ~S" name))))))))

;;; ---- cards --------------------------------------------------------------------------------------------------------------------------------------------
;;; Number 0 to 51: thirteen of each suit, from the ace to the king, in the order spades, hearts, diamonds, clubs.  Three by four tiles.

(defparameter *rank-letters*
  '(("..#.." ".#.#." "#...#" "#####" "#...#" "#...#") (".###." "#...#" "...#." "..#.." ".#..." "#####") ("####." "....#" "..##." "....#" "#...#" ".###.") ("...#." "..##." ".#.#." "#####" "...#." "...#.") ("#####" "#...." "####." "....#" "#...#" ".###.")
    (".###." "#...." "####." "#...#" "#...#" ".###.") ("#####" "....#" "...#." "..#.." "..#.." "..#..") (".###." "#...#" ".###." "#...#" "#...#" ".###.") (".###." "#...#" "#...#" ".####" "....#" ".###.") ("#.###" "#.#.#" "#.#.#" "#.#.#" "#.#.#" "#.###")
    ("..###" "...#." "...#." "...#." "#..#." ".##..") (".###." "#...#" "#...#" "#.#.#" "#..#." ".##.#") ("#...#" "#..#." "###.." "#..#." "#...#" "#...#")))
(defparameter *suit-letters*
  '(("..#.." ".###." "#####" "#####" "..#..") (".#.#." "#####" "#####" ".###." "..#..") ("..#.." ".###." "#####" ".###." "..#..") (".###." ".###." "#####" "#####" "..#..")))
(defun big-suit (suit c x y)
  "13 by 13."
  (flet ((o (cx cy r) (oval c (+ x cx) (+ y cy) r)) (p (&rest pts) (apply #'poly c (loop for (a b) on pts by #'cddr append (list (+ x a) (+ y b))))))
    (case suit
      (0 (p 6 0 12 7 0 7) (o 3 7.4 3) (o 9 7.4 3) (p 6 7 9 12 3 12))
      (1 (o 3 3 3.2) (o 9 3 3.2) (p 0 4 12 4 6 12))
      (2 (p 6 0 11.4 6 6 12 0.6 6))
      (t (o 6 3 3) (o 2.8 7 3) (o 9.2 7 3) (p 6 5 9 12 3 12)))))
(defun card-canvas (n)
  (multiple-value-bind (suit rank) (floor n 13)
    (let ((c (if (member suit '(1 2)) *red* *ink*)))
      (drawn 24 32
        (box *ink* 0 0 24 32) (box *w* 1 1 22 30)
        (apply #'stamp 2 2 (list #\# c) (nth rank *rank-letters*))
        (apply #'stamp 2 10 (list #\# c) (nth suit *suit-letters*))
        (if (< rank 10)
            (big-suit suit c 9 15)
            (progn                              ; the jack is a boy, the queen a girl, and the king has a beard
              (poly *ink* 9 30 11 25 20 25 22 30) (poly c 10 30 12 26 19 26 21 30)
              (oval *ink* 15.5 17 6 (if (= rank 11) 8 6)) (oval (if (= rank 12) *w* *red*) 15.5 17 5 (if (= rank 11) 7 5)) (when (= rank 10) (oval *ink* 15.5 16 5 4.4))
              (oval *skin* 15.5 18.6 4 4.4) (box *ink* 13 17 1 2) (box *ink* 17 17 1 2)
              (if (= rank 12) (progn (poly *w* 11 20 20 20 18 25 13 25) (box *red* 14 21 4 1)) (box *red* 14 21 3 1))
              (when (> rank 10) (poly *ink* 9 13 9 7 13 10 15.5 6 18 10 22 7 22 13) (poly *red* 10 12 10 9 13 11 15.5 8 18 11 21 9 21 12))
              (when (= rank 10) (poly *ink* 9 13 11 8 20 8 22 13) (poly c 11 12 12 9 19 9 20 12) (box *w* 18 5 2 5))))))))
(defun card-back () (drawn 24 32 (box *ink* 0 0 24 32) (box *w* 1 1 22 30) (box *red* 3 3 18 26) (loop for y from 3 below 29 do (loop for x from 3 below 21 do (when (member (mod (+ x y) 4) '(0)) (ink-dot x y *w*)) (when (= (mod (- x y) 4) 0) (ink-dot x y *w*))))))
(defun card-parts () (append (loop for n below 52 collect (list n (card-canvas n) 24 32)) (list (list 'back (card-back) 24 32))))

;;; ---- sprites on the tables ------------------------------------------------------------------------------------------------------------------------------
;;; In the second bank, from tile 0 on, each 8 by 16.  The first color of a palette is 1.
(defparameter *bit-palettes*
  (list (list *ink* *skin* *w*) (list *ink* *red* *w*) (list *ink* *blue* *w*) (list *ink* *green* *w*) (list *ink* *gold* *w*) (list *ink* #xF8F8F8 *red*) (list *ink* *gold* *orange*) (list *ink* #x50D8F0 *w*)))
(defun chip-canvas () (drawn 8 16 (oval 1 3.5 3.5 4) (oval 2 3.5 3.5 3) (box 3 3 0 2 1) (box 3 3 7 2 1) (box 3 0 3 1 2) (box 3 7 3 1 2) (box 3 3 3 2 2)))
(defun die-canvas (n) (drawn 16 16 (box 1 1 0 14 16) (box 1 0 1 16 14) (box 2 1 1 14 14)
                        (loop for (x y) in (nth (1- n) '(((7 7)) ((3 3) (11 11)) ((3 3) (7 7) (11 11)) ((3 3) (11 3) (3 11) (11 11)) ((3 3) (11 3) (7 7) (3 11) (11 11)) ((3 3) (11 3) (3 7) (11 7) (3 11) (11 11))))
                              do (if (= n 1) (oval 3 7.5 7.5 2.6) (box 1 x y 2 2)))))
(defun tumbling-canvas (n) (drawn 16 16 (if (= n 0) (progn (poly 1 7.5 -1 16 7.5 7.5 16 -1 7.5) (poly 2 7.5 1 14.4 7.5 7.5 14 0.6 7.5) (box 1 4 7 2 2) (box 1 9 7 2 2) (box 1 7 4 2 2) (box 1 7 10 2 2))
                                              (progn (poly 1 4 0 16 4 12 16 0 12) (poly 2 5 1.4 14.6 5 11 14.6 1.4 11) (box 1 5 5 2 2) (box 1 9 9 2 2)))))
(defparameter *bits*                            ; name, canvas, wide, high; the canvases have numbers of colors
  (append
   (list (list 'hand (drawn 16 16 (stamp 0 0 '(#\- 1 #\# 3 #\+ 2) ".--............." "-##-............" "-+##-..........." ".-+##-.........." "..-+##---......." "...-+##+##--...." "...-+##+##+#-..." "..--+#####+##-.."
                                         ".-##+########-.." ".-+##########-.." "..-+#########-.." "...-+#######-..." "....-++####-...." ".....------....." "................" "................")) 16 16)
         (list 'chip (chip-canvas) 8 16)
         (list 'ball (drawn 8 16 (oval 1 3.5 3.5 3.4) (oval 2 3.5 3.5 2.4)) 8 16)
         (list 'corner (drawn 8 16 (box 1 0 0 8 4) (box 1 0 0 4 8) (box 2 1 1 7 2) (box 2 1 1 2 7)) 8 16)
         (list 'spark (drawn 8 16 (stamp 0 0 '(#\- 2 #\# 3) "...-...." "...-...." "..-#-..." "--###--." "..-#-..." "...-...." "...-....")) 8 16)
         (list 'puck (drawn 16 16 (oval 1 7.5 7.5 8) (oval 3 7.5 7.5 6.6) (small-word 1 "ON" 4 5) ) 16 16))
   (loop for n from 1 to 6 collect (list (list 'die n) (die-canvas n) 16 16))
   (loop for n below 2 collect (list (list 'tumble n) (tumbling-canvas n) 16 16))))
(defparameter *bit-places* nil)
(let ((n 0) (bytes nil))
  (loop for (name canvas wide high) in *bits*
        do (setq *canvas* canvas *wide* wide *high* high) (push (cons name n) *bit-places*)
           (loop for x from 0 below wide by 8 do (setq bytes (append bytes (tile-bytes x 0 '(nil 1 2 3)) (tile-bytes x 8 '(nil 1 2 3)))) (incf n 2)))
  (when (> n 128) (error "Too many small things"))
  (defparameter *bit-count* n)
  (asset 'bits (append (sprite-colors *bit-palettes*) bytes)))
(defun bit-tile (name) (or (cdr (assoc name *bit-places* :test #'equal)) (error "No bit ~S" name)))
