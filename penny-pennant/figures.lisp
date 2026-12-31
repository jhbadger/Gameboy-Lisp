;;;; figures.lisp -- everybody on the field: small, sixteen pixels high, while the ball is in play, and larger at the plate and on the mound.
;;;;
;;;; A sprite has three colors: skin, the shirt, and a dark one for the outline, the cap and the hair.  The home team plays in white with dark
;;;; caps of its own color, the visitors in full color, so two teams never look the same.  A bat has the color of skin, which nobody has noticed.

(in-package :gb-user)

(defparameter *s* #xF8D0A8) (defparameter *j* #xF8F8F8) (defparameter *k* #x202848)
(defparameter *kit* (list *s* *j* *k*))
(defparameter *styles* '(cap pony cat robot monster ghost bun))  ; what a player looks like
(defun style (name) (or (position name *styles* :test #'same) (error "No style ~S" name)))
(defun pixels (x y &rest rows) (apply #'stamp x y (list #\k *k* #\j *j* #\s *s*) rows))

;;; ---- small ones ------------------------------------------------------------------------------------------------------------------------------------------

(defun small-head (style side x y)
  "SIDE is 0 to the front, 1 to the back, 2 to the right; the head is 9 wide and 8 high."
  (case (position style '(cap pony cat robot monster ghost bun) :test #'same)
    ((0 1 2)
     (case side
       (0 (pixels x y "..kkkkk.." ".kkkkkkk." ".kkkkkkk." "kkkkkkkkk" ".kskskskk" ".ksssssk." "..kssk..."))
       (1 (pixels x y "..kkkkk.." ".kkkkkkk." ".kkkkkkk." ".kkkkkkk." ".kkkkkkk." ".ksssssk." "..kkkkk.."))
       (t (pixels x y "..kkkkk.." ".kkkkkkk." ".kkkkkkk." ".kkkkkkkk" ".kksskskk" ".kkssssk." "..kkkkk..")))
     (case (position style '(cap pony cat) :test #'same)
       (1 (case side (0 (pixels x (+ y 4) "k.......k" "k.......k" "k.......k" "k.......k")) (1 (pixels x (+ y 4) "...kkk..." "...kkk..." "...kkk..." "...kkk..." "....k....")) (t (pixels (- x 2) (+ y 3) ".kk" "kkk" "kkk" "kk." "k..")))
          (when (= side 0) (pixels x (+ y 4) "kkskskskk")))
       (2 (pixels x (- y 1) ".k.....k." ".kk...kk." ".ksk.ksk.") (when (= side 2) (pixels x (- y 1) "..k...k.." "..kk.kk.." )))))
    (3 (pixels x (- y 1) "....k...." "....k...." ".kkkkkkk." ".kjjjjjk." (case side (0 ".kskjskjk") (1 ".kjjjjjk.") (t ".kjjkssk.")) ".kjjjjjk." ".kjkkkjk." ".kkkkkkk."))
    (4 (pixels x y ".kkkkkkk." ".kkkkkkk." ".kkkkkkk." (if (= side 1) ".kkkkkkk." ".kskskssk") (if (= side 1) "kkkkkkkkk" "kksssssk.") (if (= side 1) ".kssssk.." ".kskkksk.") "..kkkkk.."))
    (5 (pixels x y "..kkkkk.." ".kjjjjjk." ".kjjjjjk." (if (= side 1) ".kjjjjjk." (if (= side 0) ".kkjkjjk." ".kjjkjkk.")) (if (= side 1) ".kjjjjjk." (if (= side 0) ".kkjkjjk." ".kjjkjkk.")) ".kjjjjjk." ".kjjjjjk."))
    (t (pixels x (- y 1) "...kkk..." "...kjk..." "..kkkkk.." ".kjjjjjk." (case side (1 ".kjjjjjk.") (0 ".kjsssjk.") (t ".kjjsssk.")) (case side (1 ".kjjjjjk.") (0 "kkkskkkk.") (t ".kjskskk.")) (if (= side 1) ".kjjjjjk." ".kssssk..") "..kkkkk.."))))

(defparameter *small-frames* '(ready run-down stand-up run-up run-a run-b throw reach dive))
(defun small-figure (style frame)
  (new-canvas 16 16)
  (let ((n (position frame *small-frames*)))
    (case n
      (0 (pixels 2 8 "...kjjjk...." "..kjjjjjk..." ".kskjjjksk.." ".kkkjjjkkkk." "..kjjjjjkkk." "..kjjkjjkkk." ".kjjk.kjjk.." ".kkkk.kkkk..") (small-head style 0 3 1))
      (1 (pixels 2 8 "..kkjjjkk..." ".kjjjjjjjk.." ".kskjjjksk.." "..kkjjjkk..." "...kjjjjk..." "...kjkkjk..." "...kjk.kk..." "...kkk......") (small-head style 0 3 1))
      (2 (pixels 2 8 "..kkjjjkk..." ".kjjjjjjjk.." ".kjkjjjkjk.." ".kskjjjksk.." "..kkjjjkk..." "...kjkjk...." "...kjkjk...." "...kk.kk....") (small-head style 1 3 1))
      (3 (pixels 2 8 "..kkjjjkk..." ".kjjjjjjjk.." ".kskjjjkjk.." "..kkjjjksk.." "...kjjjjk..." "...kjkkkk..." "...kjk......" "...kkk......") (small-head style 1 3 1))
      (4 (pixels 2 8 "...kjjjk...." "..kjjjjjkk.." ".kskjjjjssk." "..kkjjjkkk.." "..kjjjjjk..." ".kjjkkjjjk.." "kjjk...kjkk." "kkk....kkk..") (small-head style 2 4 1))
      (5 (pixels 2 8 "...kjjjk...." "...kjjjjk..." "...kjsjjk..." "...kjjjk...." "...kjjjk...." "...kjjkk...." "...kjjk....." "...kkkk.....") (small-head style 2 4 1))
      (6 (pixels 1 7 "...........ss." "..kkjjjjjjjssk" ".kskjjjjkkkkk." ".kskjjjjk....." "..kkjjjjk....." "..kjjjjjjk...." ".kjjkkkjjjk..." ".kjk...kkjjk.." ".kkk.....kkk..") (small-head style 2 3 0))
      (7 (pixels 1 1 "kkk........ss." "kkk.......kjsk" "kjk.......kjk." "kjjk.....kjjk." ".kjk.....kjk.." ".kjjk...kjjk..") (pixels 2 8 "..kjjjjjk..." "...kjjjk...." "...kjjjk...." "...kjjjk...." "...kjjjk...." "...kjkjk...." "...kjkjk...." "...kk.kk....") (small-head style (if (eq style 'x) 0 1) 3 2))
      (t (pixels 0 9 ".kkkkkkkk......." "kjjjjjjjjk......" "kjjjjjjjjjkkkkk." ".kkkjjjjjjjssskk" "....kkkkkkkkkkkk") (small-head style 2 7 3)))
    *canvas*))

;;; nine frames of two sprites for each style, always 36 tiles
(defconst +small-tiles+ 36)
(dolist (s *styles*)
  (asset (list 'small s)
         (loop for f in *small-frames*
               append (progn (small-figure s f) (let ((p (cons nil *kit*))) (loop for x in '(0 8) append (append (tile-bytes x 0 p) (tile-bytes x 8 p))))))))

;;; ---- heads of the larger ones: seen from behind and a little from the side --------------------------------------------------------------------------------------------------

(defun big-head (style cx cy side)
  "SIDE is 0 to the front, 1 to the back, 2 to the right."
  (flet ((k (x y rx ry) (oval *k* (+ cx x) (+ cy y) rx ry)) (s (x y rx ry) (oval *s* (+ cx x) (+ cy y) rx ry)) (j (x y rx ry) (oval *j* (+ cx x) (+ cy y) rx ry))
         (b (c x y w h) (box c (floor (+ cx x)) (floor (+ cy y)) w h)))
    (case (position style '(cap pony cat robot monster ghost bun) :test #'same)
      ((0 1 2)
       (when (same style 'pony) (case side (0 (k -5 3 2 5) (k 5 3 2 5)) (1 (k 0 6 3 6)) (t (k -6 4 3 5))))
       (s 0 1 5 5.4) (k 0 -2 5.6 4.4)
       (case side
         (0 (b *k* -6 -1 12 2) (b *k* -3 2 1 2) (b *k* 2 2 1 2))
         (1 (b *k* -5 -1 11 3) (when (same style 'pony) (k 0 3 5 4)))
         (t (b *k* 2 -1 7 2) (b *k* -5 -1 5 5) (b *k* 3 2 1 2)))
       (when (same style 'cat) (poly *k* (- cx 6) (- cy 3) (- cx 5) (- cy 10) (- cx 1) (- cy 5)) (poly *k* (+ cx 6) (- cy 3) (+ cx 5) (- cy 10) (+ cx 1) (- cy 5)) (b *s* -4 -7 1 2) (b *s* 4 -7 1 2)))
      (3 (b *k* 0 -10 1 5) (b *k* -1 -11 3 2) (b *k* -6 -6 13 12) (b *j* -5 -5 11 10) (case side (0 (b *k* -4 -2 9 4) (b *s* -3 -1 2 2) (b *s* 2 -1 2 2)) (1 (b *k* -3 -3 7 1) (b *k* -3 0 7 1)) (t (b *k* 0 -2 7 4) (b *s* 3 -1 2 2))))
      (4 (b *s* -5 -4 11 10) (b *k* -5 -6 11 5) (b *k* -7 1 2 3) (b *k* 6 1 2 3) (case side (0 (b *k* -3 1 2 2) (b *k* 2 1 2 2) (b *k* -2 4 6 1)) (1 (b *k* -5 -2 11 4)) (t (b *k* 3 1 2 2) (b *k* 2 4 4 1) (b *k* -5 -2 5 4))))
      (5 (k 0 0 6.5 7) (j 0 0 5.6 6) (case side (0 (b *k* -3 -1 2 4) (b *k* 2 -1 2 4)) (1 nil) (t (b *k* 0 -1 2 4) (b *k* 4 -1 1 4))))
      (t (k 0 -7 3.4 3) (j 0 -7 2.4 2) (k 0 0 6.4 6.4) (j 0 -0.5 5.4 5.4) (case side (0 (s 0 1 4 4) (rim *k* (- cx 4) cy 4 3) (rim *k* (+ cx 1) cy 4 3)) (1 nil) (t (s 2 1 3.4 4) (rim *k* (+ cx 1) cy 4 3) (b *k* -3 0 4 1)))))))

;;; ---- at the plate: 48 by 48, the plate is to the right -------------------------------------------------------------------------------------------------------------------------------

(defun limb (c x0 y0 x1 y1 w) (line *k* (- x0 1) (- y0 1) (- x1 1) (- y1 1) (+ w 2)) (line c x0 y0 x1 y1 w))
(defun bat (x0 y0 x1 y1)
  (line *k* (- x0 1) (- y0 1) (- x1 1) (- y1 1) 4) (line *s* x0 y0 x1 y1 2)
  (let ((mx (round (+ x0 (* 0.45 (- x1 x0))))) (my (round (+ y0 (* 0.45 (- y1 y0)))))) (line *k* (- mx 1) (- my 1) (- x1 1) (- y1 1) 5) (line *s* mx my x1 y1 3)))
(defun batter-figure (style frame)
  (new-canvas 48 48)
  (flet ((legs (a b) (limb *j* 14 30 a 43 4) (limb *j* 19 30 b 43 4) (box *k* (- a 1) 45 7 3) (box *k* (- b 1) 45 7 3))
         (torso (x) (poly *k* (- x 6) 15 (+ x 6) 15 (+ x 7) 32 (- x 7) 32) (poly *j* (- x 5) 16 (+ x 5) 16 (+ x 6) 30 (- x 6) 30) (box *k* (- x 6) 29 12 1)))
    (ecase frame
      (0 (bat 25 18 32 2) (legs 9 22) (torso 16) (big-head style 16 10 2) (limb *j* 13 19 19 23 3) (limb *j* 19 23 24 19 2) (box *s* 23 17 4 4))
      (1 (bat 13 19 4 8) (legs 9 25) (torso 16) (big-head style 18 10 2) (limb *j* 20 20 15 22 3) (box *s* 12 18 4 4))
      (2 (legs 8 26) (torso 17) (big-head style 18 10 2) (limb *j* 18 20 26 23 3) (bat 28 23 46 24) (box *s* 26 22 5 4))
      (3 (legs 8 26) (torso 17) (big-head style 18 10 2) (bat 21 17 6 13) (limb *j* 20 21 23 17 3) (box *s* 20 15 5 4))
      (4 (legs 10 22) (torso 16) (big-head style 17 10 2) (limb *j* 17 21 26 24 3) (bat 24 25 42 23) (box *s* 26 23 3 3) (box *s* 34 23 3 3))))
  (list 48 48 *canvas*))

;;; ---- on the mound: 32 by 32 -------------------------------------------------------------------------------------------------------------------------------------------------

(defun pitcher-figure (style frame)
  (new-canvas 32 32)
  (flet ((torso (x y) (poly *k* (- x 5) y (+ x 5) y (+ x 5) (+ y 10) (- x 5) (+ y 10)) (poly *j* (- x 4) (+ y 1) (+ x 4) (+ y 1) (+ x 4) (+ y 9) (- x 4) (+ y 9)))
         (leg (x0 y0 x1 y1) (limb *j* x0 y0 x1 y1 3) (box *k* (- x1 1) y1 5 2)))
    (ecase frame
      (0 (leg 12 21 11 29) (leg 17 21 17 29) (torso 15 12) (limb *j* 11 15 14 19 2) (limb *j* 20 15 17 19 2) (oval *k* 16 19 3 2.6) (big-head style 15 7 0))
      (1 (leg 13 21 13 29) (limb *j* 17 21 21 20 3) (limb *j* 21 20 20 25 3) (box *k* 19 26 5 2) (torso 15 12) (limb *j* 11 14 13 10 2) (limb *j* 20 14 17 10 2) (oval *k* 16 11 3 2.6) (big-head style 15 7 0))
      (2 (leg 12 21 8 28) (leg 17 21 20 29) (torso 14 13) (limb *j* 19 15 25 18 2) (oval *k* 26 18 3 3) (limb *j* 10 15 5 9 2) (box *s* 4 5 3 3) (big-head style 15 8 0))
      (3 (leg 12 22 6 26) (leg 17 22 18 29) (torso 15 14) (limb *j* 20 16 23 21 2) (oval *k* 24 22 3 3) (limb *j* 11 17 15 24 2) (box *s* 14 25 3 3) (big-head style 16 9 0))))
  (list 32 32 *canvas*))
(dolist (s *styles*)
  (format t "~&~A: ~D and ~D tiles~%" s
          (make-cut (list 'batter s) *kit* (loop for f below 5 collect (batter-figure s f)))
          (make-cut (list 'pitcher s) *kit* (loop for f below 4 collect (pitcher-figure s f)) :most 24)))

;;; ---- the catcher from behind, and the ball ------------------------------------------------------------------------------------------------------------------------------------------

(defun catcher-figure (mitt)
  (new-canvas 32 32)
  (oval *k* 9 23 6 5) (oval *j* 9 23 5 4) (oval *k* 22 23 6 5) (oval *j* 22 23 5 4) (box *k* 4 27 8 3) (box *k* 20 27 8 3)
  (poly *k* 9 11 22 11 24 25 7 25) (poly *j* 10 12 21 12 23 24 8 24) (box *k* 12 13 1 10) (box *k* 19 13 1 10) (box *k* 10 18 12 1)
  (oval *k* 15.5 8 5.6 5.4) (box *s* 13 11 6 1) (box *j* 11 7 10 1)
  (when mitt (limb *j* 22 14 26 11 2) (oval *k* 27 8 4 4) (oval *s* 27 8 2 2))
  (list 32 32 *canvas*))
(make-cut 'catcher *kit* (list (catcher-figure nil) (catcher-figure t)) :most 14)

(defparameter *bits* '(ball-1 ball-2 ball-3 shade mark arrow spark-1 spark-2))
(defparameter *bit-kit* '(#xF8F8F8 #xF05838 #x103018))  ; white, red, and the dark of a shadow
(asset 'bits
       (loop for b in *bits*
             append (progn (new-canvas 8 16)
                           (destructuring-bind (w r k) *bit-kit*
                             (case (position b *bits*)
                               (0 (box w 3 3 2 2)) (1 (box w 2 3 4 2) (box w 3 2 2 4)) (2 (oval w 3.5 3.5 3) (box r 2 2 1 3) (box r 5 3 1 2))
                               (3 (box k 2 3 4 2) (box k 3 2 2 4)) (4 (line r 0 0 7 7) (line r 0 7 7 0)) (5 (poly w 0 0 7 0 4 5 3 5) (box r 2 1 4 1) (box r 3 2 2 2))
                               (6 (line w 3 0 3 7) (line w 0 3 7 3)) (t (line w 0 0 7 7) (line w 0 7 7 0))))
                           (append (tile-bytes 0 0 (cons nil *bit-kit*)) (tile-bytes 0 8 (cons nil *bit-kit*))))))
(defun bit-tile (name) (+ 224 (* 2 (or (position name *bits* :test #'same) (error "No bit ~S" name)))))
