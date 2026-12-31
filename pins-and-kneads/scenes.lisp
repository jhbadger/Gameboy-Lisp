;;;; scenes.lisp -- the title, the room with the machine in it, and the party at the end.

(in-package :gb-user)

(defun put-face-at (name mood x y)
  "A face without what is behind it."
  (let* ((it (face-canvas name mood)) (back (aref it 0)) (seen (make-hash-table)) (stack nil))
    (dotimes (i 40) (dolist (p (list i (* 40 i) (+ 39 (* 40 i)))) (push p stack)))
    (loop while stack do (let ((p (pop stack))) (when (and (<= 0 p) (< p 1600) (not (gethash p seen)) (member (aref it p) (list back #xFFFFFF))) (setf (gethash p seen) t) (unless (= (mod p 40) 0) (push (1- p) stack)) (unless (= (mod p 40) 39) (push (1+ p) stack)) (push (- p 40) stack) (push (+ p 40) stack))))
    (dotimes (j 40) (dotimes (i 40) (let ((p (+ i (* 40 j)))) (unless (gethash p seen) (ink-dot (+ x i) (+ y j) (aref it p))))))))
(defun put-canvas (c w h x y) (dotimes (j h) (dotimes (i w) (let ((q (aref c (+ i (* w j))))) (when q (ink-dot (+ x i) (+ y j) q))))))
(defun put-bobble (name x y &optional hit) (put-canvas (drawn 16 16 (setq *canvas* (bobble name hit))) 16 16 x y))
(defun paper () (box *cream* 0 104 160 40) (box *ink* 0 104 160 1) (box *gold* 0 105 160 1))

;;; ---- the title: words from line 13 on ---------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144 #x283868)
(loop for y from 0 below 104 by 8 do (loop for x from (if (= (mod y 16) 0) 0 8) below 160 by 16 do (box #x304880 x y 8 8)))
(poly *ink* 27 104 40 30 120 30 133 104) (poly #x58A078 30 104 42 32 118 32 130 104)
(loop for (x y w) in '((50 64 6) (110 64 6)) do (ko *red* x y w (* w 0.8)) (oval *w* x y 2))
(put-canvas (drawn 24 24 (draw-button 0)) 24 24 68 42) (put-canvas (drawn 24 24 (draw-pie 0)) 24 24 68 68)
(flip-line *ink* 48 92 68 99 4.5 3) (flip-line *gold* 48 92 68 99 3.2 1.8) (flip-line *ink* 112 92 92 99 4.5 3) (flip-line *gold* 112 92 92 99 3.2 1.8)
(ko #xD0D8E8 98 54 5) (box *w* 95 51 3 2)
(put-face-at 'kana 'glad 0 64) (put-face-at 'tamsin 'glad 120 64)
(flet ((big (c text x y) (rimmed-word c *ink* text x y 4 4))) (big #xF890B8 "PINS" 48 4) (big *w* "&" 112 4))
(rimmed-word *gold* *ink* "KNEADS" 34 30 4 4)
(paper)
(make-scene 'title *canvas* nil)

;;; ---- the back room: half of it Lantern Row in spring, half Twinbrook in the snow --------------------------------------------------------------------------------
(new-canvas 160 144 #xE8C8A0)
(loop for x from 0 below 160 by 16 do (box #xD8B088 x 0 1 70)) (box #xA06840 0 68 160 36) (loop for y in '(76 86 97) do (box #x885030 0 y 160 1))
(loop for (x sky far) in '((8 #xF8C8D8 #xF890B0) (112 #xA8C8F0 #xF8F8F8))
      do (box *ink* (1- x) 7 42 38) (box sky x 8 40 36) (oval far (+ x 10) 44 14 12) (oval far (+ x 32) 44 12 9) (box sky x 44 40 0)
         (loop for (a b) in '((5 6) (14 12) (25 5) (33 14) (20 20) (8 24) (30 24)) do (box *w* (+ x a) (+ 8 b) 2 2)) (box #x885030 (1- x) 44 42 4) (box *ink* (+ x 19) 8 2 36))
(poly *ink* 54 84 60 20 100 20 106 84) (poly *red* 56 82 62 22 98 22 104 82) (poly #x3878A8 61 78 66 32 94 32 99 78)
(small-word *w* "PINBALL" 67 25)
(ko *gold* 74 42 5) (ko *gold* 87 44 5) (ko *w* 80 53 5) (flip-line *ink* 68 70 78 74 2.6 2) (flip-line *w* 68 70 78 74 1.6 1) (flip-line *ink* 92 70 82 74 2.6 2) (flip-line *w* 92 70 82 74 1.6 1)
(loop for x in '(57 98) do (box *ink* x 82 5 20))
(box #x885030 6 54 38 4) (box *ink* 6 58 38 1) (loop for (c x) in (list (list *red* 9) (list *blue* 19) (list *gold* 29) (list #x58A078 37)) do (box *ink* x 45 7 9) (box c (1+ x) 47 5 5))
(box #x885030 116 54 38 4) (box *ink* 116 58 38 1) (put-canvas (drawn 16 16 (draw-pie 0 7.5 7.9)) 16 16 118 39) (box *ink* 138 44 12 10) (box *w* 139 45 10 8) (box *red* 139 48 10 2)
(put-bobble 'kana 16 74) (put-bobble 'tamsin 126 74) (box #xF898B0 18 90 12 9) (rim *ink* 17 89 14 11) (box #x3868C0 128 90 12 9) (rim *ink* 127 89 14 11)
(paper)
(make-scene 'room *canvas* nil :most 216)

;;; ---- the party -------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144) (blend 0 60 #x201848 #x583878 #xC05878) (box #x583040 0 60 160 44)
(setq *seed* 5) (stars *w* 30 44)
(loop for x from 6 below 160 by 22 for i from 0 do (line *ink* x 0 x 6) (ko (nth (mod i 3) (list *red* *gold* #xF08838)) (+ x 0) 12 6 7) (box *w* (- x 3) 9 1 3))
(rimmed-word *gold* *ink* "EIGHT STARS" 37 26 2 2)
(loop for (name) in *friends* for i from 0 do (put-bobble name (+ 2 (* 17 (mod i 9))) (if (< i 9) 48 74) (evenp i)))
(loop for i below 18 do (let ((x (+ 4 (* 17 (mod i 9)))) (y (if (< i 9) 64 90))) (box *ink* (1- x) y 13 9) (box (nth (mod i 5) (list *red* *blue* *gold* #x58A078 #xF890B8)) x (1+ y) 11 7)))
(paper)
(make-scene 'party *canvas* nil :most 216)
(defparameter *scene-list* '(title room party))
