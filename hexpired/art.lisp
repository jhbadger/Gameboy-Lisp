;;;; art.lisp -- what is drawn more than once: the hat, the spectacles, the cat, Philomena, Griselda, trees, hens and other neighbors.

(in-package :gb-user)

(defparameter *cream* #xF8E8B0) (defparameter *gold* #xF8C838) (defparameter *red* #xD04048) (defparameter *orange* #xF08030) (defparameter *pink* #xF8A0C0)
(defparameter *skin* #xF8D0A8) (defparameter *robe* #x8848B0) (defparameter *robe-2* #xB078D8) (defparameter *teal* #x188878) (defparameter *teal-2* #x50C0A0)
(defparameter *wood* #xB87840) (defparameter *wood-2* #x885028) (defparameter *wood-3* #xE0A860) (defparameter *night* #x182050) (defparameter *night-2* #x283878) (defparameter *night-3* #x4858A8)
(defparameter *green* #x2C6840) (defparameter *green-2* #x489058) (defparameter *green-3* #x88C070) (defparameter *gray* #x9898B8) (defparameter *gray-2* #x606088) (defparameter *gray-3* #xD0D0E0)
(defparameter *stone* #x584878) (defparameter *stone-2* #x403060) (defparameter *stone-3* #x786898)

;;; ---- small things ---------------------------------------------------------------------------------------------------------------------------------

(defun hat (x y k)
  "Philomena's hat: crooked, purple, patched.  The middle of its brim is at X, Y, and its brim is 20 K wide."
  (flet ((s (n) (* n k)))
    (opoly *robe* (- x (s 6)) y (- x (s 3)) (- y (s 9)) (+ x (s 1)) (- y (s 13)) (+ x (s 8)) (- y (s 14)) (+ x (s 5)) (- y (s 10)) (+ x (s 6)) y)
    (poly *orange* (- x (s 5.5)) (- y (s 1)) (- x (s 5)) (- y (s 3.4)) (+ x (s 5)) (- y (s 3.4)) (+ x (s 5.5)) (- y (s 1)))
    (when (>= k 1) (obox *gold* (- x (s 1.5)) (- y (s 4)) (s 3.4) (s 3.4)) (box *robe-2* (- x (s 1)) (- y (s 9)) (ceiling (s 2)) (ceiling (s 2))))
    (ooval *robe* x (+ y (s 0.6)) (s 10) (max 1 (s 1.4)))))
(defun specs (x y &optional (r 4) (mood 'calm))
  "Round spectacles with eyes behind them, their bridge at X, Y."
  (dolist (cx (list (- x r 1) (+ x r 1)))
    (oval *ink* cx y (+ r 1)) (oval *w* cx y r)
    (case mood
      (shock (box *ink* (- cx 1) (- y 1) 2 2))
      (shut (box *ink* (- cx (floor r 2)) y r 1))
      (happy (line *ink* (- cx 2) y cx (- y 2)) (line *ink* cx (- y 2) (+ cx 2) y))
      (t (box *ink* (- cx (if (> r 3) 1 0)) (- y 1) (if (> r 3) 3 2) (if (> r 3) 3 2)))))
  (box *ink* (- x 1) (- y 1) 3 1))
(defun moon (x y r sky) (oval *cream* x y r) (oval sky (+ x (* r 0.45)) (- y (* r 0.25)) (* r 0.8)))
(defun full-moon (x y r) (oval *cream* x y r) (oval *wood-3* (- x (* r 0.3)) (- y (* r 0.2)) (* r 0.2)) (oval *wood-3* (+ x (* r 0.35)) (+ y (* r 0.35)) (* r 0.28)))
(defun cat (x y &optional (mood 'asleep))
  "Mr. Pemberton, gray and disappointed; X, Y is the middle of the bottom."
  (let ((g #x606088) (g2 #x9898B8))
    (if (eq mood 'asleep)
        (progn (ooval g x (- y 6) 14 6) (oline g (+ x 6) (- y 2) (- x 8) (- y 2) 3) (ooval g (- x 9) (- y 8) 6 5) (opoly g (- x 14) (- y 11) (- x 14) (- y 17) (- x 9) (- y 13)) (opoly g (- x 8) (- y 13) (- x 4) (- y 17) (- x 4) (- y 10))
               (box *ink* (- x 13) (- y 8) 3 1) (box *ink* (- x 8) (- y 8) 3 1) (box *pink* (- x 10) (- y 6) 2 1) (loop for i below 3 do (box g2 (+ x (* 4 i)) (- y 11) 2 4)))
        (progn (oline g (+ x 9) (- y 3) (+ x 13) (- y 14) 3) (ooval g x (- y 8) 9 8) (oval g2 x (- y 6) 4 5) (ooval g x (- y 20) 9 7) (opoly g (- x 9) (- y 23) (- x 9) (- y 32) (- x 3) (- y 26)) (opoly g (+ x 9) (- y 23) (+ x 9) (- y 32) (+ x 3) (- y 26))
               (oval *gold* (- x 4) (- y 20) 2.4 2.2) (oval *gold* (+ x 4) (- y 20) 2.4 2.2) (box *ink* (- x 4) (- y 21) 1 3) (box *ink* (+ x 4) (- y 21) 1 3) (box g (- x 7) (- y 23) 15 2) (box *pink* (- x 1) (- y 17) 2 1) (box *ink* (- x 3) (- y 15) 6 1)))))
(defun hen (x y &optional (c *w*) (way 1))
  "Feet at X, Y; WAY is where she looks."
  (flet ((p (n) (+ x (* way n))))
    (line *orange* (p -2) (- y 4) (p -2) y) (line *orange* (p 2) (- y 4) (p 2) y)
    (opoly c (p -12) (- y 18) (p -5) (- y 13) (p 4) (- y 13) (p 4) (- y 4) (p -6) (- y 4))
    (ooval c (p 0) (- y 9) 8 6) (ooval c (p 7) (- y 17) 4 5) (box c (min (p 2) (p 8)) (- y 14) 7 5) (oval *red* (p 6) (- y 23) 3 2) (oval *red* (p 9) (- y 13) 1 2)
    (poly *gold* (p 11) (- y 19) (p 15) (- y 17) (p 11) (- y 15)) (box *ink* (p 8) (- y 19) 1 2) (line (if (= c *w*) *gray-3* *wood-2*) (p -5) (- y 9) (p 1) (- y 7) 2)))
(defun tree (x y w h &optional (c *green*) (c2 *green-2*))
  (obox *wood-2* (- x (floor w 10)) (- y 14) (floor w 5) 14)
  (ooval c x (- y 12 (/ h 2)) (/ w 2) (/ h 2)) (oval c2 (- x (/ w 8)) (- y 14 (* h 0.6)) (/ w 4) (/ h 4)))
(defun bare-tree (x y h &optional (c #x302848))
  (poly c (- x 5) y (- x 2) (- y h) (+ x 2) (- y h) (+ x 6) y) (line c x (- y (* h 0.6)) (- x 16) (- y (* h 0.95)) 3) (line c x (- y (* h 0.7)) (+ x 15) (- y (* h 1.05)) 3) (line c (- x 9) (- y (* h 0.78)) (- x 9) (- y (* h 1.1)) 2) (line c (+ x 9) (- y (* h 0.88)) (+ x 18) (- y (* h 0.8)) 2))
(defun planks (c line x y w h &optional (step 10)) (box c x y w h) (loop for i from x below (+ x w) by step do (box line i y 1 h)))
(defun boards (c line x y w h &optional (step 8)) (box c x y w h) (loop for j from y below (+ y h) by step for k from 0 do (box line x j w 1) (loop for i from (+ x (if (oddp k) 12 28)) below (+ x w) by 34 do (box line i j 1 step))))
(defun stones (c line light x y w h &optional (bw 16) (bh 8))
  (box c x y w h)
  (loop for j from y below (+ y h) by bh for k from 0
        do (box line x j w 1) (loop for i from (+ x (if (oddp k) (floor bw 2) 0)) below (+ x w) by bw do (box line i j 1 (min bh (- (+ y h) j))) (when (< (chance 6) 2) (box light (+ i 3) (+ j 2) (- bw 7) 1)))))
(defun door (c x y w h) (obox c x y w h) (loop for i from (+ x 5) below (+ x w -2) by 6 do (box *ink* i (1+ y) 1 (- h 2))) (oval *gold* (+ x w -5) (+ y (floor h 2)) 1.6))
(defun teapot (x y &optional (c *w*) (c2 *pink*))
  "X, Y is the middle of its foot."
  (ooval c (+ x 11) (- y 9) 5 5) (oline c (- x 9) (- y 6) (- x 15) (- y 13) 2) (ooval c x (- y 8) 10 7) (box *ink* (- x 7) (- y 1) 15 1) (box c2 (- x 9) (- y 9) 19 2) (ooval c x (- y 15) 6 2) (ooval c2 x (- y 18) 1.5))
(defun candle (x y) (obox *cream* (- x 1) (- y 8) 4 8) (oval *orange* (+ x 0.5) (- y 11) 1.6 2.6) (box *gold* x (- y 11) 1 2))
(defun toadstool (x y &optional (k 1))
  (obox *cream* (- x (* 3 k)) (- y (* 8 k)) (* 7 k) (* 8 k)) (ooval *red* x (- y (* 9 k)) (* 9 k) (* 5 k)) (box *ink* (- x (* 8 k)) (- y (* 7 k) -1) (* 17 k) 1) (loop for (a b) in '((-5 -9) (1 -12) (5 -8)) do (oval *w* (+ x (* k a)) (+ y (* k b)) (* 1.5 k) (* 1.3 k))))
(defun toad (x y &optional (k 1))
  (flet ((o (c a b r s) (ooval c (+ x (* k a)) (+ y (* k b)) (* k r) (* k s))))
    (o *green-2* -9 -3 4 3) (o *green-2* 9 -3 4 3) (o *green-3* 0 -6 10 6) (o *green-3* -5 -12 3 3) (o *green-3* 5 -12 3 3)
    (loop for a in '(-5 5) do (oval *w* (+ x (* k a)) (- y (* k 12)) (* 2 k)) (box *ink* (+ x (* k a) -1) (- y (* k 12) 1) (* 2 k) (* 2 k))) (line *ink* (- x (* 7 k)) (- y (* 6 k)) x (- y (* 4 k))) (line *ink* x (- y (* 4 k)) (+ x (* 7 k)) (- y (* 6 k)))))
(defun cow (x y &optional (c2 #x404060))
  "Seen from the side, looking left; X, Y is under her middle."
  (loop for a in '(-17 -11 11 17) do (obox *w* (+ x a -2) (- y 12) 6 12) (box *ink* (+ x a -2) (- y 3) 6 3))
  (path *ink* 1 (+ x 21) (- y 28) (+ x 27) (- y 24) (+ x 27) (- y 12)) (box *ink* (+ x 26) (- y 13) 3 4)
  (ooval *pink* (+ x 8) (- y 11) 5 3) (ooval *w* x (- y 21) 22 11) (oval c2 (+ x 6) (- y 26) 7 5) (oval c2 (- x 9) (- y 18) 5 5) (oval c2 (+ x 18) (- y 17) 3 4)
  (poly *cream* (- x 31) (- y 41) (- x 29) (- y 34) (- x 26) (- y 35)) (poly *cream* (- x 15) (- y 41) (- x 17) (- y 34) (- x 20) (- y 35))
  (ooval *w* (- x 34) (- y 33) 4 2) (ooval *w* (- x 12) (- y 33) 4 2) (ooval *w* (- x 23) (- y 29) 9 8) (oval c2 (- x 19) (- y 32) 4 4) (ooval *pink* (- x 23) (- y 23) 8 4) (box *ink* (- x 27) (- y 24) 2 2) (box *ink* (- x 21) (- y 24) 2 2)
  (box *w* (- x 28) (- y 32) 3 3) (box *w* (- x 20) (- y 32) 3 3) (box *ink* (- x 27) (- y 32) 2 3) (box *ink* (- x 20) (- y 32) 2 3))
(defun ewe (x y &optional (k 1))
  "Looking left."
  (flet ((o (c a b r &optional (s r)) (ooval c (+ x (* k a)) (+ y (* k b)) (* k r) (* k s))) (i (c a b r &optional (s r)) (oval c (+ x (* k a)) (+ y (* k b)) (* k r) (* k s))))
    (dolist (a '(-8 -4 5 9)) (box *ink* (+ x (* k a)) (- y (* 8 k)) (* 2 k) (* 8 k)))
    (loop for (a b r) in '((-10 -14 5) (-5 -19 5) (2 -20 5) (9 -18 5) (12 -12 5) (5 -9 5) (-4 -9 5) (-10 -11 4)) do (o *w* a b r)) (i *w* 0 -14 12 7) (loop for (a b) in '((-3 -15) (4 -17) (7 -12) (0 -11)) do (i *gray-3* a b 2 1))
    (o *ink* -15 -20 5 6) (o *ink* -21 -22 3 1.5) (o *ink* -9 -22 3 1.5) (o *w* -15 -26 4 2) (i *w* -17 -21 1.5) (i *w* -13 -21 1.5)))
(defun skeleton (x y &optional hatted)
  "Sitting on a chair, very patient; X, Y is where its feet are."
  (box *wood* (- x 10) (- y 40) 3 40) (box *wood* (- x 10) (- y 18) 20 4) (box *wood* (+ x 6) (- y 16) 3 16)
  (box *w* (- x 2) (- y 32) 3 14) (loop for j from 30 above 21 by 3 do (box *w* (- x 6) (- y j) 11 1)) (line *w* (- x 1) (- y 19) (+ x 6) (- y 18) 2) (line *w* (+ x 6) (- y 18) (+ x 6) (- y 2) 2) (box *w* (+ x 5) (- y 2) 6 2) (line *w* (- x 5) (- y 31) (- x 6) (- y 20) 2) (line *w* (- x 6) (- y 20) (+ x 3) (- y 22) 2)
  (ooval *w* x (- y 41) 7 7) (obox *w* (- x 4) (- y 37) 9 5) (box *ink* (- x 4) (- y 43) 3 4) (box *ink* (+ x 2) (- y 43) 3 4) (box *ink* x (- y 38) 1 2) (loop for i from -2 to 2 by 2 do (box *ink* (+ x i) (- y 35) 1 2))
  (when hatted (hat x (- y 47) 0.9)))
(defun broom (x y way)
  (flet ((p (n) (+ x (* way n)))) (oline *wood* (p -26) y (p 30) (- y 4) 2) (opoly *gold* (p -22) (- y 3) (p -46) (- y 9) (p -48) (+ y 9) (p -22) (+ y 4)) (loop for j in '(-5 0 5) do (line *wood-2* (p -25) (+ y (floor j 3)) (p -45) (+ y j))) (box *red* (min (p -26) (p -23)) (- y 4) 3 9)))

;;; ---- people ---------------------------------------------------------------------------------------------------------------------------------------

(defun frizz (x y r) "Hair that has given up." (loop for (a b s) in '((-11 -4 6) (11 -4 6) (-14 3 6) (14 3 6) (-13 11 5) (13 11 5) (-6 -9 5) (6 -9 5)) do (ooval *orange* (+ x (* a r)) (+ y (* b r)) (* s r))) (loop for (a b s) in '((-11 -4 6) (11 -4 6) (-14 3 6) (14 3 6) (-13 11 5) (13 11 5)) do (oval *orange* (+ x (* a r)) (+ y (* b r)) (* s r)) (oval *gold* (+ x (* a r) -1) (+ y (* b r) -1) 1.6)))
(defun philomena-head (x y &key (mood 'calm) (skin *skin*) (hatted t) (hair t) (mouth 'o))
  "X, Y is the middle of her face."
  (when hair (frizz x y 1))
  (ooval skin x y 11 11)
  (specs x (- y 1) 4 mood)
  (box #xD88868 (- x 1) (+ y 3) 3 1) (loop for (a b) in '((-7 5) (-5 6) (6 6) (8 5)) do (ink-dot (+ x a) (+ y b) #xD88868))
  (case mouth
    (o (ooval *red* x (+ y 7) 2 2)) (smile (line *ink* (- x 4) (+ y 5) (- x 1) (+ y 8)) (box *ink* (- x 1) (+ y 8) 3 1) (line *ink* (+ x 1) (+ y 8) (+ x 4) (+ y 5)))
    (wobble (path *ink* 1 (- x 5) (+ y 7) (- x 2) (+ y 6) (+ x 1) (+ y 8) (+ x 5) (+ y 6))) (none))
  (when hatted (hat x (- y 9) 1.5)))
(defun philomena-body (x y &key (arms 'up) (h 40))
  "The robe, its neck at X, Y."
  (opoly *robe* (- x 7) y (+ x 7) y (+ x 22) (+ y h) (- x 22) (+ y h)) (poly *robe-2* (+ x 3) (+ y 2) (+ x 7) (+ y 2) (+ x 20) (+ y h -1) (+ x 13) (+ y h -1))
  (obox *orange* (- x 10) (+ y 24) 8 8) (box *ink* (- x 11) (+ y 26) 2 1) (box *ink* (- x 3) (+ y 29) 2 1) (box *gold* (- x 10) (+ y 14) 21 3) (obox *gold* (- x 3) (+ y 12) 7 7)
  (case arms
    (up (oline *robe* (- x 8) (+ y 4) (- x 26) (- y 6) 5) (oline *robe* (+ x 5) (+ y 4) (+ x 24) (- y 6) 5) (ooval *skin* (- x 26) (- y 9) 4) (ooval *skin* (+ x 28) (- y 9) 4))
    (down (oline *robe* (- x 9) (+ y 4) (- x 18) (+ y 20) 5) (oline *robe* (+ x 5) (+ y 4) (+ x 15) (+ y 20) 5) (ooval *skin* (- x 16) (+ y 25) 3) (ooval *skin* (+ x 18) (+ y 25) 3))
    (none)))
(defun philomena (x y &key (mood 'calm) (mouth 'smile) (arms 'down)) (philomena-body x (+ y 11) :arms arms) (philomena-head x y :mood mood :mouth mouth))
(defun griselda (x y &key (mood 'smug) wand)
  "Tall, neat and pleased with herself; X, Y is the middle of her face."
  (opoly #x302848 (- x 9) (- y 6) (+ x 9) (- y 6) (+ x 13) (+ y 24) (- x 13) (+ y 24)) (box *w* (+ x 7) (- y 2) 2 24)
  (opoly *teal* (- x 5) (+ y 9) (+ x 5) (+ y 9) (+ x 9) (+ y 24) (+ x 8) (+ y 34) (+ x 16) (+ y 62) (- x 16) (+ y 62) (- x 8) (+ y 34) (- x 9) (+ y 24)) (poly *teal-2* (- x 1) (+ y 26) (+ x 3) (+ y 26) (+ x 9) (+ y 61) (- x 2) (+ y 61))
  (if wand
      (progn (oline *teal* (- x 8) (+ y 14) (- x 22) (+ y 8) 4) (ooval *skin* (- x 23) (+ y 8) 3) (line *ink* (- x 25) (+ y 6) (- x 34) (- y 2) 2) (oval *gold* (- x 35) (- y 3) 4) (oval *w* (- x 35) (- y 3) 2))
      (progn (oline *teal* (- x 8) (+ y 14) (- x 14) (+ y 24) 4) (oline *teal* (- x 13) (+ y 25) (- x 5) (+ y 28) 3)))
  (oline *teal* (+ x 6) (+ y 14) (+ x 13) (+ y 24) 4) (oline *teal* (+ x 12) (+ y 26) (+ x 5) (+ y 29) 3)
  (ooval *skin* x y 7 8) (box *ink* (- x 5) (- y 2) 4 2) (box *ink* (+ x 2) (- y 2) 4 2) (box *teal-2* (- x 4) (- y 1) 2 1) (box *teal-2* (+ x 3) (- y 1) 2 1)
  (if (eq mood 'angry) (progn (line *ink* (- x 6) (- y 6) (- x 2) (- y 4)) (line *ink* (+ x 6) (- y 6) (+ x 2) (- y 4)) (box *red* (- x 2) (+ y 4) 5 3)) (progn (box *ink* (- x 5) (- y 5) 4 1) (box *ink* (+ x 2) (- y 6) 4 1) (box *red* (- x 2) (+ y 4) 5 1) (box *red* (+ x 2) (+ y 3) 1 1)))
  (opoly #x302848 (- x 6) (- y 7) (- x 1) (- y 27) (+ x 1) (- y 27) (+ x 6) (- y 7)) (box *teal-2* (- x 5) (- y 11) 11 3) (ooval #x302848 x (- y 7) 14 1.6))
