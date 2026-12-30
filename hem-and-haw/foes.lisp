;;;; foes.lisp -- ordinary things that have been given the wrong label, and what they do about it.
;;;;
;;;; A foe is 32 by 32 pixels in white, ink and one color, in two frames: waiting, and up to something.  The large ones are 64 by 64 with three
;;;; palettes.  Everyone wears the label that did it.

(in-package :gb-user)

(defparameter *w* #xF8F8F8)
(defparameter *f* 0)                            ; the frame that is being drawn
(defun tag (x y &optional (w 9)) (box *ink* x y w 6) (box *w* (1+ x) (1+ y) (- w 2) 4) (box *ink* (+ x 2) (+ y 2) (- w 4) 1))
(defun eyes (x y &optional (gap 6) (r 2))
  "Two cross eyes; in the second frame they are narrow."
  (loop for e in (list x (+ x gap)) for in in '(1 0)
        do (oval *ink* e y (1+ r) (1+ r)) (oval *w* e y r r) (box *ink* (+ e in -1) (- y 1) 2 2)
           (when (= *f* 1) (box *ink* (- e r) (- y r) (* 2 r) 2))))
(defun grin (x y w) (if (= *f* 1) (progn (box *ink* x y w 4) (loop for i from x below (+ x w) by 2 do (ink-dot i y *w*) (ink-dot (1+ i) (+ y 3) *w*))) (box *ink* x (1+ y) w 1)))

;;; What one does: (charge speed) across the floor; (throw speed shot n) N shots along the floor; (high speed shot n) shots that pass over those who stay
;;; down; (both speed shot) at both sisters at once; (feint speed) stops half way; (label n) puts a label on a sister; (nap) gets some hearts back.
(defparameter *foes* nil)                       ; (name shown color hp pow def spd xp buttons kind attacks drop painter), the last one first
(defmacro deffoe (name shown color (hp pow def spd xp buttons) kind attacks drop &body body)
  `(push (list ',name ,shown ,color ,(list 'quote (list hp pow def spd xp buttons)) ',kind ',attacks ',drop (lambda (c) (declare (ignorable c)) ,@body)) *foes*))

;;; ---- Lantern Row --------------------------------------------------------------------------------------------------------------------------------------
(deffoe brolly "BROLLYBAT" #x7050B8 (9 5 0 7 5 4) flying ((charge 3) (feint 3)) onigiri     ; an umbrella, BAT
  (let ((up (if (= *f* 1) -4 0)))
    (poly c 16 3 2 (+ 14 up) 6 (+ 12 up) 9 (+ 16 up) 13 12 16 16 19 12 23 (+ 16 up) 26 (+ 12 up) 30 (+ 14 up)) (box *ink* 15 1 2 4) (line *ink* 16 14 16 26) (path *ink* 1 16 26 18 28 20 26)
    (eyes 13 9 6 2) (tag 12 18)))
(deffoe pigeon "MIDDLE PIGEON" #x8898B0 (11 5 1 5 6 6) nil ((throw 2 paper 1) (charge 2)) onigiri ; a pigeon, MANAGER
  (oval c 15 20 9 8) (poly c 22 17 31 22 23 25) (oval c 10 9 5 5) (box c 7 10 7 7) (eyes 9 8 4 1) (poly *w* 5 9 (if (= *f* 1) 0 2) 12 6 12)
  (poly *ink* 10 15 13 15 14 24 11 26 9 23) (box *ink* 12 28 2 3) (box *ink* 18 28 2 3) (tag 16 16))
(deffoe cone "CONE WIZARD" #xF07830 (12 6 1 4 7 6) spiky ((throw 2 star 2) (high 2 star 1)) tea ; a traffic cone, WIZARD
  (poly c 16 0 25 26 7 26) (poly *w* 13 9 19 9 20 13 12 13) (poly *w* 11 18 21 18 22 21 10 21) (box c 2 26 28 5) (eyes 13 15 6 2) (tag 12 25) (when (= *f* 1) (dolist (p '((3 6) (28 9) (4 17))) (box *w* (car p) (cadr p) 2 2))))
;;; ---- the storeroom
(deffoe squire "MOP SQUIRE" #x68A0D8 (15 7 1 5 9 7) nil ((charge 3) (throw 2 drop 2)) tea        ; a mop, SQUIRE
  (box c 15 0 3 12) (oval *w* 16 14 9 5) (loop for x from 5 to 25 by 4 for i from 0 do (poly *w* x 14 (+ x 5) 14 (+ x 3 (if (oddp (+ i *f*)) 1 -1)) 28 (+ x 1) 28) (line c (+ x 4) 16 (+ x 3) 26)) (eyes 13 15 6 2) (tag 11 20))
(deffoe teaphant "TEAPHANT" #xE06078 (18 7 2 3 10 9) nil ((throw 2 drop 1) (high 2 drop 2) (nap)) melon ; a teapot, ELEPHANT
  (oval c 18 19 11 9) (oval *w* 18 19 6 3) (box c 14 7 9 4) (oval c 18 6 2 2) (line c 8 20 3 (if (= *f* 1) 7 14) 3) (oval c 28 15 3.4 5) (oval nil 29 15 1.4 2.6) (box *ink* 10 27 4 4) (box *ink* 22 27 4 4) (eyes 14 15 6 2) (tag 14 22))
(deffoe hatbox "HAT TRICK" #x58A878 (16 8 3 6 11 12) nil ((feint 4) (charge 3)) bandage          ; a hatbox, RABBIT
  (box c 4 14 24 16) (loop for x from 6 below 28 by 6 do (box *w* x 14 2 16)) (box c 2 (if (= *f* 1) 6 11) 28 4) (when (= *f* 1) (box *ink* 5 10 22 4) (box *w* 7 10 3 2) (box *w* 21 10 3 2)) (poly *w* 9 6 11 -1 13 6) (poly *w* 19 6 21 -1 23 6) (eyes 13 19 6 2) (tag 11 24))
;;; ---- the university
(deffoe stapler "STAPLODILE" #x48A848 (22 10 3 6 15 9) nil ((charge 4) (throw 3 staple 3)) onigiri ; a stapler, CROCODILE
  (box c 3 24 27 6) (poly c 3 (if (= *f* 1) 8 16) 29 14 29 22 3 (if (= *f* 1) 14 21)) (loop for x from 4 to 22 by 4 do (poly *w* x 23 (+ x 3) 23 (+ x 1) 19)) (eyes 20 11 6 2) (tag 14 25))
(deffoe book "FLUTTERBOOK" #xD05850 (19 9 2 9 14 8) flying ((charge 4) (both 3 paper)) tea       ; a textbook, BUTTERFLY
  (let ((d (if (= *f* 1) 7 0))) (poly c 16 12 1 (+ 3 d) 1 (+ 19 d) 16 24) (poly c 16 12 31 (+ 3 d) 31 (+ 19 d) 16 24) (poly *w* 15 13 4 (+ 6 d) 4 (+ 18 d) 15 22) (poly *w* 17 13 28 (+ 6 d) 28 (+ 18 d) 17 22)
    (dolist (y '(10 13)) (line c 6 (+ y d) 13 (+ y 5)) (line c 26 (+ y d) 19 (+ y 5)))) (box *ink* 15 9 2 17) (eyes 14 8 5 2) (tag 12 24))
(deffoe flask "SMART FLASK" #x50B8D8 (20 11 2 5 16 10) nil ((throw 3 bubble 2) (high 3 bubble 2) (label 1)) bandage ; a flask, GENIUS
  (box *w* 13 2 6 11) (poly *w* 13 12 19 12 28 29 4 29) (poly c 10 18 22 18 27 28 5 28) (box *ink* 11 1 10 2) (oval *w* 11 24 1.4 1.4) (oval *w* 21 26 1.4 1.4) (eyes 13 20 6 2) (tag 12 24) (when (= *f* 1) (oval c 16 6 2 2) (oval c 22 3 2 2)))
(deffoe chalk "CHALK OUTLAW" #xB088D0 (24 12 1 8 18 14) nil ((throw 4 star 2) (feint 4)) melon   ; a piece of chalk, COWBOY
  (box *w* 11 8 10 18) (box c 4 7 24 3) (box c 10 2 12 6) (poly c 10 18 21 18 16 24) (box *ink* 12 26 3 4) (box *ink* 18 26 3 4) (line *ink* 11 20 (if (= *f* 1) 3 7) (if (= *f* 1) 17 24) 2) (eyes 13 13 6 2) (tag 12 20))
;;; ---- the river
(deffoe duck "U-DUCK" #xF0B030 (30 14 3 6 24 12) nil ((throw 3 fish 2) (charge 4)) onigiri         ; a duck, SUBMARINE
  (oval *w* 18 21 11 8) (oval *w* 10 12 6 6) (poly *w* 26 18 31 11 29 24) (poly c 5 11 (if (= *f* 1) -1 1) 14 6 15) (box *ink* 17 4 2 10) (box *ink* 14 3 5 3) (oval *ink* 15 22 2 2) (oval c 15 22 1 1) (eyes 8 10 4 1) (tag 18 21))
(deffoe frisbee "UNIDENTIFRISBEE" #xE85098 (27 14 2 10 25 13) flying ((charge 5) (feint 5) (high 3 star 3)) tea ; a frisbee, UFO
  (oval c 16 15 15 6) (oval *w* 16 12 8 6) (oval c 16 16 15 4) (dolist (x '(5 12 20 27)) (box (if (= *f* 1) *w* *ink*) x 17 2 2)) (eyes 13 10 6 2) (tag 12 19) (when (= *f* 1) (poly *w* 12 26 20 26 24 31 8 31)))
(deffoe hose "HOSS-TILE" #x50A850 (34 15 3 5 27 14) nil ((throw 3 drop 3) (both 3 drop)) bandage   ; a garden hose, SNAKE
  (oval c 17 25 13 6) (oval nil 17 25 6 1.6) (oval c 17 19 10 4) (oval nil 17 19 5 1) (line c 9 19 9 8 4) (box *w* 3 (if (= *f* 1) 4 6) 6 6) (oval c 11 8 5 5) (eyes 9 6 5 2) (tag 15 23) (when (= *f* 1) (line *ink* 2 7 -1 9)))
(deffoe goose "BOUNCER GOOSE" #x5868A0 (40 17 4 4 30 18) nil ((charge 4) (nap)) melon           ; a goose, BOUNCER
  (oval *w* 18 21 10 7) (box *w* 8 6 5 15) (oval *w* 10 6 4 4) (poly #xF0A030 6 5 0 8 6 9) (box *ink* 6 4 9 2) (poly c 10 16 26 15 28 25 12 27) (box *ink* 14 27 2 4) (box *ink* 21 27 2 4) (tag 15 18) (when (= *f* 1) (box *ink* 0 8 6 2)))
;;; ---- the kingdom of odd socks
(deffoe spirit "SOLE SPIRIT" #x70C8C8 (42 19 3 8 38 14) flying ((charge 5) (high 3 lint 2)) onigiri  ; a sock, GHOST
  (poly *w* 9 2 21 2 21 16 29 21 28 29 (if (= *f* 1) 4 8) 27 8 16) (box c 9 2 12 3) (box c 9 7 12 2) (poly c 24 19 29 21 28 28 23 27) (eyes 12 14 6 2) (tag 12 21))
(deffoe peg "PEGRANHA" #xD8A050 (46 21 5 9 40 15) spiky ((charge 5) (feint 5)) bandage             ; a clothes peg, PIRANHA
  (let ((d (if (= *f* 1) 4 0))) (poly c 2 (- 13 d) 28 9 30 15 6 17) (poly c 2 (+ 22 d) 28 20 30 15 6 18) (loop for x from 5 to 17 by 4 do (poly *w* x (- 16 d) (+ x 3) (- 16 d) (+ x 1) (- 20 d)) (poly *w* x (+ 19 d) (+ x 3) (+ 19 d) (+ x 1) (+ 15 d)))) (oval *ink* 22 15 3 3) (oval *w* 22 15 1.4 1.4) (eyes 13 9 6 2) (tag 20 22))
(deffoe soap "SOAP EXPRESS" #xF090B0 (44 20 4 12 42 16) nil ((charge 6) (throw 4 bubble 3)) tea     ; a bar of soap, TRAIN
  (poly c 6 12 30 12 30 27 2 27 2 18) (box *w* 12 15 4 4) (box *w* 18 15 4 4) (box *w* 24 15 4 4) (box *ink* 3 25 27 2) (dolist (x '(6 14 22)) (oval *ink* (+ x 2) 28 2.4 2.4)) (eyes 5 18 5 2) (tag 14 20) (dolist (p '((8 7) (13 4) (20 8))) (oval *w* (+ (car p) (* 2 *f*)) (cadr p) 2 2)))
(deffoe lint "LINT RAM" #xA8A0B8 (56 22 3 4 45 20) nil ((charge 5) (both 3 lint) (nap)) melon    ; lint, RAM
  (dolist (p '((10 15) (17 12) (24 15) (12 21) (22 21) (17 18))) (oval *ink* (car p) (cadr p) 6.6 6.6)) (dolist (p '((10 15) (17 12) (24 15) (12 21) (22 21) (17 18))) (oval *w* (car p) (cadr p) 5.8 5.8))
  (oval c 8 17 6 6) (path c 3 4 12 1 9 3 5) (path c 3 12 11 15 8 12 5) (eyes 6 16 5 2) (tag 16 18) (box *ink* 11 27 2 4) (box *ink* 22 27 2 4) (when (= *f* 1) (box *w* 1 21 3 2)))
;;; ---- the palace
(deffoe hanger "HANGRY" #x50A0E0 (56 26 4 12 60 20) flying ((charge 6) (feint 6) (throw 4 hook 2)) tea ; a clothes hanger, VULTURE
  (path c 2 16 8 16 5 19 3 16 0 13 2) (let ((d (if (= *f* 1) 5 0))) (path c 3 16 9 2 (- 20 d) 30 (- 20 d) 16 9)) (box c 3 20 26 2) (eyes 13 14 6 2) (tag 12 21))
(deffoe cushion "PINCUSHIONER" #xE04858 (64 28 7 6 64 22) spiky ((throw 4 pin 3) (both 4 pin)) bandage ; a pincushion, HEDGEHOG
  (loop for (x y) in '((4 10) (9 5) (15 3) (21 4) (27 9) (30 15)) do (line *ink* 16 18 x y) (oval *w* x y 1.6 1.6)) (oval c 16 20 13 9) (oval c 10 19 8 8) (line *ink* 16 12 18 28) (line *ink* 24 14 26 25) (eyes 8 18 6 2) (tag 14 21))
(deffoe handbag "SNAPBAG" #x40A060 (70 30 6 8 68 40) nil ((charge 5) (label 1) (high 4 coin 3)) melon ; a handbag, CROCODILE
  (path c 2 8 14 10 4 22 4 24 14) (let ((d (if (= *f* 1) 5 0))) (poly c 3 (- 14 d) 29 (- 14 d) 30 (- 19 d) 2 (- 19 d))) (poly c 2 20 30 20 28 30 4 30) (loop for x from 4 to 26 by 4 do (poly *w* x 20 (+ x 3) 20 (+ x 1) 16)) (eyes 12 11 8 2) (tag 12 23))
(deffoe heel "HIGH HEELER" #xC83060 (66 31 5 11 70 30) nil ((charge 6) (both 5 star)) tea            ; a shoe, SHEEPDOG
  (poly c 22 6 30 8 28 20 14 27 2 27 2 23 12 20) (box *ink* 26 18 3 12) (box *ink* 2 27 14 2) (poly c 21 8 17 1 25 6) (eyes 8 20 6 2) (tag 16 15) (when (= *f* 1) (box *w* 2 25 6 2)))
(deffoe iron "IRON BULL" #x7888A8 (84 34 9 5 78 36) spiky ((charge 7) (throw 4 steam 2)) melon    ; an iron, BULL
  (poly c 2 28 8 15 28 13 30 28) (path c 3 10 14 12 7 25 7 26 13) (box *ink* 2 28 28 3) (path *w* 2 8 15 3 13 3 9) (path *w* 2 14 14 18 11 17 7) (eyes 9 20 6 2) (tag 16 20) (when (= *f* 1) (oval *w* 2 24 2 1.6)))

(setq *foes* (reverse *foes*))

;;; ---- the large ones, 64 by 64 ----------------------------------------------------------------------------------------------------------------------

(defparameter *bosses* nil)                     ; as above, without a color
(defmacro defboss (name shown (hp pow def spd xp buttons) kind attacks drop &body body)
  `(push (list ',name ,shown nil ,(list 'quote (list hp pow def spd xp buttons)) ',kind ',attacks ',drop (lambda () ,@body)) *bosses*))
(defparameter *small-letters*
  '((#\A "###" "#.#" "###" "#.#" "#.#") (#\B "##." "#.#" "##." "#.#" "##.") (#\C "###" "#.." "#.." "#.." "###") (#\D "##." "#.#" "#.#" "#.#" "##.") (#\E "###" "#.." "##." "#.." "###") (#\F "###" "#.." "##." "#.." "#..")
    (#\G "###" "#.." "#.#" "#.#" "###") (#\H "#.#" "#.#" "###" "#.#" "#.#") (#\I "#" "#" "#" "#" "#") (#\K "#.#" "#.#" "##." "#.#" "#.#") (#\L "#.." "#.." "#.." "#.." "###") (#\M "#...#" "##.##" "#.#.#" "#...#" "#...#")
    (#\N "#..#" "##.#" "#.##" "#..#" "#..#") (#\O "###" "#.#" "#.#" "#.#" "###") (#\P "###" "#.#" "###" "#.." "#..") (#\R "##." "#.#" "##." "#.#" "#.#") (#\S "###" "#.." "###" "..#" "###") (#\T "###" ".#." ".#." ".#." ".#.")
    (#\U "#.#" "#.#" "#.#" "#.#" "###") (#\V "#.#" "#.#" "#.#" "#.#" ".#.") (#\W "#...#" "#...#" "#.#.#" "##.##" "#...#") (#\Y "#.#" "#.#" ".#." ".#." ".#.") (#\' "#" "#" "." "." ".") (#\Space ".." ".." ".." ".." "..")))
(defun small-width (text) (1- (loop for ch across text sum (1+ (length (cadr (assoc ch *small-letters*)))))))
(defun small-word (c text x y) (loop for ch across text for rows = (cdr (or (assoc ch *small-letters*) (error "No small ~S" ch))) do (apply #'stamp x y (list #\# c) rows) (incf x (1+ (length (car rows))))))
(defun big-tag (middle y text) (let* ((w (small-width text)) (x (- middle (ceiling w 2)))) (box *ink* (- x 3) y (+ w 6) 11) (box *w* (- x 2) (1+ y) (+ w 4) 9) (small-word *ink* text x (+ y 3))))
(defun haber-body (cloth)
  (let ((d (* 3 *f*)))
    (line #xB87840 32 14 32 58 4) (line #xB87840 32 56 20 62 3) (line #xB87840 33 56 46 62 3)
    (loop for (x y) in '((12 6) (52 6) (8 18) (56 18)) do (line #xB87840 33 20 x (- y d) 3) (oval #xE8B060 (+ x 1) (- y d) 3 3))
    (poly cloth 20 28 46 28 52 54 14 54) (poly #xF8D860 26 28 40 28 33 38) (line #xB87840 20 32 (if (= *f* 1) 2 8) (if (= *f* 1) 26 44) 4)
    (box *ink* 20 13 26 17) (box *w* 21 14 24 15) (box *ink* 25 18 3 5) (box *ink* 37 18 3 5) (line *ink* 23 15 29 17) (line *ink* 42 15 36 17)
    (if (= *f* 1) (box *ink* 27 25 12 3) (path *ink* 1 27 26 31 25 35 27 39 25)) (poly cloth 20 13 24 2 42 2 46 13) (box cloth 15 11 36 3) (box #xF8D860 23 8 21 3)))
(defboss haber-1 "HABERDASH" (26 5 0 6 16 20) nil ((charge 3) (throw 2 hook 1)) onigiri (haber-body #x7048A0) (big-tag 33 42 "MINION"))
(defboss mopping "SIR MOPPINGTON" (90 8 2 6 60 50) nil ((charge 3) (throw 3 drop 3) (both 2 drop)) melon  ; a mop, KNIGHT
  (line #xC89850 10 60 14 6 4) (box #xC0C8D8 2 (if (= *f* 1) 2 8) 18 5) (oval *w* 38 26 17 13) (loop for x from 20 to 52 by 6 for i from 0 do (poly *w* x 26 (+ x 8) 26 (+ x 5 (if (oddp (+ i *f*)) 2 -2)) 50 (+ x 1) 50) (line #xA8C8E8 (+ x 6) 30 (+ x 5) 48))
  (poly #x8898B8 22 22 26 8 50 8 54 22) (box #x586890 20 20 36 5) (poly #xE04050 36 8 40 -2 52 2 46 8) (box *ink* 26 27 24 8) (oval #xF8D860 32 31 2.4 2.4) (oval #xF8D860 44 31 2.4 2.4) (when (= *f* 1) (box *ink* 30 40 16 4))
  (poly #x8898B8 24 46 52 46 48 60 28 60) (big-tag 38 48 "KNIGHT"))
(defboss vending "PROF. VENDING" (190 12 4 5 130 90) nil ((throw 3 can 2) (both 3 can) (high 3 can 2) (label 1)) melon ; a vending machine, PROFESSOR
  (box #x3868C0 10 2 44 58) (box *w* 14 6 36 26) (loop for y in '(8 20) do (loop for x in '(16 24 32 40) for c in '(#xE04050 #xF0B030 #x50A848 #xE04050) do (box c x y 6 9))) (box #x284888 10 60 44 3)
  (box *ink* 14 6 36 1) (loop for x in '(22 38) do (oval *ink* x 18 7 7) (oval *w* x 18 5.6 5.6) (box *ink* (- x 1) 17 3 4)) (box *ink* 28 17 5 2) (poly *w* 18 26 46 26 40 (if (= *f* 1) 34 31) 24 (if (= *f* 1) 34 31))
  (box #x284888 16 48 30 9) (box *ink* 18 50 26 (if (= *f* 1) 7 5)) (box #xF0B030 47 38 4 6) (poly *ink* 6 4 32 -4 58 4 32 9) (line #xF0B030 54 4 57 14 2) (big-tag 31 36 "PROF"))
(defboss heron "ADMIRAL HERON" (340 17 4 9 230 140) nil ((charge 5) (feint 5) (throw 4 fish 3) (both 3 drop)) melon ; a heron, ADMIRAL
  (oval #x88A0C0 40 34 16 11) (poly #x586890 38 28 62 40 50 46 34 42) (path #x88A0C0 6 28 32 18 28 24 18 20 12) (oval #x88A0C0 20 11 8 7) (poly #xF0A030 14 9 (if (= *f* 1) -4 -1) (if (= *f* 1) 20 15) 14 15) (when (= *f* 1) (poly #xF0A030 14 12 0 10 14 16))
  (box *w* 16 8 6 5) (box *ink* 17 9 3 3) (path #xF0A030 2 38 44 36 60) (path #xF0A030 2 46 44 48 60) (box #xF0A030 32 60 8 2) (box #xF0A030 45 60 8 2)
  (poly #x283860 8 6 12 -2 30 -2 32 6) (box #xF8D860 8 4 24 2) (poly #x283860 26 26 52 26 54 36 30 38) (box #xF8D860 28 27 6 2) (box #xF8D860 48 27 6 2) (big-tag 42 38 "ADMIRAL"))
(defboss washmore "MT. WASHMORE" (480 23 6 4 420 220) nil ((throw 4 fire 3) (both 4 fire) (high 4 fire 3) (nap)) melon ; a dryer, VOLCANO
  (poly #xA06848 12 22 52 22 63 62 0 62) (box *w* 14 16 36 42) (box #xB8C0D0 14 16 36 6) (oval *ink* 32 40 14 14) (oval #xE85030 32 40 11.6 11.6) (oval #xF8C040 32 (if (= *f* 1) 41 45) 8 (if (= *f* 1) 8 5)) (box #xE85030 18 18 4 3) (box *ink* 40 18 7 3)
  (loop for x in '(24 40) do (box *ink* (- x 3) 34 6 6) (box *w* (- x 2) 35 3 3)) (line *ink* 18 30 28 33 2) (line *ink* 46 30 36 33 2) (when (= *f* 1) (box *ink* 25 46 14 4))
  (poly #xE85030 20 16 24 (if (= *f* 1) -2 6) 30 10 35 (if (= *f* 1) -4 4) 40 10 (if (= *f* 1) 48 45) 5 46 16) (poly #xF8C040 25 16 27 9 32 14 37 8 41 16) (big-tag 32 52 "VOLCANO"))
(defboss haber-2 "HABERDASH" (540 27 6 10 500 260) nil ((charge 6) (throw 5 hook 3) (feint 6) (label 2)) melon (haber-body #x304890) (big-tag 33 42 "BUTLER"))
(defun baroness-body (big)
  (let ((d (* 3 *f*)))
    (poly #xA02870 26 26 40 26 63 62 2 62) (poly #xD84890 30 26 36 26 42 62 22 62) (loop for x from 4 to 58 by 8 do (oval #xF8D860 (+ x 2) 60 3 2))
    (oval *w* 33 (+ 14 0) 8 9) (poly *w* 30 20 37 20 37 28 30 28) (oval #xF0F0F0 23 12 6 9) (oval #xF0F0F0 43 12 6 9) (poly #xF0F0F0 23 10 33 2 44 10 33 7)
    (poly #xF8D860 24 5 22 -3 28 1 33 -5 38 1 44 -3 42 5) (box *ink* 29 13 2 4) (box *ink* 36 13 2 4) (line *ink* 27 10 31 11) (line *ink* 39 10 35 11) (box #xC02050 31 (+ 19 0) 5 (if (= *f* 1) 3 1))
    (line *w* 27 28 (if (= *f* 1) 6 12) (- 38 d d d) 3) (line *w* 40 28 52 (+ 36 d) 3) (box #x404860 (if (= *f* 1) 0 5) (- 36 d d d) 11 7) (box #xF8D860 (if (= *f* 1) 2 7) (- 34 d d d) 6 2)
    (big-tag 33 44 (if big "MINE MINE" "BARONESS"))))
(defboss baroness-1 "THE BARONESS" (560 30 7 9 700 0) nil ((throw 5 label 3) (label 2) (both 4 label) (charge 6)) melon (baroness-body nil))
(defboss baroness-2 "EVERYTHING, MINE" (760 34 8 10 900 500) nil ((throw 5 label 3) (high 5 label 3) (label 2) (both 5 fire)) melon
  (oval #x7048A0 32 34 31 29) (dolist (p '((6 14) (58 14) (4 50) (60 50))) (oval #x7048A0 (car p) (cadr p) 6 8)) (loop for (x y w) in '((3 22 13) (50 26 12) (6 40 12) (44 8 13)) do (tag x y w)) (baroness-body t))
(setq *bosses* (reverse *bosses*))

(defconst +small+ (length *foes*))              ; from this number on they are large
(defparameter *everyone* (append *foes* *bosses*))
(defconst +foes+ (length *everyone*))
(defun foe (name) (or (position name *everyone* :key #'car :test #'same) (error "There is no foe ~S" name)))
(defun foe-canvas (f frame)
  (let ((*f* frame) (small (third f)))
    (if small (progn (new-canvas 32 32) (funcall (eighth f) small)) (progn (new-canvas 64 64) (funcall (eighth f)))) (inked) *canvas*))

;; as an asset: 6 bytes of colors, two frames of 16 tiles in rows, and the first of them again in columns of 8 by 16, for sprites
(dolist (f *foes*)
  (let ((p (list nil *w* (third f) *ink*)))
    (asset (list 'foe (car f))
           (append (nthcdr 2 (apply #'color-bytes '(0 0 0) (mapcar #'rgb-list (cdr p))))
                   (loop for frame below 2 append (progn (foe-canvas f frame) (loop for y from 0 below 32 by 8 append (loop for x from 0 below 32 by 8 append (tile-bytes x y p)))))
                   (loop for frame in '(1) append (progn (foe-canvas f frame) (loop for y in '(0 16) append (loop for x from 0 below 32 by 8 append (append (tile-bytes x y p) (tile-bytes x (+ y 8) p))))))))))
;; a large one: 18 bytes of colors, 64 numbers of palettes and 64 tiles for each frame
(dolist (f *bosses*)
  (let* ((frames (list (foe-canvas f 0) (foe-canvas f 1))) (heaps nil))
    (dolist (c frames) (setq *canvas* c *wide* 64 *high* 64) (setq heaps (append heaps (remove nil (picture-heaps 64 64)))))
    (let ((palettes (find-palettes (different-heaps heaps) 3 3)))
      (setq palettes (mapcar (lambda (p) (append p (loop repeat (- 3 (length p)) collect *ink*))) (append palettes (loop repeat (- 3 (length palettes)) collect (car palettes)))))
      (asset (list 'foe (car f))
             (append (loop for p in palettes append (apply #'color-bytes (mapcar #'rgb-list p)))
                     (flat (loop for c in frames collect
                       (progn (setq *canvas* c *wide* 64 *high* 64)
                              (let ((which (loop for h in (picture-heaps 64 64) collect (if h (best-palette h palettes) 0))))
                                (append which (loop for y from 0 below 64 by 8 append (loop for x from 0 below 64 by 8 append (tile-bytes x y (cons nil (nth (pop which) palettes)))))))))))))))

;;; ---- on the map: half as large ------------------------------------------------------------------------------------------------------------------------
(defun halved (canvas)
  "A foe in the lower half of 16 by 32.  Of four pixels, ink wins with two, white with three."
  (let ((new (make-array 512 :initial-element nil)))
    (dotimes (y 16 new)
      (dotimes (x 16)
        (let* ((four (loop for (i j) in '((0 0) (1 0) (0 1) (1 1)) collect (aref canvas (+ (* 2 x) i (* 32 (+ (* 2 y) j)))))) (best nil) (most 0))
          (dolist (c (remove-duplicates four)) (let ((n (+ (count c four) (if (eql c *ink*) 0.3 0) (if (null c) -0.2 0)))) (when (> n most) (setq most n best c))))
          (setf (aref new (+ x (* 16 (+ y 16)))) best))))))
