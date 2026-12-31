;;;; art-jungle.lisp -- a forest with a cellar, zippers that bite, and Kana, who came prepared.

(in-package :gb-user)

(defparameter *path* #xE8C078) (defparameter *path-dark* #xB88848) (defparameter *earth* #x583020) (defparameter *cave* #x281828)
(defun jungle-ground ()
  "From row 72 to 128."
  (box *path* 0 72 160 16) (box #x58A848 0 72 160 3) (loop for x from 0 below 160 by 5 for h in '(2 4 3 1 4 2 3 1 2 4 3 1 4 2 1 3 2 4 1 3 4 2 3 1 2 4 3 1 4 2 1 3) do (box #x58A848 x 74 2 h))
  (loop for (x y) in '((12 80) (30 84) (52 79) (69 85) (97 80) (121 84) (140 79) (152 85)) do (box *path-dark* x y 3 1))
  (box *path-dark* 0 86 160 2) (box *earth* 0 88 160 8)
  (loop for (x y) in '((6 90) (26 92) (44 90) (66 92) (92 90) (110 92) (130 90) (150 92)) do (box #x885030 x y 5 2))
  (box *cave* 0 96 160 24) (loop for x from 0 below 160 by 16 for h in '(4 2 5 3 1 4 6 2 3 5) do (poly *earth* x 95 (+ x 10) 95 (+ x 5) (+ 95 h)))
  (loop for (x y) in '((10 108) (40 113) (62 104) (100 110) (128 105) (149 113)) do (box #x403048 x y 2 1))
  (box #xA06838 0 119 160 2) (box *earth* 0 121 160 23) (loop for x from 4 below 160 by 20 do (box #x885030 x 124 6 2)))
(defun jungle-canopy ()
  (box #x103828 0 0 160 72)
  (loop for x from 0 below 160 by 16 for h in '(52 44 56 48 60 46 54 50 58 44) do (box #x184838 x h 16 (- 72 h)) (oval #x184838 (+ x 8) h 8 7))
  (box #x286838 0 0 160 24) (loop for x from 0 below 176 by 16 for h in '(24 20 26 22 25 19 24 21 27 20 24) do (oval #x286838 x h 10 9))
  (loop for x from 4 below 176 by 16 for h in '(12 16 11 15 13 17 12 14 16 11 13) do (oval #x48A048 x h 7 5) (oval #x80C850 (- x 1) (- h 2) 4 2) (oval #x48A048 (+ x 8) (- h 11) 7 4))
  (box #x103828 0 0 160 1))
(defun trunk-part (w)
  (let ((m (/ (1- w) 2.0)) (r (- (/ w 2.0) 3)))
    (drawn w 48 (box #x103828 0 0 w 48) (loop for y from 0 below 8 do (box #x286838 0 y w 1)) (oval #x286838 m 8 (- m 1) 4)
           (box #x402818 (floor (- m r)) 9 (ceiling (* 2 r)) 39) (box #x906038 (floor (- m r -1)) 9 (- (ceiling (* 2 r)) 2) 39) (box #xC08850 (floor (- m r -2)) 9 2 39)
           (loop for (dx y) in '((2 16) (0 24) (2 33) (1 41)) do (box #x402818 (floor (+ m dx)) y 2 3))
           (poly #x906038 (- m r 1) 47 (+ m r 1) 47 m 38) (box #x184838 0 47 2 1))))
(flet ((g (w h x y &rest more) (declare (ignore more)) (let ((c (drawn 160 144 (jungle-ground)))) (drawn w h (dotimes (j h) (dotimes (i w) (ink-dot i j (aref c (+ x i (* 160 (+ y j)))))))))))
  (flet ((pool (light middle dark r &optional water)
           (let ((*canvas* (g 96 16 32 72)) (*wide* 96) (*high* 16))
             (oval #x583020 47.5 9 (+ r 1) 6.4) (oval dark 47.5 9.6 (- r 1) 5.6) (oval middle 47.5 10.4 (- r 4) 4)
             (when water (loop for (x y) in '((-30 9) (-12 11) (8 9) (24 12) (32 8)) do (when (< (abs x) (- r 9)) (box light (+ 47 x) y 6 1))))
             (unless water (loop for (x y) in '((-24 9) (4 11) (20 9)) do (when (< (abs x) (- r 7)) (oval light (+ 47 x) y 2.4 1.2))))
             *canvas*))
         (pit (w) (let ((*canvas* (g w 16 72 72)) (*wide* w) (*high* 16)) (oval *path-dark* (/ (1- w) 2.0) 9 (- (/ w 2.0) 1) 6) (oval *cave* (/ (1- w) 2.0) 10 (- (/ w 2.0) 2.4) 4.6) *canvas*)))
    (new-canvas 160 144) (jungle-canopy) (jungle-ground)
    (make-scene 'jungle (copy-seq *canvas*)
                (list (list 'trunk-16 (trunk-part 16) 16 48) (list 'trunk-24 (trunk-part 24) 24 48)
                      (list 'pit (pit 24) 24 16)
                      (list 'shaft (drawn 16 32 (box *cave* 0 0 16 32) (box *earth* 0 0 1 8) (box *earth* 15 0 1 8) (loop for x in '(3 11) do (box #xC08850 x 0 2 31)) (loop for y from 1 below 32 by 5 do (box #xE8C078 3 y 10 2)) (box #xA06838 0 31 16 1)) 16 32)
                      (list 'wall (drawn 16 24 (box #x802830 0 0 16 24) (loop for y from 0 below 24 by 6 for o in '(0 4 0 4) do (box #xD87058 0 (+ y 1) 16 4) (loop for x from o below 16 by 8 do (box #x802830 x y 1 6)))) 16 24)
                      (list 'pond (pool #xD0F0F8 #x4898D8 #x2868A8 45 t) 96 16)
                      (list 'tar (pool #x787090 #x302840 #x181020 45) 96 16) (list 'tar-3 (pool #x787090 #x302840 #x181020 34) 96 16) (list 'tar-2 (pool #x787090 #x302840 #x181020 23) 96 16) (list 'tar-1 (pool #x787090 #x302840 #x181020 12) 96 16) (list 'tar-0 (g 96 16 32 72) 96 16)
                      (list 'fern (drawn 24 16 (box #x184838 0 0 24 16) (box #x103828 0 0 24 0) (loop for x from 1 below 24 by 3 for h in '(8 3 6 1 5 2 7 9) do (line #x48A048 12 15 x h) (line #x80C850 12 15 (+ x 1) (+ h 3)))) 24 16)
                      (list 'flowers (drawn 16 16 (box #x184838 0 0 16 16) (loop for (x y c) in '((3 9 #xF898B0) (8 5 #xF8F8F8) (12 10 #xF898B0)) do (line #x48A048 x y x 15) (oval c x y 2.2) (ink-dot x y #xF8C830))) 16 16)))))

(flet ((kana (name &rest how) (figure name 16 32 (apply #'person 'kana 7 25 how))))
  (kana 'jungle-stand) (kana 'jungle-run-0 :arms '((4 2) (-4 3)) :legs '((-5 3) (4 5))) (kana 'jungle-run-1 :arms '((2 4) (0 4)) :legs '((-1 4) (1 5))) (kana 'jungle-run-2 :arms '((-4 3) (4 2)) :legs '((4 5) (-5 3)))
  (kana 'jungle-jump :arms '((5 -3) (-4 -2)) :legs '((-6 2) (5 2))) (kana 'jungle-swing :arms '((2 -8) (1 -7)) :legs '((-5 3) (-2 5)))
  (kana 'jungle-climb-0 :look 'back :arms '((4 -4) (-4 1)) :legs '((-2 5) (2 3))) (kana 'jungle-climb-1 :look 'back :arms '((4 1) (-4 -4)) :legs '((-2 3) (2 5)))
  (kana 'jungle-hit :arms '((6 -2) (-6 -2)) :legs '((-4 5) (4 5)) :head-down 1))
(defun spool (turn)
  (oval *ink* 7.5 8.5 7.6 7.5) (oval #xE8C078 7.5 8.5 6.6 6.5) (oval #xA06838 7.5 8.5 4.8 4.7) (oval #xE04858 7.5 8.5 3.9 3.8)
  (loop for k below 3 for a = (+ (* k 2.09) (* turn 0.7)) do (line *ink* (round (+ 7.5 (* 2 (cos a)))) (round (+ 8.5 (* 2 (sin a)))) (round (+ 7.5 (* 5.5 (cos a)))) (round (+ 8.5 (* 5.5 (sin a)))))))
(dotimes (i 3) (figure (list 'jungle-spool i) 16 16 (spool i)))
(dotimes (i 2) (figure (list 'jungle-iron i) 16 16 (poly *ink* 0 15 1 9 6 5 15 5 15 15) (poly #x90A0B8 1 13 2 10 7 7 14 7 14 13) (box #xE04858 6 1 9 3) (box *ink* 12 3 2 3) (box *ink* 6 4 9 1) (box #xF8F8F8 7 8 5 1)
                       (loop for (x h) in (if (= i 0) '((2 3) (6 2) (10 3)) '((3 2) (7 3) (12 2))) do (box #xF8F8F8 x (- 4 h) 1 h))))
(dotimes (i 2) (figure (list 'jungle-tape i) 16 16 (oval *ink* 10 11 5.4 4.8) (oval #xF8C830 10 11 4.4 3.8) (oval *ink* 10 11 1.6) (path *ink* 4 6 12 3 9 (if (= i 0) 4 3) 4 1 (if (= i 0) 4 3)) (path #xF8C830 2 7 13 4 10 (if (= i 0) 5 4) 5 2 (if (= i 0) 5 4)) (box *ink* 3 (if (= i 0) 5 4) 1 1) (when (= i 1) (box #xE04858 0 6 2 1))))
(dotimes (i 2) ; a scorpion that is a safety pin
  (figure (list 'jungle-pin i) 16 16 (path *ink* 3 1 13 12 13 14 9 12 5 8 5) (path #xD0E0F0 1 2 14 13 14 15 10 13 6 9 6) (path #xF8F8F8 1 3 14 9 14) (oval *ink* 3 12 3 3) (oval #x58A8E8 3 12 2 2) (box *ink* 2 11 1 2)
          (loop for x from (+ 5 i) below 14 by 3 do (box *ink* x 15 1 1))))
(loop for open in '(nil t) for name in '(jungle-zip-shut jungle-zip-open)      ; a crocodile that is a zipper
      do (figure name 24 16
           (if open
               (progn (poly *ink* 0 1 14 10 14 13 0 5) (poly #x58B858 1 3 13 11 13 12 1 4) (loop for i from 0 below 5 do (box #xF8F8F8 (+ 1 (* i 2)) (+ 5 i) 1 2)) (box *ink* 0 12 24 4) (box #x58B858 1 13 22 3) (loop for x from 1 below 12 by 3 do (box #xF8F8F8 x 11 2 2)))
               (progn (box *ink* 0 9 24 7) (box #x58B858 1 10 22 6) (loop for x from 1 below 14 by 2 do (box #xF8F8F8 x (if (evenp (floor x 2)) 11 13) 1 2)) (box *ink* 1 13 13 0)))
           (oval *ink* 18 (if open 11 9) 5 4) (oval #x58B858 18 (if open 11 9) 4 3) (oval #xF8F8F8 17 (if open 9 7) 2) (box *ink* 16 (if open 9 7) 1 2)))
(figure 'jungle-vine 8 16 (loop for (x y) in '((3 0) (4 1) (4 2) (3 3) (3 4) (4 5)) do (box #x80C850 x y 2 1) (box #x286838 (+ x 2) y 1 1)))
(figure 'jungle-knot 8 16 (oval *ink* 4 3 3 3) (oval #x80C850 4 3 2 2))
;; treasures: a spool of silver thread, golden scissors, a thimble with a crown, the big golden button
(figure 'jungle-gold-0 16 16 (box *ink* 3 1 10 14) (box #xC0C8D8 4 5 8 6) (loop for y in '(6 8 10) do (box #xF8F8F8 4 y 8 1)) (box #xF8C830 3 2 10 2) (box #xF8C830 3 12 10 2))
(figure 'jungle-gold-1 16 16 (path *ink* 4 2 1 10 10) (path *ink* 4 12 1 4 10) (path #xF8F8F8 2 3 2 9 9) (path #xF8F8F8 2 12 2 6 9) (loop for x in '(3.5 11.5) do (oval *ink* x 12 3.5) (oval #xF8C830 x 12 2.6) (oval *ink* x 12 1)))
(figure 'jungle-gold-2 16 16 (poly *ink* 1 15 3 4 12 4 14 15) (poly #xF8C830 2 14 4 6 11 6 13 14) (loop for (x y) in '((5 8) (8 8) (10 10) (6 11) (9 12) (4 12)) do (box *ink* x y 1 1)) (poly *ink* 3 5 3 0 6 3 7 0 9 3 12 0 12 5) (box #xF8F8F8 4 3 1 2) (box #xF8F8F8 7 2 1 3) (box #xF8F8F8 11 3 1 2))
(figure 'jungle-gold-3 16 16 (oval *ink* 7.5 7.5 7.7) (oval #xF8C830 7.5 7.5 6.7) (oval *ink* 7.5 7.5 5) (oval #xF8C830 7.5 7.5 4.2) (loop for (x y) in '((5 5) (9 5) (5 9) (9 9)) do (box *ink* x y 2 2)) (box #xF8F8F8 3 3 3 1) (box #xF8F8F8 3 4 1 2))
(make-sheet 'jungle)

(defun cover-jungle ()
  (new-canvas 160 144) (jungle-canopy) (jungle-ground) (box *cave* 0 88 160 56)
  (put-canvas (trunk-part 24) 24 48 12 24) (put-canvas (trunk-part 16) 16 48 126 24)
  (loop for i below 9 do (put-figure 'jungle-vine (- 74 (floor (* i i 0.35))) (* i 6))) (put-figure 'jungle-swing 44 44) (put-figure 'jungle-zip-open 64 72) (put-figure 'jungle-zip-shut 92 72) (put-figure 'jungle-gold-3 100 40) (put-figure 'jungle-gold-1 4 56))

;;; ---- the 256 screens: ground, what is in the way, trees, and the cellar ----------------------------------------------------------------------------------------------
;;; ground: 0 a ladder down, 1 two pits as well, 2 tar and a vine, 3 water and a vine, 4 zippers, 5 zippers and a vine, 6 tar that comes and goes,
;;; 7 that and a vine.  In the way: 0 nothing, 1 to 3 spools that roll, 4 one that lies there, 5 an iron, 6 a tape measure, from 8 on a treasure.
;;; The cellar: 0 a scorpion, 1 a wall at the left, 2 at the right, 3 nothing.
(defparameter *screens*
  (progn (setq *seed* 1977)
    (let ((kinds (list 3 2 1 0)) (n 0))
      (loop for i below 256
            collect (let* ((treasure (= (mod i 8) (nth (mod (floor i 8) 8) '(5 3 6 2 7 4 1 6)))) (ground (cond ((= i 0) 0) (treasure (nth (chance 4) '(2 4 6 5))) (t (nth (chance 11) '(0 1 0 1 2 3 4 5 6 7 1)))))
                           (hazard (cond (treasure (prog1 (+ 8 n) (incf n))) ((= i 0) 0) ((< ground 2) (nth (chance 8) (if (= ground 0) '(1 1 2 3 4 5 6 2) '(1 1 2 3 1 2 3 2)))) (t (nth (chance 6) '(0 4 5 6 0 4))))))
                      (declare (ignorable kinds))
                      (list ground hazard (chance 4) (cond ((= i 0) 3) ((< ground 2) (nth (chance 5) '(1 2 1 2 3))) (t (nth (chance 4) '(0 0 3 0))))))))))
(unless (= 32 (count-if (lambda (s) (>= (second s) 8)) *screens*)) (error "There should be 32 treasures"))
