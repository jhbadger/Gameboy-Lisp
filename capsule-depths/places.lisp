;;;; places.lisp -- the cells of 16 by 16 pixels that everything is made of, Lantern Row, and the eighteen floors below it.
;;;;
;;;; The floors are laid out by a function while the game is built, always in the same way: rooms in a grid, all of them connected, with a
;;;; locked gate before the stairs and the key at the end of some other way.  Every floor is then walked through to see that it can be done.

(in-package :gb-user)

;;; ---- cells ------------------------------------------------------------------------------------------------------------------------------------
;;; What a cell does: 0 one can walk, 1 a wall, 2 a way out, 3 low: shots pass over it, 4 a gate, 5 it breaks, 6 a wall with something to say.

(defparameter *cells* nil)                      ; (set name does canvas), the last one first
(defparameter *k* #x181828)
(defun b (c x y w h) (box c x y w h))
(defun d (c x y &rest rows) (apply #'stamp x y (list #\# c) rows))
(defmacro defcell (set name does &body body) `(push (list ,set ',name ,does (progn (new-canvas 16 16) ,@body *canvas*)) *cells*))

(defun bricks (light dark line) (b light 0 0 16 16) (loop for y in '(3 7 11 15) do (b line 0 y 16 1)) (loop for y in '(0 8) do (b line 3 y 1 3) (b line 11 y 1 3)) (loop for y in '(4 12) do (b line 7 y 1 3) (b line 15 y 1 3)) (b dark 4 2 7 1) (b dark 8 6 7 1) (b dark 12 10 4 1) (b dark 0 14 7 1))
(defun slabs (light line) (b light 0 0 16 16) (b line 0 7 16 1) (b line 0 15 16 1) (b line 3 0 1 7) (b line 11 8 1 7))
(defun plates (light line) (b light 0 0 16 16) (b line 0 0 16 1) (b line 0 0 1 16) (dolist (q '((2 2) (13 2) (2 13) (13 13))) (ink-dot (car q) (cadr q) line)))

;; Each dungeon has the same twelve cells: its floor twice, the top and the face of a wall, a pillar, something low, a gate, the stairs down and
;; up, a crate that breaks, an ornament on the floor and one that is in the way.
(defmacro defdungeon (set (f1 f2 w1 w2 a1 a2) floor other top face pillar low ornament thing)
  `(let ((f1 ,f1) (f2 ,f2) (w1 ,w1) (w2 ,w2) (a1 ,a1) (a2 ,a2))
     (declare (ignorable f1 f2 w1 w2 a1 a2))
     (defcell ,set floor 0 ,floor)
     (defcell ,set other 0 ,floor ,other)
     (defcell ,set top 1 ,top)
     (defcell ,set face 1 ,face)
     (defcell ,set pillar 1 ,floor ,pillar)
     (defcell ,set low 3 ,low)
     (defcell ,set gate 4 ,floor (b *k* 0 0 16 16) (loop for x in '(1 5 9 13) do (b a1 x 0 2 16)) (b *k* 0 4 16 1) (b a1 0 5 16 2) (b *k* 0 7 16 1) (b *k* 5 7 6 6) (b a2 6 8 4 4) (b *k* 7 9 2 2))
     (defcell ,set down 2 ,floor (b *k* 1 1 14 14) (loop for i below 4 do (b (if (evenp i) a2 a1) (+ 2 i) (+ 2 (* 3 i)) (- 12 (* 2 i)) 2)))
     (defcell ,set up 0 ,floor (b w2 1 1 14 14) (loop for i below 4 do (b f1 2 (+ 2 (* 3 i)) 12 2)))
     (defcell ,set crate 5 ,floor (b *k* 1 2 14 13) (b a1 2 3 12 11) (b a2 3 4 10 2) (line *k* 3 7 12 12) (line *k* 12 7 3 12) (b *k* 2 7 12 1))
     (defcell ,set ornament 0 ,floor ,ornament)
     (defcell ,set thing 1 ,floor ,thing)))

(defdungeon 0 (#x8890B0 #x687098 #xA05048 #x703038 #xE8A840 #xF8E8A0) ; Tanuki Alley, in the rain
  (slabs f1 f2) (d #xB8C8E0 5 2 "##...." "..##.." "....##")
  (progn (b #x484868 0 0 16 16) (d f2 2 3 "#....#...." "" "....#....#" "" "..#....#.."))
  (progn (bricks w1 #xC87860 w2) (b *k* 0 15 16 1))
  (progn (b *k* 5 5 6 11) (b f2 6 6 4 9) (oval *k* 7.5 5 6 5.4) (oval #xE8A840 7.5 5 5 4.4) (b #xF8E8A0 5 3 2 4) (b *k* 2 5 11 1))
  (progn (b f2 0 0 16 16) (oval #x4870A8 7.5 7.5 9 8) (oval #x4870A8 7.5 7.5 7.4 6.4) (d #xB8C8E0 4 4 ".####" "#...." "" "......###"))
  (progn (oval f2 7.5 7.5 5 5) (oval f1 7.5 7.5 4 4) (loop for x in '(5 7 9) do (b f2 x 5 1 6)))
  (progn (b *k* 2 2 12 13) (b #x4870A8 3 3 10 11) (b #xB8C8E0 4 4 3 4) (b #xB8C8E0 9 4 3 4) (b *k* 3 9 10 1) (b #xB8C8E0 5 11 6 1)))
(defdungeon 1 (#xA0A890 #x788068 #x587058 #x385040 #xE8A840 #xF8E8A0) ; the storm drains
  (slabs f1 f2) (d f2 4 3 "#..#" ".##." "..#.")
  (progn (b w2 0 0 16 16) (d w1 3 4 "##....##" "" "" "....##...." "" "" "#......#"))
  (progn (b w1 0 0 16 16) (b f1 0 0 16 2) (b w2 0 7 16 1) (b w2 7 2 1 5) (b w2 3 8 1 6) (b w2 12 8 1 6) (b *k* 0 14 16 2) (b #x88B048 9 2 2 6) (b #x88B048 12 2 1 3))
  (progn (oval *k* 7.5 8 7 7.4) (oval w1 7.5 8 6 6.4) (oval f1 6 6 3 3) (oval *k* 7.5 8 2 2))
  (progn (b #x307898 0 0 16 16) (b #x70B8C8 2 3 6 1) (b #x70B8C8 9 9 5 1) (b #x70B8C8 0 13 4 1) (b #x204868 0 6 5 1) (b #x204868 10 14 6 1))
  (progn (b *k* 2 2 12 12) (loop for y in '(3 6 9 12) do (b f2 3 y 10 1)))
  (progn (b *k* 1 4 14 8) (b #xE8A840 2 5 12 6) (b *k* 5 4 2 8) (b *k* 10 4 2 8) (b #xF8E8A0 2 6 3 1)))
(defdungeon 2 (#xF0DCB8 #xD0A878 #xB05878 #x703050 #xD8A038 #xF8E8A0) ; the department store at night
  (progn (b f1 0 0 16 16) (b f2 0 0 8 8) (b f2 8 8 8 8)) (d #xF8F8F8 5 5 "#.#" ".#." "#.#")
  (progn (b w2 0 0 16 16) (loop for (x y) in '((3 3) (11 3) (7 8) (3 13) (11 13)) do (d w1 x y "##" "##")))
  (progn (b w1 0 0 16 16) (loop for x from 1 below 16 by 4 do (b #xD88098 x 0 1 11)) (b #xD8A038 0 11 16 1) (b w2 0 12 16 3) (b *k* 0 15 16 1))
  (progn (b *k* 3 0 10 16) (b #xF8F8F8 4 1 8 14) (b f2 9 1 3 14) (b *k* 2 0 12 3) (b #xD8A038 3 1 10 1) (b *k* 2 13 12 3) (b #xD8A038 3 14 10 1))
  (progn (b *k* 0 2 16 14) (b #xF8F8F8 1 3 14 5) (b f2 1 8 14 7) (d w1 3 4 "##..##..##" "##..##..##") (b w2 1 14 14 1))
  (progn (b w1 1 1 14 14) (b #xD8A038 2 2 12 12) (b w1 3 3 10 10) (d #xF8E8A0 6 6 ".##." "####" "####" ".##."))
  (progn (b *k* 2 0 12 15) (b #xD8A038 3 1 10 13) (b #xF8F8F8 4 2 8 11) (line f2 5 9 9 3) (b *k* 1 14 14 2)))
(defdungeon 3 (#x283060 #x384888 #x5870C8 #x182048 #x30A878 #xC8F8D8) ; the server
  (plates f1 f2) (d #x30A878 3 4 "##.###.#" "" "#.##.###" "" "###.#")
  (progn (b #x101838 0 0 16 16) (b w2 3 0 2 16) (b w2 11 0 1 16) (b #x30A878 3 5 2 2) (b #x30A878 11 11 1 2))
  (progn (b w2 0 0 16 16) (b w1 1 1 14 13) (b w2 2 2 12 11) (loop for y in '(3 6 9) do (b #x30A878 3 y 3 1) (b #xC8F8D8 8 y 1 1) (b w1 10 y 3 1)) (b *k* 0 15 16 1))
  (progn (b *k* 2 0 12 16) (b w1 3 1 10 14) (b *k* 4 2 8 11) (loop for y in '(3 5 7 9 11) do (b #x30A878 5 y 3 1) (b #xC8F8D8 10 y 1 1)))
  (progn (b #x080818 0 0 16 16) (d #x384888 2 3 "#" "" "" "......#" "" "" "" "...........#" "" "##"))
  (progn (b #x30A878 7 0 2 16) (b #x30A878 0 7 16 2) (b f1 5 5 6 6) (b #xC8F8D8 6 6 4 4))
  (progn (b *k* 1 1 14 13) (b w1 2 2 12 11) (b *k* 3 3 10 7) (d #xC8F8D8 4 4 "#.##.###" "" "###.#" "" "##.#.##") (b *k* 4 14 8 2)))
(defdungeon 4 (#xF8F8F8 #xC0D8F0 #x7888B0 #x485880 #xB07840 #xE8C078) ; the Moonveil keep, from Starfall Online
  (progn (b f1 0 0 16 16) (d f2 2 4 "###" ".##") (d f2 10 11 "##" "###")) (d #x7888B0 5 5 "#..#" ".##." ".##." "#..#")
  (progn (b w2 0 0 16 16) (b w1 1 1 6 6) (b w1 9 1 6 6) (b w1 1 9 6 6) (b w1 9 9 6 6))
  (progn (b w1 0 0 16 16) (b f1 0 0 16 3) (b f2 0 3 16 1) (d f1 3 4 "##....##" "#......#") (b w2 0 8 16 1) (b w2 7 4 1 4) (b w2 3 9 1 5) (b w2 12 9 1 5) (b *k* 0 14 16 2))
  (progn (b *k* 3 2 10 14) (b w1 4 3 8 12) (b f2 5 3 2 12) (oval *k* 7.5 3 6.4 3.4) (oval f1 7.5 3 5.4 2.4))
  (progn (b #x80B8E8 0 0 16 16) (line f1 2 8 7 3) (line f1 9 13 13 9) (d f1 1 1 "##") (d f2 11 3 "###" "##"))
  (progn (loop for i below 8 for a = (* i 0.785) do (line f2 7 7 (round (+ 7 (* 6 (cos a)))) (round (+ 7 (* 6 (sin a)))))) (oval #x7888B0 7.5 7.5 2 2))
  (progn (b *k* 5 9 6 7) (poly *k* 7.5 -2 16 12 -1 12) (poly w2 7.5 1 14 11 1 11) (poly f1 7.5 1 10 6 5 6) (d f1 3 9 "##...##.##")))
(defdungeon 5 (#xF0B8D0 #xD890B0 #xC04880 #x702858 #xE0A030 #xF8F0D0) ; inside the machine
  (plates f1 f2) (progn (oval f2 7.5 7.5 4 4) (oval f1 7.5 7.5 2.4 2.4))
  (progn (b w2 0 0 16 16) (loop for (x y) in '((3 3) (11 11)) do (oval w1 x y 2.6)) (b w1 8 2 6 2) (b w1 2 10 6 2))
  (progn (b w1 0 0 16 16) (b #xF8F0D0 0 1 16 2) (loop for x in '(3 11) do (oval w2 x 8 3) (oval #xE0A030 x 8 2)) (b w2 0 12 16 2) (b *k* 0 14 16 2))
  (progn (oval *k* 7.5 7.5 7.6 7.6) (oval #xE0A030 7.5 7.5 6.6 6.6) (b *k* 1 7 14 2) (b #xF8F0D0 4 3 4 2) (loop for x from 2 to 12 do (loop for y from 9 to 13 do (when (eql (at x y) #xE0A030) (ink-dot x y w1)))))
  (progn (b #x301838 0 0 16 16) (b w2 0 0 16 2) (d w2 3 5 "#.#.#.#.#.") (d w2 2 9 "#.#.#.#.#.#") (d w2 3 13 "#.#.#.#.#."))
  (progn (path #xE0A030 2 1 7 7 7 7 13 14 13) (oval #xE0A030 3 7 2 2) (oval #xE0A030 13 13 2 2))
  (progn (b *k* 2 1 12 15) (b #xF8F0D0 3 2 10 6) (oval w1 6 6 2 2) (oval #xE0A030 10 6 2 2) (b w1 3 8 10 7) (b *k* 6 10 4 3)))

;; Lantern Row: spring in the west, snow in the east.
(defparameter *g1* #xA8E080) (defparameter *g2* #x60A850) (defparameter *g3* #x286848) (defparameter *pk* #xF8A8C8)
(defparameter *s1* #xF8F8F8) (defparameter *s2* #xB8D0F0) (defparameter *s3* #x6080B8)
(defparameter *p1* #xF0DCA8) (defparameter *p2* #xD0A070) (defparameter *r1* #xD85048) (defparameter *r2* #x903040)
(defun lawn () (b *g1* 0 0 16 16) (d *g2* 2 4 "#.#" ".#.") (d *g2* 10 11 "#.#" ".#."))
(defun snow () (b *s1* 0 0 16 16) (d *s2* 2 5 "##") (d *s2* 10 12 "###"))
(defun lane () (b *p1* 0 0 16 16) (d *p2* 3 3 "##") (d *p2* 11 10 "##"))
(defcell 6 grass 0 (lawn))
(defcell 6 petals 0 (lawn) (d *pk* 5 2 "##") (d *pk* 12 7 "#" "#") (d *pk* 3 12 "##") (d *pk* 9 14 "#"))
(defcell 6 snow 0 (snow))
(defcell 6 lane 0 (lane))
(defcell 6 plowed 0 (b *s2* 0 0 16 16) (d *s1* 0 0 "################" ".##...###....##." "") (d *s1* 0 14 "..###.....##...." "################") (d *s3* 5 7 "##") (d *s3* 11 10 "##"))
(defcell 6 cherry 1 (lawn) (b *k* 6 11 4 5) (oval *k* 7.5 6.5 8 7) (oval #xE070A0 7.5 6.5 7 6) (oval *pk* 6.6 5.2 5.4 4.4) (d #xE070A0 3 3 "#...#..#" "" "..#...#") (b #x905060 7 12 2 4))
(defcell 6 pine 1 (snow) (b *k* 6 12 4 4) (poly *k* 7.5 -1 16 13 -1 13) (poly *s3* 7.5 1 14 12 1 12) (poly *s1* 7 2 11 7 4 7) (line *k* 4 8 11 8) (b *s1* 4 9 5 1))
(defcell 6 holly 1 (snow) (oval *k* 7.5 9 7.8 6.8) (oval *g3* 7.5 9 6.8 5.8) (poly *s1* 2 7 4 3 11 3 13 7 9 6 5 8) (dolist (q '((4 10) (9 12) (11 9))) (b *r1* (car q) (cadr q) 2 2)))
(defcell 6 fence 1 (lawn) (dolist (x '(1 9)) (b *k* x 2 6 13) (b #xF8F8F8 (+ x 1) 3 4 11)) (b *k* 0 5 16 5) (b #xF8F8F8 0 6 16 3))
(defcell 6 rail 1 (snow) (b *k* 0 3 16 1) (b *k* 0 12 16 1) (loop for x from 0 below 16 by 4 do (line *s3* x 11 (+ x 3) 4)) (b *k* 7 2 2 13))
(defun wall-cell () (b #xF8F8F8 0 0 16 16) (b *s2* 0 14 16 2))
(defun window () (b *k* 3 2 10 11) (b *s3* 4 3 8 9) (b *k* 7 3 1 9) (b #xF8F8F8 5 4 1 3))
(defun roof (c dark) (b c 0 0 16 16) (b *k* 0 0 16 1) (b dark 0 5 16 1) (b dark 0 10 16 1) (loop for x from 2 below 16 by 5 do (b dark x 1 1 4) (b dark (mod (+ x 2) 16) 6 1 4)) (b *k* 0 15 16 1))
(defcell 6 roof 1 (roof *r1* *r2*)) (defcell 6 snowroof 1 (roof *s1* *s2*))
(defcell 6 window 1 (wall-cell) (window))
(defcell 6 brick 1 (bricks *r1* #xF8F8F8 *r2*) (window))
(defun door-cell () (b *k* 2 1 12 15) (b *r2* 3 2 10 14) (b *r1* 4 3 8 5) (b *r1* 4 10 8 5) (b #xF8F8F8 10 9 1 2))
(defcell 6 door 1 (wall-cell) (door-cell))
(defcell 6 brickdoor 1 (bricks *r1* #xF8F8F8 *r2*) (door-cell))
(defun way-in (c) (b *k* 0 0 16 16) (b c 1 1 14 2) (b c 1 1 2 15) (b c 13 1 2 15) (loop for i below 3 do (b (if (= i 1) *s2* *s3*) (+ 4 i) (+ 13 (* -3 i)) (- 8 (* 2 i)) 2)))
(defcell 6 way-store 2 (way-in *r1*)) (defcell 6 way-alley 2 (way-in #xF8F8F8))
(defcell 6 manhole 2 (snow) (oval *k* 7.5 8 7 6) (oval *s3* 7.5 8 6 5) (oval *k* 7.5 9 4.4 3.4))
(defun signboard () (wall-cell) (b *k* 1 1 14 12) (b #xF8F8F8 2 2 12 10))
(defcell 6 sign-dress 1 (signboard) (d *r1* 4 3 ".##..##." "..####.." "..####.." "..####.." ".######." ".######." "########" "########"))
(defcell 6 sign-star 1 (signboard) (d *s3* 4 3 "...##..." "...##..." "########" ".######." "..####.." ".######." ".##..##." "##....##"))
(defcell 6 sign-data 1 (signboard) (d *s3* 4 3 "..#..#.." ".######." "##.##.##" "########" ".######." "..####.." "...##..."))
(defcell 6 sign-tea 1 (signboard) (d *r1* 4 4 "######.." "########" "######.#" "########" "######.." ".####..."))
(defcell 6 lantern 1 (lane) (b *k* 7 0 2 16) (oval *k* 7.5 6 5.4 5) (oval *r1* 7.5 6 4.4 4) (b #xF8F8F8 6 4 1 4) (b *k* 5 14 6 2))
(defcell 6 lamp 1 (snow) (b *k* 7 4 2 12) (b *k* 4 0 8 6) (b #xF8F8F8 5 1 6 4) (b *k* 5 14 6 2))
(defcell 6 board 1 (snow) (b *k* 1 3 14 11) (b #xF8F8F8 2 4 12 9) (b *s3* 4 4 1 9) (loop for y in '(5 7 9 11) do (b *s3* 5 y 2 1)))
(defcell 6 bench 1 (lane) (b *k* 1 4 14 8) (b *p2* 2 5 12 3) (b *p1* 2 8 12 3) (b *k* 2 12 2 3) (b *k* 12 12 2 3))
(defcell 6 car 1 (snow) (oval *k* 7.5 9 8 6.4) (oval *s1* 7.5 8 7 5) (b *s3* 2 9 12 2) (b *k* 2 13 3 2) (b *k* 11 13 3 2))
(defcell 6 gacha-top 1 (lane) (b *k* 1 1 14 15) (b #xE070A0 2 2 12 14) (b *k* 3 4 10 9) (b #xF8F8F8 4 5 8 7) (loop for (x y c) in (list (list 5 9 *pk*) (list 8 8 #xE070A0) (list 9 10 *pk*) (list 6 6 #xE070A0)) do (b c x y 2 2)))
(defcell 6 gacha 2 (lane) (b *k* 1 0 14 16) (b #xE070A0 2 0 12 15) (b #xF8F8F8 4 2 3 3) (b *k* 4 7 8 9) (b *s3* 6 10 4 2) (b *s2* 6 13 4 2))
(setq *cells* (reverse *cells*))

(defun set-cells (set) (remove-if-not (lambda (c) (= (first c) set)) *cells*))
(defun cell (set name) (or (position name (set-cells set) :key #'second :test #'same) (error "Place ~D has no cell ~S" set name)))
(defparameter *cell-room* 44)
(loop for set below 7
      do (let* ((mine (set-cells set)) (wide (* 16 (length mine))) (known (make-hash-table :test #'equal)) (tiles nil) (n 0) (numbers nil) (attributes nil))
           (new-canvas wide 16)
           (loop for c in mine for k from 0 do (dotimes (y 16) (dotimes (x 16) (ink-dot (+ x (* 16 k)) y (aref (fourth c) (+ x (* 16 y)))))))
           (let ((palettes (some-palettes (different-heaps (picture-heaps wide 16)) 4)))
             (loop for k below (length mine)
                   do (loop for (x y) in '((0 0) (8 0) (0 8) (8 8))
                            do (let* ((px (+ x (* 16 k))) (p (best-palette (tile-heap px y) palettes)) (bytes (tile-bytes px y (nth p palettes))) (found (gethash bytes known)))
                                 (unless found
                                   (push bytes tiles) (setq found (cons n 0)) (incf n)
                                   (loop for (across down flags) in '((t t #x60) (t nil #x20) (nil t #x40))
                                         do (let ((f (flipped-tile bytes across down))) (unless (gethash f known) (setf (gethash f known) (cons (car found) flags)))))
                                   (setf (gethash bytes known) found))
                                 (push (car found) numbers) (push (logior 8 (+ p 1) (cdr found)) attributes))))
             (setq numbers (nreverse numbers) attributes (nreverse attributes))
             (format t "~&place ~D: ~D cells, ~D tiles~%" set (length mine) n)
             (when (> n 128) (error "Place ~D has ~D tiles" set n))
             ;; 32 bytes of colors, 44 of what the cells do, for each 4 tiles and 4 attributes, and 2 KB of tiles
             (asset (list 'cells set)
                    (append (palette-bytes palettes) (loop for k below *cell-room* collect (if (nth k mine) (third (nth k mine)) 1))
                            (loop for k below *cell-room* append (if (nth k mine) (append (subseq numbers (* 4 k) (* 4 (1+ k))) (subseq attributes (* 4 k) (* 4 (1+ k)))) '(0 0 0 0 8 8 8 8)))
                            (flat (nreverse tiles)) (loop repeat (* 16 (- 128 n)) collect 0))))))

;;; ---- laying out ------------------------------------------------------------------------------------------------------------------------------

(defparameter *map* nil) (defparameter *map-wide* 0) (defparameter *map-high* 0)
(defun new-map (w h fill) (setq *map-wide* w *map-high* h *map* (make-array (* w h) :initial-element fill)))
(defun cell-at (x y) (if (and (< -1 x *map-wide*) (< -1 y *map-high*)) (aref *map* (+ x (* y *map-wide*))) 2))
(defun put-cell (c x y) (when (and (< -1 x *map-wide*) (< -1 y *map-high*)) (setf (aref *map* (+ x (* y *map-wide*))) c)))
(defun fill-cells (c x y w h) (dotimes (j h) (dotimes (i w) (put-cell c (+ x i) (+ y j)))))
(defun does (set c) (or (third (nth c (set-cells set))) 1))
(defun reachable (set x y &optional gates blocked)
  "A table of the cells one can walk to; through GATES or not."
  (let ((seen (make-hash-table)) (stack (list (list x y))))
    (loop while stack
          do (destructuring-bind (a c) (pop stack)
               (let ((i (+ a (* c *map-wide*))) (what (does set (cell-at a c))))
                 (when (and (not (gethash i seen)) (not (member (list a c) blocked :test #'equal)) (or (member what '(0 2 5)) (and gates (= what 4))))
                   (setf (gethash i seen) t)
                   (unless (= what 2) (push (list (1+ a) c) stack) (push (list (1- a) c) stack) (push (list a (1+ c)) stack) (push (list a (1- c)) stack))))))
    seen))
(defun reached-p (seen x y) (gethash (+ x (* y *map-wide*)) seen))

;; . floor , floor with something on it, o pillar, ~ low, # wall, x crate, * an ornament, t in the way.  Nine by six; the ways in are in the
;; middle of each side.
(defparameter *room-plans*
  '(("........." "..o...o.." "....,...." "........." "..o...o.." ".........")
    ("........." ".~~...~~." ".~.....~." ".~.....~." ".~~...~~." ".........")
    ("x......x." "..t......" "....*...." "........." "......t.." "x.......x")
    ("........." ".oo...oo." "........." "........." ".oo...oo." ".........")
    ("....x...." "..#...#.." "..#.*.#.." "..#...#.." "..#...#.." ".........")
    ("..,......" ".~~~.~~~." "........." "........." ".~~~.~~~." "......,..")
    ("t.......t" "........." "...~~~..." "...~~~..." "........." "t.......t")
    ("........." ".o..x..o." "...x.x..." "...x.x..." ".o..x..o." ".........")
    ("..x...x.." "##.....##" "....*...." "........." "##.....##" ".........")
    ("........." "..~~~~..." "..~......" "......~.." "...~~~~.." ".........")
    (",...,...," "........." "..t.*.t.." "........." "........." ",...,...,")
    ("x.......x" ".o.....o." "....*...." "...,.,..." ".o.....o." "x.......x")))
(dolist (p *room-plans*) (unless (and (= (length p) 6) (every (lambda (r) (= (length r) 9)) p)) (error "A room isn't 9 by 6: ~S" p)))
(defparameter *plan-letters* '((#\. . 0) (#\, . 1) (#\o . 4) (#\~ . 5) (#\# . 2) (#\x . 9) (#\* . 10) (#\t . 11)))

(defparameter *things* nil)                     ; (x y what), in the order in which they are found
;; what lies or lives somewhere: 0 to 3 a creature of this dungeon, of which 3 is the nest; 16 and more things to pick up; 32 and more ways
;; down; 64 and more people
(defconst +treasure+ 16)
(defun treasure (name) (+ 16 (position name '(bun tea coffee key coin gem) :test #'same)))
(defun free-place (set seen &optional (x0 0) (y0 0) (w *map-wide*) (h *map-high*))
  "Some empty place in a part of the map that can be reached."
  (loop repeat 4000
        do (let ((x (+ x0 (chance w))) (y (+ y0 (chance h))))
             (when (and (< (cell-at x y) 2) (reached-p seen x y) (not (find-if (lambda (th) (and (= (first th) x) (= (second th) y))) *things*))) (return (list x y))))
        finally (error "There is no room on floor of ~S at ~D ~D" set x0 y0)))
(defun faces ()
  "Walls with open ground below them show their face."
  (dotimes (y *map-high*) (dotimes (x *map-wide*) (when (and (= (cell-at x y) 2) (< y (1- *map-high*)) (/= (cell-at x (1+ y)) 2)) (put-cell 3 x y)))))

(defun lay-floor (set seed &rest more)
  "The first floor from SEED on that comes out well."
  (loop for i below 40
        do (let ((at (ignore-errors (apply #'try-floor set (+ seed (* i 101)) more)))) (when at (return at)))
        finally (error "No floor of place ~D comes out well" set)))
(defun try-floor (set seed across down nests monsters)
  "A floor of ACROSS by DOWN rooms.  Its value is where one begins."
  (setq *seed* seed *things* nil)
  (new-map (1+ (* 10 across)) (1+ (* 8 down)) 2)
  (let* ((rooms (loop for r below down append (loop for c below across collect (list c r)))) (start (nth (chance (length rooms)) rooms)) (parent (list (list start nil))) (stack (list start)) (order (list start)))
    (flet ((far (room) (loop for r = room then (second (assoc r parent :test #'equal)) while r count t))
           (corner (room) (values (1+ (* 10 (first room))) (+ 2 (* 8 (second room))))))
      ;; a tree of rooms
      (loop while stack
            do (let* ((at (if (= (chance 3) 0) (nth (chance (length stack)) stack) (car stack)))
                      (next (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1)) for n = (list (+ (first at) dx) (+ (second at) dy)) when (and (member n rooms :test #'equal) (not (assoc n parent :test #'equal))) collect n)))
                 (if next (let ((n (nth (chance (length next)) next))) (push (list n at) parent) (push n stack) (push n order)) (setq stack (remove at stack :test #'equal)))))
      (let* ((leaves (remove-if (lambda (r) (or (equal r start) (find r parent :key #'second :test #'equal))) rooms))
             (leaves (sort (copy-list leaves) #'> :key #'far)) (exit (first leaves)) (hidden (second leaves)))
        (unless hidden (error "Floor ~D of place ~D has only one end" seed set))
        ;; the rooms
        (dolist (room rooms)
          (multiple-value-bind (x y) (corner room)
            (let ((plan (if (or (equal room start) (equal room exit)) '("t.......t" "........." "........." "........." "........." "t.......t") (nth (chance (length *room-plans*)) *room-plans*))) (turned (= (chance 2) 0)))
              (dotimes (j 6) (dotimes (i 9) (put-cell (cdr (assoc (char (nth j plan) (if turned (- 8 i) i)) *plan-letters*)) (+ x i) (+ y j)))))))
        ;; the ways between them, and one or two more that make a round
        (flet ((open-way (a c what)
                 (let ((c0 (min (first a) (first c))) (r0 (min (second a) (second c))))
                   (if (= (second a) (second c)) (fill-cells what (+ 10 (* 10 c0)) (+ 4 (* 8 r0)) 1 2)
                       (progn (fill-cells 0 (+ 5 (* 10 c0)) (+ 8 (* 8 r0)) 2 2) (fill-cells what (+ 5 (* 10 c0)) (+ 8 (* 8 r0)) 2 1))))))
          (loop for (room from) in parent when from do (open-way room from (if (equal room exit) 6 0)))
          (loop repeat 2 do (let* ((a (nth (chance (length rooms)) rooms)) (c (list (1+ (first a)) (second a)))) (when (and (member c rooms :test #'equal) (not (equal a exit)) (not (equal c exit))) (open-way a c 0)))))
        (faces)
        (multiple-value-bind (sx sy) (corner start) (multiple-value-bind (ex ey) (corner exit) (multiple-value-bind (hx hy) (corner hidden)
          (setq sx (+ sx 4) sy (+ sy 2))
          (put-cell 8 sx sy) (put-cell 7 (+ ex 4) (+ ey 2))
          (let ((before (reachable set sx sy)) (after (reachable set sx sy t)))
            (when (reached-p before (+ ex 4) (+ ey 2)) (error "The gate of floor ~D of place ~D can be walked round" seed set))
            (unless (reached-p after (+ ex 4) (+ ey 2)) (error "Nobody gets to the stairs of floor ~D of place ~D" seed set))
            (push (append (free-place set before hx hy 9 6) (list (treasure 'key))) *things*)
            (push (append (free-place set before hx hy 9 6) (list 3)) *things*)
            (dolist (room (remove start rooms :test #'equal))
              (multiple-value-bind (x y) (corner room)
                (when (< (chance 100) nests) (push (append (free-place set after x y 9 6) (list 3)) *things*))
                (dotimes (i (+ monsters (chance 2) -1)) (push (append (free-place set after x y 9 6) (list (chance 3))) *things*))
                (let ((k (chance 12))) (when (< k 9) (push (append (free-place set after x y 9 6) (list (treasure (nth k '(bun bun bun tea tea coffee coffee gem coin))))) *things*)))))
            (loop for name in '(tea coffee bun gem) do (push (append (free-place set after) (list (treasure name))) *things*)))
          (list sx (1+ sy)))))))))
(defun floor-bytes (at)
  "Wide, high, where one begins, how many things, 80 things of three bytes, and the map."
  (when (> (length *things*) 80) (error "~D things are too many" (length *things*)))
  (when (> (* *map-wide* *map-high*) 1500) (error "A map of ~D cells" (* *map-wide* *map-high*)))
  (append (list *map-wide* *map-high* (first at) (second at) (length *things*)) (flat *things*) (loop repeat (* 3 (- 80 (length *things*))) collect 0) (coerce *map* 'list)))

;;; seed, rooms across and down, percent of rooms with a nest, monsters in a room
(defparameter *floors*
  '(((3 3 3 25 2) (17 3 3 45 2)) ((5 3 4 40 2) (29 4 3 50 3)) ((7 4 3 45 3) (31 4 4 50 2)) ((11 3 4 50 3) (37 4 4 55 3)) ((13 4 4 55 3) (41 4 4 60 3)) ((19 4 4 60 3) (43 4 4 70 3))))
(defun lay-arena (set)
  (setq *things* nil *seed* (+ 50 set))
  (new-map 14 13 2) (fill-cells 0 1 2 12 10)
  (loop for (x y) in (case set (0 '((3 4) (10 4) (3 9) (10 9))) (2 '((2 5) (11 5) (2 8) (11 8))) (4 '((4 9) (9 9) (4 4) (9 4))) (t nil)) do (put-cell 4 x y))
  (loop for (x y) in (case set (1 '((1 2) (2 2) (1 3) (11 2) (12 2) (12 3) (1 11) (2 11) (1 10) (11 11) (12 11) (12 10))) (3 '((3 4) (10 4) (3 9) (10 9))) (5 '((1 6) (1 7) (12 6) (12 7))) (t nil)) do (put-cell 5 x y))
  (dotimes (i 5) (put-cell 1 (+ 2 (chance 10)) (+ 5 (chance 3))))
  (faces) (put-cell 10 6 3) (put-cell 10 7 3)
  (list 7 10))
(defparameter *floor-maps* nil)
(loop for set below 6
      do (loop for f in *floors* for i below 6 when (= i set)
               do (loop for (seed across down nests monsters) in f for k from 0
                        do (let ((at (lay-floor set seed across down nests monsters))) (push (list set k *map-wide* *map-high* *map* *things*) *floor-maps*) (asset (list 'floor set k) (floor-bytes at)))))
         (asset (list 'floor set 2) (floor-bytes (lay-arena set))))

;;; ---- Lantern Row -----------------------------------------------------------------------------------------------------------------------------------------

(defun hub (name x y &optional (w 1) (h 1)) (fill-cells (cell 6 name) x y w h))
(defun hub-strew (name n x y w h over) (dotimes (i n) (let ((a (+ x (chance w))) (c (+ y (chance h)))) (when (= (cell-at a c) (cell 6 over)) (hub name a c)))))
(defun house (x y w door sign west)
  "A roof, and a wall with a door or a way in and a sign beside it."
  (hub (if west 'roof 'snowroof) x y w) (hub (if west 'roof 'snowroof) x (1+ y) w) (hub (if west 'window 'brick) x (+ y 2) w)
  (when sign (hub sign (+ x (floor w 2) -1) (+ y 2))) (hub door (+ x (floor w 2)) (+ y 2)))
(defparameter *hub-people*
  ;; where everybody stands; those who are with the player aren't there
  '((kenji 6 7) (mika 13 7) (kana 19 7) (pell 28 7) (tim 35 7) (tamsin 41 7)
    (natsuki 6 16) (yui 12 16) (ren 18 16) (pon 24 16) (fergus 31 16) (kerensa 37 16) (pym 44 16)
    (kuroda 5 25) (aya 12 25) (priya 31 25) (sartori 37 25) (loomis 44 25)))
(defparameter *hub-doors* '((0 21 13) (1 36 20) (2 9 6) (3 43 6) (4 15 22) (5 24 13)))
(progn
  (setq *seed* 9 *things* nil)
  (new-map 49 30 (cell 6 'grass))
  (hub 'snow 25 0 24 30)
  (hub 'cherry 0 0 25 3) (hub 'pine 25 0 24 3) (hub 'cherry 0 27 25 3) (hub 'pine 25 27 24 3) (hub 'cherry 0 0 3 30) (hub 'pine 46 0 3 30)
  (hub 'lane 3 7 22 2) (hub 'lane 3 15 22 2) (hub 'lane 3 23 22 2) (hub 'lane 21 7 2 18) (hub 'plowed 25 7 21 2) (hub 'plowed 25 15 21 2) (hub 'plowed 25 23 21 2) (hub 'plowed 38 9 2 14) (hub 'lane 23 12 3 5)
  (hub-strew 'petals 70 3 3 22 24 'grass)
  (house 6 4 6 'way-store 'sign-dress t) (house 12 4 4 'door 'sign-tea t) (house 16 4 4 'door nil t)
  (house 4 12 5 'door nil t) (house 10 12 5 'door nil t) (house 5 20 5 'door nil t) (house 12 20 6 'way-store 'sign-star t)
  (house 27 4 5 'brickdoor nil nil) (house 33 4 5 'brickdoor nil nil) (house 40 4 6 'way-store 'sign-data nil)
  (house 28 12 5 'brickdoor nil nil) (house 41 12 5 'brickdoor nil nil) (house 28 20 5 'brickdoor nil nil) (house 41 20 5 'brickdoor nil nil)
  (hub 'way-alley 21 13) (hub 'way-alley 22 13)
  (hub 'roof 19 12 5) (hub 'window 19 13 2) (hub 'way-alley 21 13) (hub 'window 22 13 2) (hub 'lane 21 14 1)
  (hub 'gacha-top 24 12) (hub 'gacha 24 13)
  (hub 'plowed 36 21 1 2) (hub 'manhole 36 20)
  (loop for (x y) in '((4 6) (20 9) (20 17) (4 14) (17 14) (26 14) (23 22)) do (hub 'lantern x y)) (loop for (x y) in '((26 9) (39 6) (40 17) (27 17) (40 25) (34 14)) do (hub 'lamp x y))
  (hub 'board 32 10) (hub 'holly 35 10) (hub 'holly 27 25) (hub 'car 34 26) (hub 'car 40 10) (hub 'car 44 18) (hub 'bench 9 17) (hub 'bench 15 9) (hub 'bench 17 25)
  (hub 'rail 25 10 3) (hub 'fence 3 10 5) (hub 'fence 12 26 5)
  (hub-strew 'cherry 16 3 9 18 5 'grass) (hub-strew 'cherry 10 3 17 18 3 'grass) (hub-strew 'pine 14 26 9 12 9 'snow) (hub-strew 'pine 8 40 9 6 3 'snow) (hub-strew 'pine 8 28 17 9 3 'snow)
  (dolist (p *hub-people*) (push (list (second p) (third p) (+ 64 (figure (car p)))) *things*))
  (dolist (q *hub-doors*) (push (list (second q) (third q) (+ 32 (first q))) *things*))
  (let ((seen (reachable 6 24 15 nil (mapcar #'cdr *hub-people*))))
    (dolist (p *hub-people*) (unless (< (does 6 (cell-at (second p) (third p))) 1) (error "~S stands in a wall" (car p)))
      (unless (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1)) thereis (reached-p seen (+ (second p) dx) (+ (third p) dy))) (error "Nobody can get to ~S" (car p))))
    (dolist (q *hub-doors*) (unless (and (= (does 6 (cell-at (second q) (third q))) 2) (reached-p seen (second q) (third q))) (error "Nobody can get to the door ~S" q))))
  ;; the console has colors for two people besides the heroes
  (dotimes (y 30) (dotimes (x 49)
    (let ((n (count-if (lambda (p) (and (<= x (second p) (+ x 10)) (<= y (third p) (+ y 8)))) *hub-people*))) (when (> n 2) (error "At ~D ~D one sees ~D people" x y n)))))
  (push (list 6 0 *map-wide* *map-high* *map* *things*) *floor-maps*)
  (asset '(floor 6 0) (floor-bytes '(24 15))))

(defun floor-sheet (set k)
  (destructuring-bind (w h m things) (cddr (find-if (lambda (f) (and (= (first f) set) (= (second f) k))) *floor-maps*))
    (let ((sheet (make-array (* 256 w h))) (wide (* 16 w)))
      (dotimes (y h) (dotimes (x w)
        (let ((c (fourth (nth (aref m (+ x (* w y))) (set-cells set)))) (thing (find-if (lambda (th) (and (= (first th) x) (= (second th) y))) things)))
          (dotimes (j 16) (dotimes (i 16) (setf (aref sheet (+ (* 16 x) i (* wide (+ j (* 16 y))))) (if (and thing (< 4 i 11) (< 4 j 11)) (cond ((< (third thing) 3) #xF80000) ((= (third thing) 3) #xF800F8) (t #x00F8F8)) (aref c (+ i (* 16 j)))))))))) 
      (setq *canvas* sheet *wide* wide *high* (* 16 h)))))
