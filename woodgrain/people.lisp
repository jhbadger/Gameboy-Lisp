;;;; people.lisp -- both casts: faces of 40 by 40 for talking, heads of 16 by 16, and whole figures seen from the side, which are put together from
;;;; limbs, so that one line makes one more position.
;;;;
;;;; Kana, Mika, Ren, Aya, Kenji, Yui, Natsuki, Kiki and Old Pon are from Hand-Me-Downs, the others from Snow Depth at Twinbrook, with Tamsin and
;;;; Tim's triplets.  The pen for faces comes from Capsule Depths and its sisters, the heads and the narrow letters from Pins & Kneads.

(in-package :gb-user)

(defparameter *ink* #x181020)
(defun shade (c by) (flet ((part (n) (min 255 (floor (* by (logand (ash c (- n)) 255)))))) (logior (ash (part 16) 16) (ash (part 8) 8) (part 0))))

;;; ---- faces ------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *faces* nil)                      ; ((name mood) . canvas)
(defparameter *hair-behind*
  '((long  (6 40 5 22 8 10 20 4 32 10 35 22 34 40))
    (wavy  (5 38 3 30 7 22 7 12 20 4 33 12 33 22 37 30 35 38))
    (bob   (6 30 6 14 12 6 28 6 34 14 34 30 28 31 12 31))
    (tail  (28 8 36 5 39 14 37 26 33 28 33 14))
    (bun   (21 6 24 0 32 0 34 5 30 10))
    (big   (5 24 3 14 10 4 30 4 37 14 35 24))))
(defparameter *hair-front*
  ;; the cap of hair and its fringe
  '((long  (9 25 8 13 13 6 20 4 27 6 32 13 31 25 29 17 26 13 24 16 21 12 18 16 15 13 11 17))
    (short (9 18 8 11 14 4 27 4 32 10 31 18 29 13 21 12 17 17 15 12 11 15))
    (spiky (8 19 6 13 9 12 7 7 12 8 13 3 18 6 21 1 24 6 29 3 29 8 34 8 31 13 33 19 30 16 27 12 25 16 22 12 18 16 15 12 11 17))
    (bob   (8 26 8 12 14 5 26 5 32 12 32 26 30 16 30 14 10 14 10 16))
    (part  (8 27 8 12 14 5 21 5 27 5 32 12 32 27 30 18 23 7 18 13 11 18))
    (tail  (9 21 8 12 13 6 20 4 27 6 32 12 31 21 29 16 26 13 23 17 20 13 17 17 14 13 11 16))
    (neat  (9 17 9 10 15 5 26 5 31 10 31 17 29 12 24 9 13 11 11 13))
    (bald  (9 17 9 14 11 12 11 17))
    (none  (9 9 9 9 9 9))))
