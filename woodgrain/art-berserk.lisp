;;;; art-berserk.lisp -- the arcade at night, its cleaning robots, and the big button that comes when one stays too long.

(in-package :gb-user)

(new-canvas 256 144 #x141028)
(loop for y from 0 below 144 by 8 do (loop for x from 0 below 256 by 8 do (if (evenp (floor (+ x y) 8)) (box #x1C1838 x y 8 8)) (when (and (= (mod x 32) 16) (= (mod y 40) 16)) (box #x3A3070 (+ x 3) (+ y 3) 2 2))))
(flet ((wall (light middle dark)
         (list (drawn 8 8 (box dark 0 0 8 8) (box middle 0 1 8 6) (box light 0 3 8 2)) (drawn 8 8 (box dark 0 0 8 8) (box middle 1 0 6 8) (box light 3 0 2 8))
               (drawn 8 8 (box dark 0 0 8 8) (box middle 1 1 6 6) (box light 2 2 4 4)))))
  (make-scene 'berserk (copy-seq *canvas*)
              (loop for (l m d) in '((#xF8D0F8 #xE040C0 #x602070) (#xD0F8F8 #x30B0E0 #x204880) (#xF8F8C0 #xF0A030 #x804018) (#xD8F8C8 #x40C060 #x186048)) for k from 0
                    append (loop for c in (wall l m d) for n from 0 collect (list (intern (format nil "WALL-~D-~D" k n)) c 8 8)))
              :wide 256))

(flet ((kenji (name &rest how) (figure name 16 16 (apply #'person 'kenji 7 12 :body 4 :r 4.4 how))))
  (kenji 'berserk-stand :legs '((-2 2) (2 2)) :arms '((2 2) (-2 2))) (kenji 'berserk-run-0 :legs '((-4 1) (3 2)) :arms '((4 1) (-3 2))) (kenji 'berserk-run-1 :legs '((1 2) (-1 1)) :arms '((-2 2) (3 1)))
  (kenji 'berserk-shoot :legs '((-3 2) (3 2)) :arms '((6 0) (5 0))) (kenji 'berserk-shoot-up :legs '((-3 2) (3 2)) :arms '((4 -5) (3 -5))) (kenji 'berserk-shoot-down :legs '((-3 2) (3 2)) :arms '((5 3) (4 3))))
(dotimes (i 2) (figure (list 'berserk-zapped i) 16 16 (person 'kenji 7 12 :body 4 :r 4.4 :legs '((-4 2) (4 2)) :arms '((5 -3) (-5 -3)))
                       (dotimes (y 16) (dotimes (x 16) (when (at x y) (ink-dot x y (if (= (mod (+ x y) 4) (* 2 i)) #xF8F8C0 (if (eql (at x y) *ink*) *ink* #x58C8F8))))))))
(dotimes (i 4)                                  ; a robot with a broom, 0 and 1 walking, 2 and 3 looking the other way about
  (figure (list 'berserk-robot i) 16 16
    (box *ink* 2 1 11 9) (box #xB8C8D8 3 2 9 7) (box *ink* 4 3 7 3) (box #xF05050 (nth i '(5 8 6 7)) 4 2 1) (box #xF8F8F8 3 2 9 1) (box #xF05050 7 0 1 1)
    (box *ink* 0 9 15 4) (box #xB8C8D8 1 10 13 2) (box #xF05050 6 10 3 1)
    (box #xB8C8D8 (if (evenp i) 2 4) 13 3 2) (box #xB8C8D8 (if (evenp i) 10 8) 13 3 2)))
(loop for name in '(berserk-boom-0 berserk-boom-1 berserk-boom-2) for r in '(3 5 7)
      do (figure name 16 16 (loop for i below 8 for a = (* i 0.785) do (line (if (evenp i) #xF0A030 #xF8F8C0) (round (+ 7.5 (* 0.4 r (cos a)))) (round (+ 7.5 (* 0.4 r (sin a)))) (round (+ 7.5 (* r (cos a)))) (round (+ 7.5 (* r (sin a)))) (if (< r 7) 2 1)))))
(figure 'berserk-shot-h 8 16 (box #x58C8F8 0 2 8 3) (box #xF8F8F8 1 3 6 1)) (figure 'berserk-shot-v 8 16 (box #x58C8F8 2 0 3 8) (box #xF8F8F8 3 1 1 6)) (figure 'berserk-shot-d 8 16 (line #x58C8F8 0 6 6 0 2) (line #xF8F8F8 1 6 6 1))
(figure 'berserk-bolt 8 16 (oval #xF05050 3.5 3.5 2.6) (oval #xF8F8F8 3.5 3.5 1.2))
(dotimes (i 2)                                  ; the big button
  (figure (list 'berserk-button i) 24 32
    (let ((cy (if (= i 0) 19 20)) (ry (if (= i 0) 11 10)))
      (oval *ink* 11.5 cy 11.6 ry) (oval #xF8D030 11.5 cy 10.6 (- ry 1)) (oval #xE89820 11.5 cy 9 (- ry 2.6)) (oval #xF8D030 11.5 cy 8 (- ry 3.6))
      (box *ink* 7 (- cy 4) 3 4) (box *ink* 13 (- cy 4) 3 4) (path *ink* 1 6 (+ cy 2) 8 (+ cy 5) 14 (+ cy 5) 17 (+ cy 2)))))
(make-sheet 'berserk)

(defun cover-berserk ()
  (dotimes (y 12) (dotimes (x 20) (box (if (evenp (+ x y)) #x1C1838 #x141028) (* 8 x) (* 8 y) 8 8)))
  (loop for (x y w h) in '((0 0 160 8) (0 0 8 78) (152 0 8 60) (64 0 8 36) (104 36 56 8)) do (box #x602070 x y w h) (box #xE040C0 (+ x 1) (+ y 1) (- w 2) (- h 2)) (box #xF8D0F8 (+ x 3) (+ y 3) (- w 6) (- h 6)))
  (put-figure '(berserk-robot 0) 82 14) (put-figure '(berserk-robot 1) 116 14) (put-figure '(berserk-robot 2) 20 16) (put-figure 'berserk-shoot 14 54) (put-figure 'berserk-shot-h 40 57) (put-figure 'berserk-shot-h 54 57) (put-figure 'berserk-boom-2 70 52) (put-figure '(berserk-button 0) 36 10))
