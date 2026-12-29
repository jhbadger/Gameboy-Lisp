;;;; things.lisp -- what Kana finds and wears, what lives on the island, the six who guard the bells, and whatever is small.
;;;;
;;;; Everything here is drawn in three colors of a sprite palette: L light, M middle and K ink.  F is 0 or 1, for the two pictures of a walk.

(in-package :gb-user)

(defparameter *layer-c* '(nil l m k))
(defun eyes (x y &optional (gap 4)) (box 'l x y 2 3) (box 'l (+ x gap) y 2 3) (box 'k (1+ x) (1+ y) 1 2) (box 'k (+ x gap) (1+ y) 1 2))
(defun pic (&rest rows) (apply #'stamp 0 0 '(#\K k #\M m #\L l) rows))

;;; ---- what one can have -------------------------------------------------------------------------------------------------------------------------------
;;; 0 to 5 go on a button.  6 to 10 and 11 to 15 are worn, one of each pair at a time: knickers, bra, socks, dress, hair.  6, 7 and 8 match, and
;;; so do 11, 12 and 13.  Then come keys and other finds, and 23 to 28 are what people swap.
;;; name, color of its picture (0 pink, 1 gold, 2 blue, 3 green, 4 violet), two lines of words, picture

(defparameter *items*
  (macrolet ((it (name color a c &body body) `(list ',name ,color ,a ,c (lambda () ,@body))))
    (list
     (it "NEEDLE OF NERVE" 2 "Point it at what" "scares you."
         (line 'l 3 12 11 4 2) (line 'm 4 13 12 5) (poly 'l 10 3 15 0 12 6) (inked 'k) (box 'k 4 11 2 2) (path 'm 1 1 15 3 11 5 14 8 15))
     (it "PARASOL OF PARRYING" 0 "Hold the button. It" "stops what flies."
         (oval 'm 7.5 8 7 7) (box nil 0 8 16 8) (dolist (x '(2.5 7.5 12.5)) (oval nil x 8.4 2 1.2)) (line 'l 5 3 3 6) (line 'l 10 3 12 6) (line 'l 7 2 7 6 2) (box 'm 7 8 1 6) (box 'm 8 13 2 1) (inked 'k))
     (it "BOOTS OF BOUNDING" 1 "One press, and the" "ground lets go."
         (box 'm 2 2 5 9) (box 'm 2 9 7 4) (box 'm 9 1 5 8) (box 'm 9 7 6 4) (box 'l 2 2 5 2) (box 'l 9 1 5 2) (box 'l 2 12 7 1) (box 'l 9 10 6 1) (inked 'k))
     (it "MINISKIRT OF MAGIC" 4 "Twirl! Sparks fly" "and lamps catch."
         (poly 'm 4 4 11 4 14 12 1 12) (box 'l 4 3 8 2) (loop for (a c) in '((5 3) (7 7) (10 12)) do (line 'k a 6 c 12)) (line 'l 1 12 14 12) (inked 'k) (box 'l 1 2 1 3) (box 'l 0 3 3 1) (box 'l 14 5 1 3) (box 'l 13 6 3 1))
     (it "RIBBON OF REACH" 0 "It catches posts" "and pulls you over."
         (oval 'm 4 5 3.4 3.4) (oval 'm 11 5 3.4 3.4) (oval 'l 4 5 1.4 1.4) (oval 'l 11 5 1.4 1.4) (box 'm 6 4 4 4) (path 'm 2 6 8 4 11 6 14) (path 'm 2 8 8 11 11 9 14) (inked 'k) (box 'l 7 5 2 2))
     (it "BOBBINS OF BOOM" 1 "Put one by a crack" "and step back."
         (box 'm 3 3 9 2) (box 'm 3 12 9 2) (box 'l 4 5 7 7) (loop for y in '(6 8 10) do (box 'm 4 y 7 1)) (path 'l 1 8 2 10 0 13 1) (inked 'k) (box 'l 14 1 1 1))
     (it "PANTIES OF POWER" 0 "You can lift stones" "and hit harder."
         (box 'm 1 4 14 3) (poly 'm 1 6 14 6 9 12 6 12) (box 'l 1 4 14 1) (inked 'k) (box 'l 7 6 2 1) (box 'l 6 7 1 1) (box 'l 9 7 1 1) (box 'l 4 8 1 1) (box 'l 11 8 1 1))
     (it "BRA OF BRAVERY" 0 "Everything hurts" "half as much."
         (path 'm 1 2 1 3 6) (path 'm 1 13 1 12 6) (oval 'm 4.5 8 3.6 3.4) (oval 'm 10.5 8 3.6 3.4) (box 'm 1 9 14 3) (box 'l 1 11 14 1) (inked 'k) (box 'l 7 8 2 1) (box 'l 3 7 1 1) (box 'l 11 7 1 1))
     (it "STOCKINGS OF SPEED" 0 "You run like" "Natsuki. Nearly."
         (box 'm 3 1 4 10) (box 'm 3 10 6 4) (box 'm 9 0 4 9) (box 'm 9 8 6 4) (box 'l 3 1 4 2) (box 'l 9 0 4 2) (inked 'k) (box 'l 3 5 4 1) (box 'l 3 8 4 1) (box 'l 9 4 4 1) (box 'l 9 7 4 1))
     (it "SWIMSUIT OF THE SEA" 2 "Deep water is only" "water now."
         (path 'm 1 5 1 5 4) (path 'm 1 10 1 10 4) (poly 'm 3 4 12 4 11 8 13 12 9 14 6 14 2 12 4 8) (box 'l 4 5 8 1) (inked 'k) (box 'l 4 8 8 1) (box 'l 7 5 2 2))
     (it "BOW OF BEAUTY" 0 "Monsters leave more" "hearts behind."
         (poly 'm 0 3 7 7 0 12) (poly 'm 15 3 8 7 15 12) (box 'l 6 5 4 5) (inked 'k) (line 'l 2 6 4 7) (line 'l 13 6 11 7) (line 'k 2 10 5 8) (line 'k 13 10 10 8))
     (it "PANTIES OF PLENTY" 3 "Every coin counts" "twice."
         (box 'm 1 4 14 3) (poly 'm 1 6 14 6 9 12 6 12) (box 'l 1 4 14 1) (inked 'k) (box 'l 7 6 2 4) (box 'l 6 7 4 2))
     (it "BRA OF BLESSINGS" 3 "Hearts come back," "little by little."
         (path 'm 1 2 1 3 6) (path 'm 1 13 1 12 6) (oval 'm 4.5 8 3.6 3.4) (oval 'm 10.5 8 3.6 3.4) (box 'm 1 9 14 3) (box 'l 1 11 14 1) (inked 'k) (box 'l 4 6 1 3) (box 'l 3 7 3 1) (box 'l 10 6 1 3) (box 'l 9 7 3 1))
     (it "SOCKS OF SILENCE" 3 "Nobody hears you" "until you're close."
         (box 'm 3 5 4 6) (box 'm 3 10 6 4) (box 'm 9 3 4 6) (box 'm 9 8 6 4) (box 'l 3 5 4 2) (box 'l 9 3 4 2) (inked 'k) (box 'l 8 12 1 2) (box 'l 14 10 1 2))
     (it "NIGHTGOWN OF NIGHT" 4 "You see in the dark." "Magic comes back."
         (poly 'm 5 2 10 2 12 13 3 13) (poly 'm 5 2 1 7 3 9 6 6) (poly 'm 10 2 14 7 12 9 9 6) (box 'l 3 13 10 1) (box 'l 6 1 4 2) (inked 'k) (box 'l 7 6 1 1) (box 'l 9 9 1 1) (box 'l 6 11 1 1))
     (it "BERET OF BRILLIANCE" 3 "Magic costs half" "as much."
         (oval 'm 7.5 7 7 4) (box 'm 3 9 9 3) (box 'l 3 11 9 1) (box 'm 7 1 2 3) (inked 'k) (line 'l 3 6 6 4))
     (it "SMALL KEY" 1 "It opens one lock." "Then it's gone."
         (oval 'm 7.5 4 3.4 3.4) (oval nil 7.5 4 1.4) (box 'm 7 7 2 7) (box 'm 9 10 2 1) (box 'm 9 12 3 2) (inked 'k) (box 'l 5 3 1 2))
     (it "BIG KEY" 0 "For the largest" "door in here."
         (oval 'm 7.5 4 5 4) (oval nil 5.5 4 1.4) (oval nil 9.5 4 1.4) (box 'm 6 7 3 8) (box 'm 9 9 3 2) (box 'm 9 12 4 3) (inked 'k) (box 'l 6 8 1 6))
     (it "HEART PATCH" 0 "Four of them make" "another heart."
         (box 'l 1 1 14 14) (inked 'k) (oval 'm 5 6 2.6) (oval 'm 10 6 2.6) (poly 'm 2 7 13 7 7.5 13) (loop for i from 2 to 13 by 3 do (box 'm i 1 2 1) (box 'm i 14 2 1)))
     (it "GOLDEN NEEDLE" 1 "Twice as sharp, and" "it matches nothing."
         (line 'm 3 12 11 4 2) (line 'l 4 13 12 5) (poly 'm 10 3 15 0 12 6) (inked 'k) (box 'k 4 11 2 2) (box 'l 13 9 1 3) (box 'l 12 10 3 1) (box 'l 3 3 1 3) (box 'l 2 4 3 1))
     (it "BELL OF THE CLOCK" 1 "Another heart, and" "one bell nearer."
         (oval 'm 7.5 6 5 5) (poly 'm 3 6 12 6 14 12 1 12) (box 'l 1 11 14 1) (box 'm 7 0 2 2) (inked 'k) (oval 'k 7.5 13.6 2 1.6) (line 'l 5 4 4 9))
     (it "TWENTY COINS" 1 "Well, somebody lost" "them."
         (oval 'm 7.5 7.5 6 6.4) (oval 'l 7.5 7.5 4 4.6) (inked 'k) (box 'm 6 5 3 1) (box 'm 6 5 1 5) (box 'm 6 10 3 1))
     (it "FIFTY COINS" 1 "Somebody will miss" "these."
         (oval 'm 5 9 4.6 5) (oval 'm 10.5 6 4.4 5) (inked 'k) (oval 'l 10.5 6 2 3) (oval 'l 5 9 2 3))
     (it "SPOOL OF RED THREAD" 0 "Aya never has any" "red left."
         (box 'l 3 2 10 2) (box 'l 3 12 10 2) (box 'm 4 4 8 8) (inked 'k) (loop for y in '(5 7 9) do (line 'k 4 (1+ y) 11 y)))
     (it "FASHION MAGAZINE" 4 "Yui reads anything." "Even this."
         (box 'm 2 1 12 14) (inked 'k) (box 'l 3 2 10 3) (oval 'l 8 9 2) (poly 'l 8 10 11 14 5 14))
     (it "FOUNTAIN PEN" 2 "Kenji writes his" "recipes in soup."
         (line 'm 6 9 12 3 3) (poly 'l 3 10 7 13 1 15) (inked 'k) (line 'k 2 14 5 12) (box 'l 12 3 1 2))
     (it "THROAT SWEETS" 3 "Ren hasn't said a" "word all week."
         (box 'm 3 4 10 10) (box 'l 4 1 8 3) (inked 'k) (box 'l 4 7 8 4) (box 'm 6 8 2 2) (box 'm 9 8 2 2))
     (it "RICE BALL" 1 "Natsuki runs on" "these."
         (poly 'l 7.5 1 14 12 1 12) (oval 'l 7.5 9 6.4 4) (inked 'k) (box 'k 5 9 6 5) (box 'm 6 5 1 1) (box 'm 9 6 1 1))
     (it "GOLDEN THIMBLE" 1 "Mika could work" "wonders with this."
         (poly 'm 5 2 10 2 13 12 2 12) (oval 'm 7.5 3 2.6) (box 'l 1 11 14 2) (inked 'k) (loop for (x y) in '((6 4) (9 4) (5 7) (8 7) (10 7) (4 9) (7 9) (10 9)) do (box 'k x y 1 1)))
     (it "TEN BOBBINS" 1 "Mind your fingers." ""
         (box 'm 3 3 9 2) (box 'm 3 12 9 2) (box 'l 4 5 7 7) (loop for y in '(6 8 10) do (box 'm 4 y 7 1)) (path 'l 1 8 2 10 0 13 1) (inked 'k)))))
(defparameter *item-keys* '(needle parasol boots miniskirt ribbon bobbins power bravery speed swimsuit bow plenty blessing silence nightgown beret
                            key big-key patch golden bell coins fifty spool magazine pen sweets rice thimble refill))
(unless (= (length *items*) (length *item-keys*)) (error "Items without a key"))
(defun item (name) (or (position name *item-keys* :test #'same) (error "There is no item ~S" name)))
(defgbmacro item-is (name) (item name))
(defconst +items+ (length *items*))
(defun item-canvas (i) (new-canvas 16 16) (funcall (fifth i)) *canvas*)
(asset 'item-pictures (loop for i in *items* append (progn (item-canvas i) (loop for (x y) in '((0 0) (0 8) (8 0) (8 8)) append (layer-bytes x y *layer-c*)))))
(defdata item-color u8 (mapcar #'second *items*))
(defdata item-names (array u8 +items+ 20) (loop for i in *items* append (padded (first i) 20)))
(defdata item-words (array u8 +items+ 40) (loop for i in *items* append (progn (padded (third i) 20) (padded (fourth i) 20) (append (padded (third i) 20) (padded (fourth i) 20)))))
(defparameter *item-palettes* '((#xF8F4E8 #xF8D0E0 #xE84878 #x302040) (#xF8F4E8 #xF8E8A0 #xE8A030 #x302040) (#xF8F4E8 #xC0E0F8 #x4888D0 #x302040) (#xF8F4E8 #xD0F0C0 #x48A868 #x302040) (#xF8F4E8 #xE0D0F8 #x8860C8 #x302040)))
(defdata item-colors (array u8 5 8) (palette-bytes *item-palettes*))

;;; ---- who lives here ---------------------------------------------------------------------------------------------------------------------------------------
;;; How they move: 0 straight at her, 1 anywhere, 2 anywhere, and it throws, 3 bouncing, 4 waits and then charges, 5 stays and throws, 6 through walls.
;;; Numbers: move, hearts, speed in sixteenths of a pixel, how many halves of a heart it costs, what it throws or 0, how often, which of the four
;;; palettes, and 1 if it flies.

(defparameter *creatures* nil)
(defmacro defcreature (name numbers &body body) `(push (list* ',name (lambda (f) (declare (ignorable f)) ,@body) ',numbers) *creatures*))
;; ---- the island
(defcreature bunny (1 2 8 1 0 0 3 0)            ; a dust bunny
  (oval 'm 7.5 (+ 10 f) 6 (- 5 f)) (oval 'm 5 (+ 3 f) 1.4 3) (oval 'm 10 (+ 3 f) 1.4 3) (inked 'k) (oval 'l 7.5 (+ 12 f) 3 1.6) (box 'k 5 (+ 8 f) 1 2) (box 'k 10 (+ 8 f) 1 2) (box 'l 7 (+ 10 f) 2 1))
(defcreature mothling (3 1 10 1 0 0 3 1)
  (oval 'm 7.5 8 1.6 4) (if (= f 0) (progn (oval 'm 3.4 6 3.2 4) (oval 'm 11.6 6 3.2 4)) (progn (oval 'm 4.4 9 2 4.4) (oval 'm 10.6 9 2 4.4))) (inked 'k) (box 'k 5 0 1 2) (box 'k 9 0 1 2) (box 'l (+ 3 f) 6 1 2) (box 'l (- 12 f) 6 1 2) (box 'k 6 6 1 1) (box 'k 9 6 1 1))
(defcreature button (0 3 6 1 0 0 0 0)           ; a button with legs
  (oval 'm 7.5 7 6 5.6) (inked 'k) (oval 'l 7.5 7 4 3.6) (oval 'm 7.5 7 3 2.6) (box 'k 6 5 1 1) (box 'k 9 5 1 1) (box 'k 6 8 1 1) (box 'k 9 8 1 1) (box 'k (- 5 f) 13 2 2) (box 'k (+ 9 f) 13 2 2))
(defcreature sock (4 3 7 2 0 0 0 0)             ; a sock that thinks it is a snake
  (if (= f 0) (path 'm 4 2 11 6 11 9 8 9 3) (path 'm 4 3 11 8 11 8 7 9 3)) (oval 'm 10 4 3.6 3) (inked 'k) (box 'l 2 11 2 4) (box 'l 9 2 2 2) (box 'k 10 3 1 1) (box 'l 12 5 2 1) (box 'l 6 11 1 4))
(defcreature peg (1 2 9 1 0 0 1 0)              ; a clothes peg that lives like a crab
  (box 'm 3 2 3 12) (box 'm 9 2 3 12) (box 'm 5 7 5 3) (when (= f 1) (box nil 3 2 1 3) (box nil 11 2 1 3) (box 'm 6 2 1 3) (box 'm 8 2 1 3)) (inked 'k) (box 'l 6 8 3 1) (box 'l 4 9 1 2) (box 'l 10 9 1 2) (box 'k 4 5 1 1) (box 'k 10 5 1 1))
(defcreature thistle (5 3 0 1 pin 80 2 0)
  (oval 'm 7.5 5 4 4) (poly 'm 3 3 7 0 12 3) (box 'l 7 9 2 6) (oval 'l 4 12 3 1.4) (oval 'l 11 11 3 1.4) (inked 'k) (box 'l 5 4 2 2) (box 'l 9 4 2 2) (box 'k 6 4 1 2) (box 'k 9 4 1 2) (when (= f 1) (box 'k 6 7 4 1)))
(defcreature spool (2 4 7 1 drop 70 1 0)
  (box 'l 2 2 12 2) (box 'l 2 11 12 2) (box 'm 4 4 8 7) (box 'l (+ 3 f) 13 2 2) (box 'l (- 11 f) 13 2 2) (inked 'k) (box 'l 5 5 2 3) (box 'l 9 5 2 3) (box 'k 6 6 1 2) (box 'k 9 6 1 2) (box 'k 7 9 2 1))
;; ---- further in
(defcreature hanger (3 3 13 1 0 0 0 1)
  (path 'm 2 1 (+ 10 f f) 7 6 13 (+ 10 f f)) (path 'm 2 1 (+ 10 f f) 13 (+ 10 f f)) (line 'm 7 6 7 3 2) (box 'm 7 1 4 2) (box 'm 10 2 2 3) (inked 'k) (box 'l 5 8 1 2) (box 'l 9 8 1 2))
(defcreature sheet (6 4 6 2 0 0 1 1)            ; the ghost of a bedsheet
  (oval 'l 7.5 6 5 5.4) (box 'l 3 6 10 7) (dotimes (i 3) (oval 'l (+ 4 (* 3.5 i)) (+ 13 (if (= (mod i 2) f) 1 0)) 1.6)) (inked 'k) (box 'k 5 5 2 3) (box 'k 9 5 2 3) (oval 'm 7.5 10.5 1.4) (line 'm 4 13 4 9) (line 'm 11 12 11 9))
(defcreature mannequin (4 6 6 2 0 0 0 0)
  (oval 'l 7.5 4 3 3.4) (poly 'm 4 8 11 8 10 12 5 12) (line 'l 4 8 (if (= f 0) 2 4) 12 2) (line 'l 10 8 (if (= f 0) 12 10) 12 2) (poly 'm 5 11 10 11 12 15 3 15) (inked 'k) (line 'm 6 2 9 2) (box 'k 7 0 2 1))
(defcreature scissors (4 4 9 2 0 0 1 0)
  (if (= f 0) (progn (line 'l 4 1 9 9 2) (line 'l 10 1 5 9 2)) (progn (line 'l 6 0 8 9 2) (line 'l 8 0 6 9 2))) (oval 'm 4 12 2.6) (oval 'm 11 12 2.6) (inked 'k) (oval 'k 4 12 1) (oval 'k 11 12 1) (box 'k 7 8 1 1))
(defcreature shard (2 5 8 2 bit 64 3 0)         ; a piece of mirror
  (poly 'l 7 0 13 6 10 14 4 14 2 6) (inked 'k) (poly 'm 8 2 11 6 9 12 7 12) (box 'k 5 6 1 2) (box 'k 9 6 1 2) (if (= f 0) (box 'k 6 10 3 1) (box 'k 6 9 3 2)) (line 'l 4 5 7 2))
(defcreature bubble (3 2 9 1 0 0 1 1)
  (oval 'l 7.5 7.5 (+ 6 (* 1/2 f)) (- 6.4 (* 1/2 f))) (inked 'k) (oval 'm 7.5 8.5 4.6 4.4) (oval 'l 7.5 7 4.6 4.4) (box 'k 5 6 1 2) (box 'k 9 6 1 2) (box 'k 7 9 1 1) (box 'm 11 4 1 2))
(defcreature mouse (1 3 14 1 0 0 3 0)           ; it is wound up
  (oval 'm 8 9.5 5.5 4) (oval 'l 4 6 2 2) (inked 'k) (box 'l 5 9 2 2) (box 'k 5 10 1 1) (box 'k 2 10 1 1) (path 'k 1 13 10 15 7) (if (= f 0) (progn (box 'l 8 2 1 4) (box 'l 7 2 3 1)) (progn (box 'l 8 3 1 3) (box 'l 8 3 1 1))) (box 'k 5 13 2 1) (box 'k 10 13 2 1))
(defcreature knight (2 7 6 2 pin 56 0 0)        ; a pincushion in armor
  (oval 'm 7.5 9 6 5.4) (inked 'k) (box 'k 4 6 8 3) (box 'l 5 7 2 1) (box 'l 9 7 2 1) (loop for (x y) in '((3 1) (7 0) (11 1)) do (line 'k x (+ y f) 7 5) (box 'l x (+ y f) 2 2)) (line 'l 3 11 6 13) (line 'l 12 11 9 13) (box 'k (- 5 f) 14 2 1) (box 'k (+ 9 f) 14 2 1))
(defcreature gear (3 5 12 2 0 0 0 0)
  (dotimes (i 6) (let ((a (+ (* i 1.047) (* f 0.52)))) (oval 'm (+ 7.5 (* 5.4 (cos a))) (+ 7.5 (* 5.4 (sin a))) 1.6))) (oval 'm 7.5 7.5 5 5) (inked 'k) (oval 'l 7.5 7.5 3 3) (box 'k 6 6 1 2) (box 'k 9 6 1 2) (box 'k 7 9 2 1))
(setq *creatures* (reverse *creatures*))
(defconst +creatures+ (length *creatures*))
(defun creature (name) (or (position name *creatures* :key #'car :test #'same) (error "There is no creature ~S" name)))
(defun creature-canvas (c f) (new-canvas 16 16) (funcall (second c) f) *canvas*)
(asset 'creatures (loop for c in *creatures* append (loop for f below 2 append (progn (creature-canvas c f) (loop for (x y) in '((0 0) (0 8) (8 0) (8 8)) append (layer-bytes x y *layer-c*))))))
(defparameter *monster-palettes* '((nil #xF8E8D0 #xC84858 #x181020) (nil #xE8F8F8 #x4890D0 #x181020) (nil #xE8F0A8 #x48A050 #x181020) (nil #xF0E8F8 #x9078B8 #x181020)))
(defun sprite-bytes (palettes) (loop for p in palettes append (list 0 0) append (apply #'color-bytes (mapcar #'rgb-list (cdr p)))))
(defdata monster-colors u8 (sprite-bytes (append *monster-palettes* '((nil #xF8F8F8 #xF0B030 #x181020) (nil #xF8D0E0 #xE84878 #x181020)))))

;;; ---- the six -------------------------------------------------------------------------------------------------------------------------------------------------
;;; 32 by 32 pixels, in real colors, with two palettes that share an ink.  Numbers: hearts; how it moves: 0 hops after her, 1 jumps up and comes down on
;;; her, 2 is suddenly somewhere else, 3 charges, 4 walks slowly, 5 flies; how much it hurts; what it throws; how often; and how: 1 at her, 2 all
;;; round, 4 three at once, 8 it calls somebody small.

(defparameter *bosses* nil)
(defmacro defboss (name numbers minion colors &body body) `(setq *bosses* (append *bosses* (list (list ',name ',numbers ',minion ',colors (lambda () ,@body))))))
(defboss odd-sock (14 0 1 drop 100 1) bunny ((nil #xF8F0D8 #xD84858 #x181020) (nil #xF8D048 #x4870C0 #x181020))
  (let ((r #xD84858) (w #xF8F0D8) (y #xF8D048) (b #x4870C0))
    (poly r 9 3 23 3 23 18 9 18) (oval r 17 21 12 8) (oval r 9 22 7 7) (box b 9 1 15 5) (box y 9 3 15 1) (inked)
    (loop for x in '(12 19) do (oval w (+ x 1) 11 3 3.4) (box *ink* (+ x 1) 10 2 4))
    (path *ink* 1 4 24 10 26 18 24) (loop for x in '(7 11 15) do (box w x 25 2 2)) (poly y 24 18 28 20 27 25 23 25) (line w 11 16 15 17) (box b 19 16 3 1)))
(defboss stiletto (20 1 2 pin 110 2) mothling ((nil #xF8D0E0 #xD02860 #x181020) (nil #xF8F0A0 #xD89828 #x181020))
  (let ((r #xD02860) (l #xF8D0E0) (g #xD89828) (y #xF8F0A0))
    (poly r 1 24 8 16 16 13 24 4 30 6 28 14 20 21 12 27 3 28) (box g 26 13 3 15) (box g 2 28 10 2) (inked)
    (line l 5 21 11 17) (line l 17 13 23 7) (oval y 9 18 2.6 3) (oval y 16 15 2.6 3) (box *ink* 9 17 2 3) (box *ink* 16 14 2 3) (path *ink* 1 4 25 8 24 11 22) (box y 26 14 1 10)))
(defboss looking-glass (24 2 2 bit 80 5) shard ((nil #xE8F8F8 #x70A8D8 #x181020) (nil #xF8E8A0 #xC88830 #x181020))
  (let ((w #xE8F8F8) (b #x70A8D8) (y #xF8E8A0) (g #xC88830))
    (oval g 15.5 12 12 11.6) (box g 13 22 6 9) (inked) (oval *ink* 15.5 12 9.6 9.4) (oval b 15.5 12 8.6 8.4) (poly w 9 14 18 4 22 6 11 18)
    (box *ink* 11 9 3 5) (box *ink* 18 9 3 5) (box w 12 10 1 2) (box w 19 10 1 2) (path *ink* 1 12 17 15 15 19 17) (loop for (x y1) in '((15 1) (4 9) (26 9) (15 25)) do (box y x y1 2 2)) (box y 14 24 1 6)))
(defboss pincushion (30 4 2 pin 90 6) spool ((nil #xF8E0B0 #xC83838 #x181020) (nil #xB0F0C0 #x309050 #x181020))
  (let ((r #xC83838) (l #xF8E0B0) (g #x309050) (m #xB0F0C0))
    (oval r 15.5 19 14 11) (inked) (loop for (x0 y0 x1 y1 c) in (list (list 6 12 3 4 l) (list 11 9 9 1 m) (list 16 9 16 0 l) (list 21 9 23 1 m) (list 26 12 29 4 l)) do (line *ink* x0 y0 x1 y1) (oval *ink* x1 (+ y1 1) 2.4) (oval c x1 (+ y1 1) 1.6))
    (loop for x from 5 to 26 by 5 do (line *ink* 15 9 x 28)) (poly g 11 8 20 8 23 12 15 10 8 12) (oval l 10 18 3 3.4) (oval l 21 18 3 3.4) (box *ink* 10 17 2 3) (box *ink* 20 17 2 3) (box *ink* 11 24 9 2) (loop for x in '(12 15 18) do (box l x 24 1 1))))
(defboss steam-iron (34 3 2 ring 84 5) bubble ((nil #xF0F8F8 #x7890A8 #x181020) (nil #xF8D868 #xE05038 #x181020))
  (let ((w #xF0F8F8) (g #x7890A8) (r #xE05038) (y #xF8D868))
    (path r 4 8 13 10 5 23 4 25 12) (poly g 1 24 6 14 27 12 30 24) (box w 1 24 30 4) (inked)
    (line w 7 16 24 14) (oval y 11 19 3) (oval y 20 19 3) (box *ink* 10 18 2 3) (box *ink* 20 18 2 3) (line *ink* 7 15 13 17) (line *ink* 24 14 18 17) (loop for x from 5 to 26 by 4 do (box *ink* x 26 1 1)) (box y 13 5 8 1)))
(defboss unpicker (48 5 2 orb 64 7) mothling ((nil #xE8D8F0 #x7858A0 #x181020) (nil #xF8C860 #xC83050 #x181020))
  (let ((l #xE8D8F0) (v #x7858A0) (y #xF8C860) (r #xC83050))
    (poly v 14 10 3 1 0 9 3 17 0 25 6 30 14 22) (poly v 17 10 28 1 31 9 28 17 31 25 25 30 17 22) (oval l 15.5 17 3.6 11) (inked)
    (path *ink* 1 14 6 10 0) (path *ink* 1 17 6 21 0) (oval r 6 9 3) (oval r 25 9 3) (oval y 6 9 1.4) (oval y 25 9 1.4) (oval r 6 22 2) (oval r 25 22 2)
    (loop for y1 from 17 to 26 by 3 do (box v 13 y1 6 1)) (oval r 13 10 2 2.6) (oval r 18 10 2 2.6) (box *ink* 13 10 1 1) (box *ink* 18 10 1 1)))
(defconst +bosses+ (length *bosses*))
(defun boss-canvas (b) (new-canvas 32 32) (funcall (fifth b)) *canvas*)
(loop for b in *bosses* for i from 0
      do (progn (boss-canvas b)
           ;; 16 bytes for the two palettes, 8 that say which, and 16 tiles: two rows of four sprites
           (let ((palettes (fourth b)) (which nil) (tiles nil))
             (loop for y in '(0 16) do (loop for x from 0 below 32 by 8 do (let ((p (best-palette (add-heaps (tile-heap x y) (tile-heap x (+ y 8))) (mapcar #'cdr palettes)))) (push p which) (push (append (tile-bytes x y (nth p palettes)) (tile-bytes x (+ y 8) (nth p palettes))) tiles))))
             (asset (list 'boss i) (append (sprite-bytes palettes) (nreverse which) (flat (nreverse tiles)))))))

;;; ---- small things, 8 by 8 or 8 by 16 ------------------------------------------------------------------------------------------------------------------------------
;;; # ink, + the middle color, - the light one.  Palette 6 is gold and white, 7 rose and pink.  On the line with the hearts they have the colors of the words.

(defparameter *shapes*
  '((needle-up 6 "...##..." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#--#.." "..#++#.." "..#..#.." "..#..#.." "...##...")
    (needle-tail 6 "........" ".#######" "#+++----" "#+..----" "#+++----" ".#######" "........" "........")
    (needle-tip 6 "........" "#####..." "-----##." "-------#" "-----##." "#####..." "........" "........")
    (parasol-l 7 "........" "........" "........" "........" "........" "........" "........" "......##" "....##--" "...#++--" "..#+++--" ".#++++--" ".#+++++-" "#.##.##+" "........" "........")
    (parasol-side 7 "##......" "#-##...." "#---#..." "#+---#.." "#++---#." "#++++-#." "#-----+#" "#-----+#" "#-----+#" "#-----+#" "#++++-#." "#++---#." "#+---#.." "#---#..." "#-##...." "##......")
    (spark 6 "...#...." "..#-#..." "###-###." "#--+--#." ".#-+-#.." "#--#--#." "##...##." "........")
    (bow-tip 7 "##...##." "#++#++#." "#++-++#." "#++#++#." "##...##." "........" "........" "........")
    (bow-dot 7 "........" "..##...." ".#++#..." ".#++#..." "..##...." "........" "........" "........")
    (bobbin 6 "....#..." "...#-#.." "..####.." ".#++++#." "..#--#.." "..#++#.." "..#--#.." ".#++++#.")
    (boom 6 "#..##..#" ".#----#." ".--++--." "#-++++-#" "#-++++-#" ".--++--." ".#----#." "#..##..#")
    (stone-l 6 "........" "........" "........" "...#####" "..#-----" ".#---++-" "#---+---" "#-------" "#--+----" "#-+-----" "#-------" "#+------" "#++-----" ".#+++---" "..######" "........")
    (stone-r 6 "........" "........" "........" "#####..." "-----#.." "------#." "---+---#" "--++---#" "------+#" "------+#" "-+----+#" "+----++#" "----+++#" "--++++#." "######.." "........")
    (shade 6 "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "..####.." ".######." "..####..")
    (splash 6 "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "-.-..-.-" ".--..--." "--------" "--------" ".------." "..----..")
    (pin 6 "........" ".##....." "#++###.." "#++---##" ".##....." "........" "........" "........")
    (drop 6 "...#...." "..#-#..." "..#+#..." ".#+++#.." "#+-+++#." "#+++++#." ".#+++#.." "..###...")
    (bit 7 "..####.." ".#----#." "#--++--#" "#-+..+-#" "#-+..+-#" "#--++--#" ".#----#." "..####..")
    (ring 6 "..####.." ".#----#." "#-####-#" "#-#..#-#" "#-#..#-#" "#-####-#" ".#----#." "..####..")
    (orb 7 "..####.." ".#+++-#." "#++++--#" "#++++++#" "#++++++#" "#++++++#" ".#++++#." "..####..")
    (heart 7 ".##.##.." "#++#++#." "#--+++#." "#+++++#." ".#+++#.." "..#+#..." "...#...." "........")
    (coin 6 "..####.." ".#++++#." "#+-##++#" "#+#-+#+#" "#+#++#+#" "#++##++#" ".#++++#." "..####..")
    (gem 7 "...##..." "..#--#.." ".#-++#.." "#-++++#." "#-++++#." ".#+++#.." "..#+#..." "...#....")
    (magic 6 "...##..." "...##..." ".##--##." "#--++--#" "#--++--#" ".##--##." "...##..." "...##...")
    (refill 6 ".######." "#++++++#" ".#----#." ".#++++#." ".#----#." ".#++++#." "#++++++#" ".######.")
    (puff 6 "........" "..#..#.." ".#-##-#." "..#--#.." "..#--#.." ".#-##-#." "..#..#.." "........")
    (star 6 "...#...." "..#+#..." "###+###." "#+++++#." ".#+-+#.." "#++#++#." "##...##." "........")
    (i-needle 6 "......##" ".....#-#" "....#-#." "...#-#.." "..#-#..." ".#+#...." "#+#....." "##......")
    (i-parasol 6 "..####.." ".#++--#." "#++++--#" "#+#++#+#" "...##..." "...##..." "...##.#." "....##..")
    (i-boots 6 ".####..." ".#++#..." ".#++#..." ".#++#..." ".#++###." ".#+++++#" ".#------" ".#######")
    (i-skirt 6 "..####.." "..#--#.." ".#++++#." ".#+#+##." "#++#++##" "#+#+++##" "#------#" "########")
    (i-ribbon 6 "##....##" "#+#..#+#" "#++##++#" "#++--++#" "#+#--#+#" "##.##.##" "..#..#.." ".#....#.")
    (i-bobbin 6 ".....#.-" "....#.#." ".######." "#++++++#" ".#----#." ".#++++#." "#++++++#" ".######.")
    (heart-half 7 ".##.##.." "#++#..#." "#--#..#." "#+++..#." ".#++.#.." "..#+#..." "...#...." "........")
    (heart-none 7 ".##.##.." "#..#..#." "#.....#." "#.....#." ".#...#.." "..#.#..." "...#...." "........")
    (i-key 6 ".###...." "#+++#..." "#+#+####" "#+++++++" "#+#+####" "#+++#+#." ".###.#.." "........")
    (i-bell 6 "...##..." "..#++#.." ".#+-++#." ".#+-++#." ".#++++#." "#++++++#" "########" "...##...")
    (zed 6 "######.." "#----#.." "###-#..." ".#-#...." "#-###..." "#----#.." "######.." "........")
    (note 7 "...####." "...#++#." "...####." "...#..#." ".###.##." "#++#+#.." "#++###.." ".##.....")))
(defun shape-number (name) (or (position name *shapes* :key #'car :test #'same) (error "There is no shape ~S" name)))
(dolist (s *shapes*) (unless (and (member (length s) '(10 18)) (every (lambda (r) (= (length r) 8)) (cddr s))) (error "The shape ~S isn't 8 by 8" (car s))))
(defconst +shapes+ 160)                         ; the tile of the first
(when (> (length *shapes*) 48) (error "Too many shapes"))
(defgbmacro shape (name) (+ 160 (* 2 (shape-number name))))
(defdata shape-palette u8 (mapcar #'second *shapes*) :near t)
(asset 'shapes (loop for s in *shapes*
                     append (loop for i below 16 for row = (or (nth i (cddr s)) "........")
                                  append (let ((low 0) (high 0)) (loop for ch across row do (let ((n (position ch ".-+#"))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1))))) (list low high)))))
(defdata creature-data (array u8 +creatures+ 8)
  (loop for (nil nil move hp speed hurt shot often palette flies) in *creatures* append (list move hp speed hurt (if (eql shot 0) 255 (+ 160 (* 2 (shape-number shot)))) often palette flies)))
(defdata boss-data (array u8 +bosses+ 7) (loop for (nil (hp move hurt shot often how) minion) in *bosses* append (list hp move hurt (+ 160 (* 2 (shape-number shot))) often how (creature minion))))

(defun thing-sheet ()
  (let* ((w 400) (h 130) (sheet (make-array (* w h) :initial-element #x90B090)))
    (flet ((put (c cw ch x0 y0 colors) (dotimes (y ch) (dotimes (x cw) (let ((q (aref c (+ x (* cw y))))) (when q (setf (aref sheet (+ x0 x (* w (+ y0 y)))) (if (symbolp q) (nth (position q '(l m k)) colors) q))))))))
      (loop for i in *items* for n from 0 do (put (item-canvas i) 16 16 (+ 2 (* 20 (mod n 20))) (* 18 (floor n 20)) (cdr (nth (second i) *item-palettes*))))
      (loop for c in *creatures* for n from 0 do (dotimes (f 2) (put (creature-canvas c f) 16 16 (+ (* 18 f) (* 40 (mod n 10))) (+ 38 (* 18 (floor n 10))) (cdr (nth (ninth c) *monster-palettes*)))))
      (loop for b in *bosses* for n from 0 do (put (boss-canvas b) 32 32 (* n 36) 76 nil))
      (loop for s in *shapes* for n from 0 do (loop for row in (cddr s) for y from 0 do (loop for ch across row for x from 0 do (let ((q (position ch "-+#"))) (when q (setf (aref sheet (+ (* 10 n) x (* w (+ 112 y)))) (nth q (if (= (second s) 6) '(#xF8F8F8 #xF0B030 #x181020) '(#xF8D0E0 #xE84878 #x181020))))))))))
    (setq *canvas* sheet *wide* w *high* h)))