(defun shape (c points &optional (grow 0))
  (if (= grow 0)
      (apply #'poly c points)
      (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1)) do (apply #'poly c (loop for (x y) on points by #'cddr append (list (+ x dx) (+ y dy)))))))
(defun face (&key (back #xF8D8E0) (skin #xF8D0A8) (shadow #xD89878) (hair #x584048) (gleam #x907080) (eyes #x704838) (cloth #x4870C0) (trim #xF8F8F8)
                  (front 'short) behind (mood 'calm) (lips *ink*) round specs beard old extra (shoulders 0))
  (new-canvas 40 40 back)
  (when (member mood '(glad) :test #'same) (loop for (x y) in '((4 5) (35 9) (3 24) (37 31)) do (box #xFFFFFF x y 1 3) (box #xFFFFFF (- x 1) (+ y 1) 3 1)))
  (when behind (let ((p (cadr (assoc behind *hair-behind* :test #'same)))) (shape *ink* p 1) (shape hair p)))
  ;; shoulders and neck
  (shape *ink* (list (- 3 shoulders) 40 (- 7 shoulders) 34 15 31 25 31 (+ 33 shoulders) 34 (+ 37 shoulders) 40) 1)
  (poly cloth (- 3 shoulders) 40 (- 7 shoulders) 34 15 31 25 31 (+ 33 shoulders) 34 (+ 37 shoulders) 40)
  (box shadow 17 28 7 5) (poly trim 13 31 20 38 28 31 28 34 20 40 12 34)
  ;; the head
  (let ((w (if round 11.5 10.4)))
    (oval *ink* 20 18 (+ w 0.9) 13) (oval skin 20 18 w 12)
    (unless round (poly skin 11 22 29 22 21 31 19 31)))
  (oval skin 9 20 1.6 2.4) (oval skin 31 20 1.6 2.4)
  ;; eyes and brows
  (loop for x in '(12 23) for brow in '(1 -1)
        do (if (or (same mood 'laugh) (same mood 'smug) (and old (not (member mood '(stern shock) :test #'same))))
               (path *ink* 1 x 21 (+ x 2) 19 (+ x 4) 21)
               (progn (box #xFFFFFF x 18 5 5) (box eyes (+ x 1) 18 3 5) (box *ink* (+ x 2) 19 1 3) (box #xFFFFFF (+ x 1) 18 1 2) (box *ink* x 17 5 1)
                      (when (same mood 'sad) (box skin x 17 5 1) (box *ink* x 18 5 1))))
           (case (position mood '(stern sad) :test #'same)
             (0 (if (= brow 1) (line hair 12 14 16 16) (line hair 27 14 23 16)))
             (1 (if (= brow 1) (line hair 12 15 16 13) (line hair 27 15 23 13)))
             (t (box hair x 14 4 1))))
  (loop for x in '(11 26) do (box #xF0A0A0 x 24 3 1))
  (box shadow 19 23 2 1)
  (case (position mood '(calm glad laugh sad stern smug shock) :test #'same)
    (0 (path lips 1 18 26 20 27 22 26))
    ((1 2) (poly *ink* 16 25 24 25 22 29 18 29) (box #xE87078 18 27 5 2) (box #xFFFFFF 18 25 5 1))
    (3 (path lips 1 18 27 20 26 22 27))
    (4 (box lips 17 27 6 1))
    (5 (path lips 1 17 26 20 28 24 25))
    (t (oval *ink* 20 27 3 3.4) (oval #xE87078 20 28 1.6 1.6)))
  (when beard (poly *ink* 9 22 13 25 27 25 31 22 29 33 20 38 11 33) (poly beard 10 23 13 26 27 26 30 23 28 32 20 37 12 32) (box *ink* 17 28 6 1))
  ;; hair in front
  (unless (same front 'none)
    (let ((p (cadr (assoc front *hair-front* :test #'same)))) (shape *ink* p 1) (shape hair p))
    (unless (same front 'bald) (line gleam 13 9 18 7) (line gleam 22 7 26 8)))
  (when specs
    (loop for x in '(10 22)
          do (if (same specs 'round) (loop for (dx dy w h) in '((2 0 4 1) (2 7 4 1) (0 2 1 4) (7 2 1 4) (1 1 1 1) (6 1 1 1) (1 6 1 1) (6 6 1 1)) do (box *ink* (+ x dx) (+ 16 dy) w h))
                 (rim *ink* x 17 8 7)))
    (box *ink* 18 19 4 1))
  (when extra (funcall extra))
  *canvas*)
(defmacro defface (name moods &rest arguments)
  `(dolist (m ',moods) (setq *faces* (append *faces* (list (cons (list ',name m) (face :mood m ,@arguments)))))))
(defun cat-ears (left right &optional (inside #xF0A0A0))
  (loop for (x c) in (list (list 8 left) (list 32 right)) for s in '(1 -1)
        do (poly *ink* (- x (* 3 s)) 13 (- x (* 2 s)) 0 (+ x (* 8 s)) 7) (poly c (- x (* 2 s)) 12 (- x (* 1 s)) 2 (+ x (* 6 s)) 7) (poly inside (- x (* 0 s)) 10 (- x (* 0 s)) 5 (+ x (* 3 s)) 8)))
(defun draw-pon ()
  (new-canvas 40 40 #x7888B0)
  (loop for (x y) in '((3 3) (34 6) (6 22) (37 24) (2 36)) do (line #xB0C0E0 x y (- x 1) (+ y 4)))
  (shape *ink* '(6 40 9 32 31 32 34 40) 1) (poly #x986840 6 40 9 32 31 32 34 40) (oval #xF0E0B8 20 41 9 7)
  (loop for x in '(9 31) do (oval *ink* x 15 4.6) (oval #x986840 x 15 3.6))
  (oval *ink* 20 23 13.6 11.6) (oval #xB88050 20 23 12.6 10.6) (oval #xF0E0B8 20 27 8 6)
  (loop for x in '(14 26) do (oval #x503020 x 22 4.6 3.6) (oval #xFFFFFF x 22 2 2) (box *ink* x 21 2 3))
  (oval *ink* 20 26 2 1.4) (path *ink* 1 15 29 18 31 20 29 22 31 25 29)
  (oval *ink* 20 13 17 3.8) (oval #xE8C868 20 13 16 2.8) (poly *ink* 10 12 13 2 27 2 30 12) (poly #xE8C868 11 12 14 3 26 3 29 12) (box #xC03848 11 10 18 2)
  *canvas*)

(defface kana (calm glad sad shock) :front 'long :behind 'long :hair #x704830 :gleam #xA87858 :cloth #xF898B0 :eyes #x805030
  :extra (lambda () (poly *ink* 27 8 36 2 37 12) (poly #xF05878 28 8 35 4 36 11) (poly *ink* 27 8 24 3 21 9) (poly #xF05878 26 8 24 5 22 8) (box #xFFFFFF 26 7 2 2)))
(defface mika (calm laugh sad) :back #xF8E8C0 :front 'long :behind 'bun :hair #x704830 :gleam #xB88058 :cloth #xF8F0F0 :trim #xF898B0
  :extra (lambda () (loop for (x y) in '((9 37) (30 36) (33 39)) do (box #xF898B0 (- x 1) y 3 1) (box #xF898B0 x (- y 1) 1 3))))
(defface ren (calm glad sad) :back #xC8E0F8 :front 'short :hair #x302838 :gleam #x606080 :skin #xE8B088 :shadow #xB87858 :cloth #xF8F8F8 :trim #x3068C0 :eyes #x503828
  :extra (lambda () (poly #xF8F8F8 9 12 31 11 31 14 9 15) (line *ink* 9 11 31 10)))
(defface aya (calm glad sad smug) :back #xF8C8C8 :front 'part :behind 'wavy :hair #xF0C860 :gleam #xF8F0B0 :cloth #x282030 :trim #xC82848 :eyes #x4078B0 :lips #xD02040
  :extra (lambda () (loop for (x y) in '((13 25) (15 24) (25 24) (27 25)) do (ink-dot x y #xD89878))))
(defface kenji (calm glad sad shock) :back #xD8F0D0 :front 'spiky :hair #x302838 :gleam #x606080 :cloth #x708040 :trim #x485828 :eyes #x503828 :specs 'square)
(defface yui (calm glad sad) :back #xE0D8F8 :front 'bob :behind 'bob :hair #x302840 :gleam #x7068A0 :cloth #xB0A8B8 :trim #xF8F8F8 :eyes #x5058A0 :specs 'round)
(defface natsuki (calm glad sad) :back #xC8F0F0 :front 'tail :behind 'tail :hair #xD85030 :gleam #xF89858 :skin #xF0C098 :cloth #xF8F8F8 :trim #xE84838 :eyes #x308050
  :extra (lambda () (line *ink* 9 11 31 11) (loop for x in '(15 25) do (oval *ink* x 10 4 3) (oval #x90E0F0 x 10 3 2) (ink-dot (- x 1) 9 #xFFFFFF))))
(defface kiki (laugh calm) :back #xF8F0A0 :front 'long :behind 'big :hair #xF088C0 :gleam #xF8D0E8 :cloth #x70C8E8
  :extra (lambda () (loop for x in '(9 31) do (box #xF8D020 (- x 1) 25 3 3) (box #xF8D020 x 24 1 5))))
(setq *faces* (append *faces* (list (cons '(pon calm) (draw-pon)))))
(defface tamsin (calm glad sad stern) :back #xF8E0C0 :front 'long :behind 'long :hair #x383040 :gleam #x685870 :cloth #x3868C0 :trim #xF8F8F8 :eyes #x309060
  :extra (lambda () (cat-ears #xD87030 #x383040) (poly #xD87030 8 14 13 7 15 9 11 17 10 30 7 32) (poly #xF8F8F8 19 5 24 6 23 14 20 11)))
(defface tim (calm glad sad) :back #xC8D8F0 :front 'short :hair #x805838 :gleam #xB88858 :cloth #x4878C8 :trim #xF8F8F8 :eyes #x486890
  :extra (lambda () (path #x305898 1 9 36 14 33) (path #x305898 1 31 36 26 33)))
(defface kerensa (calm glad sad) :back #xC8F0E0 :front 'spiky :behind 'bob :hair #xD04828 :gleam #xF89058 :cloth #xF0C030 :trim #xF8F0B0 :eyes #x309060
  :extra (lambda () (cat-ears #xD04828 #xD04828) (loop for x in '(8 32) do (oval #xF8D850 x 27 2.4) (oval #xC8F0E0 x 27 1))))
(defface pell (calm glad sad) :back #xE8D8F8 :front 'part :behind 'bun :hair #xA8A0B0 :gleam #xE0D8E8 :cloth #xA888D8 :trim #xF8F8F8 :old t :round t
  :extra (lambda () (cat-ears #xA8A0B0 #x787080)))
(defface sartori (stern glad sad) :back #xD0E8E8 :front 'neat :behind 'bob :hair #x707080 :gleam #xB8B8C8 :skin #xF0C8A0 :cloth #xF8F8F8 :trim #x386070 :eyes #x503828 :specs 'square
  :extra (lambda () (path #xC04048 1 13 34 16 39) (path #xC04048 1 27 34 24 39)))
(defface fergus (calm laugh sad) :back #xF0E0B8 :front 'short :hair #x483028 :gleam #x806048 :skin #xD09868 :shadow #xA06840 :cloth #xE88030 :trim #x386040 :beard #x483028 :round t :shoulders 3)
(defface dale (calm glad sad) :back #xD0E8C8 :front 'short :hair #xD85028 :gleam #xF89058 :cloth #x3878D0 :eyes #x486890 :round t :shoulders -5
  :extra (lambda () (loop for (x y) in '((13 24) (15 23) (25 23) (27 24)) do (ink-dot x y #xD89878))))
(defface bea (calm glad sad) :back #xE0D8F0 :front 'bob :behind 'bob :hair #x383040 :gleam #x686078 :cloth #xF8F8F8 :eyes #x309060 :round t :shoulders -5
  :extra (lambda () (cat-ears #x383040 #x383040)))
(defface morwenna (calm glad sad smug) :back #xF8E0C0 :front 'long :behind 'long :hair #x483848 :gleam #x706080 :cloth #xE07030 :eyes #x309060 :round t :shoulders -5
  :extra (lambda () (cat-ears #x383040 #xD87030) (poly #xD87030 32 14 27 7 25 9 29 17 30 30 33 32) (poly #xF8F8F8 21 5 16 6 17 14 20 11)))

(defun face-canvas (name mood)
  (cdr (or (assoc (list name mood) *faces* :test (lambda (a b) (and (same (first a) (first b)) (same (second a) (second b)))))
           (find-if (lambda (f) (same (caar f) name)) *faces*) (error "~S has no face" name))))
(defun face-number (name &optional mood)
  (or (position-if (lambda (f) (and (same (caar f) name) (or (null mood) (same (cadar f) mood)))) *faces*) (error "~S has no face ~S" name mood)))
(defun face-asset (key canvas size)
  "The tiles, as many numbers of palettes, and 16 bytes of colors."
  (setq *canvas* canvas *wide* size *high* size)
  (let* ((palettes (some-palettes (picture-heaps size size) 2)) (which nil)
         (tiles (loop for y from 0 below size by 8
                      append (loop for x from 0 below size by 8 append (let ((p (best-palette (tile-heap x y) palettes))) (push (+ p 6) which) (tile-bytes x y (nth p palettes)))))))
    (asset key (append tiles (nreverse which) (palette-bytes palettes)))))
(loop for (key . canvas) in *faces* do (face-asset (cons 'face key) canvas 40))

;;; ---- letters of three by five, for pictures ------------------------------------------------------------------------------------------------------------
(defparameter *small-letters*
  '((#\A "###" "#.#" "###" "#.#" "#.#") (#\B "##." "#.#" "##." "#.#" "##.") (#\C "###" "#.." "#.." "#.." "###") (#\D "##." "#.#" "#.#" "#.#" "##.") (#\E "###" "#.." "##." "#.." "###") (#\F "###" "#.." "##." "#.." "#..")
    (#\G "###" "#.." "#.#" "#.#" "###") (#\H "#.#" "#.#" "###" "#.#" "#.#") (#\I "###" ".#." ".#." ".#." "###") (#\J "..#" "..#" "..#" "#.#" "###") (#\K "#.#" "#.#" "##." "#.#" "#.#") (#\L "#.." "#.." "#.." "#.." "###") (#\M "#.#" "###" "###" "#.#" "#.#")
    (#\N "##." "#.#" "#.#" "#.#" "#.#") (#\O "###" "#.#" "#.#" "#.#" "###") (#\P "###" "#.#" "###" "#.." "#..") (#\Q "###" "#.#" "#.#" "###" "..#") (#\R "##." "#.#" "##." "#.#" "#.#") (#\S "###" "#.." "###" "..#" "###") (#\T "###" ".#." ".#." ".#." ".#.")
    (#\U "#.#" "#.#" "#.#" "#.#" "###") (#\V "#.#" "#.#" "#.#" "#.#" ".#.") (#\W "#.#" "#.#" "###" "###" "#.#") (#\X "#.#" "#.#" ".#." "#.#" "#.#") (#\Y "#.#" "#.#" ".#." ".#." ".#.") (#\Z "###" "..#" ".#." "#.." "###")
    (#\0 "###" "#.#" "#.#" "#.#" "###") (#\1 ".#." "##." ".#." ".#." "###") (#\2 "###" "..#" "###" "#.." "###") (#\3 "###" "..#" ".##" "..#" "###") (#\4 "#.#" "#.#" "###" "..#" "..#") (#\5 "###" "#.." "###" "..#" "###")
    (#\6 "###" "#.." "###" "#.#" "###") (#\7 "###" "..#" ".#." ".#." ".#.") (#\8 "###" "#.#" "###" "#.#" "###") (#\9 "###" "#.#" "###" "..#" "###")
    (#\' ".#." ".#." "..." "..." "...") (#\- "..." "..." "###" "..." "...") (#\: "..." ".#." "..." ".#." "...") (#\. "..." "..." "..." "..." ".#.") (#\, "..." "..." "..." ".#." "#..") (#\+ "..." ".#." "###" ".#." "...") (#\? "##." "..#" ".#." "..." ".#.") (#\! ".#." ".#." ".#." "..." ".#.")
    (#\< "..#" ".#." "#.." ".#." "..#") (#\> "#.." ".#." "..#" ".#." "#..") (#\/ "..#" "..#" ".#." "#.." "#..") (#\= "..." "###" "..." "###" "...") (#\* "#.#" ".#." "###" ".#." "#.#") (#\& ".#." "#.#" ".#." "#.#" ".##") (#\Space "..." "..." "..." "..." "...")))
(defun small-rows (ch) (cdr (or (assoc ch *small-letters*) (error "No small ~S" ch))))
(defun small-width (text &optional (k 1)) (* k (1- (* 4 (length text)))))
(defun small-word (c text x y &optional (k 1) (j k))
  (loop for ch across text for rows = (small-rows ch)
        do (loop for row in rows for r from 0 do (loop for p across row for i from 0 do (when (char= p #\#) (box c (+ x (* k i)) (+ y (* j r)) k j))))
           (incf x (* k 4))))
(defun middle-word (c text middle y &optional (k 1) (j k)) (small-word c text (- middle (floor (small-width text k) 2)) y k j))
(defun rimmed-word (c rim text x y &optional (k 1) (j k)) (loop for (dx dy) in '((-1 0) (1 0) (0 -1) (0 1) (1 1)) do (small-word rim text (+ x dx) (+ y dy) k j)) (small-word c text x y k j))
(defun put-face-at (name mood x y)
  "A face without what is behind it."
  (let* ((it (face-canvas name mood)) (back (aref it 0)) (seen (make-hash-table)) (stack nil))
    (dotimes (i 40) (dolist (p (list i (* 40 i) (+ 39 (* 40 i)))) (push p stack)))
    (loop while stack do (let ((p (pop stack))) (when (and (<= 0 p) (< p 1600) (not (gethash p seen)) (member (aref it p) (list back #xFFFFFF))) (setf (gethash p seen) t) (unless (= (mod p 40) 0) (push (1- p) stack)) (unless (= (mod p 40) 39) (push (1+ p) stack)) (push (- p 40) stack) (push (+ p 40) stack))))
    (dotimes (j 40) (dotimes (i 40) (let ((p (+ i (* 40 j)))) (unless (gethash p seen) (ink-dot (+ x i) (+ y j) (aref it p))))))))
;;; ---- the friends, as they stand on a table ---------------------------------------------------------------------------------------------------------------
;;; name, label, hits it takes, what happens then (their number is what play.lisp goes by), words for the bin, hair, skin, how the head looks

(defparameter *friends*
  '((kana     "KANA"     3 "CHANGES" "TIMES+1"  #x885038 #xF8D0A8 long   bow)
    (mika     "MIKA"     6 "ONE MORE" "BALL!"   #x885038 #xF8D0A8 bun)
    (ren      "REN"      4 "BALL"    "SAVER"    #x4060A8 #xE8B088 short)
    (aya      "AYA"      4 "BUMPERS" "PAY X3"   #xE8B030 #xF8D0A8 long)
    (kenji    "KENJI"    5 "CHEATS:" "ALL LIT"  #x507838 #xF8D0A8 spiky  specs)
    (yui      "YUI"      3 "DREAMS:" "FLOATING" #x7058A8 #xF8D0A8 bob    specs)
    (natsuki  "NATSUKI"  1 "FASTER"  "BALL"     #xE05830 #xF0C098 tail)
    (kiki     "KIKI"     1 "MORE FOR" "EACH HIT" #xF070B8 #xF8D0A8 big)
    (pon      "OLD PON"  3 "OPENS A" "CAPSULE"  #x986840 #xF0E0B8 pon)
    (tamsin   "TAMSIN"   8 "8 LAYERS" "=1 BALL" #xD87030 #xF8D0A8 long   ears calico)
    (tim      "TIM"      1 "MEASURES" "SPEED"   #x906038 #xF8D0A8 short)
    (kerensa  "KERENSA"  4 "SINGS:"  "ALL PAYS" #xD84828 #xF8D8B8 spiky  ears)
    (pell     "MRS PELL" 2 "HUSH!"   "SLOWER"   #x9890A8 #xF8D8C0 bun    ears)
    (sartori  "SARTORI"  5 "SECOND"  "WIND"     #x707888 #xF0C8A0 short  specs)
    (fergus   "FERGUS"   1 "THROWS"  "IT UP"    #x684030 #xD89868 beard)
    (dale     "DALE"     2 "NOTES"   "BONUS"    #xE05828 #xF8D8B8 short)
    (bea      "BEA"      1 "HIDES"   "5000"     #x584868 #xF8D8B8 bob    ears)
    (morwenna "MORWENNA" 3 "SWAPS"   "BUTTONS"  #xD87030 #xF8D8B8 long   ears calico-2)))
(defun friend (name) (or (position name *friends* :key #'car :test #'same) (error "~S is nobody's friend" name)))

(defun bobble (name hit)
  "A head of 16 by 16 in ink, skin and hair."
  (destructuring-bind (hair skin cut &rest has) (nthcdr 5 (nth (friend name) *friends*))
    (new-canvas 16 16)
    (flet ((h (cx cy rx ry) (oval hair cx cy rx ry)) (has (x) (member x has :test #'same)))
      (if (same cut 'pon)
          (progn (oval hair 7.5 11 6 4.4) (oval skin 7.5 12 4 2.6) (box skin 0 6 16 2) (box skin 4 2 8 4) (box *ink* 4 5 8 1))
          (progn
            (case (position cut '(bun big tail long) :test #'same)
              (0 (h 7.5 2 3 2)) (1 (h 2.5 11 2.6 4) (h 12.5 11 2.6 4)) (2 (h 13 9 2 4.6)) (3 (box hair 1 7 14 8)))
            (when (same cut 'spiky) (loop for x in '(1 4 7 10) do (poly hair x 6 (+ x 2.5) 0 (+ x 5) 6)))
            (when (has 'ears) (poly hair 1 7 2 0 7 3) (poly (cond ((has 'calico) *ink*) (t hair)) 14 7 13 0 8 3))
            (h 7.5 7.6 6.6 (if (same cut 'bun) 5.6 6.4))
            (when (same cut 'bob) (box hair 1 7 14 6))
            (oval skin 7.5 10 4.8 4.4)
            (box hair 4 5 8 2) (when (member cut '(long bob big) :test #'same) (box hair 3 6 2 3) (box hair 11 6 2 3))
            (when (same cut 'beard) (poly hair 2 11 13 11 11 15 4 15) (box skin 6 11 4 1))
            (when (has 'calico) (box *ink* 9 2 4 4) (box *ink* 12 6 2 8)) (when (has 'calico-2) (poly *ink* 1 7 2 0 7 3) (box *ink* 3 2 4 4) (box *ink* 1 6 2 8))
            (when (has 'bow) (box skin 9 1 2 2) (box skin 12 1 2 2) (box skin 11 2 1 1)))))
    (if hit
        (progn (box *ink* 4 9 3 1) (box *ink* 9 9 3 1) (oval *ink* 7.5 12.4 1.6 1.4))
        (progn (box *ink* 5 9 1 3) (box *ink* 10 9 1 3) (box *ink* 7 13 2 1) (when (member 'specs has :test #'same) (rim *ink* 3 8 4 4) (rim *ink* 9 8 4 4) (box *ink* 7 9 2 1))))
    ;; an outline inside the 16 by 16
    (let ((old (copy-seq *canvas*)))
      (dotimes (y 16) (dotimes (x 16) (when (and (aref old (+ x (* 16 y))) (or (= x 0) (= x 15) (= y 15) (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1)) thereis (let ((i (+ x dx)) (j (+ y dy))) (and (< -1 i 16) (< -1 j 16) (null (aref old (+ i (* 16 j)))))))) (ink-dot x y *ink*)))))
    *canvas*)))

;;; ---- whole figures from the side, looking right --------------------------------------------------------------------------------------------------------------

(defparameter *red* #xE03850) (defparameter *gold* #xF8C830) (defparameter *blue* #x3878D8) (defparameter *w* #xF8F8F8) (defparameter *cream* #xF8F0D8)
(defparameter *people*
  ;; hair, skin, what one wears above and below, how the hair is cut, and more
  '((kana     #x885038 #xF8D0A8 #xF07898 #x5878C8 long)
    (ren      #x4060A8 #xE8B088 #xF8F8F8 #x3868B8 short band)
    (natsuki  #xE86030 #xF0C098 #xF8F8F8 #xE04040 tail band)
    (aya      #xF0C048 #xF8D0A8 #xD02848 #x302838 long)
    (mika     #x905838 #xF8D0A8 #xF8A8C0 #xF8F0F0 bun)
    (kenji    #x584870 #xF8D0A8 #x78A840 #x405088 spiky specs)
    (tamsin   #xD87030 #xF8D0A8 #x3868C0 #xF8F8F8 long ears)
    (tim      #x906038 #xF8D0A8 #x4888D8 #x685848 short)
    (kerensa  #xE05028 #xF8D8B8 #xF0C030 #x308868 spiky ears)
    (fergus   #x684030 #xD89868 #xE88030 #x386848 short beard)
    (dale     #xE85828 #xF8D8B8 #x3878D0 #x685848 short)
    (bea      #x504060 #xF8D8B8 #xF8F8F8 #x8868B8 bob ears)
    (morwenna #xD87030 #xF8D8B8 #xE8A030 #x584878 long ears)))
(defun person-of (who) (or (cdr (assoc who *people* :test #'same)) (error "~S is nobody" who)))
(defun limb (c x0 y0 x1 y1 w) (line *ink* (1- x0) (1- y0) (1- x1) (1- y1) (+ w 2)) (line c x0 y0 x1 y1 w))
(defun side-head (who x y &optional (r 5.5) (look 'front))
  "The middle at X, Y.  LOOK is FRONT, or BACK for somebody who climbs."
  (destructuring-bind (hair skin nil nil cut &rest more) (person-of who)
    (flet ((has (m) (member m more :test #'same)) (is (&rest c) (member cut c :test #'same)))
      (when (is 'long) (poly hair (- x r) (- y 2) (- x r 1) (+ y r 2) (- x 1) (+ y r 2) x y))
      (when (is 'tail) (poly hair (- x r -1) (- y 4) (- x r 4) (- y 3) (- x r 5) (+ y 4) (- x r 2) (+ y 2) (- x r -1) y))
      (when (is 'bun) (oval hair (- x 3) (- y r) 2.6))
      (when (is 'bob) (box hair (round (- x r)) (round y) 6 6))
      (oval hair x y r)
      (when (is 'spiky) (loop for (dx dy) in '((-6 -3) (-3 -7) (1 -8) (5 -6)) do (poly hair (+ x dx) (+ y dy) (+ x (* 0.2 dx) -3) (- y 1) (+ x (* 0.2 dx) 3) (- y 2))))
      (when (has 'ears) (poly hair (- x 4) (- y 3) (- x 4) (- y r 4) (+ x 1) (- y r -1)) (poly hair (+ x 1) (- y r -1) (+ x 4) (- y r 3) (+ x 5) (- y 2)))
      (unless (same look 'back)
        (oval skin (+ x 1.4) (+ y 1.8) (- r 1.9) (- r 2))
        (box hair (round (- x 2)) (round (- y 2)) (round (+ r 1)) 2)
        (box *ink* (round (+ x 3)) (round y) 1 3) (ink-dot (round x) (round y) *ink*) (ink-dot (round x) (round (+ y 1)) *ink*)
        (when (has 'specs) (rim *ink* (round (+ x 2)) (round (- y 1)) 4 4) (box *ink* (round (- x 2)) (round y) 4 1))
        (when (has 'beard) (poly hair (- x 3) (+ y 2) (+ x 5) (+ y 3) (+ x 3) (+ y r 2) (- x 2) (+ y r 1))))
      (when (has 'band) (line *w* (round (- x r -1)) (round (- y 2)) (round (+ x r -1)) (round (- y 3))))
      (when (has 'bow) (box *red* (round (- x 4)) (round (- y r 1)) 3 3) (box *red* (round x) (round (- y r 1)) 3 3) (box *w* (round (- x 1)) (round (- y r)) 1 1)))))
(defun person (who x y &key (arms '((2 5) (-2 5))) (legs '((-2 6) (2 6))) (body 6) (w 2) (r 5.5) (look 'front) (lean 0) (head-down 0) shoes sleeves)
  "The hips are at X, Y.  ARMS and LEGS say where hands and feet are from shoulder and hip, the far one first."
  (destructuring-bind (nil skin cloth trousers &rest nil) (person-of who)
    (let ((sx (+ x lean)) (sy (- y body)) (shoes (or shoes *ink*)))
      (flet ((arm (a) (when a (limb (if (or sleeves (= w 2)) cloth skin) sx (1+ sy) (+ sx (first a)) (+ sy 1 (second a)) w) (when (and sleeves (> w 2)) (box skin (+ sx (first a)) (+ sy 1 (second a)) w w))))
             (leg (l) (limb trousers (round x) y (+ x (first l)) (+ y (second l)) w) (box shoes (+ x (first l) -1) (+ y (second l)) (+ w 2) w)))
        (unless (same look 'back) (arm (first arms)))
        (leg (first legs)) (leg (second legs))
        (poly cloth (- sx w) sy (+ sx w 1) sy (+ x w 1) (+ y 1) (- x w) (+ y 1))
        (when (same look 'back) (arm (first arms)))
        (arm (second arms))
        (side-head who (+ sx 0.5 (* 0.3 lean)) (- (+ sy head-down) r -1) r look)
        (inked)))))
