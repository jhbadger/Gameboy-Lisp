;;;; art-tanks.lisp -- tanks made from biscuit tins, on three tables laid for tea, and the eight rooms they fight in.

(in-package :gb-user)

(defun tank-dot (u v tin light)
  "The color of a tank that looks along U."
  (cond ((and (<= 0 u 8.2) (< (abs v) 1.1)) *ink*)                     ; the barrel is a straw
        ((and (<= 1 u 7.2) (< (abs v) 1.9)) (if (< (abs v) 1) light *ink*))
        ((< (+ (* u u) (* v v)) 5) light) ((< (+ (* u u) (* v v)) 10) *ink*)
        ((and (<= -6 u 5.4) (< (abs v) 3.4)) tin)
        ((and (<= -7 u 6.4) (< (abs v) 6.6)) (if (or (< (abs v) 4.2) (evenp (floor (+ u 20) 1.6))) *ink* light))
        (t nil)))
(loop for (name tin light) in '((tanks-own #x3878D8 #xF8F0D8) (tanks-other #xE04058 #xF8D050))
      do (dotimes (d 9)
           (let ((a (* pi (/ d 8.0))))         ; 0 is up, 4 right, 8 down
             (figure (list name d) 16 16
               (dotimes (y 16) (dotimes (x 16) (let* ((dx (- x 7.5)) (dy (- y 7.5)) (c (tank-dot (- (* dx (sin a)) (* dy (cos a))) (+ (* dx (cos a)) (* dy (sin a))) tin light))) (when c (ink-dot x y c)))))))))
(figure 'tanks-shot 8 16 (oval *ink* 3.5 3.5 2.8) (oval #xF8F0D8 3.5 3.5 1.8))
(loop for name in '(tanks-boom-0 tanks-boom-1 tanks-boom-2) for r in '(4 6 7.5)
      do (figure name 16 16 (loop for i below 7 for a = (* i 0.9) do (oval *ink* (+ 7.5 (* 0.6 r (cos a))) (+ 7.5 (* 0.6 r (sin a))) (* 0.45 r))) (loop for i below 7 for a = (* i 0.9) do (oval #xF8D050 (+ 7.5 (* 0.6 r (cos a))) (+ 7.5 (* 0.6 r (sin a))) (- (* 0.45 r) 1))) (oval #xF8F0D8 7.5 7.5 (* 0.4 r))))
(make-sheet 'tanks)

(defparameter *tables*
  (list (cons (drawn 16 16 (box #x88B8E0 0 0 16 16) (box #xA0C8E8 0 0 8 8) (box #xA0C8E8 8 8 8 8))
              (drawn 16 16 (box #x7080A0 0 0 16 16) (box #xF8F8F8 0 0 15 12) (box #xD0D8E8 1 9 14 3) (box #xD0D8E8 12 1 3 10) (box #xF8F8F8 1 1 12 8) (loop for (x y) in '((3 3) (8 5) (5 7) (10 2)) do (ink-dot x y #xD0D8E8)))) ; sugar
        (cons (drawn 16 16 (box #xF0D8A8 0 0 16 16) (loop for i from 0 below 16 by 8 do (box #xE8C890 i 0 4 16)) (box #xE8C890 0 4 16 1) (box #xE8C890 0 12 16 1))
              (drawn 16 16 (box #x401808 0 0 16 16) (box #x703818 1 0 14 13) (box #x985828 1 0 14 1) (loop for (x y) in '((2 2) (9 2) (2 7) (9 7)) do (box #x985828 x y 5 1) (box #x985828 x y 1 4) (box #x401808 (+ x 1) (+ y 4) 5 1) (box #x401808 (+ x 5) (+ y 1) 1 4)))) ; chocolate
        (cons (drawn 16 16 (box #x487850 0 0 16 16) (loop for (x y) in '((2 2) (10 2) (6 10) (14 10)) do (box #x588860 x y 2 2)))
              (drawn 16 16 (box #x884818 0 0 16 16) (box #xF0B860 0 0 15 13) (box #xD89038 0 11 15 2) (loop for x from 1 below 16 by 4 do (box #x884818 x 0 1 1) (box #x884818 x 12 1 1)) (loop for (x y) in '((3 3) (7 3) (11 3) (5 6) (9 6) (3 9) (7 9) (11 9)) do (box #x884818 x y 1 1)))))) ; a biscuit
(new-canvas 160 144 #x7080A0) (dotimes (y 9) (dotimes (x 10) (put-canvas (car (first *tables*)) 16 16 (* 16 x) (* 16 y))))
(make-scene 'tanks (copy-seq *canvas*) (loop for (floor . wall) in *tables* for i from 0 append (list (list (intern (format nil "FLOOR-~D" i)) floor 16 16) (list (intern (format nil "WALL-~D" i)) wall 16 16))))

;; # a wall; 1 and 2 are where the tanks begin.  Rooms with a * bounce shots.
(defparameter *arenas*
  '((nil "##########" "#........#" "#.#.##.#.#" "#1#....#2#" "#.#....#.#" "#.#.##.#.#" "#........#" "##########")
    (t   "##########" "#........#" "#..#..#..#" "#1......2#" "#...##...#" "#..#..#..#" "#........#" "##########")
    (nil "##########" "#...##...#" "#.#....#.#" "#1#.##.#2#" "#...##...#" "#.#....#.#" "#...##...#" "##########")
    (t   "##########" "#1.......#" "#####.##.#" "#........#" "#.##.#####" "#........#" "#.......2#" "##########")
    (nil "##########" "#1.#.....#" "#..#..##.#" "#.....#..#" "#..#.....#" "#.##..#..#" "#.....#.2#" "##########")
    (t   "##########" "#...#....#" "#.#...##.#" "#1..#...2#" "#..#...#.#" "#.....#..#" "#.##.....#" "##########")
    (nil "##########" "#........#" "#.######.#" "#1.......#" "#.......2#" "#.######.#" "#........#" "##########")
    (t   "##########" "#1.......#" "#........#" "#...##...#" "#...##...#" "#........#" "#.......2#" "##########")))
(dolist (a *arenas*) (dolist (r (cdr a)) (unless (= (length r) 10) (error "A room of the tanks is not 10 wide: ~S" r))) (unless (= (length a) 9) (error "A room of the tanks is not 8 high")))

(defun cover-tanks ()
  (loop for y below 6 do (loop for x below 10 do (put-canvas (car (first *tables*)) 16 16 (* 16 x) (* 16 y))))
  (loop for (x y) in '((0 0) (1 0) (2 0) (3 0) (4 0) (5 0) (6 0) (7 0) (8 0) (9 0) (4 2) (5 2) (4 3) (9 1) (9 2)) do (put-canvas (cdr (first *tables*)) 16 16 (* 16 x) (* 16 y)))
  (put-figure '(tanks-own 3) 20 46) (put-figure '(tanks-other 6) 100 20 t) (put-figure 'tanks-shot 44 42) (put-figure 'tanks-boom-2 88 24) (put-figure '(tanks-other 1) 104 54))
