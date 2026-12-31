;;;; art-snowed.lisp -- the old mine under the snow, in blocks of 16 by 16, who lives in it, who got lost in it, and Tim with a rotor on his back.
;;;; And the plans of the mine: SNOWED looks after the levels in them.

(in-package :gb-user)

;;; ---- blocks --------------------------------------------------------------------------------------------------------------------------------------------------
(defparameter *mine-dark* '(#x181830 #x202848 #x283860))
(defun mine-air () (destructuring-bind (a b c) *mine-dark* (box a 0 0 16 16) (box b 1 1 6 6) (box b 9 2 6 5) (box b 3 9 7 6) (box b 12 10 4 5) (ink-dot 2 2 c) (box c 10 3 3 1) (box c 4 10 2 1)))
(defun mine-rock (&optional top)
  (box #x303858 0 0 16 16) (box #x6078A0 0 0 15 15) (box #x8098C0 1 0 12 2) (box #x485880 2 5 6 4) (box #x485880 9 9 5 4) (box #x8098C0 10 4 3 2) (box #x303858 7 3 1 4) (box #x303858 4 11 4 1)
  (when top (box #xF8F8F8 0 0 16 4) (loop for x in '(1 6 11) for h in '(6 5 7) do (box #xF8F8F8 x 0 4 h)) (box #xB8D8F0 0 3 1 1) (box #xB8D8F0 5 4 1 1) (box #xB8D8F0 10 4 1 1) (box #xB8D8F0 15 3 1 2)))
(defparameter *mine-parts*
  (list (list 'gap (drawn 16 16 (mine-air)) 16 16) (list 'rock (drawn 16 16 (mine-rock)) 16 16) (list 'snowy (drawn 16 16 (mine-rock t)) 16 16)
        (list 'rubble (drawn 16 16 (box #x302018 0 0 16 16) (loop for (x y w h) in '((0 0 7 5) (8 0 8 4) (0 6 4 5) (5 6 7 5) (13 5 3 6) (0 12 8 4) (9 12 7 4)) do (box #xB07840 x y w h) (box #xE0A868 x y (- w 1) 1))) 16 16)
        (list 'glow (drawn 16 16 (box #x781020 0 0 16 16) (box #xE84020 1 1 14 14) (box #xF89830 3 3 5 4) (box #xF89830 9 8 5 5) (box #xF8E060 4 4 3 2) (box #xF8E060 10 9 3 3) (box #x781020 8 2 1 5) (box #x781020 3 9 5 1)) 16 16)
        (list 'lantern (drawn 16 16 (mine-air) (box *ink* 7 0 2 3) (box *ink* 4 3 8 10) (box #xF8E060 5 5 6 6) (box #xF8F8F8 7 6 2 4) (box #xB07840 5 3 6 1) (box #xB07840 5 12 6 1)) 16 16)))
(new-canvas 160 144) (dotimes (y 9) (dotimes (x 10) (put-canvas (second (first *mine-parts*)) 16 16 (* 16 x) (* 16 y))))
(make-scene 'snowed (copy-seq *canvas*) *mine-parts*)

;;; ---- who is there --------------------------------------------------------------------------------------------------------------------------------------------
(flet ((tim (name &rest how)
         (figure name 16 32
           (box #xD03848 2 20 3 6) (box #xF87080 2 20 1 5) (apply #'person 'tim 8 27 :body 4 :r 4.4 how))))
  (tim 'snowed-stand :legs '((-2 2) (2 2)) :arms '((3 2) (4 1))) (tim 'snowed-walk-0 :legs '((-4 1) (3 2)) :arms '((3 2) (4 1))) (tim 'snowed-walk-1 :legs '((1 2) (-1 1)) :arms '((3 2) (4 1)))
  (tim 'snowed-fly :legs '((-3 1) (-1 2)) :arms '((3 2) (4 1))) (tim 'snowed-beam :legs '((-2 2) (2 2)) :arms '((5 -1) (5 0))))
(figure '(snowed-rotor 0) 16 16 (box #xF8F8F8 0 10 14 1) (box #xB8D8F0 0 11 14 1) (box *ink* 6 12 2 3)) (figure '(snowed-rotor 1) 16 16 (box #xF8F8F8 4 10 6 1) (box #xB8D8F0 4 11 6 1) (box *ink* 6 12 2 3))
(figure 'snowed-ray 8 16 (box #xF8E060 0 6 8 3) (box #xF8F8F8 0 7 8 1))
(figure 'snowed-stick 8 16 (box #xD03848 2 8 4 8) (box #xF87080 3 8 1 7) (box *ink* 4 5 1 3) (box #xF8E060 4 3 2 2))
(loop for name in '((snowed-boom 0) (snowed-boom 1) (snowed-boom 2)) for r in '(8 13 15.5) for hole in '(0 5 12)
      do (figure name 32 32 (oval #xF89830 15.5 15.5 r) (oval #xF8E060 15.5 15.5 (- r 2)) (oval #xF8F8F8 15.5 15.5 (- r 5)) (when (> hole 0) (dotimes (y 32) (dotimes (x 32) (when (< (+ (expt (- x 15.5) 2) (expt (- y 15.5) 2)) (* hole hole)) (ink-dot x y nil)))))))
(dotimes (i 2)
  (figure (list 'snowed-spider i) 16 32         ; on its thread
    (box #xB8D8F0 7 0 1 18) (oval *ink* 7.5 22 4.4 4) (oval #xA050B8 7.5 22 3.4 3) (box #xF8F8F8 5 22 2 2) (box #xF8F8F8 9 22 2 2) (loop for (x fx) in '((3 0) (11 15)) do (line *ink* x 21 fx (if (= i 0) 18 20)) (line *ink* x 24 fx (if (= i 0) 29 27))))
  )(dotimes (i 2)
  (figure (list 'snowed-bat i) 16 16
    (poly #xA050B8 7 7 0 (if (= i 0) 1 12) 4 (if (= i 0) 9 6)) (poly #xA050B8 8 7 15 (if (= i 0) 1 12) 11 (if (= i 0) 9 6)) (oval #xA050B8 7.5 8 3 3.4) (box #xA050B8 5 3 1 3) (box #xA050B8 9 3 1 3) (inked) (box #xF8F8F8 6 7 1 2) (box #xF8F8F8 9 7 1 2))
  )(dotimes (i 2)
  (figure (list 'snowed-snake i) 16 16
    (line #x58B050 0 9 9 (if (= i 0) 8 9) 3) (oval #x58B050 11 8 3.4 3) (inked) (box #xF8F8F8 11 6 2 2) (box *ink* 12 7 1 1) (when (= i 1) (box #xD03848 15 9 1 1))))
(defparameter *lost* '(morwenna dale bea mika kenji kerensa))
(loop for who in *lost* do (dotimes (i 2) (figure (list 'snowed-lost who i) 16 16 (person who 7 12 :body 4 :r 4.4 :legs '((-2 2) (2 2)) :arms (if (= i 0) '((5 -4) (-5 -4)) '((6 -1) (-6 -1)))))))
(make-sheet 'snowed)
(defun cover-snowed ()
  (loop for row in '("####__####" "#___o___##" "#________%" "#___######" "#___!!####" "##########") for y from 0
        do (loop for c across row for x from 0 do (put-canvas (second (assoc (case c (#\# (if (= y 3) 'snowy 'rock)) (#\o 'lantern) (#\% 'rubble) (#\! 'glow) (t 'gap)) *mine-parts*)) 16 16 (* 16 x) (* 16 y))))
  (put-figure 'snowed-beam 28 20) (put-figure '(snowed-rotor 0) 24 14) (dotimes (i 6) (put-figure 'snowed-ray (+ 44 (* 8 i)) 38)) (put-figure '(snowed-bat 0) 94 34) (put-figure '(snowed-spider 0) 18 4) (put-figure '(snowed-lost morwenna 0) 122 32))

;;; ---- plans ----------------------------------------------------------------------------------------------------------------------------------------------------------
;;; 10 by 8 blocks: # rock, % rubble, ! glowing rock, o a lantern, s a spider, b a bat, k a snake that comes out of a wall, p somebody lost.
;;; First the columns of the way in and the way out, 1, 4 or 7, NIL for the last screen of a level, and how hard it is.  Each one is there turned round too.
(defparameter *plans*
  '((1 7 0 "#..#######" "#..##o...#" "#........#" "#.....b..#" "#######..#" "#######..#" "#######..#" "#######..#")
    (1 1 0 "#..#######" "#..#######" "#........#" "#o.......#" "#######..#" "#..b.....#" "#..#######" "#..#######")
    (4 4 0 "####..####" "#........#" "####..####" "#........#" "#.o####..#" "#..####..#" "#....s...#" "####%%####")
    (4 1 0 "####..####" "####..####" "#........#" "#..####..#" "#..####..#" "#..b.....#" "#..#######" "#%%#######")
    (4 7 0 "####..####" "#........#" "#.o....b.#" "#..#######" "#........#" "#######..#" "#######..#" "#######%%#")
    (1 4 1 "#..#######" "#..!...o.#" "#........#" "#..!..#..#" "####..####" "#k......k#" "#........#" "####..####")
    (1 7 1 "#..#######" "#..%..s..#" "#..%.....#" "#..####..#" "#..!!!#..#" "#..o..%..#" "#######..#" "#######..#")
    (4 4 1 "####..####" "#..#..#..#" "#........#" "#.b.!!...#" "#...!!.b.#" "#........#" "#..#..#..#" "####..####")
    (4 1 1 "####..####" "####..!###" "####..!###" "#......o.#" "#..b.....#" "#..!!!####" "#..!!!####" "#..#######")
    (1 1 1 "#..#######" "#..###s..#" "#..%.....#" "#######..#" "#k.......#" "#........#" "#..!!!!!!#" "#..#######")
    (4 7 1 "####..####" "#........#" "#.!!!!!..#" "#.o..!!..#" "#.b....%.#" "#.....#..#" "#######..#" "#######..#")
    (1 4 2 "#..#######" "#..!!!!!!#" "#.....b..#" "#!!!!!...#" "#o..s....#" "#k......!#" "#!!!..!!!#" "####..####")
    (4 4 2 "####..####" "#!!!..!!!#" "#........#" "#.!!%%!!.#" "#..!o.!..#" "#..b.....#" "#!!!..!!!#" "####%%####")
    (4 1 2 "####..####" "###!..!###" "###!..!###" "#....b..o#" "#..!!!!!!#" "#k.......#" "#%%!!!!!!#" "#..#######")
    (1 7 2 "#..#######" "#..!..s..#" "#..!.....#" "#.%%.!!..#" "#..!.!!b.#" "#....!!..#" "#.o..!!..#" "#######..#")
    (1 1 2 "#..#######" "#..!!!!!!#" "#..%..b..#" "#!!!!!...#" "#s.......#" "#..!!!!!!#" "#%%!!!!!!#" "#..#######")
    (1 nil 0 "#..#######" "#..#######" "#........#" "#.o....b.#" "#..#######" "#......%p#" "##########" "##########")
    (4 nil 0 "####..####" "#........#" "#..####..#" "#..####..#" "#o.####..#" "#..%.....#" "#p.%.....#" "##########")
    (1 nil 1 "#..#######" "#..!!!!!!#" "#...b....#" "#######..#" "#!!!!!!..#" "#p%..s...#" "##########" "##########")
    (4 nil 2 "####..####" "###!..!###" "#..b.....#" "#..!!!!..#" "#..!!!!%%#" "#..!!o...#" "#.%.....p#" "##########")))
(defun other-side (column) (and column (- 8 column)))
(defparameter *mines*
  (append (loop for (in out hard . rows) in *plans* collect (list in out hard rows)) (loop for (in out hard . rows) in *plans* collect (list (other-side in) (other-side out) hard (mapcar #'reverse rows)))))
(dolist (m *mines*)                             ; can one get through, or to whoever is lost?
  (destructuring-bind (in out nil rows) m
    (unless (and (= (length rows) 8) (every (lambda (r) (= (length r) 10)) rows)) (error "A plan is not 10 by 8: ~S" rows))
    (let ((seen (list (cons in 0))) (todo (list (cons in 0))) (fine nil))
      (loop while todo
            do (let ((at (pop todo)))
                 (when (if out (and (= (cdr at) 7) (= (car at) out)) (char= (char (nth (cdr at) rows) (car at)) #\p)) (setq fine t))
                 (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1))
                       do (let ((x (+ (car at) dx)) (y (+ (cdr at) dy))) (when (and (<= 0 x 9) (<= 0 y 7) (not (find (char (nth y rows) x) "#!")) (not (member (cons x y) seen :test #'equal))) (push (cons x y) seen) (push (cons x y) todo))))))
      (unless fine (error "No way through ~S" rows)))))
(defparameter *levels*                          ; 20 of them, longer and harder; lists of numbers of *MINES*
  (progn
    (setq *seed* 77)
    (loop for level below 20
          collect (let ((way 4) (long (min 10 (+ 2 level))) (most (cond ((< level 2) 0) ((< level 5) 1) (t 2))) (last-one nil))
                    (loop for s below long
                          collect (let* ((fits (loop for (in out hard) in *mines* for i from 0
                                                     when (and (= in way) (<= hard most) (>= hard (if (> level 11) 1 0)) (not (eql i last-one)) (if (= s (1- long)) (null out) out)) collect i))
                                         (n (nth (chance (length fits)) (or fits (error "Nothing goes on from ~D" way)))))
                                    (setq way (second (nth n *mines*)) last-one n)
                                    n))))))
