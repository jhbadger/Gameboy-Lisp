;;;; places.lisp -- the cells of 16 by 16 pixels that the world is made of, the world, and its rooms and caves.
;;;;
;;;; The world is one map of 80 by 64 cells, laid out here by Lisp functions: MEADOW west of the city, the WOOD beyond it, the LAKE in the
;;;; south, the MOUNTAIN in the north and the GARDEN where it is always night in the east.  The rooms are drawn as letters.

(in-package :gb-user)

;;; ---- cells ------------------------------------------------------------------------------------------------------------------------------------
;;; What a cell does: 0 one can walk, 1 one can't, 2 a door, 3 somebody may be in the grass, 4 a ledge to jump down, 5 a counter to talk over.

(defparameter *cells* nil)                      ; (name set does painter), the last one first
(defparameter *cx* 0)
(defun b (c x y w h) (box c (+ *cx* x) y w h))
(defun d (c x y &rest rows) (apply #'stamp (+ *cx* x) y (list #\# c) rows))
(defun ov (c cx cy rx &optional (ry rx)) (oval c (+ *cx* cx) cy rx ry))
(defun ln (c x0 y0 x1 y1 &optional (w 1)) (line c (+ *cx* x0) y0 (+ *cx* x1) y1 w))
(defun pg (c &rest pts) (apply #'poly c (loop for (x y) on pts by #'cddr append (list (+ *cx* x) y))))
(defmacro defcell (name set does &body body) `(push (list ',name ,set ,does (lambda () ,@body)) *cells*))
(defparameter *k* #x282038)
(defparameter *g1* #xA0E078) (defparameter *g2* #x68B850) (defparameter *g3* #x307848)
(defparameter *s1* #xF8F8F8) (defparameter *s2* #xB8D0F0) (defparameter *s3* #x6888B8)
(defparameter *r1* #xD0A878) (defparameter *r2* #x906050) (defparameter *r3* #x282038)
(defparameter *n1* #x8898D8) (defparameter *n2* #x5060A8) (defparameter *n3* #x283068)
(defparameter *w1* #xF8F8F8) (defparameter *w2* #xB8D0F0)
(defparameter *p1* #xF0DCA8) (defparameter *p2* #xD0A878)
(defparameter *c1* #xE8E0D8) (defparameter *c2* #xB8B0B8)

(defun lawn () (b *g1* 0 0 16 16) (d *g2* 2 4 "#.#" ".#.") (d *g2* 10 11 "#.#" ".#."))
(defun snow () (b *s1* 0 0 16 16) (d *s2* 2 5 "##") (d *s2* 10 12 "###"))
(defun rock () (b *r1* 0 0 16 16) (d *r2* 3 4 "##") (d *r2* 11 11 "##" ".#"))
(defun night () (b *n1* 0 0 16 16) (d *n2* 2 4 "#.#" ".#.") (d *n2* 10 11 "#.#" ".#."))
(defun paving () (b *c1* 0 0 16 16) (b *c2* 0 7 16 1) (b *c2* 0 15 16 1) (b *c2* 3 0 1 7) (b *c2* 11 8 1 7))
(defun blades (light dark)
  (loop for y in '(0 8) do (loop for x in '(0 8) do (d dark x y "..#...#." ".##..##." ".#.#.#.#" "#..##..#" "#..##..#" "#.#.##.#" "##.####." ".####.##") (d light x y "........" "........" "..#...#." ".##..##." ".##..##."))))

(defcell grass 0 0 (lawn))
(defcell flowers 0 0 (lawn) (dolist (q '((4 9) (11 3))) (ov #xF8F8F8 (car q) (cadr q) 1.5) (b #xF078A8 (car q) (cadr q) 1 1)))
(defcell tall 0 3 (lawn) (blades *g2* *g3*))
(defcell tree 0 1 (lawn) (b *k* 5 12 6 4) (b *g3* 6 12 4 3) (ov *k* 7.5 6.5 8 7.4) (ov *g3* 7.5 6.5 7 6.4) (ov *g2* 7 5 5.4 4) (d *g1* 4 2 "##.." "#..#"))
(defcell pine 0 1 (lawn) (b *k* 6 12 4 4) (pg *k* 7.5 -1 16 13 -1 13) (pg *g3* 7.5 1 14 12 1 12) (pg *g2* 7 3 9 8 4 8) (ln *k* 4 8 11 8))
(defcell path 0 0 (b *p1* 0 0 16 16) (d *p2* 3 3 "##") (d *p2* 11 10 "##"))
(defcell paved 0 0 (paving))
(defcell water 0 1 (b #x58A8E8 0 0 16 16) (b #xB8E0F8 2 4 5 1) (b #xB8E0F8 10 11 5 1))
(defcell shore 0 1 (b #x58A8E8 0 0 16 16) (b *g2* 0 0 16 3) (b *k* 0 3 16 1) (b #xB8E0F8 0 4 16 2) (b #xB8E0F8 10 11 5 1))
(defcell bridge 0 0 (b *p2* 0 0 16 16) (loop for y in '(0 5 10 15) do (b *r3* 0 y 16 1)) (b *r3* 0 0 1 16) (b *r3* 15 0 1 16) (b *p1* 2 2 6 1) (b *p1* 6 7 7 1) (b *p1* 3 12 5 1))
(defcell fence 0 1 (lawn) (dolist (x '(1 9)) (b *k* x 2 6 13) (b #xF8F8F8 (+ x 1) 3 4 11)) (b *k* 0 5 16 5) (b #xF8F8F8 0 6 16 3))
(defcell ledge 0 4 (b *g1* 0 0 16 7) (b *g2* 0 7 16 2) (b *r2* 0 9 16 5) (b *k* 0 14 16 1) (b *g2* 0 15 16 1) (loop for x from 1 below 16 by 4 do (b *r3* x 10 1 3)))
(defcell sign 0 1 (lawn) (b *k* 2 2 12 9) (b *r2* 3 3 10 7) (b *p1* 4 4 8 5) (b *k* 5 5 6 1) (b *k* 5 7 4 1) (b *k* 6 11 4 4))
(defcell bench 0 1 (paving) (b *k* 1 4 14 8) (b *r2* 2 5 12 3) (b *p2* 2 8 12 3) (b *k* 2 12 2 3) (b *k* 12 12 2 3))
(defcell lamp 0 1 (paving) (b *k* 6 0 4 16) (b #xF8D850 5 1 6 6) (b *k* 5 0 6 1) (b *k* 5 7 6 1) (b *k* 4 14 8 2))
(defcell bush 0 1 (paving) (ov *k* 7.5 8.5 7.9 7.2) (ov *g3* 7.5 8.5 6.9 6.2) (ov *g2* 6.5 7 5 4) (dolist (q '((4 7) (10 6) (8 11))) (b #xF078A8 (car q) (cadr q) 2 2)))
(defun fountain (dx dy)
  (let ((*cx* (- *cx* dx)))
    (flet ((bx (c x y w h) (loop for j from y below (+ y h) do (loop for i from x below (+ x w) do (when (and (<= dx i (+ dx 15)) (<= dy j (+ dy 15))) (ink-dot (+ *cx* i) (- j dy) c))))))
      (loop for j below 32 do (loop for i below 32 do (let ((r (+ (expt (/ (- i 15.5) 15.6) 2) (expt (/ (- j 18) 13.6) 2))))
        (bx (cond ((> r 1) *c1*) ((> r 0.88) *k*) ((> r 0.62) *c2*) ((> r 0.55) *k*) (t #x58A8E8)) i j 1 1))))
      (bx *k* 12 3 8 18) (bx *c2* 13 4 6 16) (bx #xF8F8F8 14 0 4 8) (bx #xB8E0F8 10 4 3 9) (bx #xB8E0F8 19 4 3 9) (bx #xF8F8F8 8 14 4 1) (bx #xF8F8F8 20 22 5 1))))
(defcell fount-1 0 1 (fountain 0 0)) (defcell fount-2 0 1 (fountain 16 0)) (defcell fount-3 0 1 (fountain 0 16)) (defcell fount-4 0 1 (fountain 16 16))
(defcell rampart 0 1 (b *k* 0 0 16 16) (b *k* 0 0 16 1) (b *c1* 0 1 16 3) (b *k* 0 4 16 1) (loop for y in '(5 9 13) for o in '(0 4 0) do (b *c2* 0 y 16 3) (loop for x from o below 16 by 8 do (b *k* x y 1 3))) (b *k* 0 15 16 1))
(defcell snow 0 0 (snow))
(defcell drift 0 3 (snow) (blades *s2* *s3*))
(defcell snowpine 0 1 (snow) (b *k* 6 12 4 4) (pg *k* 7.5 -1 16 13 -1 13) (pg *s3* 7.5 1 14 12 1 12) (pg *s1* 7 2 11 7 4 7) (ln *k* 4 8 11 8) (b *s1* 4 9 5 1))
(defcell scree 0 0 (rock))
(defcell brush 0 3 (rock) (blades *r2* *r3*))
(defcell cliff 0 1 (b *r2* 0 0 16 16) (b *r1* 0 0 16 4) (b *k* 0 15 16 1) (ln *r3* 4 5 2 14) (ln *r3* 5 5 5 14) (ln *r3* 11 4 13 14) (ln *r1* 8 6 8 11) (b *r3* 0 4 16 1))
(defcell boulder 0 1 (rock) (ov *k* 7.5 8.5 7.9 7) (ov *r2* 7.5 8.5 6.9 6) (ov *r1* 5.5 6 3 2))
(defcell cave 0 2 (b *r2* 0 0 16 16) (b *r1* 0 0 16 3) (ov *k* 7.5 9 7 8) (b *k* 1 9 14 7))
(defcell night 0 0 (night))
(defcell nightflower 0 3 (night) (blades *n2* *n3*) (dolist (q '((3 2) (11 9))) (b #xF8C0F8 (car q) (cadr q) 2 2)))
(defcell hedge 0 1 (b *n3* 0 0 16 16) (b *n2* 1 1 14 8) (d *n1* 3 2 "#..#..##.." ".#....#..#" "...#......") (b *k* 0 15 16 1) (d *n2* 2 11 "#...#...#" "..#...#.."))
(defcell rosehedge 0 1 (b *n3* 0 0 16 16) (b *n2* 1 1 14 8) (dolist (q '((3 2) (10 4) (5 10) (12 11))) (b #xF8C0F8 (car q) (cadr q) 3 3)) (b *k* 0 15 16 1))
(defcell nightlamp 0 1 (night) (b *k* 6 0 4 16) (b #xF8C0F8 5 1 6 6) (b *k* 5 0 6 1) (b *k* 5 7 6 1))
;; houses: a row of roof, one of wall and signs, one of windows and the door
(defun roof (c dark left right)
  (progn
    (b c 0 0 16 16) (b *k* 0 0 16 1) (b dark 0 5 16 1) (b dark 0 10 16 1) (loop for x from 2 below 16 by 5 do (b dark x 1 1 4) (b dark (mod (+ x 2) 16) 6 1 4)) (b *k* 0 15 16 1)
    (when left (b *k* 0 0 1 16)) (when right (b *k* 15 0 1 16))))
(defmacro defroof (left middle right c dark) `(progn (defcell ,left 0 1 (roof ,c ,dark t nil)) (defcell ,middle 0 1 (roof ,c ,dark nil nil)) (defcell ,right 0 1 (roof ,c ,dark nil t))))
(defroof red-l red-m red-r #xE86050 #xA83848) (defroof blue-l blue-m blue-r #x58A8E8 #xB8E0F8) (defroof plum-l plum-m plum-r *n2* *n3*)
(defun wall (left right) (b *w1* 0 0 16 16) (when left (b *k* 0 0 1 16)) (when right (b *k* 15 0 1 16)))
(defun window () (b *k* 3 1 10 11) (b *s3* 4 2 8 9) (b *k* 7 2 1 9) (b *w1* 5 3 1 3) (b *w2* 0 14 16 2))
(defcell wall-l 0 1 (wall t nil) (b *w2* 0 0 16 2)) (defcell wall-m 0 1 (wall nil nil) (b *w2* 0 0 16 2)) (defcell wall-r 0 1 (wall nil t) (b *w2* 0 0 16 2))
(defcell win-l 0 1 (wall t nil) (window)) (defcell win-m 0 1 (wall nil nil) (window)) (defcell win-r 0 1 (wall nil t) (window))
(defcell door 0 2 (b *k* 0 0 16 16) (b *r2* 2 1 12 15) (b *p2* 4 3 8 5) (b *p2* 4 10 8 5) (b *p1* 11 8 2 2))
(defun signboard () (wall nil nil) (b *k* 1 1 14 13) (b *w1* 2 2 12 11))
(defcell sign-tea 0 1 (signboard) (b *k* 4 6 7 5) (b *s3* 5 7 5 3) (b *k* 11 7 2 1) (b *k* 12 8 1 1) (b *k* 11 9 2 1) (b *k* 6 3 1 2) (b *k* 8 3 1 2))
(defcell sign-shop 0 1 (signboard) (b *k* 4 6 8 6) (b *s3* 5 7 6 4) (d *k* 5 3 ".####." "#....#" "#....#"))
(defcell sign-lab 0 1 (signboard) (d *k* 5 3 "..##.." ".####." ".####." "######" "######" "..##.."))
(defcell sign-crest 0 1 (signboard) (d *k* 4 3 ".##..##." "########" "########" ".######." "..####.." "...##..."))
(defcell spire 0 1 (b *c1* 0 0 16 16) (pg *k* 7.5 -2 16 16 -1 16) (pg #x58A8E8 7.5 1 14 16 1 16) (b *k* 0 15 16 1))
(defcell slate 0 1 (b #x58A8E8 0 0 16 16) (b *k* 0 0 16 1) (loop for y in '(4 9) do (b *k* 0 y 16 1)) (loop for x in '(3 11) do (b *k* x 0 1 4) (b *k* x 9 1 6)) (b *k* 7 4 1 5) (b *k* 0 15 16 1))
(defcell manor 0 1 (b *c1* 0 0 16 16) (b *c2* 0 7 16 1) (b *c2* 0 15 16 1) (b *k* 4 2 8 12) (b #x58A8E8 5 3 6 10) (b *k* 7 3 1 10) (b *k* 5 8 6 1))
(defcell gate 0 2 (b *c1* 0 0 16 16) (ov *k* 7.5 8 7.5 8) (b *k* 0 8 16 8) (b *r2* 2 6 5 10) (b *r2* 9 6 5 10) (b *r2* 4 3 3 4) (b *r2* 9 3 3 4) (b *c1* 6 10 1 2) (b *c1* 9 10 1 2))

;; indoors
(defun boards () (b #xE8C088 0 0 16 16) (b #xC89860 0 7 16 1) (b #xC89860 0 15 16 1) (b #xC89860 5 0 1 7) (b #xC89860 13 8 1 7))
(defun checks () (b #xF8F0E8 0 0 16 16) (b #xC8B8C8 0 0 8 8) (b #xC8B8C8 8 8 8 8))
(defun papered () (b #xF8E8D0 0 0 16 16) (loop for x from 2 below 16 by 4 do (b #xE8C8B0 x 0 1 13)) (b *k* 0 12 16 1) (b #xA86848 0 13 16 3))
(defcell void 1 1 (b #x181020 0 0 16 16))
(defcell floor 1 0 (boards)) (defcell tiles 1 0 (checks))
(defcell carpet 1 0 (b #xD84858 0 0 16 16) (b #xF8D850 0 0 1 16) (b #xF8D850 15 0 1 16) (d #xA82848 5 5 "..##.." ".####." ".####." "..##.."))
(defcell mat 1 2 (boards) (b *k* 1 3 14 12) (b #xD84858 2 4 12 10) (b #xF8D850 4 6 8 1) (b #xF8D850 4 11 8 1))
(defcell papered 1 1 (papered))
(defcell pane 1 1 (papered) (b *k* 2 0 12 10) (b #x90D0F8 3 1 10 8) (b *k* 7 1 1 8) (b #xF8F8F8 4 2 2 3))
(defcell painting 1 1 (papered) (b *k* 2 1 12 9) (b #xF8D850 3 2 10 7) (b #x90D0F8 4 3 8 5) (b *g2* 4 6 8 2))
(defcell books 1 1 (b *k* 0 0 16 16) (b #xA86848 1 1 14 14) (b *k* 1 7 14 1) (loop for i from 2 to 12 by 3 for c in '(#xD84858 #x6090D8 #xF8D850 #xD84858 #x6090D8) do (b c i 2 2 5) (b c (- 14 i) 9 2 5)))
(defcell goods 1 1 (b *k* 0 0 16 16) (b #xF8F0E8 1 1 14 14) (b *k* 1 7 14 1) (loop for i from 2 to 10 by 4 for c in '(#xF8D850 #xD84858 #xF8D850) do (b *k* i 2 3 5) (b c i 3 3 4) (b *k* i 9 3 5) (b #xD84858 i 10 3 3)))
(defcell counter 1 5 (boards) (b *k* 0 2 16 14) (b #xF8F0E8 0 3 16 6) (b #xA86848 0 10 16 5))
(defcell table 1 1 (boards) (b *k* 0 2 16 12) (b #xF8F0E8 1 3 14 8) (b #xA86848 1 12 14 1) (ov *k* 7.5 7 3.4 2.6) (ov #x90D0F8 7.5 7 2 1.4))
(defcell seat 1 0 (boards) (b *k* 3 4 10 10) (b #xD84858 4 5 8 6) (b #xA86848 4 12 8 1))
(defcell stove 1 1 (b *k* 0 0 16 16) (b #xC8B8C8 1 1 14 6) (ov *k* 4.5 4 2 1.6) (ov *k* 11 4 2 1.6) (b #x786878 1 8 14 7) (b *k* 3 9 10 5) (b #xF8A040 4 11 8 3))
(defcell urn 1 5 (checks) (ov *k* 7.5 7 7 7) (b *k* 3 12 10 4) (ov #xF8D850 7.5 7 6 6) (b #xF8F0E8 4 3 2 4) (b #xF8D850 6 0 4 2) (b #xD84858 6 8 4 4) (b #xC8B8C8 4 13 8 2))
(defcell trunk 1 5 (boards) (b *k* 0 2 16 14) (b #xA86848 1 3 14 5) (b #xC89860 1 9 14 6) (b #xF8D850 6 7 4 5) (b *k* 7 9 2 2))
(defcell bed-1 1 1 (boards) (b *k* 0 0 16 16) (b #xF8F0E8 1 1 14 9) (b #xC8B8C8 3 3 10 5) (b #xD84858 1 11 14 5))
(defcell bed-2 1 1 (boards) (b *k* 0 0 16 15) (b #xD84858 1 0 14 13) (b #xF8D850 1 3 14 1) (b #xA86848 1 12 14 2))
(defcell plant 1 1 (boards) (b *k* 4 9 8 7) (b #xD84858 5 10 6 5) (ov *k* 7.5 5 6 5.4) (ov *g3* 7.5 5 5 4.4) (ov *g2* 6 3 2.6 2))
(defcell clock 1 1 (papered) (b *k* 3 0 10 16) (b #xA86848 4 1 8 14) (ov #xF8F0E8 7.5 4 3 3) (b *k* 7 2 1 3) (b #xF8D850 7 9 2 5))
(defcell pillar 1 1 (checks) (b *k* 2 0 12 16) (b #xF8F0E8 3 0 10 15) (b #xC8B8C8 9 0 4 15) (b *k* 3 2 10 1) (b *k* 3 12 10 1))
(defcell statue 1 1 (checks) (b *k* 3 11 10 5) (b #xC8B8C8 4 12 8 3) (ov *k* 7.5 5 4 4.6) (ov #xF8F0E8 7.5 5 3 3.6) (b *k* 4 8 8 4) (b #xC8B8C8 5 9 6 3))
(defcell pool 1 1 (b #x58A8E8 0 0 16 16) (b #xB8E0F8 2 4 5 1) (b #xB8E0F8 10 11 5 1))
(defcell iceblock 1 1 (b *k* 0 0 16 16) (b #x90D0F8 1 1 14 14) (b #xF8F8F8 2 2 11 3) (b #xF8F8F8 2 2 3 9) (ln #xF8F8F8 8 12 12 8))
(defcell bed-rose 1 1 (boards) (b *k* 0 1 16 14) (b *g3* 1 2 14 9) (d #xD84858 3 3 "##..##" "##..##" "......" "..##..##" "..##..##") (b #xA86848 1 12 14 2))
(defcell candle 1 1 (checks) (b *k* 5 5 6 11) (b #xF8F0E8 6 6 4 9) (ov #xF8D850 7.5 2 1.6 2.6))
;; the cave
(defun cavefloor () (b #xB098A0 0 0 16 16) (d #x806878 3 4 "##") (d #x806878 11 11 "##" ".#") (d #x806878 9 2 "#"))
(defcell cavefloor 1 3 (cavefloor)) (defcell cavepath 1 0 (cavefloor) (b #x806878 5 8 1 1))
(defcell caverock 1 1 (b #x806878 0 0 16 16) (b #xB098A0 0 0 16 2) (ln #x483850 4 3 2 14) (ln #x483850 5 3 6 14) (ln #x483850 11 3 13 14) (b #x483850 0 14 16 2) (b #x483850 0 2 16 1))
(defcell crystal 1 1 (cavefloor) (pg *k* 7 0 13 6 11 15 3 15 1 7) (pg #x90D0F8 7 2 11 7 10 13 4 13 3 7) (pg #xF8F8F8 6 3 8 7 6 11 4 7))
(defcell stalagmite 1 1 (cavefloor) (pg #x483850 7.5 0 14 15 1 15) (pg #x806878 7 3 11 14 4 14) (b #xB098A0 6 6 1 6))
(defcell daylight 1 2 (b #x483850 0 0 16 16) (b #xF8F0E8 2 1 12 15) (b #xF8D850 2 13 12 3))

(setq *cells* (reverse *cells*))
(defconst +cells+ (length *cells*))
(defun cell (name) (or (position name *cells* :key #'car :test #'same) (error "There is no cell ~S" name)))
(defun does (n) (third (nth n *cells*)))
(defparameter *cell-canvases* (loop for c in *cells* collect (let ((*cx* 0)) (new-canvas 16 16) (funcall (fourth c)) *canvas*)))

;; a set: 56 bytes of colors, 4 KB of tiles; and for each cell 4 tiles and 4 attributes
(defparameter *cell-tiles* (make-array (length *cells*)))
(loop for set below 2
      do (let* ((mine (loop for c in *cells* for i from 0 when (= (second c) set) collect i)) (wide (* 16 (length mine))) (heaps nil) (known (make-hash-table :test #'equal)) (tiles nil) (n 0))
           (new-canvas wide 16)
           (loop for i in mine for k from 0 do (dotimes (y 16) (dotimes (x 16) (ink-dot (+ x (* 16 k)) y (aref (nth i *cell-canvases*) (+ x (* 16 y)))))))
           (setq heaps (some-palettes (different-heaps (picture-heaps wide 16)) 7))
           (loop for i in mine for k from 0
                 do (setf (aref *cell-tiles* i)
                          (loop for (x y) in '((0 0) (8 0) (0 8) (8 8))
                                collect (let* ((px (+ x (* 16 k))) (p (best-palette (tile-heap px y) heaps)) (bytes (tile-bytes px y (nth p heaps))) (found (gethash bytes known)))
                                          (unless found
                                            (push bytes tiles) (setq found (cons n 0)) (incf n)
                                            (loop for (across down flags) in '((t t #x60) (t nil #x20) (nil t #x40))
                                                  do (let ((f (flipped-tile bytes across down))) (unless (gethash f known) (setf (gethash f known) (cons (car found) flags)))))
                                            (setf (gethash bytes known) found))
                                          (list (car found) (logior 8 (+ p 1) (cdr found)))))))
           (format t "~&set ~D: ~D cells, ~D tiles~%" set (length mine) n)
           (when (> n 256) (error "Set ~D has ~D tiles" set n))
           (asset (list 'cells set) (append (palette-bytes heaps) (loop repeat 8 collect 0) (flat (nreverse tiles)) (loop repeat (* 16 (- 256 n)) collect 0)))))
(defdata cell-tiles (array u8 +cells+ 8) (loop for c across *cell-tiles* append (append (mapcar #'first c) (mapcar #'second c))) :near t)
(defdata cell-does u8 (mapcar #'third *cells*) :near t)

;;; ---- laying out ------------------------------------------------------------------------------------------------------------------------------

(defparameter *map* nil) (defparameter *map-wide* 0) (defparameter *map-high* 0)
(defun new-map (w h fill) (setq *map-wide* w *map-high* h *map* (make-array (* w h) :initial-element (cell fill))))
(defun cell-at (x y) (if (and (< -1 x *map-wide*) (< -1 y *map-high*)) (aref *map* (+ x (* y *map-wide*))) -1))
(defun lay (name x y &optional (w 1) (h 1)) (let ((c (cell name))) (dotimes (j h) (dotimes (i w) (when (>= (cell-at (+ x i) (+ y j)) 0) (setf (aref *map* (+ x i (* *map-wide* (+ y j)))) c))))))
(defun lay-round (name cx cy rx ry &optional over)
  (loop for y from (floor (- cy ry)) to (ceiling (+ cy ry))
        do (loop for x from (floor (- cx rx)) to (ceiling (+ cx rx))
                 do (when (and (<= (+ (expt (/ (- x cx) (float rx)) 2) (expt (/ (- y cy) (float ry)) 2)) 1) (or (null over) (member (cell-at x y) (mapcar #'cell over)))) (lay name x y)))))
(defun way (name w &rest points) (loop for (x0 y0 x1 y1) on points by #'cddr do (when y1 (lay name (min x0 x1) (min y0 y1) (+ w (abs (- x1 x0))) (+ w (abs (- y1 y0)))))))
(defun strew (name n x y w h over) (dotimes (i n) (let ((a (+ x (chance w))) (c (+ y (chance h)))) (when (member (cell-at a c) (mapcar #'cell over)) (lay name a c)))))
(defun building (x y w color sign)
  "Three rows; the door is in the middle of the last."
  (let ((middle (floor w 2)) (names (ecase color (red '(red-l red-m red-r)) (blue '(blue-l blue-m blue-r)) (plum '(plum-l plum-m plum-r)))))
    (dotimes (i w)
      (let ((k (cond ((= i 0) 0) ((= i (1- w)) 2) (t 1))))
        (lay (nth k names) (+ x i) y)
        (lay (if (and sign (= i middle)) sign (nth k '(wall-l wall-m wall-r))) (+ x i) (+ y 1))
        (lay (if (= i middle) 'door (nth k '(win-l win-m win-r))) (+ x i) (+ y 2))))))
(defun maze (x y across down pitch open &optional (loops 4))
  "Carve rooms of PITCH - 1 cells, all of them connected, with a few ways round."
  (let ((seen (make-hash-table :test #'equal)) (stack (list (cons 0 0))))
    (flet ((carve (a c &optional (dx 0) (dy 0)) (lay open (+ x (* a pitch) (if (> dx 0) (1- pitch) 0)) (+ y (* c pitch) (if (> dy 0) (1- pitch) 0)) (if (/= dx 0) 1 (1- pitch)) (if (/= dy 0) 1 (1- pitch)))))
      (setf (gethash (cons 0 0) seen) t) (carve 0 0)
      (loop while stack
            do (let* ((at (car stack))
                      (next (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1))
                                  for a = (+ (car at) dx) for c = (+ (cdr at) dy)
                                  when (and (< -1 a across) (< -1 c down) (not (gethash (cons a c) seen))) collect (list a c dx dy))))
                 (if (null next) (pop stack)
                     (destructuring-bind (a c dx dy) (nth (chance (length next)) next)
                       (setf (gethash (cons a c) seen) t) (carve a c)
                       (carve (min a (car at)) (min c (cdr at)) (abs dx) (abs dy))
                       (push (cons a c) stack)))))
      (dotimes (i loops) (if (= (chance 2) 0) (carve (chance (1- across)) (chance down) 1 0) (carve (chance across) (chance (1- down)) 0 1))))))

(defun lay-world ()
  (setq *seed* 7)
  (new-map 80 64 'tree)
  ;; the meadow
  (lay 'grass 3 27 24 14)
  (lay-round 'tall 19 28 4 1.6) (lay-round 'tall 17 36 5 2.5) (lay-round 'tall 6 32 2.5 4) (lay-round 'tall 13 32 2 1)
  (lay-round 'water 23 39 3 1.6) (lay 'ledge 12 34 9 1) (lay 'ledge 4 38 7 1)
  (way 'path 1 26 31 10 31 10 26) (way 'path 1 21 31 21 34) (lay 'sign 24 30) (lay 'sign 9 28)
  (strew 'flowers 26 3 27 24 14 '(grass)) (strew 'tree 7 3 34 20 7 '(grass))
  ;; the wood
  (lay 'pine 2 2 23 24)
  (maze 3 4 6 6 4 'grass 5)
  (dolist (q '((3 20) (11 16) (15 20) (19 12) (7 8) (3 4) (19 4) (15 12))) (lay-round 'tall (+ (car q) 1) (+ (cadr q) 1) 1.5 1.5 '(grass)))
  (strew 'flowers 16 3 4 22 22 '(grass))
  (lay 'grass 10 23 3 4) (lay 'path 10 25 1 3) (lay 'grass 10 3 7 7) (building 11 4 5 'red 'sign-crest) (way 'path 1 13 7 13 9)
  ;; the lake
  (lay 'grass 21 45 38 17)
  (lay-round 'water 40 53 13 5.4) (lay-round 'grass 40 53 4 2.4)
  (lay-round 'tall 25 49 3 2.6) (lay-round 'tall 55 50 2.6 3) (lay-round 'tall 30 59 4 1.6) (lay-round 'tall 50 59 4 1.6)
  (lay 'bridge 40 55 1 4) (building 38 51 5 'blue 'sign-crest) (lay 'grass 38 54 5 1) (lay 'path 40 54) (lay 'bridge 40 55 1 4)
  (way 'path 1 40 43 40 46 24 46) (way 'path 1 40 46 56 46) (way 'path 1 40 59 40 60 36 60) (lay 'sign 41 45)
  (strew 'flowers 40 21 45 38 17 '(grass)) (strew 'tree 14 22 47 7 14 '(grass)) (strew 'tree 10 53 48 6 10 '(grass)) (way 'grass 1 22 47 22 60 40 60 57 60 57 47)
  ;; the mountain
  (lay 'cliff 28 2 28 20)
  (lay 'scree 30 15 24 6) (lay 'scree 49 19 1 3) (lay-round 'brush 34 18 3 2) (lay-round 'brush 43 18 3 2) (lay-round 'brush 52 17 1.5 2) (strew 'boulder 12 30 16 24 4 '(scree))
  (lay 'scree 46 15) (lay 'cave 46 14)
  (lay 'snow 30 4 24 8) (lay-round 'drift 38 9 4 2) (lay-round 'drift 46 9 3 2) (lay-round 'drift 33 5 2 1) (strew 'snowpine 16 36 4 18 8 '(snow))
  (lay 'cave 33 3) (lay 'snow 32 4 3 3) (way 'snow 1 33 6 52 6) (building 48 3 5 'blue 'sign-crest) (lay 'snow 48 6 5 1) (lay 'snow 41 4 3 4)
  ;; the garden of the night
  (lay 'hedge 55 10 24 43)
  (maze 57 13 5 9 4 'night 9)
  (lay 'night 55 30 3 3)
  (dolist (q '((61 13) (65 21) (57 25) (69 29) (73 17) (61 37) (65 45) (57 41) (73 37) (69 45) (61 33))) (lay-round 'nightflower (+ (car q) 1) (+ (cadr q) 1) 1.5 1.5 '(night)))
  (strew 'rosehedge 90 55 10 24 43 '(hedge))
  (dolist (q '((59 23) (67 31) (75 43) (63 39) (71 19))) (lay 'nightlamp (car q) (cadr q)))
  (lay 'night 69 11 7 5) (building 70 11 5 'plum 'sign-crest)
  ;; the city
  (lay 'rampart 27 22 28 22) (lay 'grass 28 23 26 20)
  (way 'paved 1 27 31 54 31) (way 'paved 1 28 32 53 32) (way 'paved 2 40 28 40 42) (lay 'paved 40 43) (lay 'paved 49 22 1 10) (way 'paved 1 28 37 53 37) (way 'paved 1 28 42 53 42)
  (lay 'paved 37 28 8 9) (loop for (name x y) in '((fount-1 40 33) (fount-2 41 33) (fount-3 40 34) (fount-4 41 34)) do (lay name x y))
  (dolist (q '((37 29) (44 29) (37 35) (44 35))) (lay 'bush (car q) (cadr q))) (dolist (q '((38 32) (43 32) (47 30) (34 30) (36 38) (43 38))) (lay 'lamp (car q) (cadr q)))
  (dolist (q '((38 36) (43 36) (38 29) (43 29))) (lay 'bench (car q) (cadr q)))
  (building 29 26 4 'red nil) (lay 'paved 31 29 1 2)            ; home
  (building 28 34 7 'blue 'sign-lab)                            ; the laboratory
  (building 45 34 3 'red 'sign-tea) (building 49 34 4 'plum 'sign-shop)
  (building 30 39 4 'plum nil) (building 46 39 4 'blue nil) (building 50 26 4 'red nil) (lay 'paved 52 29 1 2)
  (loop for i below 10 do (lay (if (member i '(0 3 6 9)) 'spire 'slate) (+ 36 i) 23) (lay 'slate (+ 36 i) 24) (lay 'manor (+ 36 i) 25 1 3)) (lay 'gate 40 27) (lay 'gate 41 27)
  (lay 'paved 40 28 2 1)
  (strew 'flowers 40 28 23 26 20 '(grass)) (lay 'sign 28 30) (lay 'sign 42 42) (lay 'sign 48 30) (lay 'fence 28 25 5 1) (lay 'fence 46 25 3 1)
  ;; where water begins
  (loop for y from 1 below 64 do (loop for x below 80 do (when (and (= (cell-at x y) (cell 'water)) (not (member (cell-at x (1- y)) (mapcar #'cell '(water shore bridge))))) (lay 'shore x y)))))

(defparameter *indoor-letters*
  '((#\  . void) (#\o . floor) (#\c . tiles) (#\r . carpet) (#\d . mat) (#\W . papered) (#\w . pane) (#\q . painting) (#\k . books) (#\e . goods) (#\K . counter) (#\t . table) (#\a . seat) (#\s . stove)
    (#\u . urn) (#\x . trunk) (#\b . bed-1) (#\B . bed-2) (#\p . plant) (#\m . clock) (#\l . pillar) (#\g . statue) (#\v . pool) (#\i . iceblock) (#\R . bed-rose) (#\y . candle)
    (#\. . cavefloor) (#\, . cavepath) (#\# . caverock) (#\% . crystal) (#\^ . stalagmite) (#\O . daylight)))
(defparameter *rooms*
  '((home "WwWWqWWw" "bboookse" "BBoooooo" "ooottoox" "ooaaaaoo" "poooooop" "    d   ")
    (lab "WkkWwwWkkW" "kccccccccs" "cccccccccc" "ccccKKKccc" "cccccccccc" "gcccccccck" "kccccccccp" "    d     ")
    (tearoom "WqWWuWWmW" "ooooooooo" "KKKKKKKxo" "ooooooooo" "taootaoop" "ooooooooo" "    d    ")
    (shop "WeeWeeeW" "oooooooo" "KKKoooee" "oooooooo" "eeoooeeo" "poooooop" "    d   ")
    (house-a "WwqkWwWW" "bosoookk" "Bootaoop" "ooataooo" "poooooox" "    d   ")
    (house-b "WwWmkkWW" "soooooob" "kotaoooB" "ooooooop" "pooooooo" "    d   ")
    (house-c "WqwWkkWW" "bbooosoo" "BBoooooo" "ootatoop" "pooooooo" "    d   ")
    (lodge "WwRWqqWRwW" "RooooooooR" "oooorroooo" "RRRorroRRR" "oooorroooo" "oooorroooo" "RRRRRRorRR" "oooorroooo" "oooorroooo" "RorRRRRRRR" "oooorroooo" "poooooooop" "    d     ")
    (pavilion "WwqWWWWqwW" "vccccccccv" "vvcccccvvv" "vvvvcvvvvv" "vcccccccvv" "vcvvvvvcvv" "vcccvvccvv" "vvvcvvcvvv" "vvccccccvv" "vvvvcvvvvv" "vvcccccccv" "pccccccccp" "    d     ")
    (icehouse "WwqWWWWqwW" "icccccccci" "icccccccci" "iiiccciiii" "cccccciccc" "ciiiiiiccc" "cccccccccc" "ccciiiiiii" "cccccccccc" "iiiiiicccc" "cccccccccc" "gccccccccg" "    d     ")
    (conserve "WkqWWWWqkW" "ycccrrcccy" "ccccrrcccc" "lkkcrrckkl" "ccccrrcccc" "ccccrrcccc" "ykkkcckkky" "cccccccccc" "ckkkkkkkkc" "cccccccccc" "ycccrrcccy" "gcccrrcccg" "    d     ")
    (hall "WqWqWqqWqWqW" "yccccrrccccy" "gccccrrccccg" "cccccrrccccc" "lccccrrccccl" "cccccrrccccc" "WwWwlrllwWwW" "cccccrrccccc" "lccccrrccccl" "cccccrrccccc" "WqWWlrllWWqW" "cccccrrccccc" "lccccrrccccl" "cccccrrccccc"
     "WkWWlrllWWkW" "cccccrrccccc" "lccccrrccccl" "gccccrrccccg" "pccccrrccccp" "     dd     ")
    (cavern
     "############################"
     "#####O######################"
     "#..,,,,..#######........####"
     "#..,,,,,.####^.............#"
     "#..,,,,,..##...%%......^...#"
     "##..,,...###...%%...####...#"
     "###....#####......##########"
     "###....######....###########"
     "#^.....#######..####....%%##"
     "#......#######..###.......##"
     "#..##########....##..%.....#"
     "#..#%.....###..^.##........#"
     "#.........###....###..^...##"
     "#..#......###....####....###"
     "#..###...####..#######..####"
     "#...###.#####............###"
     "##..............^........###"
     "###.........#####....#######"
     "####..^..#########...#######"
     "#####....########,,,,,######"
     "#################,,,,,######"
     "###################O########")))

(defparameter *areas* nil)                      ; (name wide high map)
(flet ((keep (name) (setq *areas* (append *areas* (list (list name *map-wide* *map-high* *map*))))))
  (lay-world) (keep 'world)
  (dolist (r *rooms*)
    (new-map (length (second r)) (length (cdr r)) 'void)
    (loop for row in (cdr r) for y from 0
          do (unless (= (length row) *map-wide*) (error "A row of ~S is not ~D wide: ~S" (car r) *map-wide* row))
             (loop for c across row for x from 0 do (lay (or (cdr (assoc c *indoor-letters*)) (error "What is ~S?" c)) x y)))
    (keep (car r))))
(defconst +areas+ (length *areas*))
(defun area (name) (or (position name *areas* :key #'car :test #'same) (error "There is no place called ~S" name)))
(defun use-area (name) (destructuring-bind (w h m) (cdr (nth (area name) *areas*)) (setq *map-wide* w *map-high* h *map* m)))

(defdata map-cells u8 (loop for a in *areas* append (coerce (fourth a) 'list)))
(defdata area-start u16 (running (mapcar (lambda (a) (coerce (fourth a) 'list)) *areas*)))
(defdata area-wide u8 (mapcar #'second *areas*)) (defdata area-high u8 (mapcar #'third *areas*))

;;; doors: from a cell to a cell, and the way one faces: 0 down, 1 up, 2 left, 3 right
(defparameter *entrances*
  '((home 31 28 4 6) (lab 31 36 4 7) (tearoom 46 36 4 6) (shop 51 36 4 6) (house-a 32 41 4 5) (house-b 48 41 4 5) (house-c 52 28 4 5) (lodge 13 6 4 12) (pavilion 40 53 4 12) (icehouse 50 5 4 12) (conserve 72 13 4 12)
    (hall 40 27 5 19) (hall 41 27 6 19)))
(defparameter *doors*
  (append (loop for (room x y rx ry) in *entrances*
                collect (list 0 x y (area room) rx (1- ry) 1) collect (list (area room) rx ry 0 x (1+ y) 0))
          (list (list 0 46 14 (area 'cavern) 19 20 1) (list (area 'cavern) 19 21 0 46 15 0)
                (list 0 33 3 (area 'cavern) 5 2 0) (list (area 'cavern) 5 1 0 33 4 0))))
(defconst +doors+ (length *doors*))
(defdata doors (array u8 +doors+ 7) (flat *doors*))
(dolist (a *areas*)
  (use-area (car a))
  (dotimes (y *map-high*) (dotimes (x *map-wide*)
    (let ((door (find-if (lambda (d) (and (= (first d) (area (car a))) (= (second d) x) (= (third d) y))) *doors*)))
      (unless (eq (and door t) (= (does (cell-at x y)) 2)) (error "In ~S at ~D ~D is ~A" (car a) x y (if door "no door" "a door that leads nowhere")))))))

(defun reachable (name x y &optional blocked)
  "A table of the cells one can walk to; ledges only downwards."
  (use-area name)
  (let ((seen (make-hash-table)) (stack (list (cons x y))))
    (loop while stack
          do (let* ((at (pop stack)) (i (+ (car at) (* *map-wide* (cdr at)))))
               (unless (gethash i seen)
                 (setf (gethash i seen) t)
                 (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1))
                       do (let* ((a (+ (car at) dx)) (c (+ (cdr at) dy)) (n (cell-at a c)))
                            (when (and (>= n 0) (= (does n) 4) (= dy 1)) (incf c) (setq n (cell-at a c)))
                            (when (and (>= n 0) (member (does n) '(0 2 3)) (not (member (list a c) blocked :test #'equal))) (push (cons a c) stack)))))))
    seen))

(defun map-sheet (name)
  (use-area name)
  (let ((sheet (make-array (* 256 *map-wide* *map-high*))) (w (* 16 *map-wide*)))
    (dotimes (y *map-high*) (dotimes (x *map-wide*)
      (let ((c (nth (cell-at x y) *cell-canvases*))) (dotimes (j 16) (dotimes (i 16) (setf (aref sheet (+ (* 16 x) i (* w (+ j (* 16 y))))) (aref c (+ i (* 16 j)))))))))
    (setq *canvas* sheet *wide* w *high* (* 16 *map-high*))))
