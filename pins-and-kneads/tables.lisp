;;;; tables.lisp -- the eight tables that are there already, and the two that a new one can begin with.
;;;;
;;;; (deftable NAME HOST THEME FLOOR PICTURE MUSIC (gravity speed bounce kick) STAR (what the wires A to D do) (what the host says of it) walls parts)
;;;; A wall is a paint, 0 to 2, and its corners in pixels, which must be multiples of 4.  A part is its name, its cell and perhaps its wire, A to D.
;;;; STAR is how many times 10,000 points are worth a star.

(in-package :gb-user)

(defparameter *tables* nil)
(defparameter *table-music* '(waltz oven lanterns snow starfall jig))
(defparameter *most* '(40 16 100))
(defun kit-bytes (name world looks star rewards walls parts)
  (let ((n (loop for w in walls sum (floor (length (cdr w)) 2))))
    (when (or (> (length parts) 40) (> (length walls) 16) (> n 100)) (error "The table ~A has ~D parts, ~D walls and ~D corners" name (length parts) (length walls) n))
    (dolist (w walls) (unless (every (lambda (v) (= (mod v 4) 0)) (cdr w)) (error "~A: a corner of ~S is not on the grid" name w)) (unless (loop for (x y) on (cdr w) by #'cddr always (and (<= 0 x 128) (<= 0 y 256))) (error "~A: ~S is not on the table" name w)))
    (loop for (p x y) in parts for d = (nth (1- (part-number* p)) *parts*) do (when (or (> (+ x (second d)) 16) (> (+ y (third d)) 32)) (error "~A: ~S at ~D ~D is not on the table" name p x y)))
    (when (> (length (remove-duplicates (remove-if (lambda (p) (<= (part-number* p) (length *plain-parts*))) (mapcar #'car parts)))) 6) (error "~A has too many friends" name))
    (flet ((fill-up (l n) (append l (loop repeat (- n (length l)) collect 0))))
      (append (map 'list #'char-code name) (loop repeat (- 12 (length name)) collect 32) world looks rewards (list (length parts) (length walls) n star 0 0)
              (fill-up (loop for p in parts collect (part-number* (first p))) 40) (fill-up (mapcar #'second parts) 40) (fill-up (mapcar #'third parts) 40)
              (fill-up (loop for p in parts collect (if (fourth p) (1+ (position (fourth p) '(a b c d))) 0)) 40)
              (fill-up (loop for w in walls collect (floor (length (cdr w)) 2)) 16) (fill-up (mapcar #'car walls) 16)
              (fill-up (loop for w in walls append (loop for (x) on (cdr w) by #'cddr collect (floor x 4))) 100) (fill-up (loop for w in walls append (loop for (nil y) on (cdr w) by #'cddr collect (floor y 4))) 100)))))
(defmacro deftable (name host theme pattern emblem music world star rewards words walls parts)
  `(push (list ,name ',host ',words (kit-bytes ,name ',world (list ,theme ,pattern ,emblem (position ',music *table-music*) (friend ',host) 3) ,star ',rewards ,walls ,parts)) *tables*))

(defparameter *usual-walls*                     ; the corners at the top, the lane of the launcher, and the rails to the flippers
  '((0 0 0 28 0 16 4 8 8 4 16 0 28) (0 88 0 128 0 128 32 124 20 116 12 104 4) (0 112 48 116 48 116 256 112 256)
    (0 12 184 16 184 16 208 28 220 28 228 12 212) (0 96 184 100 184 100 212 84 228 84 220 96 208)))
(defparameter *usual-parts* '((launcher 14 29) (gate-u 14 5) (flip-l 3 27) (flip-r 8 27)))
(defparameter *kickers* '((kick-l 4 22) (kick-r 8 22)))

(deftable "BUTTON BOX" kana 0 1 1 waltz (3 4 3 3) 8 (2 3 0 0)
  "It's my button tin, with the lid off. Light the lamps, wake the cushions, and bump into me!"
  (append *usual-walls* '((1 36 20 40 20 40 36 36 36) (1 60 20 64 20 64 36 60 36) (1 84 20 88 20 88 36 84 36)
                          (2 0 124 8 132 8 156 0 164) (2 112 124 104 132 104 156 112 164)))
  (append *usual-parts* *kickers*
          '((star 3 3 a) (star 6 3 a) (star 9 3 a) (star 12 3 a)
            (button 2 7) (button 9 7) (button 5 11) (kana 6 7)
            (target-v 1 16 b) (target-v 1 18 b) (target-v 12 16 b) (target-v 12 18 b) (spinner 0 11))))

(deftable "EIGHT LAYERS" tamsin 1 4 2 oven (3 4 2 3) 6 (5 1 0 0)
  "Eight layers, sugar. Knock every slice off the shelf, then come and tell me about it. Eight times."
  (append *usual-walls* '((1 32 76 80 76 80 80 32 80) (1 44 40 68 40 68 44 44 44) (2 0 140 12 152 12 160 0 172) (2 112 140 100 152 100 160 112 172)))
  (append *usual-parts* *kickers*
          '((drop-h 4 10 a) (drop-h 6 10 a) (drop-h 8 10 a) (drop-v 3 7 a) (drop-v 10 7 a) (tamsin 6 2) (pie 2 13) (pie 9 13)
            (star 4 7 b) (star 9 7 b) (star 1 11 b) (star 12 11 b) (slot 6 7) (thimble 6 17) (pin 1 5) (pin 12 5))))

(deftable "LANTERN ROW" ren 2 5 3 lanterns (3 4 3 4) 50 (6 4 0 0)
  "It's our street at night. The chutes go from one end to the other. Mind the raccoon. He's working."
  (append *usual-walls* '((1 28 48 40 40 40 56 28 72) (1 84 48 72 40 72 56 84 72) (2 0 140 16 156 16 160 0 172) (2 112 140 96 156 96 160 112 172)))
  (append *usual-parts* *kickers*
          '((ren 6 6) (pon 2 12) (mika 10 12) (chute 1 5) (chute 11 17) (slot 6 2) (thimble 4 15) (thimble 8 15) (thimble 6 12)
            (target-v 0 14 b) (target-v 13 14 b) (star 1 10 a) (star 3 8 a) (star 10 8 a) (star 12 10 a) (star 6 18 a) (star 7 18 a))))

(deftable "SNOW DEPTH" tim 3 6 4 snow (1 4 2 2) 6 (7 1 0 0)
  "Everything falls slowly in snow. Fourteen pins, ten inches apart. I measured. Bea is in there somewhere."
  (append *usual-walls* '((1 0 60 12 72 12 88 0 100) (1 112 60 100 72 100 88 112 100) (2 20 144 32 152 32 156 20 160) (2 92 144 80 152 80 156 92 160)))
  (append *usual-parts* *kickers*
          '((pin 3 5) (pin 6 5) (pin 9 5) (pin 4 8) (pin 7 8) (pin 10 8) (pin 3 11) (pin 6 11) (pin 9 11) (pin 5 14) (pin 8 14)
            (tim 6 17) (bea 1 14) (bea 11 14) (star 2 8 a) (star 5 10 a) (star 8 10 a) (star 11 6 a) (star 2 18 b) (star 11 18 b) (fan-u 0 25) (target-h 6 2 b))))

(deftable "STARFALL" kenji 4 7 6 starfall (3 5 3 4) 50 (4 2 1 0)
  "I made the last dungeon. Two save points, a wind tunnel, and me at the end of it. I'm the boss. Hi."
  (append *usual-walls* '((1 24 56 28 56 28 104 24 112) (1 84 56 88 56 88 112 84 104) (2 44 88 68 88 60 96 52 96) (2 0 156 12 164 12 168 0 176) (2 112 156 100 164 100 168 112 176)))
  (append *usual-parts* *kickers*
          '((fan-u 1 10) (fan-u 11 10) (kenji 6 4) (yui 4 7) (natsuki 8 7) (catcher 6 9) (catcher 6 17) (target-h 3 15 b) (target-h 9 15 b)
            (star 1 6 a) (star 12 6 a) (star 2 16 a) (star 11 16 a) (button 1 17) (button 10 17) (chute 0 23) (chute 6 1))))

(deftable "THE TRIPLETS" morwenna 5 2 7 jig (3 4 4 4) 50 (4 5 3 0)
  "There's three of us, so there's got to be three balls. That's MATHS. Don't hit Bea, she'll hide. Hit Dale."
  (append *usual-walls* '((1 48 52 64 52 56 64) (2 0 112 16 124 16 128 0 144) (2 112 112 96 124 96 128 112 144) (1 40 148 48 144 64 144 72 148 64 152 48 152)))
  (append *usual-parts* *kickers*
          '((dale 2 9) (bea 6 9) (morwenna 10 9) (catcher 2 4) (catcher 10 4) (pie 5 13) (thimble 2 18) (thimble 10 18)
            (drop-v 1 12 b) (drop-v 12 12 b) (star 5 5 a) (star 8 5 a) (star 6 20 a) (star 7 20 a) (spring 0 26) (spinner 6 3))))

(deftable "SHOP WINDOW" aya 0 3 5 waltz (4 5 3 5) 15 (2 1 6 0)
  "It has to be seen from the street, babe. Three flippers, and nothing that doesn't match. Aim higher."
  (append *usual-walls* '((1 0 84 20 104 20 112 0 124) (1 36 28 44 28 44 60 36 68) (2 72 28 80 28 80 60 72 52) (1 112 108 104 116 104 128 112 136)))
  (append *usual-parts* *kickers*
          '((flip-l 2 13) (aya 6 7) (kiki 10 7) (natsuki 2 6) (button 5 11) (button 8 12)
            (target-v 3 10 b) (drop-h 6 2 c) (star 2 3 a) (star 11 4 a) (star 12 12 a) (target-v 13 17 b) (target-v 0 16 b) (target-v 0 18 b) (magnet 6 17) (slot 0 8))))

(deftable "HEARTBEAT" sartori 7 0 5 starfall (4 4 4 4) 40 (3 4 1 0)
  "Four chambers, so four flippers. Kerensa sings, Fergus throws. Your rhythm is irregular! I like it."
  (append *usual-walls* '((0 0 92 16 100 16 112 0 124) (0 112 92 96 100 96 112 112 124) (1 48 28 56 36 64 28 64 24 48 24) (2 48 148 56 140 64 148 56 156)))
  (append *usual-parts* *kickers*
          '((flip-l 2 13) (flip-r 9 13) (kerensa 3 6) (fergus 9 6) (sartori 6 7) (pell 6 14) (thimble 4 11) (thimble 8 11) (magnet 6 10)
            (catcher 0 9) (target-v 0 16 a) (target-v 13 16 a) (drop-h 4 2 b) (drop-h 8 2 b) (star 1 5 c) (star 12 5 c) (star 3 17 c) (star 10 17 c) (pin 4 20) (pin 9 20) (chute 12 9) (chute 1 20))))

(setq *tables* (reverse *tables*))
(defparameter *beginnings*                      ; an empty table, and one with what every table needs
  (list (kit-bytes "MY TABLE" '(3 4 3 3) '(0 1 0 0 0 3) 0 '(2 3 4 1) nil '((launcher 14 29)))
        (kit-bytes "MY TABLE" '(3 4 3 3) '(5 1 0 1 9 3) 0 '(2 3 4 1) *usual-walls* (append *usual-parts* *kickers*))))
(asset 'kits (append (loop for tb in *tables* append (fourth tb)) (flat *beginnings*)))
(defdata table-names (array u8 #.(length *tables*) 12) (loop for tb in *tables* append (padded (first tb) 12)))
(defdata table-star u8 (loop for tb in *tables* collect (nth 29 (fourth tb))))
(defdata table-host u8 (loop for tb in *tables* collect (friend (second tb))))
