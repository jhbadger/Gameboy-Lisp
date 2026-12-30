;;;; scenes.lisp -- the tables and the machines from close up, the mirror, and the title.
;;;;
;;;; At every table the face of whoever runs it is in the corner, 0 to 4, their words go beside it, and the last four rows, 14 to 17, are for the
;;;; money and the choices.

(in-package :gb-user)

(defparameter *cream* #xF8F4E8) (defparameter *felt* #x207848) (defparameter *felt-2* #x186038) (defparameter *line* #xF0C860)
(defparameter *spots* nil)                      ; (game ((name pays x y covered) ...)); where the hand points, and what the bet is called
(defmacro defspots (game &body form) `(push (cons ',game (progn ,@form)) *spots*))
(defun face-parts (name moods) (loop for m in moods collect (list m (cdr (or (assoc (list name m) *faces* :test (lambda (a b) (and (same (first a) (first b)) (same (second a) (second b))))) (error "No face ~S ~S" name m))) 40 40)))
(defun paper (x y w h) (box *words-ink* x y w h) (box *cream* x (1+ y) w (1- h)))
(defparameter *words-ink* #x201830)
(defun table-base (&optional (felt *felt*) (felt-2 *felt-2*))
  (box felt 0 0 160 144) (loop for y from 0 below 112 by 8 do (loop for x from (if (= (mod y 16) 0) 2 6) below 160 by 8 do (box felt-2 x (+ y 3) 1 1)))
  (box *cream* 40 0 120 24) (box *cream* 0 112 160 32) (box *words-ink* 0 112 160 1) (box *line* 0 113 160 1))
(defun frame (c x y w h) (rim c x y w h))

;;; ---- blackjack ------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144) (table-base)
(box *felt-2* 0 56 160 8) (middle-word *line* "BLACKJACK PAYS 3 TO 2" 80 58)
(make-scene 'blackjack *canvas* (append (card-parts) (face-parts 'kana '(calm glad sad shock))))

;;; ---- baccarat -------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144) (table-base #x284890 #x203870)
(middle-word *w* "PLAYER" 36 41) (middle-word *w* "BANKER" 124 41)
(loop for (x w name pays) in '((0 56 "PLAYER" "1 TO 1") (56 48 "TIE" "8 TO 1") (104 56 "BANKER" "19 TO 20"))
      do (frame *line* (+ x 1) 82 (- w 2) 28) (middle-word *w* name (+ x (floor w 2)) 85 (if (= w 48) 2 1) (if (= w 48) 2 1)) (middle-word *line* pays (+ x (floor w 2)) 102))
(defspots baccarat '(("PLAYER" "1 TO 1" 28 96) ("TIE" "8 TO 1" 80 98) ("BANKER" "19 TO 20" 132 96)))
(make-scene 'baccarat *canvas* (append (card-parts) (face-parts 'ren '(calm glad sad))))

;;; ---- roulette ----------------------------------------------------------------------------------------------------------------------------------------------
(defparameter *red-numbers* '(1 3 5 7 9 12 14 16 18 19 21 23 25 27 30 32 34 36))
(defun pocket-color (n) (cond ((= n 0) #x189048) ((member n *red-numbers*) #xC82040) (t *ink*)))
(new-canvas 160 144) (table-base)
(box *w* 0 44 160 65)
(box (pocket-color 0) 1 45 7 35) (small-word *w* "0" 3 60)
(dotimes (c 12) (dotimes (r 3) (let ((n (+ 1 (* 3 c) (- 2 r))) (x (+ 9 (* 12 c))) (y (+ 45 (* 12 r)))) (box (pocket-color n) x y 11 11) (middle-word *w* (format nil "~D" n) (+ x 6) (+ y 3)))))
(dotimes (r 3) (box *felt-2* 153 (+ 45 (* 12 r)) 6 11) (small-word *w* "2" 155 (+ 48 (* 12 r))))
(dotimes (i 3) (box *felt-2* (+ 9 (* 48 i)) 81 47 11) (middle-word *w* (nth i '("1ST 12" "2ND 12" "3RD 12")) (+ 33 (* 48 i)) 84))
(dotimes (i 6) (box (nth i (list *felt-2* *felt-2* (pocket-color 1) *ink* *felt-2* *felt-2*)) (+ 9 (* 24 i)) 93 23 15) (middle-word *w* (nth i '("1-18" "EVEN" "RED" "BLACK" "ODD" "19-36")) (+ 21 (* 24 i)) 98))
(box *felt* 0 81 8 28) (box *felt* 153 81 7 28)
;; each place on the table and what it covers; splits and corners are between the numbers
(defspots roulette
  (append
   (loop for gy below 5
         append (loop for gx below 23
                      collect (let ((all (loop for n from 1 to 36 for c = (floor (1- n) 3) for r = (- 2 (mod (1- n) 3)) when (and (<= (abs (- (* 2 c) gx)) 1) (<= (abs (- (* 2 r) gy)) 1)) collect n)))
                                (list (case (length all) (1 (format nil "NUMBER ~D" (car all))) (2 (format nil "~D + ~D" (first all) (second all))) (t (format nil "~D TO ~D" (first all) (car (last all)))))
                                      (format nil "~D TO 1" (1- (/ 36 (length all)))) (+ 14 (* 6 gx)) (+ 51 (* 6 gy)) all))))
   (list (list "NUMBER 0" "35 TO 1" 4 62 '(0)))
   (loop for r below 3 collect (list (nth r '("TOP ROW" "MIDDLE ROW" "BOTTOM ROW")) "2 TO 1" 155 (+ 51 (* 12 r)) (loop for c below 12 collect (+ (* 3 c) (- 3 r)))))
   (loop for i below 3 collect (list (nth i '("1ST DOZEN" "2ND DOZEN" "3RD DOZEN")) "2 TO 1" (+ 33 (* 48 i)) 87 (loop for n from 1 to 12 collect (+ n (* 12 i)))))
   (loop for (name test) in `(("1 TO 18" ,(lambda (n) (< n 19))) ("EVEN" ,#'evenp) ("RED" ,(lambda (n) (member n *red-numbers*))) ("BLACK" ,(lambda (n) (not (member n *red-numbers*)))) ("ODD" ,#'oddp) ("19 TO 36" ,(lambda (n) (> n 18))))
         for i from 0 collect (list name "1 TO 1" (+ 21 (* 24 i)) 100 (remove-if-not test (loop for n from 1 to 36 collect n))))))
(loop for (name nil nil nil all) in (cdr (assoc 'roulette *spots*)) do (unless (member (length all) '(1 2 4 12 18)) (error "~A covers ~S" name all)))
(make-scene 'roulette *canvas* (face-parts 'aya '(calm glad sad smug)))

(defparameter *pockets* '(0 32 15 19 4 21 2 25 17 34 6 27 13 36 11 30 8 23 10 5 24 16 33 1 20 14 31 9 22 18 29 7 28 12 35 3 26))
(unless (equal (sort (copy-list *pockets*) #'<) (loop for i below 37 collect i)) (error "The wheel isn't right"))
(new-canvas 160 144) (table-base) (box *felt* 40 0 120 24)
(dotimes (y 112)
  (dotimes (x 112)
    (let* ((dx (- x 55.5)) (dy (- y 55.5)) (r (sqrt (+ (* dx dx) (* dy dy)))))
      (when (< r 56)
        (let ((c (pocket-color (nth (turn-of dx dy 37) *pockets*))))
          (ink-dot x y (cond ((> r 54.6) *ink*) ((> r 52.6) *line*) ((> r 36) c) ((> r 35) *w*) ((> r 24) c) ((> r 22.6) *line*) (t *brown*))))))))
(loop for n in *pockets* for i from 0 do (destructuring-bind (x y) (around 55.5 55.5 44.6 37 i) (middle-word *w* (format nil "~D" n) (+ 1 (round x)) (- (round y) 2))))
(oval *ink* 55.5 55.5 10) (oval *line* 55.5 55.5 9) (oval #xC08030 55.5 55.5 5) (loop for (x y) in '((55 36) (55 74) (36 55) (74 55)) do (line *line* 55 55 x y 2)) (oval #xF8F0C0 55.5 55.5 3)
(box *cream* 112 48 48 24) (rim *words-ink* 112 48 48 24)
(make-scene 'wheel *canvas* (face-parts 'aya '(calm glad sad smug)))

;;; ---- craps ----------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144) (table-base)
(dotimes (i 6) (frame *w* (* 20 i) 42 21 17) (let ((t1 (nth i '("4" "5" "SIX" "8" "NINE" "10")))) (if (= (length t1) 1) (middle-word *line* t1 (+ 11 (* 20 i)) 46 2) (middle-word *line* t1 (+ 11 (* 20 i)) (if (= i 5) 46 48) (if (= i 5) 2 1)))))
(frame *w* 0 58 121 17) (small-word *w* "FIELD" 4 64) (small-word *line* "2 3 4 9 10 11 12" 34 64)
(frame *w* 0 74 121 17) (small-word *w* "DON'T PASS" 4 80) (small-word *line* "12 IS A TIE" 56 80)
(frame *w* 0 90 81 20) (small-word *w* "PASS LINE" 4 95 2) (frame *w* 80 90 41 20) (small-word *w* "ODDS" 90 97)
(frame *w* 123 42 37 17) (middle-word *red* "SEVEN" 142 45) (middle-word *line* "4 TO 1" 142 52)
(frame *w* 123 58 37 17) (middle-word *w* "CRAPS" 142 61) (middle-word *line* "7 TO 1" 142 68)
(loop for (n x y) in '((4 123 74) (6 141 74) (8 123 92) (10 141 92)) do (frame *w* x y 19 19) (middle-word *line* "HARD" (+ x 9) (+ y 3) 1) (middle-word *w* (format nil "~D" n) (+ x 10) (+ y 11)))
(defspots craps '(("PASS LINE" "1 TO 1" 62 104) ("DON'T PASS" "1 TO 1" 110 84) ("THE FIELD" "1 TO 1" 110 68)
                  ("PLACE 4" "9 TO 5" 10 54) ("PLACE 5" "7 TO 5" 30 54) ("PLACE 6" "7 TO 6" 50 54) ("PLACE 8" "7 TO 6" 70 54) ("PLACE 9" "7 TO 5" 90 54) ("PLACE 10" "9 TO 5" 110 54)
                  ("ANY SEVEN" "4 TO 1" 154 54) ("ANY CRAPS" "7 TO 1" 154 70) ("HARD 4" "7 TO 1" 132 88) ("HARD 6" "9 TO 1" 150 88) ("HARD 8" "9 TO 1" 132 106) ("HARD 10" "7 TO 1" 150 106)
                  ("ODDS" "NO EDGE!" 110 104)))
(make-scene 'craps *canvas* (face-parts 'mika '(calm laugh sad shock)))

;;; ---- the money wheel ------------------------------------------------------------------------------------------------------------------------------------------------
(defparameter *wheel-places*                    ; which kind each of the 54 is: as evenly spread as can be, and the jokers opposite each other
  (let ((v (make-array 54 :initial-element nil)))
    (setf (aref v 0) 5 (aref v 27) 6)
    (loop for (kind n start) in '((4 2 13) (3 4 7) (2 7 3) (1 15 1) (0 24 2))
          do (dotimes (i n) (let ((at (mod (+ start (floor (* i 54) n)) 54))) (loop while (aref v at) do (setq at (mod (1+ at) 54))) (setf (aref v at) kind))))
    (coerce v 'list)))
(loop for (nil n) in *wheel-money* for k from 0 do (unless (= n (count k *wheel-places*)) (error "The money wheel is wrong")))
(new-canvas 160 144) (table-base #x503078 #x402860)
(dotimes (y 88)
  (dotimes (x 88)
    (let* ((dx (- x 43.5)) (dy (- y 43.5)) (r (sqrt (+ (* dx dx) (* dy dy)))))
      (when (< r 44) (ink-dot (+ 72 x) (+ 24 y) (cond ((> r 42.6) *ink*) ((> r 40.6) *line*) ((> r 17) (fourth (nth (nth (turn-of dx dy 54) *wheel-places*) *wheel-money*))) ((> r 15.6) *ink*) (t *line*)))))))
(dotimes (i 54) (destructuring-bind (x y) (around 43.5 43.5 41 108 (1+ (* 2 i))) (destructuring-bind (a b) (around 43.5 43.5 17 108 (1+ (* 2 i))) (line *ink* (+ 72 (round a)) (+ 24 (round b)) (+ 72 (round x)) (+ 24 (round y))))))
(let ((*k* 1) (*ox* 104) (*oy* 56)) (so *ink* 12 12 10) (so *w* 12 12 9) (sp *ink* 5 8 6 2 10 5) (sp *ink* 19 8 18 2 14 5) (sb *ink* 8 10 2 3) (sb *ink* 14 10 2 3) (sb *red* 11 14 2 2) (sl *ink* 1 9 17 12 16 15 17)) ; a cat, for luck
(loop for (name nil nil color) in *wheel-money* for i from 0
      do (let ((y (+ 48 (* 8 i)))) (box *ink* 0 y 70 9) (box #x402860 1 (1+ y) 68 7) (box color 2 (+ y 2) 7 5) (small-word *w* name 12 (+ y 2))))
(defspots bigsix (loop for (nil nil pays) in *wheel-money* for i from 0 for color in '("YELLOW" "BLUE" "RED" "GREEN" "PURPLE" "LUCKY CAT" "BIG SUN") collect (list color (format nil "~D TO 1" pays) 60 (+ 53 (* 8 i)))))
(make-scene 'bigsix *canvas* (face-parts 'natsuki '(calm glad sad)))

;;; ---- cho-han -------------------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144) (table-base #xC8C080 #xB0A868)
(loop for x in '(0 53 106 159) do (box #x406048 x 24 1 88))
(box *ink* 52 30 58 48) (box #x902838 53 31 56 46) (rim *line* 55 33 52 42)
(defun red-cloth () (box #x902838 0 0 40 40))
(defun dice-cup () (red-cloth) (poly *ink* 8 2 32 2 38 38 2 38) (poly *brown* 9 3 31 3 36 37 4 37) (loop for y in '(10 18 26 34) do (box #xC89058 6 y 28 2)) (box #x583018 9 3 22 3))
(loop for (x name what) in '((2 "CHO" "EVEN") (82 "HAN" "ODD")) do (box *ink* x 82 76 28) (box *cream* (1+ x) 83 74 26) (middle-word (if (= x 2) *red* *ink*) name (+ x 38) 86 2 3) (middle-word *ink* what (+ x 38) 103))
(defspots chohan '(("CHO, EVEN" "19 TO 20" 14 104) ("HAN, ODD" "19 TO 20" 146 104)))
(make-scene 'chohan *canvas* (append (face-parts 'yui '(calm glad stern)) (list (list 'cloth (drawn 40 40 (red-cloth)) 40 40) (list 'cup (drawn 40 40 (dice-cup)) 40 40))))

;;; ---- the one-armed bandits ------------------------------------------------------------------------------------------------------------------------------------------------------
(defun bulbs (x y n step on across) (dotimes (i n) (let ((a (+ x (if across (* i step) 0))) (b (+ y (if across 0 (* i step))))) (oval *ink* a b 2.6) (oval (if (= (mod i 2) on) #xF8F0A0 *orange*) a b 1.8))))
(defun lever (down)
  (drawn 24 64 (box *body-color* 0 0 24 64) (box *ink* 4 24 14 24) (box *gray* 5 25 12 22)
    (if down (progn (box *ink* 9 34 5 22) (box *w* 10 35 3 20) (oval *ink* 11.5 56 6) (oval *red* 11.5 56 5) (box *w* 9 53 2 2))
        (progn (box *ink* 9 10 5 26) (box *w* 10 11 3 24) (oval *ink* 11.5 8 6) (oval *red* 11.5 8 5) (box *w* 9 5 2 2)))))
(defparameter *body-color* 0)
(loop for (name title symbols) in *bandits* for body in '(#xB83048 #x287858 #x3858A0)
      do (setq *body-color* body)
         (let ((base (drawn 160 144
                       (box body 0 0 160 144) (rimmed-word *line* *ink* title (- 64 (floor (small-width title 2) 2)) 3 2)
                       (box *ink* 6 14 116 100) (box *gray* 7 15 114 98) (dotimes (i 3) (box *ink* (+ 7 (* 40 i)) 15 34 98) (box *w* (+ 8 (* 40 i)) 16 32 96))
                       (poly *ink* 0 58 8 64 0 70) (poly *line* 0 60 6 64 0 68) (poly *ink* 127 58 119 64 127 70) (poly *line* 127 60 121 64 127 68)
                       (box *cream* 0 112 160 32) (box *words-ink* 0 112 160 1) (box *line* 0 113 160 1))))
           (make-scene name base (append (loop for (s) in symbols collect (list s (draw-symbol s 32) 32 32)) (list (list 'up (lever nil) 24 64) (list 'down (lever t) 24 64))))))

;;; ---- the machines with many lines --------------------------------------------------------------------------------------------------------------------------------------------------
(loop for (name title nil symbols) in *videos* for body in '(#x2868A8 #x885028 #x302060)
      do (let ((base (drawn 160 144
                       (box body 0 0 160 144)
                       (when (same name 'starfall) (dotimes (i 26) (box *w* (chance 160) (chance 24) 1 1)))
                       (let ((k (if (> (length title) 12) 1 2))) (rimmed-word *line* *ink* title (- 80 (floor (small-width title 2) 2)) (if (= k 1) 4 4) 2 (if (= k 1) 2 2)))
                       (bulbs 5 20 16 10 0 t)
                       (box *cream* 16 24 120 8)
                       (box *ink* 14 31 124 74) (box *gray* 15 32 122 72) (box *w* 16 32 120 72)
                       (bulbs 6 37 7 11 0 nil) (bulbs 146 37 7 11 1 nil) (bulbs 154 37 7 11 0 nil) (bulbs 5 108 16 10 1 t)
                       (box *cream* 0 112 160 32) (box *words-ink* 0 112 160 1) (box *line* 0 113 160 1))))
           (make-scene name base (loop for (s) in symbols unless (same s 'nothing) collect (list s (draw-symbol s 24) 24 24)))))

;;; ---- video poker ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144 #x181848)
(make-scene 'poker *canvas* (append (card-parts) (list (list 'space (drawn 24 32 (box #x181848 0 0 24 32)) 24 32))) :words '(#x181848 #xF8D040 #xF05868 #xF8F8F8))

;;; ---- the mirror, where one chooses how to look ---------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144)
(box *cream* 0 0 160 144) (dotimes (i 7) (box (if (evenp i) #xB02848 #x801838) (* i 8) 0 8 144)) (box *line* 56 0 1 144) (box *ink* 57 0 1 144)
(box *ink* 4 20 48 48) (box *line* 5 21 46 46) (box *ink* 7 23 42 42) (box *w* 8 24 40 40)
(oval *ink* 28 130 24 9) (oval *brown* 28 129 23 8)
(make-scene 'mirror *canvas* nil :most 230 :fixed (copy-list *portrait-palettes*))
;; the tiles of the portraits have a place of their own, from 231 on: 20 for a head and 5 for a shirt, and after them their palettes
(defun portrait-asset (name canvas high)
  (setq *canvas* canvas *wide* 40 *high* high)
  (let ((which nil))
    (asset name (append (loop for y from 0 below high by 8 append (loop for x from 0 below 40 by 8 append (let ((p (best-palette (tile-heap x y) *portrait-palettes*))) (push p which) (tile-bytes x y (nth p *portrait-palettes*))))) (reverse which)))))
(dolist (man '(t nil)) (dolist (c *cuts*) (portrait-asset (list 'portrait man (car c)) (portrait-head man (car c)) 32)))
(dolist (o *outfits*) (portrait-asset (list 'shirt (car o)) (portrait-shirt (car o)) 8))

;;; ---- the title ------------------------------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144)
(blend 0 112 #x181040 #x402068 #x803078)
(setq *seed* 5) (stars *w* 40 60)
(loop for (x w h) in '((0 18 30) (16 22 44) (36 16 26) (120 18 40) (136 24 28)) do (box #x201038 x (- 112 h) w h) (loop for i from (+ x 3) below (+ x w -3) by 5 do (loop for j from (- 116 h) below 110 by 7 do (when (= 0 (chance 2)) (box *gold* i j 2 3)))))
(let ((x 14)) (loop for (dx dy) in '((-2 0) (2 0) (0 -2) (0 2) (3 3)) do (small-word *ink* "KANA'S" (+ 34 x dx) (+ 8 dy) 4 4) (small-word *ink* "CASINO" (+ 26 x dx -12) (+ 34 dy) 5 5)) (small-word #xF898C0 "KANA'S" (+ 34 x) 8 4 4) (small-word *gold* "CASINO" (+ 14 x) 34 5 5))
(face-onto 'kana 'glad 60 68)
(loop for (n x y) in '((0 20 72) (24 36 78) (12 112 72) (13 128 78)) do (let ((c (card-canvas n))) (dotimes (j 32) (dotimes (i 24) (ink-dot (+ x i) (+ y j) (aref c (+ i (* 24 j))))))))
(box *green* 0 106 160 6) (box *ink* 0 105 160 1)
(box *cream* 0 112 160 32) (box *words-ink* 0 112 160 1) (box *line* 0 113 160 1)
(make-scene 'title *canvas* nil)
