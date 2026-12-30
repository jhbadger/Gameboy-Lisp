;;;; places.lisp -- the cells of 16 by 16 pixels that the island and its rooms are made of, the colors of the seasons and hours, and the maps.
;;;;
;;;; What a cell does: 0 one can walk, 1 one can't, 2 a door, 3 water, 4 a flat that is dry at low tide, 5 a counter to talk over, 6 a pot in the
;;;; water, 7 the lane, where the golf cart goes, 8 the field.

(in-package :gb-user)

;;; ---- the colors out of doors -----------------------------------------------------------------------------------------------------------------------------------
;;; Five palettes: what grows and its shadow; water and paint; sand and wood; dry soil and wet soil with what is on them.  Every tile outside is drawn
;;; in one of them, and so four seasons and four lights are only other numbers.

(defparameter *k* #x282038)
(defparameter *g1* #xA8DC70) (defparameter *g2* #x60B048) (defparameter *g3* #x286848)
(defparameter *w1* #xF8F8F8) (defparameter *w2* #x90C8F0) (defparameter *w3* #x4080C8)
(defparameter *s1* #xF0DCA8) (defparameter *s2* #xC89C60) (defparameter *s3* #x805038)
(defparameter *dry* #xB88858) (defparameter *wet* #x704830) (defparameter *green* #x307838) (defparameter *red* #xE05030) (defparameter *pale* #xF8F0B0)
(defparameter *outside* (list (list *g1* *g2* *g3* *k*) (list *w1* *w2* *w3* *k*) (list *s1* *s2* *s3* *k*) (list *dry* *green* *red* *pale*) (list *wet* *green* *red* *pale*)))
(defparameter *seasons*
  ;; what the first three palettes are in summer, fall and winter
  '(nil
    ((#x90D050 #x48A038 #x185838 #x282038) (#xF8F8F8 #x80D0F0 #x3890D0 #x282038) (#xF8E8B0 #xD8AC60 #x885830 #x282038))
    ((#xE0C060 #xB88030 #x704020 #x282038) (#xF8F8F0 #x98B8D8 #x4870A8 #x282038) (#xF0D8A0 #xD09850 #x884828 #x282038))
    ((#xF8F8F8 #xB8D0E8 #x587898 #x282038) (#xF8F8F8 #x98B0C8 #x486888 #x282038) (#xE8E0D8 #xB8A088 #x705850 #x282038))))
(defun lit (c r g b) (+ (ash (min 255 (round (* r (ash c -16)))) 16) (ash (min 255 (round (* g (logand 255 (ash c -8))))) 8) (min 255 (round (* b (logand 255 c))))))
;; by day, in rain, in the evening, at night
(defparameter *lights* '((1 1 1) (0.72 0.78 0.88) (1.0 0.78 0.66) (0.40 0.45 0.72)))
(asset 'outside-colors
  (loop for s in *seasons* append (loop for (r g b) in *lights* append (palette-bytes (loop for p in *outside* for i from 0 collect (mapcar (lambda (c) (lit c r g b)) (or (nth i s) p)))))))

;;; ---- cells ---------------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *cells* nil)                      ; (name set does canvas), the last one first
(defun b (c x y w h) (box c x y w h))
(defun d (c x y &rest rows) (apply #'stamp x y (list #\# c) rows))
(defun ov (c cx cy rx &optional (ry rx)) (oval c cx cy rx ry))
(defun ln (c x0 y0 x1 y1 &optional (w 1)) (line c x0 y0 x1 y1 w))
(defun pg (c &rest pts) (apply #'poly c pts))
(defmacro defcell (name set does &body body) `(push (list ',name ,set ,does (progn (new-canvas 16 16) ,@body *canvas*)) *cells*))

(defun lawn () (b *g1* 0 0 16 16) (d *g2* 2 4 "#.#" ".#.") (d *g2* 10 11 "#.#" ".#."))
(defun sand () (b *s1* 0 0 16 16) (d *s2* 3 3 "##") (d *s2* 11 10 "##"))
(defun water () (b *w3* 0 0 16 16) (b *w2* 2 4 5 1) (b *w2* 10 11 5 1))
(defun planks () (b *s2* 0 0 16 16) (loop for y in '(3 7 11 15) do (b *s3* 0 y 16 1)) (b *s1* 2 1 5 1) (b *s1* 9 9 4 1))
(defcell grass 0 0 (lawn))
(defcell tuft 0 0 (lawn) (d *g2* 6 6 "#..#..#" "##.#.##" ".#####."))
(defcell flowers 0 0 (lawn) (b *w1* 0 0 8 8) (b *g1* 0 0 8 8) (d *g3* 4 2 "#.#" "###" ".#.") (d *g3* 11 5 "#.#" "###" ".#."))
(defcell tree 0 1 (lawn) (b *k* 5 12 6 4) (b *g3* 6 12 4 3) (ov *k* 7.5 6.5 8 7.4) (ov *g3* 7.5 6.5 7 6.4) (ov *g2* 7 5 5.4 4) (d *g1* 4 2 "##.." "#..#"))
(defcell bush 0 1 (lawn) (ov *k* 7.5 9 7.4 6) (ov *g3* 7.5 9 6.4 5) (ov *g2* 6.5 8 4.6 3) (d *g1* 4 6 "#.#"))
(defcell path 0 7 (sand))
(defcell yard 0 0 (sand))
(defcell planks 0 0 (planks))
(defcell pile 0 1 (water) (b *k* 4 1 8 13) (b *w1* 5 2 6 2) (b *w2* 5 4 6 9))
(defcell water 0 3 (water))
(defcell bank 0 3 (water) (b *w1* 0 0 16 1) (b *w2* 0 1 16 2))
(defcell flat-wet 0 4 (b *w3* 0 0 16 16) (b *w2* 1 3 4 1) (b *w2* 8 3 5 1) (b *w2* 4 8 6 1) (b *w2* 11 13 4 1) (b *w2* 0 13 3 1))
(defcell flat-dry 0 0 (b *s2* 0 0 16 16) (b *s3* 1 3 5 1) (b *s3* 9 5 5 1) (b *s3* 3 10 6 1) (b *s1* 11 12 3 1) (b *s1* 7 1 3 1))
(defcell bed-wet 0 4 (b *w3* 0 0 16 16) (b *w2* 1 3 4 1) (b *w2* 8 3 5 1) (b *w2* 4 8 6 1) (b *w2* 11 13 4 1) (b *w1* 6 6 2 1) (b *w1* 9 10 2 1))
(defcell bed-dry 0 0 (b *s2* 0 0 16 16) (b *s3* 1 3 5 1) (b *s3* 9 13 5 1) (dolist (q '((4 7) (10 5) (9 10))) (ov *k* (car q) (cadr q) 2.6 2) (ov *s1* (car q) (cadr q) 1.4 1)))
(defcell marsh 0 0 (b *s1* 0 0 16 16) (loop for (x y) in '((0 1) (8 1) (4 9) (12 9)) do (d *s2* x y "#..#..#." ".#.#.#.." ".#####.." "..###...") (d *s3* (+ x 1) (+ y 4) ".#.#")))
(defcell reeds 0 1 (b *s1* 0 0 16 16) (loop for x in '(1 5 9 13) for y in '(1 0 2 0) do (b *s3* x (+ y 3) 1 12) (b *s2* (- x 1) y 3 5) (b *s2* (+ x 1) (+ y 7) 1 8)) (b *s3* 0 15 16 1))
(defcell fence 0 1 (b *s2* 0 0 16 16) (b *k* 0 5 16 4) (b *k* 0 10 16 4) (b *s1* 0 6 16 2) (b *s1* 0 11 16 2) (dolist (x '(1 9)) (b *k* x 1 6 14) (b *s1* (+ x 1) 2 4 12)))
(defcell crabpots 0 1 (b *s1* 0 0 16 16) (dolist (y '(1 8)) (b *k* 1 y 14 7) (b *s2* 2 (+ y 1) 12 5) (loop for x from 4 below 14 by 3 do (b *s3* x (+ y 1) 1 5)) (b *s3* 2 (+ y 3) 12 1)))
(defcell crate 0 1 (b *s1* 0 0 16 16) (b *k* 0 2 16 13) (b *s2* 1 3 14 11) (b *s3* 1 6 14 1) (b *s3* 1 10 14 1) (b *s1* 2 4 5 1) (b *k* 6 7 5 3) (b *s1* 7 8 3 1))
(defcell float 0 1 (b *s3* 0 0 16 16) (rim *k* 0 0 16 16) (b *s1* 1 1 14 2) (b *s2* 1 3 14 2) (b *k* 3 6 10 7) (b *s2* 4 7 8 5) (b *s1* 5 8 4 1) (b *s1* 7 10 4 1))
(defcell board 0 1 (sand) (b *k* 1 1 14 10) (b *s2* 2 2 12 8) (b *s1* 3 3 4 3) (b *s1* 9 3 4 5) (b *s1* 4 7 3 2) (b *k* 3 11 2 5) (b *k* 11 11 2 5))
(defcell sign 0 1 (sand) (b *k* 2 2 12 9) (b *s2* 3 3 10 7) (b *k* 5 5 6 1) (b *k* 5 7 4 1) (b *k* 6 11 4 5))
(defcell stone 0 1 (lawn) (b *k* 4 3 8 12) (b *g2* 5 4 6 11) (b *g1* 5 4 4 3) (b *k* 6 7 4 1) (b *k* 6 9 3 1))
(defcell knoll 0 1 (lawn) (ov *g3* 7.5 9 7 5) (ov *g2* 7.5 8 6 4) (b *k* 6 7 4 2))
(defcell shoot 0 1 (lawn) (ov *g3* 7.5 11 6 3) (ov *g2* 7.5 10 5 2) (b *k* 7 3 1 8) (d *g3* 4 2 "##...##" ".##.##." "...#..."))
(defcell sapling 0 1 (lawn) (ov *g3* 7.5 13 6 2) (b *k* 7 6 2 8) (ov *k* 7.5 5 5.6 4.6) (ov *g3* 7.5 5 4.6 3.6) (ov *g2* 7 4 3 2))
(defcell peachtree 0 1 (b *w1* 0 0 16 16) (ov *k* 7.5 6.5 8 7.2) (ov *w2* 7.5 6.5 7 6.2) (ov *w1* 6.5 5.5 5 4) (b *k* 6 13 4 3) (d *w3* 4 4 "#..#" "...." ".#..#"))
(defcell reef 0 1 (water) (ov *k* 7.5 8 6 5) (ov *w3* 7.5 8 5 4) (ov *w2* 6 7 3 2))
;; a white house: roof, wall, windows, door
(defun roof (left right) (b *red* 0 0 16 16) (loop for y in '(4 9 14) do (b *dry* 0 y 16 1)) (loop for x from 2 below 16 by 5 do (b *dry* x 0 1 4) (b *dry* (mod (+ x 2) 16) 5 1 4) (b *dry* x 10 1 4)) (when left (b *dry* 0 0 1 16)) (when right (b *dry* 15 0 1 16)))
(defcell roof-l 0 1 (roof t nil)) (defcell roof-m 0 1 (roof nil nil)) (defcell roof-r 0 1 (roof nil t))
(defun slate () (b *w3* 0 0 16 16) (loop for y in '(4 9 14) do (b *k* 0 y 16 1)) (loop for x from 2 below 16 by 5 do (b *k* x 0 1 4) (b *k* (mod (+ x 2) 16) 5 1 4) (b *k* x 10 1 4)))
(defcell slate 0 1 (slate))
(defun wall () (b *w1* 0 0 16 16) (loop for y in '(3 7 11 15) do (b *w2* 0 y 16 1)))
(defcell wall 0 1 (wall))
(defcell window 0 1 (wall) (b *k* 3 1 10 11) (b *w3* 4 2 8 9) (b *k* 7 2 1 9) (b *k* 4 6 8 1) (b *w1* 5 3 1 2))
(defcell door 0 2 (wall) (b *k* 2 0 12 16) (b *w3* 3 1 10 15) (b *w2* 4 2 8 5) (b *w2* 4 9 8 5) (b *w1* 10 8 2 1))
(defcell shut 0 1 (wall) (b *k* 2 0 12 16) (b *w3* 3 1 10 15) (b *w1* 4 2 8 5) (b *w2* 4 9 8 5) (b *w1* 10 8 2 1))
(defcell steeple 0 1 (b *w3* 0 0 16 16) (b *w1* 0 0 16 16) (pg *k* 7.5 -2 16 16 -1 16) (pg *w3* 7.5 1 14 16 1 16))
(defcell belfry 0 1 (b *k* 0 0 16 16) (b *w1* 1 0 14 16) (ov *k* 7.5 8 4 5) (b *k* 4 8 8 5) (ov *w2* 7.5 9 2 3) (b *w2* 5 11 6 1))
(defcell shopsign 0 1 (wall) (b *k* 1 2 14 12) (b *w1* 2 3 12 10) (d *w3* 3 4 "##.#.###" "#..#..#." ".#.#..#." "##.#..#.") (b *w3* 3 10 10 1))
(defcell crabsign 0 1 (wall) (b *k* 1 2 14 12) (b *w1* 2 3 12 10) (ov *w3* 7.5 8 3.4 2.4) (d *w3* 3 4 "#........#" ".#......#."))
(defcell coop 0 1 (b *s1* 0 0 16 16) (pg *k* 7.5 -1 16 6 -1 6) (pg *s3* 7.5 1 14 6 1 6) (b *k* 1 6 14 10) (b *s2* 2 7 12 8) (ov *k* 7.5 11 3 3) (b *k* 5 11 6 5))
(defcell trough 0 1 (b *s1* 0 0 16 16) (b *k* 1 6 14 8) (b *s3* 2 7 12 6) (b *s1* 3 7 10 2))
(defcell trough-full 0 1 (b *s1* 0 0 16 16) (b *k* 1 6 14 8) (b *s3* 2 9 12 4) (ov *s1* 7.5 7.5 5 1.6) (d *s2* 4 7 "#.#.#.#"))
(defcell nest 0 1 (b *s1* 0 0 16 16) (ov *k* 7.5 9 7 5) (ov *s3* 7.5 9 6 4) (ov *k* 7.5 8 4 2))
(defcell nest-egg 0 1 (b *s1* 0 0 16 16) (ov *k* 7.5 9 7 5) (ov *s3* 7.5 9 6 4) (ov *k* 7.5 8 4.4 3.4) (ov *s1* 5.5 8 1.6 2) (ov *s1* 9.5 8 1.6 2))
(defcell buoy 0 6 (water) (b *k* 5 3 6 9) (b *w1* 6 4 4 3) (b *w3* 6 7 4 2) (b *w1* 6 9 4 2) (b *k* 7 1 2 2) (b *w2* 3 13 10 1))
(defcell buoy-full 0 6 (water) (b *k* 5 5 6 9) (b *w1* 6 6 4 3) (b *w3* 6 9 4 2) (b *w1* 6 11 4 2) (b *k* 7 3 2 2) (d *w1* 1 2 "#....#......#" ".#...#.....#." ) (b *w2* 2 14 12 1))
;; the mail boat, three by two
(defun boat (dx dy)
  (flet ((bx (c x y w h) (box c (- x dx) (- y dy) w h)))
    (bx *w3* 0 0 48 32) (bx *w2* 4 28 10 1) (bx *w2* 30 29 12 1)
    (bx *k* 16 1 18 14) (bx *w1* 17 2 16 12) (bx *k* 19 4 5 5) (bx *w2* 20 5 3 3) (bx *k* 26 4 5 5) (bx *w2* 27 5 3 3)
    (loop for i from 0 below 12 do (bx *k* (+ 1 (floor i 3)) (+ 13 i) (- 46 (* 2 (floor i 3))) 1) (bx (if (< i 5) *w1* *w3*) (+ 2 (floor i 3)) (+ 13 i) (- 44 (* 2 (floor i 3))) 1))
    (bx *k* 5 25 38 1) (bx *k* 1 12 46 1)))
(defcell boat-1 0 1 (boat 0 0)) (defcell boat-2 0 1 (boat 16 0)) (defcell boat-3 0 1 (boat 32 0)) (defcell boat-4 0 1 (boat 0 16)) (defcell boat-5 0 1 (boat 16 16)) (defcell boat-6 0 1 (boat 32 16))

;; the field: weeds, and then pairs of dry and wet: hoed, sown, sprout, leaves, and nine ripe ones
(defcell weeds 0 8 (lawn) (d *g3* 2 3 "#..#..#...#" ".#.#.#.#.#." "..###...#.." "...#....#..") (d *g3* 4 10 "#..#.#" ".#.##." "..##.."))
(defun soil (c) (b c 0 0 16 16))
(defun plant (what)
  (case what
    (hoed (loop for y in '(3 7 11 15) do (d *pale* 0 y (if (= (mod y 8) 3) "#...#...#...#..." "..#...#...#...#."))))
    (sown (loop for y in '(3 7 11 15) do (d *pale* 0 y (if (= (mod y 8) 3) "#...#...#...#..." "..#...#...#...#."))) (loop for (x y) in '((3 5) (11 5) (3 13) (11 13)) do (b *green* x y 2 1)))
    (sprout (loop for (x y) in '((3 3) (10 3) (3 10) (10 10)) do (d *green* x y "#.#" ".#." ".#.")))
    (leaves (loop for (x y) in '((0 0) (8 0) (0 8) (8 8)) do (d *green* x y "..#..#.." ".##.##.." "..####.." ".#.##.#." "..###..." "...#....")))
    (t (loop for (x y) in '((0 0) (8 0) (0 8) (8 8))
             do (case what
                  (pea (d *green* x y "#..#..#." ".####.#." "#.##.##." ".##.###." "#.####.." ".##..##.") (d *pale* x y "........" "..#....." ".....#.." ".#......" "...#...."))
                  (berry (d *green* x y "........" ".##.###." "###.####" ".##.###." "..###...") (d *red* x y "........" "........" ".......#" ".##....." ".##..##." ".#...##."))
                  (potato (d *green* x y "..#..#.." ".######." "########" ".######." "#.####.#" "..#..#..") (d *pale* x y "........" "..#....." "......#."))
                  (tomato (d *green* x y "..###..." ".#####.." "#######." ".#####.." "..###..." "...#....") (d *red* x y "........" ".##....." ".##..##." ".....##." "..##...." "..##...."))
                  (corn (d *green* x y "...#...." "..##..#." "#.##.#.." ".###.#.." "..####.." "...##..." "..###..." "...##...") (d *pale* x y "...##..." "...##..." "...##..." "........"))
                  (sweet (d *green* x y "........" ".#..##.." "########" "#.####.#" ".##..##." "........") (d *red* x y "........" "........" "........" "........" "........" "..##.##." "..##.##."))
                  (kale (d *green* x y ".##.##.." "#######." "##.#.##." "#######." ".#####.." "..###...") (d *pale* x y "........" "...#...." "..#.#..." "...#...." "...#...." "...#...."))))
       (case what
         (melon (d *green* 0 1 "#..#.........#.." ".##...........##") (ov *green* 7.5 8.5 7 5.4) (loop for x in '(4 8 11) do (b *pale* x 5 1 7)) (d *green* 1 14 "#..##.....#..#"))
         (pumpkin (d *green* 0 1 "##.#.........##." ".####....#...##.") (ov *red* 7.5 9 7 5.4) (loop for x in '(4 11) do (b *pale* x 6 1 6)) (b *green* 7 2 2 3))))))
(defmacro defplants (&rest names)
  `(progn ,@(loop for n in names append (list `(defcell ,n 0 8 (soil *dry*) (plant ',n)) `(defcell ,(intern (format nil "~A-WET" n) :gb-user) 0 8 (soil *wet*) (plant ',n))))))
(defplants hoed sown sprout leaves pea berry potato tomato corn melon sweet pumpkin kale)
(defcell plot 0 8 (lawn))

;; indoors
(defparameter *f1* #xE8C088) (defparameter *f2* #xC89860) (defparameter *f3* #x986040)
(defun boards () (b *f1* 0 0 16 16) (b *f2* 0 7 16 1) (b *f2* 0 15 16 1) (b *f2* 5 0 1 7) (b *f2* 13 8 1 7))
(defun paper () (b #xD8E8E0 0 0 16 16) (loop for x from 2 below 16 by 4 do (b #xA8C8C0 x 0 1 12)) (b *k* 0 12 16 1) (b #xF8F8F8 0 13 16 3))
(defcell void 1 1 (b #x181020 0 0 16 16))
(defcell floor 1 0 (boards))
(defcell mat 1 2 (boards) (b *k* 1 3 14 12) (b *f3* 2 4 12 10) (b *f1* 4 6 8 1) (b *f1* 4 11 8 1))
(defcell paper 1 1 (paper))
(defcell pane 1 1 (paper) (b *k* 2 0 12 10) (b #x78B8E8 3 1 10 8) (b *k* 7 1 1 8) (b #xF8F8F8 4 2 2 3))
(defcell pans 1 1 (paper) (dolist (q '((3 3) (8 3) (12 3) (5 8) (10 8))) (ov *k* (car q) (cadr q) 2 2) (ov #x708890 (car q) (cadr q) 1.2 1.2)))
(defcell books 1 1 (b *k* 0 0 16 16) (b *f3* 1 1 14 14) (b *k* 1 7 14 1) (loop for i from 2 to 12 by 3 do (b (if (evenp i) *f1* *f2*) i 2 2 5) (b (if (evenp i) *f2* *f1*) (- 14 i) 9 2 5)))
(defcell goods 1 5 (b *k* 0 0 16 16) (b *f1* 1 1 14 14) (b *k* 1 7 14 1) (loop for i from 2 to 10 by 4 do (b *k* i 2 3 5) (b *f3* i 3 3 4) (b *k* i 9 3 5) (b *f2* i 10 3 3)))
(defcell counter 1 5 (boards) (b *k* 0 2 16 14) (b *f1* 0 3 16 6) (b *f3* 0 10 16 5))
(defcell table 1 5 (boards) (b *k* 0 2 16 12) (b #xF8F8F8 1 3 14 8) (b #x708890 1 12 14 1) (ov *k* 7.5 7 3.4 2.6) (ov #xD0D8D8 7.5 7 2 1.4))
(defcell stool 1 0 (boards) (ov *k* 7.5 8 5 4.6) (ov *f3* 7.5 8 4 3.6))
(defcell stove 1 1 (b *k* 0 0 16 16) (b #xD0D8D8 1 1 14 6) (ov *k* 4.5 4 2 1.6) (ov *k* 11 4 2 1.6) (b #x708890 1 8 14 7) (b *k* 3 9 10 5) (b #xF8A040 4 10 8 3))
(defcell sink 1 1 (b *k* 0 0 16 16) (b #xD0D8D8 1 1 14 14) (b *k* 3 5 10 6) (b #x78B8E8 4 6 8 4) (b *k* 7 1 2 5))
(defcell bed-1 1 1 (boards) (b *k* 0 0 16 16) (b #xF8F8F8 1 1 14 9) (b #xD0D8D8 3 3 10 5) (b #xD84848 1 11 14 5))
(defcell bed-2 1 1 (boards) (b *k* 0 0 16 15) (b #xD84848 1 0 14 13) (b #xF8D850 1 3 14 1) (b #xF8D850 5 0 1 13) (b #xF8D850 10 0 1 13))
(defcell cot 1 1 (boards) (b *k* 1 0 14 16) (b #xF8F8F8 2 1 12 6) (b #x78B8E8 2 7 12 8) (b #xF8F8F8 2 10 12 1) (b #xF8F8F8 7 7 1 8))
(defcell chest 1 1 (boards) (b *k* 0 2 16 14) (b *f3* 1 3 14 5) (b *f2* 1 9 14 6) (b #xF8D850 6 7 4 5) (b *k* 7 9 2 2))
(defcell clock 1 1 (paper) (b *k* 3 0 10 13) (b *f3* 4 1 8 11) (ov #xF8F8F8 7.5 4 3 3) (b *k* 7 2 1 3))
(defcell pew 1 1 (boards) (b *k* 0 4 16 10) (b *f3* 0 5 16 4) (b *f2* 0 10 16 3))
(defcell pulpit 1 1 (boards) (b *k* 2 1 12 15) (b *f3* 3 2 10 13) (b #xF8F8F8 4 3 8 4) (b *k* 7 8 2 6) (b *k* 5 10 6 2))
(defcell stained 1 1 (paper) (ov *k* 7.5 6 5 6) (ov #x78B8E8 7.5 6 4 5) (b *k* 7 1 1 11) (b *k* 3 6 10 1) (b #xF8F8F8 5 3 2 2) (b #xF8F8F8 9 8 2 2))
(defcell slateboard 1 1 (paper) (b *f3* 0 1 16 10) (b *k* 1 2 14 8) (d #xF8F8F8 3 4 "##.#.###.#" "#..#.#..##"))
(defcell desk 1 1 (boards) (b *k* 1 4 14 10) (b *f2* 2 5 12 5) (b #xF8F8F8 4 6 5 3) (b *f3* 2 11 12 2))
(defcell bushel 1 1 (boards) (ov *k* 7.5 9 7 6) (ov *f2* 7.5 9 6 5) (ov #x4888D0 7.5 7 5 3) (d *k* 4 5 "#..#..#"))
(defcell pickers 1 5 (boards) (b *k* 0 1 16 13) (b #xD0D8D8 0 2 16 9) (b #x708890 0 11 16 2) (ov #xD84848 4 6 2.4 1.6) (ov #xD84848 11 7 2.4 1.6) (b #xF8F8F8 7 4 2 1))
(defcell tidebooks 1 5 (boards) (b *k* 0 2 16 13) (b #xF8F8F8 1 3 14 8) (b #x708890 1 12 14 2) (b *k* 3 4 9 6) (b #x78B8E8 4 5 7 4))
(defcell ladder 1 1 (paper) (b *k* 3 0 2 16) (b *k* 11 0 2 16) (dolist (y '(2 6 10 14)) (b *f3* 5 y 6 2)))

(setq *cells* (reverse *cells*))
(defconst +cells+ (length *cells*))
(defun cell (name) (or (position name *cells* :key #'car :test #'same) (error "There is no cell ~S" name)))
(defgbmacro cell-is (name) (cell name))
(defparameter *cell-tiles* (make-array (length *cells*)))
(defparameter *inside* nil)
;; a set: 40 bytes of colors, 24 of nothing, and 216 tiles
(loop for set below 2
      do (let* ((mine (loop for c in *cells* for i from 0 when (= (second c) set) collect i)) (wide (* 16 (length mine))) (palettes nil) (known (make-hash-table :test #'equal)) (tiles nil) (n 0))
           (new-canvas wide 16)
           (loop for i in mine for k from 0 do (let ((c (fourth (nth i *cells*)))) (dotimes (y 16) (dotimes (x 16) (ink-dot (+ x (* 16 k)) y (aref c (+ x (* 16 y))))))))
           (setq palettes (if (= set 0) *outside* (some-palettes (different-heaps (picture-heaps wide 16)) 5)))
           (loop for i in mine for k from 0
                 do (setf (aref *cell-tiles* i)
                          (loop for (x y) in '((0 0) (8 0) (0 8) (8 8))
                                collect (let* ((px (+ x (* 16 k))) (heap (tile-heap px y)) (p (best-palette heap palettes)) (bytes (tile-bytes px y (nth p palettes))) (found (gethash bytes known)))
                                          (when (and (= set 0) (> (loss heap (nth p palettes)) 0)) (error "A tile of ~A has colors of more than one palette: ~{~X ~}" (first (nth i *cells*)) (mapcar #'car heap)))
                                          (unless found
                                            (push bytes tiles) (setq found (cons n 0)) (incf n)
                                            (loop for (across down flags) in '((t t #x60) (t nil #x20) (nil t #x40))
                                                  do (let ((f (flipped-tile bytes across down))) (unless (gethash f known) (setf (gethash f known) (cons (car found) flags)))))
                                            (setf (gethash bytes known) found))
                                          (list (car found) (logior 8 (+ p 1) (cdr found)))))))
           (format t "~&set ~D: ~D cells, ~D tiles~%" set (length mine) n)
           (when (> n 216) (error "Set ~D has ~D tiles" set n))
           (asset (list 'cells set) (append (palette-bytes palettes) (loop repeat 24 collect 0) (flat (nreverse tiles)) (loop repeat (* 16 (- 216 n)) collect 0)))))
(defdata cell-tiles (array u8 +cells+ 8) (loop for c across *cell-tiles* append (append (mapcar #'first c) (mapcar #'second c))) :near t)
(defdata cell-does u8 (mapcar #'third *cells*) :near t)

;;; ---- the island --------------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *key*
  '((#\~ water) (#\. grass) (#\, tuft) (#\* flowers) (#\T tree) (#\B bush) (#\: path) (#\; yard) (#\= planks) (#\| pile) (#\m marsh) (#\r reeds) (#\f flat-wet) (#\o bed-wet) (#\F fence)
    (#\p crabpots) (#\C crate) (#\Q float) (#\N board) (#\S sign) (#\+ stone) (#\^ knoll) (#\[ roof-l) (#\- roof-m) (#\] roof-r) (#\/ slate) (#\W wall) (#\w window) (#\D door) (#\d shut)
    (#\A steeple) (#\b belfry) (#\$ shopsign) (#\% crabsign) (#\c coop) (#\t trough) (#\n nest) (#\& reef) (#\# plot)))
(defparameter *island*
  ;; 48 by 42
  '("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~rrrrr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
    "~~~~rrmmmmmrrTTT.T.TTTTTT..T[---]TTTBrr~~~~~~~~~"
    "~~~rmmmmmmmr,..............B[---].F.F.Brr~~~~~~~"
    "~~rmmmmmmmmrFFFFFFFFFFFFF...wWDwWB;c;n;Brr~~~~~~"
    "~~rmmmm~~mmrF##########F..*..::*..;;;;;F.mr~~~~~"
    "~~rmmm~~~mmrF##########F.*...::..*;;t;;F.mr~~~~~"
    "~~rmmm~~mmmrF##########F..:::::.,.FFF;FF.m===Q~~"
    "~~~rmm~~mmmrF##########F..::...,......:..m===~~~"
    "~~~rmmm~~mmrF##########...::.::::::::::::====~~~"
    "~~~~rmm~~mmrF##########.::::::....,......mr~~~~~"
    "~~~~rmmm~~mrF##########F.S::.....*...BBB.mr~~~~~"
    "~~~rmmmm~~mrFFFFFFFFFFFFF.::..A......B^..mmr~~~~"
    "~~~rmmm~~mmr..T....*.....,::..b..B..,....mmr~~~~"
    "~~rmmm~~~mmr.[---].......,:://///.B..B.Bmmmroor~"
    "~~rmm~~~mmm..[---]..p.*...::WwWwW..T..Bmmffff~~~"
    "~~rmmm~~mmm*.wWDwW.pp.....::wWDWw....Tmmffof~~~~"
    "~~~rmm~~~mm.,..:..........::..:..*...mmmffff~~~~"
    "~~~rmmm~~mmm...:::::::::::::::::....mmmffffff~~~"
    "~~~~rmmm~~mmm.............::.......,mmffmmfoff~~"
    "~~~~rmmm~~~mmm.T..B..*....::...*..Bmmmfmmmmmffr~"
    "~~~rmmmmm~~mmr[---]..,.T..::[---].Bmmffm.+.+mrf~"
    "~~rmmmmmm~~mmr[---].......::[---]..mmfffm...+mr~"
    "~~rmmmm~~~mmmmwWDW$.N.....::wWDwW.,mmfffffm+.mr~"
    "~~rmmm~~~mmmm...:..........:..:..*.mmfffffm.,.r~"
    "~~~rmm~~mmmmm*..:::::::::::::::....mmmffmmm+mmr~"
    "~~~rmmm~~mmmm.........*...::....,..mmmmfffmmrr~~"
    "~~~~rmmm~~mmmB..,.........::........mmmmffffr~~~"
    "~~~~~rmmm~~mmmB[---].T....::..T[---]Bmmmmrrr~~~~"
    "~~~~~~rmmm~~mmm[---].....*::..*[---].mmmrr~~~~~~"
    "~~~~~~rmmmm~~mmwWDW%.pp...::..FwdWwWFmmrr~~~~~~~"
    "~~~~~~~rrmm~~~mm.:....pp..::...:.*...mr~~~~~~~~~"
    "~~~~~~~~~rmm~~mm.::::::::::::::::..,mrr~~~~~~~~~"
    "~~~~~~~~~~rroooff..,...;;;;;;.......rr~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~fff.p.C;;;;;;;N.rrrr~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~~~~~|====|~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~~~~~~====~~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~~~~~|====|~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~=========~~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~|=|~|====|~~~~~~~~~~~~~~~~~~~"
    "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"))
(defparameter *room-key*
  '((#\Space void) (#\. floor) (#\_ mat) (#\# paper) (#\o pane) (#\P pans) (#\B books) (#\G goods) (#\= counter) (#\t table) (#\s stool) (#\O stove) (#\S sink) (#\1 bed-1) (#\2 bed-2) (#\c cot) (#\h chest)
    (#\K clock) (#\p pew) (#\U pulpit) (#\Y stained) (#\L slateboard) (#\d desk) (#\u bushel) (#\X pickers) (#\T tidebooks) (#\l ladder)))
(defparameter *rooms*
  '((home  "############" "#oPP#K##o#o#" "SO=..B1..ccc" "....s.2....h" "..tt........" ".stts......." "............" "....._......")
    (elders "##########" "#o#PO#K#o#" "S.....T..1" ".........2" "..tt......" "..tt...B.." ".........." "...._.....")
    (church "##########" "#Y##Y##Y##" "....U....." ".........." "ppp...pppp" "ppp...pppp" "ppp...pppp" ".........." "...._.....")
    (school "##########" "#oLLLL#oB#" ".........." ".d..d..d.." ".........." ".d..d..d.." ".........." "...._.....")
    (store "##########" "GGGG#o#GGG" ".........G" "====.....G" "...=.uu..." "........hh" ".........." "...._.....")
    (crabhouse "##########" "#o##o##o##" "uu......uu" ".XXXXXXX.." ".s.s.s.s.." ".........." "u........u" "...._.....")))
(defparameter *areas* (append (list (cons 'island *island*)) *rooms*))
(defun area (name) (or (position name *areas* :key #'car :test #'same) (error "There is no place ~S" name)))
(defparameter *maps*
  ;; name, how wide, how high, and the cells
  (loop for (name . rows) in *areas*
        collect (let ((w (length (first rows))) (key (if (eq name 'island) *key* *room-key*)))
                  (dolist (r rows) (unless (= (length r) w) (error "A row of ~A has ~D letters and not ~D: ~S" name (length r) w r)))
                  (list name w (length rows) (loop for r in rows append (map 'list (lambda (ch) (cell (or (second (assoc ch key)) (error "What is ~S in ~A?" ch name)))) r))))))
(defdata area-wide u8 (mapcar #'second *maps*)) (defdata area-high u8 (mapcar #'third *maps*))
(defconst +field-x+ 13) (defconst +field-y+ 6) (defconst +field-w+ 10) (defconst +field-h+ 7) (defconst +plots+ 70)
(defun map-cell (area x y) (let ((m (nth (area area) *maps*))) (nth (+ x (* y (second m))) (fourth m))))
(defun map-does (area x y) (third (nth (map-cell area x y) *cells*)))
;; water below land has a white edge
(let* ((m (first *maps*)) (cells (coerce (fourth m) 'vector)) (soft (mapcar #'cell '(water pile bank flat-wet bed-wet planks reef float))))
  (loop for i from 48 below (* 48 42) do (when (and (= (aref cells i) (cell 'water)) (not (member (aref cells (- i 48)) soft))) (setf (aref cells i) (cell 'bank))))
  (setf (car (nthcdr 3 m)) (coerce cells 'list)))
(dolist (m *maps*) (asset (list 'map (first m)) (fourth m)))
;; the doors: a place, where, where to, where, and which way one looks then (0 down, 1 up, 2 left, 3 right)
(defparameter *doors*
  (loop for (room x y rx ry) in '((home 30 5 5 7) (elders 15 17 4 7) (church 30 17 4 8) (school 30 24 4 7) (store 16 24 4 7) (crabhouse 17 31 4 7))
        append (list (list 'island x y room rx (1- ry) 1) (list room rx ry 'island x (1+ y) 0))))
(loop for (a x y to tx ty) in *doors* do (unless (= (map-does a x y) 2) (error "No door at ~S" (list a x y))) (unless (member (map-does to tx ty) '(0 7)) (error "The door ~S leads into a wall" (list a x y to tx ty))))
(defdata doors (array u8 12 7) (loop for (a x y to tx ty way) in *doors* append (list (area a) x y (area to) tx ty way)))
(defun find-cells (name) (loop for y below 42 append (loop for x below 48 when (= (map-cell 'island x y) (cell name)) collect (+ x (* 48 y)))))
(defdata oyster-beds u16 (find-cells 'bed-wet))
(defconst +beds+ (length (find-cells 'bed-wet)))

(defun map-sheet (area &optional (season 0) (light 0))
  "The map in a season, for a look."
  (destructuring-bind (name w h cells) (nth (area area) *maps*)
    (declare (ignorable name))
    (let ((sheet (make-array (* 256 w h) :initial-element 0)) (table (make-hash-table)))
      (loop for p in *outside* for q in (append (nth season *seasons*) (list nil nil nil nil nil)) do (loop for a in p for i from 0 do (setf (gethash a table) (apply #'lit (if q (nth i q) a) (nth light *lights*)))))
      (loop for c in cells for n from 0
            do (let ((canvas (fourth (nth c *cells*))))
                 (dotimes (y 16) (dotimes (x 16) (let ((q (aref canvas (+ x (* 16 y))))) (setf (aref sheet (+ (* 16 (mod n w)) x (* 16 w (+ y (* 16 (floor n w)))))) (gethash q table q)))))))
      (setq *canvas* sheet *wide* (* 16 w) *high* (* 16 h)))))
