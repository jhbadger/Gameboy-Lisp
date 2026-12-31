;;;; art-moths.lisp -- the closet, three kinds of moth, and Mika with her mothballs.

(in-package :gb-user)

(defparameter *moth-night* #x201838)
(defparameter *moth-palettes* `((,*moth-night* #xF8E8A0 #xE07038 #x803058) (,*moth-night* #xD8F0F8 #x58A8E8 #x3848A0) (,*moth-night* #xF0E0F0 #xC078D0 #x603878)))
(defun moth (kind up)
  "16 by 16, on the night."
  (destructuring-bind (back light middle dark) (nth kind *moth-palettes*)
    (new-canvas 16 16 back)
    (flet ((wing (c dx dy rx ry) (oval c (- 7.5 dx) dy rx ry) (oval c (+ 7.5 dx) dy rx ry)))
      (if up
          (progn (wing dark 4 4.5 3.4 4.4) (wing middle 4 4.5 2.4 3.4) (wing dark 3 10 2.8 2.6) (wing light 3 10 1.8 1.6))
          (progn (wing dark 4.4 6 3.2 2.9) (wing middle 4.2 6 2.4 1.9) (wing dark 4 11 3.4 2.6) (wing light 4 11 2.4 1.6)))
      (case kind (0 (wing light 4.5 (if up 4 6) 1 1)) (1 (wing light 4.5 (if up 3 6) 1.4 0.8)) (t (wing dark 4.5 (if up 4 6) 1 1)))
      (oval dark 7.5 8 1.9 5) (oval light 7.5 8 0.8 3.6)
      (loop for (x y) in '((5 1) (6 2) (10 1) (9 2)) do (ink-dot x y light)))
    *canvas*))
(asset 'moth-tiles
  (loop for up in '(t nil)
        append (loop for k below 3 append (let ((*canvas* nil) (*wide* 0) (*high* 0)) (moth k up) (loop for (x y) in '((0 0) (8 0) (0 8) (8 8)) append (tile-bytes x y (full-palette (nth k *moth-palettes*))))))))

(new-canvas 256 256 *moth-night*)
;; the rail, rows 24 and 25
(box #x382850 0 192 256 16) (box #x885030 0 193 256 3) (box #xC88850 0 193 256 1)
(loop for x from 4 below 256 by 32 for c in '(#xE07038 #x58A8E8 #xC078D0 #xF8E8A0 #x58A8E8 #xE07038 #xC078D0 #x58A8E8)
      do (line #xD8F0F8 (+ x 7) 196 (+ x 7) 198) (poly #x201020 (- x 1) 208 (+ x 6) 198 (+ x 9) 198 (+ x 16) 208) (poly c x 208 (+ x 6) 200 (+ x 9) 200 (+ x 15) 208))
;; the floor, rows 22 and 23
(box #x885030 0 176 256 16) (box #xC88850 0 176 256 2) (box #x201020 0 178 256 1) (box #x603020 0 185 256 1) (loop for x from 0 below 256 by 32 do (box #x603020 (+ x 9) 179 1 6) (box #x603020 (+ x 25) 186 1 6))
(make-scene 'moths (copy-seq *canvas*) (list (list 'blank (drawn 8 8 (box *moth-night* 0 0 8 8)) 8 8)) :wide 256 :high 256 :like *moth-palettes*)

(flet ((mika (name arms legs) (figure name 16 32 (person 'mika 7 25 :arms arms :legs legs))))
  (mika 'moths-mika '((3 4) (-2 5)) '((-2 5) (2 5))) (mika 'moths-mika-1 '((4 3) (-4 3)) '((-4 4) (4 4))) (mika 'moths-mika-2 '((1 4) (0 5)) '((0 5) (0 4))) (mika 'moths-mika-up '((4 -4) (-3 -5)) '((-2 5) (2 5))))
(figure 'moths-mika-hit 16 32 (person 'mika 7 26 :arms '((6 -3) (-6 -3)) :legs '((-4 4) (4 4)) :head-down 1) (box *w* 1 9 2 2) (box *w* 13 7 2 2))
(figure 'moths-ball 8 16 (oval *ink* 3.5 3.5 3.3) (oval *w* 3.5 3.5 2.4) (ink-dot 2 2 #xB8D8F0) (ink-dot 4 5 #xB8D8F0))
(figure 'moths-dust-0 8 16 (oval #x603878 3.5 3.5 3) (oval #xC078D0 3.5 3.5 2) (ink-dot 3 1 #xF0E0F0) (ink-dot 6 5 #xF0E0F0) (ink-dot 1 5 #xF0E0F0))
(figure 'moths-dust-1 8 16 (oval #x603878 3.5 3.5 2.4 3.4) (oval #xC078D0 3.5 3.5 1.4 2.4) (ink-dot 5 1 #xF0E0F0) (ink-dot 1 2 #xF0E0F0) (ink-dot 4 6 #xF0E0F0))
(loop for name in '(moths-puff-0 moths-puff-1 moths-puff-2) for r in '(3 5 7)
      do (figure name 16 16 (loop for i below 8 for a = (* i 0.785) do (oval (if (evenp i) #xF8E8A0 *w*) (+ 7.5 (* r (cos a))) (+ 7.5 (* r (sin a))) (- 3 (* r 0.3)))) (when (< r 5) (oval *w* 7.5 7.5 3))))
(defun jumper (c d state)
  (oval *ink* 7.5 5 7.6 3.5) (box *ink* 0 5 16 10) (box c 1 5 14 9) (oval c 7.5 5 6.6 2.6) (box d 1 11 14 2) (box d 6 2 4 2) (loop for x from 1 below 15 by 3 do (box *w* x 8 1 1) (box *w* (1+ x) 7 1 1))
  (loop for (x y rx ry) in (nth state '(nil ((3 13 2 2) (12 3 2.4 2)) ((3 13 3 3) (12 3 3 3) (9 10 2 2) (3 4 2 2)) ((3 12 4 4) (12 3 4 4) (9 10 3 3) (2 4 3 3) (14 14 3 3))))
        do (loop for j from (floor (- y ry)) to (ceiling (+ y ry)) do (loop for i from (floor (- x rx)) to (ceiling (+ x rx)) do (when (<= (+ (expt (/ (- i x) rx) 2) (expt (/ (- j y) ry) 2)) 1.0) (ink-dot i j nil))))))
(loop for (c d) in '((#xE04858 #xA02848) (#x48A868 #x287048)) for k from 0 do (dotimes (s 4) (figure (list 'moths-jumper k s) 16 16 (jumper c d s))))
(flet ((luna (name w) (figure name 24 16 (flet ((wing (c dx dy rx ry) (oval c (- 11.5 dx) dy rx ry) (oval c (+ 11.5 dx) dy rx ry)))
                                           (wing *ink* 6 6 w 5.6) (wing #x88E0A0 6 6 (- w 1) 4.6) (wing *ink* 4 12 2.4 4) (wing #x88E0A0 4 12 1.4 3) (wing *w* 6 5 1.4 1.4) (oval *ink* 11.5 7 2.4 5) (oval *w* 11.5 7 1.4 4)))))
  (luna 'moths-luna-0 5.6) (luna 'moths-luna-1 4))
(make-sheet 'moths)
