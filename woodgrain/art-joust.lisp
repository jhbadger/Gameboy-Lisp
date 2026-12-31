;;;; art-joust.lisp -- the shore at sunset, Kerensa on a gull, garden gnomes on cormorants, eggs, a pelican, and a claw.

(in-package :gb-user)

(defparameter *decks* '((24 136 112) (0 36 44) (56 104 36) (124 160 52) (0 40 84) (64 104 76) (120 160 90)) "Left, right and top, in pixels.")
(new-canvas 160 144) (blend 0 104 #x283878 #x7850A0 #xE87888 #xF8C888) (setq *seed* 11) (stars *w* 22 34)
(oval #xF8F0C0 116 92 13) (oval #xF8E098 116 92 11)
(poly #x684878 0 104 0 88 18 80 40 90 60 98 72 104) (poly #x503868 128 104 140 94 160 86 160 104)
(box #x287898 0 104 160 40) (loop for y from 105 below 144 by 4 for k from 0 do (loop for x from (mod (* k 13) 24) below 160 by 24 do (box (if (< y 112) #xF8C888 #x58B0C8) x y (- 14 (mod k 5)) 1)))
(box #x184868 0 122 160 22) (loop for x from 3 below 160 by 20 do (box #x287898 x 124 9 1))
(loop for (x0 x1 y) in *decks* for i from 0
      do (box *ink* x0 y (- x1 x0) 8) (box #xE8B878 x0 y (- x1 x0) 2) (box #xB07840 x0 (+ y 2) (- x1 x0) 4) (loop for x from (+ x0 9) below x1 by 16 do (box *ink* x (+ y 1) 1 6) (ink-dot (+ x 3) (+ y 3) #x704020))
         (when (= i 0) (loop for x from (+ x0 8) below x1 by 32 do (box *ink* x (+ y 8) 5 12) (box #x704020 (+ x 1) (+ y 8) 3 12))))
(make-scene 'joust (copy-seq *canvas*) nil)

(defun bird (body dark beak wing)
  "24 by 32, looking right; WING is UP, DOWN, or a number for walking."
  (flet ((leg (x fx) (line beak x 26 fx 30) (box beak fx 31 2 1)))
    (case wing (up (leg 9 6) (leg 12 9)) (down (leg 9 7) (leg 12 10)) (0 (leg 9 6) (leg 13 15)) (t (leg 10 11) (leg 12 9))))
  (poly dark 0 20 6 21 6 25 2 24) (oval body 10.5 22.5 6.6 4) (poly body 14 21 16 14 20 14 18 23)
  (oval body 18 14.5 2.8 2.6) (poly beak 20 14 23.5 15.5 20 16.5) (box *ink* 18 14 1 1)
  (inked))
(defun bird-wing (light wing) (case wing (up (poly *ink* 3 23 0 11 6 14 11 22) (poly light 4 22 2 13 6 16 9 21)) (down (poly *ink* 5 20 1 31 9 30 15 21) (poly light 6 21 3 29 8 28 13 21)) (t (oval *ink* 9 22 5 3) (oval light 9 22 4 2))))
(loop for wing in '(0 1 up down)
      do (figure (list 'joust-own wing) 24 32
           (bird #xF8F8F8 #x90A8C0 #xF0A030 wing)
           (person 'kerensa 9 18 :body 4 :r 4.4 :legs '((3 3) (2 4)) :arms '((5 1) (4 2)))
           (bird-wing #x90A8C0 wing)))
(loop for (hat dark light) in '((#xE04050 #x384870 #x6078B0) (#x50B858 #x584060 #x9878A8) (#xF8D040 #x402838 #x886050)) for kind from 0
      do (loop for wing in '(0 1 up down)
               do (figure (list 'joust-gnome kind wing) 24 32
                    (bird dark dark #xF0A030 wing)
                    (box hat 7 14 5 5) (oval #xF8D0A8 10 11.5 3.4 3) (poly #xF8F8F8 7 12 13 13 11 18 8 17) (poly hat 5 10 13 10 6 0) (box *ink* 11 11 1 1) (inked)
                    (bird-wing light wing))))
(figure '(joust-egg 0) 8 16 (oval *ink* 3.5 11.5 3.6 4.4) (oval #xF8F8F8 3.5 11.5 2.6 3.4) (ink-dot 4 13 #xD0B8A0) (ink-dot 2 11 #xD0B8A0))
(figure '(joust-egg 1) 8 16 (oval *ink* 3.5 11.5 3.6 4.4) (oval #xF8F8F8 3.5 11.5 2.6 3.4) (path *ink* 1 1 11 3 10 4 12 6 11))
(loop for up in '(t nil) for i from 0
      do (figure (list 'joust-pelican i) 32 32
           (oval #xF8F0D8 11 18 8 5) (poly #xF8F0D8 17 18 19 9 23 9 21 20) (oval #xF8F0D8 22 10 3.4 3) (poly #xF0A030 23 9 31 12 31 13 24 18) (box *ink* 22 9 1 1) (if up (poly #x786878 4 17 0 3 10 6 15 16) (poly #x786878 4 18 1 30 11 27 15 19)) (inked)))
(loop for i below 2 do (figure (list 'joust-claw i) 16 32 (line #xE05038 8 31 8 14 3) (poly #xE05038 4 14 2 (if (= i 0) 4 2) 6 8 9 12) (poly #xE05038 8 14 14 (if (= i 0) 4 2) 15 9 12 14) (inked) (box *w* 8 18 1 8)))
(loop for name in '(joust-splash-0 joust-splash-1) for r in '(3 6) do (figure name 16 16 (loop for i below 8 for a = (* i 0.785) do (oval *ink* (+ 7.5 (* r (cos a))) (+ 7.5 (* r (sin a))) 1.8)) (loop for i below 8 for a = (* i 0.785) do (oval *w* (+ 7.5 (* r (cos a))) (+ 7.5 (* r (sin a))) 1))))
(make-sheet 'joust)
(defun cover-joust ()
  (destructuring-bind (nil c w h) (assoc 'joust *looks-of-scenes* :test #'same) (put-canvas c w h 0 0)) (box #x287898 0 104 160 40)
  (put-figure '(joust-own up) 24 28) (put-figure '(joust-gnome 0 down) 66 2 t) (put-figure '(joust-gnome 1 up) 104 18 t) (put-figure '(joust-gnome 2 0) 4 52) (put-figure '(joust-egg 0) 80 44) (put-figure '(joust-claw 0) 48 60))
