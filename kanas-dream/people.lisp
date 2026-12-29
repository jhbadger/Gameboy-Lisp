;;;; people.lisp -- Kana and those she meets: 16 by 16 pixels each on the ground, and a face of 40 by 40.
;;;;
;;;; The heads, the bodies and the pen for faces come from Capsule Depths and its sisters.  Somebody on the ground has two layers of sprites
;;;; with three colors each: K ink, S skin, H hair, and T top, B bottom, W white.  What Kana wears is only a palette, so she can change.
;;;; Everybody here is grown up; Kana and her friends are nineteen.

(in-package :gb-user)

(defparameter *layer-a* '(nil k s h))
(defparameter *layer-b* '(nil t* b w))
(defun layer-bytes (x y layer)
  "The tile at X, Y, only what is in the colors of LAYER."
  (loop for j below 8
        append (let ((low 0) (high 0))
                 (dotimes (i 8)
                   (let* ((c (at (+ x i) (+ y j))) (n (if c (or (position c layer) 0) 0))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1)))))
                 (list low high))))

(defparameter *people*
  '((kana     long  "#684838" "#F8D0A8" "#F898B0" "#D04060" "#F8F8F8" skirt)
    (mika     bun   "#885038" "#F8D0A8" "#F8D8E0" "#D870A0" "#F8F8F8" skirt)
    (ren      band  "#302830" "#E8B088" "#F8F8F8" "#3068C0" "#F8F8F8" shorts)
    (kenji    spiky "#382830" "#F8D0A8" "#F8F8F8" "#485070" "#80C0A0" shorts)
    (yui      bob   "#383060" "#F8D8C0" "#9078C0" "#484068" "#F8F8F8" skirt)
    (natsuki  tail  "#D85030" "#F0C098" "#40B0B8" "#E84838" "#F8F8F8" shorts)
    (aya      long  "#E8B840" "#F8D8C0" "#403850" "#C82848" "#F8F8F8" skirt)
    (pon      pon   "#986840" "#E0B880" "#5868A0" "#484058" "#E8C868" skirt)))
(defun figure (name) (or (position name *people* :key #'car :test #'same) (error "Nobody is called ~S" name)))
(defun color-of (string) (parse-integer string :start 1 :radix 16))
(defdata people-colors (array u8 8 10) (loop for p in *people* append (flat (mapcar #'color-bytes (list (fourth p) (third p) (fifth p) (sixth p) (seventh p))))))

;;; ---- in town: 16 by 16, down, up and to the side, standing and walking ------------------------------------------------------------------------------
;;; Drawn by hand.  K ink, S skin, H hair, W white; E is an eye, and what hangs down.

(defparameter *town-heads*
  ;; ten rows: from in front, from behind, from the side (to the right)
  '((long  ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHSHHSSHHHK.." "..KHSSSSSSSSHK.." "..KHSKSSSSKSHK.." "..KHSKSSSSKSHK.." "..KHHSSSSSSHHK..")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK..")
           ("................" "....KKKKKKK....." "...KHHHHHHHK...." "..KHHHHHHHHHK..." "..KHHHHHHHHHK..." "..KHHHHHHHSSK..." "..KHHHHHSSSSK..." "..KHHHHSSSKSK..." "..KHHHHSSSKSK..." "..KHHHHSSSSK...."))
    (band  ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KWWWHHWWWWWK.." "..KHHHHHSSSHHK.." "...KSSHSSSSSK..." "...KSKSSSSKSK..." "...KSKSSSSKSK..." "....KSSSSSSK....")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KWWWWWWWWWWK.." "..KHHHHHHHHHHK.." "...KHHHHHHHHK..." "...KHHHHHHHHK..." "...KSHHHHHHSK..." "....KSSSSSSK....")
           ("................" "....KKKKKKK....." "...KHHHHHHHK...." "..KHHHHHHHHHK..." "..KWWWWWWWWWK..." "..KHHHHHHHSSK..." "..KHHHHSSSSSK..." "...KHHSSSSKSK..." "...KHHSSSSKSK..." "....KKSSSSSK...."))
    (spiky ("...K..K.KK..K..." "..KHKKHKHHKKHK.." "..KHHHHHHHHHHK.." ".KHHHHHHHHHHHHK." "..KHHHHHHHHHHK.." "..KHHSHHSHSHHK.." "...KSSSSSSSSK..." "...KSKSSSSKSK..." "...KSKSSSSKSK..." "....KSSSSSSK....")
           ("...K..K.KK..K..." "..KHKKHKHHKKHK.." "..KHHHHHHHHHHK.." ".KHHHHHHHHHHHHK." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "...KHHHHHHHHK..." "...KHHHHHHHHK..." "...KSHHHHHHSK..." "....KSSSSSSK....")
           ("...K..K.KK......" "..KHKKHKHHKK...." "..KHHHHHHHHHK..." ".KHHHHHHHHHHK..." "..KHHHHHHHHHK..." "..KHHHHHHSHSK..." "...KHHHSSSSSK..." "...KHHSSSSKSK..." "...KSHSSSSKSK..." "....KKSSSSSK...."))
    (bob   ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHSSSSSSSSHK.." "..KHSKSSSSKSHK.." "..KHSKSSSSKSHK.." "...KHSSSSSSHK...")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "...KHHHHHHHHK...")
           ("................" "....KKKKKKK....." "...KHHHHHHHK...." "..KHHHHHHHHHK..." "..KHHHHHHHHHK..." "..KHHHHHHHHHK..." "..KHHHHHSSSSK..." "..KHHHHSSSKSK..." "..KHHHHSSSKSK..." "...KHHHSSSSK...."))
    (tail  ("................" "....KKKKKKKKKK.." "...KHHHHHHHHHHK." "..KHWWHHWWHHHHHK" "..KHWWHHWWHHKHHK" "..KHHSHHSHHHKHHK" "...KSSSSSSSSKHHK" "...KSKSSSSKSKHK." "...KSKSSSSKSKK.." "....KSSSSSSK....")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHKKKKHHHK.." "..KHHKHHHHKHHK.." "...KHKHHHHKHK..." "...KHKHHHHKHK..." "...KSKHHHHKSK..." "....KKHHHHKK....")
           ("................" "....KKKKKKK....." ".KKKHHHHHHHK...." "KHHHHHHHHWWHK..." "KHHKHHHHHWWHK..." "KHHKHHHHHHHSK..." "KHHKHHHSSSSSK..." ".KHKHHSSSSKSK..." "..KKSHSSSSKSK..." "....KKSSSSSK...."))
    (bun   ("......KKKK......" ".....KHHHHK....." "....KKHHHHKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHSHHHHHHK.." "..KHSSSSSSSSHK.." "...KSKSSSSKSK..." "...KSKSSSSKSK..." "....KSSSSSSK....")
           ("......KKKK......" ".....KHHHHK....." "....KKHHHHKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "...KHHHHHHHHK..." "...KSHHHHHHSK..." "....KSSSSSSK....")
           ("....KKKK........" "...KHHHHK......." "...KHHHHKKK....." "...KHHHHHHHK...." "..KHHHHHHHHHK..." "..KHHHHHHHHSK..." "..KHHHHSSSSSK..." "...KHHSSSSKSK..." "...KSHSSSSKSK..." "....KKSSSSSK...."))
    (beard ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHSSHHSSHHK.." "..KHSSSSSSSSHK.." "..KHSKSSSSKSHK.." "..KHSKSSSSKSHK.." "..KHHHHHHHHHHK.." "...KHHHKKHHHK...")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KSHHHHHHHHSK.." "...KSSSSSSSSK...")
           ("................" "....KKKKKKK....." "...KHHHHHHHK...." "..KHHHHHHHHHK..." "..KHHHHHHHSSK..." "..KHHHHSSSSSK..." "..KHHHSSSSKSK..." "..KSHHSSSSKSK..." "..KHHHHHHHHHK..." "...KHHHHHHHK...."))
    (neat  ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHSSSSHHK.." "..KHSSSSSSSSHK.." "...KSSSSSSSSK..." "...KSKSSSSKSK..." "...KSKSSSSKSK..." "....KSSSSSSK....")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "...KHHHHHHHHK..." "...KSHHHHHHSK..." "...KSSSSSSSSK..." "....KSSSSSSK....")
           ("................" "....KKKKKKK....." "...KHHHHHHHK...." "..KHHHHHHHHHK..." "..KHHHHHHSSSK..." "..KHHHHSSSSSK..." "...KHHSSSSSSK..." "...KSHSSSSKSK..." "...KSSSSSSKSK..." "....KKSSSSSK...."))
    (cap   ("................" "....KKKKKKKK...." "...KHHHWWHHHK..." "..KHHHHWWHHHHK.." "..KHHHHHHHHHHK.." ".KKKKKKKKKKKKKK." "...KSSSSSSSSK..." "...KSKSSSSKSK..." "...KSKSSSSKSK..." "....KSSSSSSK....")
           ("................" "....KKKKKKKK...." "...KHHHHHHHHK..." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "...KSSSSSSSSK..." "...KSSSSSSSSK..." "...KSSSSSSSSK..." "....KSSSSSSK....")
           ("................" "....KKKKKKK....." "...KHHHHHHWK...." "..KHHHHHHHWWK..." "..KHHHHHHHHHK..." "..KKKKKKKKKKKKK." "...KSSSSSSSSK..." "...KSSSSSSKSK..." "...KSSSSSSKSK..." "....KKSSSSSK...."))
    (pon   ("......KKKK......" "....KWWWWWWK...." "....KWWWWWWK...." ".KKKKKKKKKKKKKK." "KWWWWWWWWWWWWWWK" ".KKKKKKKKKKKKKK." "..KSHHHSSHHHSK.." "..KSHKHSSHKHSK.." "..KSSHSKKSHSSK.." "...KSSSSSSSSK...")
           ("......KKKK......" "....KWWWWWWK...." "....KWWWWWWK...." ".KKKKKKKKKKKKKK." "KWWWWWWWWWWWWWWK" ".KKKKKKKKKKKKKK." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "..KHHHHHHHHHHK.." "...KHHHHHHHHK...")
           ("......KKKK......" "....KWWWWWWK...." "....KWWWWWWK...." ".KKKKKKKKKKKKKK." "KWWWWWWWWWWWWWWK" ".KKKKKKKKKKKKKK." "...KHHHSSHHSK..." "...KHHSSHKHSSK.." "...KHHSSSHSSKK.." "....KHHSSSSK...."))))
(defparameter *town-bodies*
  ;; six rows; standing, then walking
  '((skirt  (("...KTTTTTTTTK..." "..KSTTTTTTTTSK.." "..KSKTTTTTTKSK.." "...KBBBBBBBBK..." "....KSSKKSSK...." "....KWWKKWWK....")
             ("...KTTTTTTTTK..." "..KSTTTTTTTTSK.." "..KSKTTTTTTKSK.." "...KBBBBBBBBK..." "....KSSKKWWK...." "....KWWK.KK....."))
            (("....KTTTTTK....." "....KTTSTTK....." "....KTTSTTK....." "...KBBBBBBBK...." "....KKSSKK......" ".....KWWWK......")
             ("....KTTTTTK....." "....KTTSTTK....." "...KSTTTTTSK...." "...KBBBBBBBK...." "...KSSKKSSK....." "...KWWK.KWWK....")))
    (shorts (("...KTTTTTTTTK..." "..KSTTTTTTTTSK.." "..KSKTTTTTTKSK.." "....KBBBBBBK...." "....KBBKKBBK...." "....KWWKKWWK....")
             ("...KTTTTTTTTK..." "..KSTTTTTTTTSK.." "..KSKTTTTTTKSK.." "....KBBBBBBK...." "....KBBKKWWK...." "....KWWK.KK....."))
            (("....KTTTTTK....." "....KTTSTTK....." "....KTTSTTK....." "....KBBBBBK....." "....KKBBBK......" ".....KWWWK......")
             ("....KTTTTTK....." "....KTTSTTK....." "...KSTTTTTSK...." "....KBBBBBK....." "...KBBKKBBK....." "...KWWK.KWWK....")))))
(dolist (h *town-heads*)
  (dolist (rows (cdr h)) (unless (and (= (length rows) 10) (every (lambda (r) (= (length r) 16)) rows)) (error "A head ~S is not 16 by 10: ~S" (car h) (find-if (lambda (r) (/= (length r) 16)) rows)))))
(defparameter *town-colors* '(#\K k #\S s #\H h #\T t* #\B b #\W w))
(defun adorn (name side)
  "What makes somebody themselves: glasses, a bow."
  (flet ((st (x y &rest rows) (apply #'stamp x y *town-colors* rows)))
    (case (position name '(kenji yui kana) :test #'same)
      ((0 1) (case side (0 (st 4 6 "KKK..KKK") (st 4 7 "KSKKKKSK") (st 4 8 "KKK..KKK")) (2 (st 8 6 "KKK") (st 8 7 "KSK") (st 8 8 "KKK"))))
      (2 (case side (0 (st 9 0 "BB.BB" "BBBBB" "BB.BB")) (1 (st 2 0 "BB.BB" "BBBBB" "BB.BB")) (t (st 5 0 "BB.BB" "BBBBB" "BB.BB")))))))
(defun town-canvas (person cut side step)
  (new-canvas 16 16)
  (let ((head (cdr (assoc (second person) *town-heads* :test #'same))) (body (cdr (assoc cut *town-bodies* :test #'same))))
    (apply #'stamp 0 10 *town-colors* (nth step (if (= side 2) (second body) (first body))))
    (apply #'stamp 0 0 *town-colors* (nth side head))
    (when (and (same (second person) 'long) (= side 1)) (stamp 3 10 '(#\H h) "HHHHHHHHHH" ".HHHHHHHH." "..HHHHHH.."))
    (when (and (same (second person) 'long) (= side 2)) (stamp 3 10 '(#\H h #\K k) "HHHHK" "HHHK."))
    (adorn (first person) side))
  *canvas*)
(defun town-frame (canvas)
  (setq *canvas* canvas *wide* 16 *high* 16)
  (loop for layer in (list *layer-a* *layer-b*) append (loop for (x y) in '((0 0) (0 8) (8 0) (8 8)) append (layer-bytes x y layer))))
;; 128 bytes for each frame, 6 frames for each: down, up and to the right, standing and walking
(asset 'figures (loop for p in *people* append (town-frame (town-canvas p (eighth p) 0 0)) append (town-frame (town-canvas p (eighth p) 0 1))))
;; Kana has ten frames of 128 bytes: down, up and to the right, standing and walking; then with the needle, down, up, right; and arms up.
(defparameter *reach-bodies*
  '((0 "...KTTTTTTTTK..." "..KSTTTTTTTTK..." "..KKTTTTTTTTK..." "...KBBSSBBBBK..." "....KKSSKSSK...." "......KKKWWK....")
    (1 "...KTTTTTTTTSK.." "...KTTTTTTTTSK.." "...KTTTTTTTTKK.." "...KBBBBBBBBK..." "....KSSKKSSK...." "....KWWKKWWK....")
    (2 "....KTTTTTKKK..." "....KTTTSSSSSK.." "....KTTTTTKKK..." "...KBBBBBBBK...." "...KSSKKSSK....." "...KWWK.KWWK....")))
(defun reach-canvas (side)
  (let ((p (first *people*))) (town-canvas p 'skirt side 0) (apply #'stamp 0 10 *town-colors* (cdr (assoc side *reach-bodies*)))
    (when (= side 1) (stamp 3 10 '(#\H h) "HHHHHHHH" ".HHHHHH."))
    *canvas*))
(defun lift-canvas ()
  (town-canvas (first *people*) 'skirt 0 0)
  (stamp 0 3 *town-colors* ".KK..........KK." "KSSK........KSSK" "KSSK........KSSK" "KTTK........KTTK" "KTTK........KTTK" ".KTTK......KTTK." "..KTTK....KTTK..")
  (stamp 2 11 *town-colors* ".KTTTTTTTTK." ".KTTTTTTTTK.")
  (stamp 3 7 *town-colors* "HSKSSSSKSH" "HSKSSSSKSH")
  *canvas*)
(defun kana-frames () (append (loop for side below 3 append (loop for step below 2 collect (copy-seq (town-canvas (first *people*) 'skirt side step)))) (loop for side below 3 collect (copy-seq (reach-canvas side))) (list (copy-seq (lift-canvas)))))
(asset 'kana (loop for c in (kana-frames) append (town-frame c)))

(defun figure-sheet ()
  (let ((sheet (make-array (* 288 32) :initial-element #x90B090)))
    (flet ((paste (c p n row) (dotimes (y 16) (dotimes (x 16) (let ((q (aref c (+ x (* 16 y))))) (when q (setf (aref sheet (+ (* 18 n) x (* 288 (+ y (* 16 row))))) (if (eq q 'k) #x181020 (color-of (nth (+ 2 (position q '(h s t* b w))) p))))))))))
      (loop for c in (kana-frames) for n from 0 do (paste c (first *people*) n 0))
      (loop for p in *people* for n from 0 do (paste (town-canvas p (eighth p) 0 0) p n 1)))
    (setq *canvas* sheet *wide* 288 *high* 32)))

;;; ---- faces ----------------------------------------------------------------------------------------------------------------------------------------

(defparameter *faces* nil)                      ; ((name mood) . canvas)
(defparameter *ink* #x181020)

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
        do (if (or (same mood 'laugh) (and old (not (same mood 'stern))))
               (path *ink* 1 x 21 (+ x 2) 19 (+ x 4) 21)
               (progn (box #xFFFFFF x 18 5 5) (box eyes (+ x 1) 18 3 5) (box *ink* (+ x 2) 19 1 3) (box #xFFFFFF (+ x 1) 18 1 2) (box *ink* x 17 5 1)
                      (when (same mood 'sad) (box skin x 17 5 1) (box *ink* x 18 5 1))))
           (case (position mood '(stern sad) :test #'same)
             (0 (if (= brow 1) (line hair 12 14 16 16) (line hair 27 14 23 16)))
             (1 (if (= brow 1) (line hair 12 15 16 13) (line hair 27 15 23 13)))
             (t (box hair x 14 4 1))))
  (loop for x in '(11 26) do (box #xF0A0A0 x 24 3 1))
  (box shadow 19 23 2 1)
  (case (position mood '(calm glad laugh sad stern) :test #'same)
    (0 (path lips 1 18 26 20 27 22 26))
    ((1 2) (poly *ink* 16 25 24 25 22 29 18 29) (box #xE87078 18 27 5 2) (box #xFFFFFF 18 25 5 1))
    (3 (path lips 1 18 27 20 26 22 27))
    (t (box lips 17 27 6 1)))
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

(defface kana (calm glad) :front 'long :behind 'long :hair #x604048 :gleam #xA07880 :cloth #xF898B0 :eyes #x805030
  :extra (lambda () (poly *ink* 27 8 36 2 37 12) (poly #xF05878 28 8 35 4 36 11) (poly *ink* 27 8 24 3 21 9) (poly #xF05878 26 8 24 5 22 8) (box #xFFFFFF 26 7 2 2)))
(defface kenji (calm glad) :back #xD8F0D0 :front 'spiky :hair #x302838 :gleam #x606080 :cloth #x708040 :trim #x485828 :eyes #x503828 :specs 'square)
(defface yui (calm glad) :back #xE0D8F8 :front 'bob :behind 'bob :hair #x302840 :gleam #x7068A0 :cloth #xB0A8B8 :trim #xF8F8F8 :eyes #x5058A0 :specs 'round)
(defface ren (calm glad) :back #xC8E0F8 :front 'short :hair #x302838 :gleam #x606080 :skin #xE8B088 :shadow #xB87858 :cloth #xF8F8F8 :trim #x3068C0 :eyes #x503828
  :extra (lambda () (poly #xF8F8F8 9 12 31 11 31 14 9 15) (line *ink* 9 11 31 10) (path #x302838 2 15 12 14 17 18 12)))
(defface natsuki (calm glad) :back #xC8F0F0 :front 'tail :behind 'tail :hair #xD85030 :gleam #xF89858 :skin #xF0C098 :cloth #xF8F8F8 :trim #xE84838 :eyes #x308050
  :extra (lambda () (line *ink* 9 11 31 11) (loop for x in '(15 25) do (oval *ink* x 10 4 3) (oval #x90E0F0 x 10 3 2) (ink-dot (- x 1) 9 #xFFFFFF))))
(defface aya (calm glad) :back #xF8C8C8 :front 'part :behind 'wavy :hair #xF0C860 :gleam #xF8F0B0 :cloth #x282030 :trim #xC82848 :eyes #x4078B0 :lips #xD02040
  :extra (lambda () (loop for (x y) in '((13 25) (15 24) (25 24) (27 25)) do (ink-dot x y #xD89878))))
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
(setq *faces* (append *faces* (list (cons '(pon calm) (draw-pon)))))
(defface mika (calm laugh) :back #xF8E8C0 :front 'long :behind 'bun :hair #x885038 :gleam #xC88858 :cloth #xF8F0F0 :trim #xF898B0
  :extra (lambda () (loop for (x y) in '((9 37) (30 36) (33 39)) do (box #xF898B0 (- x 1) y 3 1) (box #xF898B0 x (- y 1) 1 3))))
(defface moth (calm) :back #x302848 :skin #xC8B8D0 :shadow #x8878A0 :front 'none :eyes #xC03050 :cloth #x685078 :trim #xE8E0F0
  :extra (lambda () (path #xC8B8D0 1 14 8 10 3 5 2) (path #xC8B8D0 1 26 8 30 3 35 2) (oval *ink* 14 20 4.6 5.6) (oval *ink* 26 20 4.6 5.6) (oval #xC03050 14 20 3.6 4.6) (oval #xC03050 26 20 3.6 4.6) (box #xF8F8F8 12 17 2 2) (box #xF8F8F8 24 17 2 2)))
(defconst +faces+ (length *faces*))
(defun face-number (name &optional mood)
  (or (position-if (lambda (f) (and (same (caar f) name) (or (null mood) (same (cadar f) mood)))) *faces*) (error "~S has no face ~S" name mood)))
(defparameter *face-pictures*
  (loop for (nil . canvas) in *faces*
        collect (progn (setq *canvas* canvas *wide* 40 *high* 40)
                       (let* ((palettes (some-palettes (picture-heaps 40 40) 2)) (which nil)
                              (tiles (loop for y from 0 below 40 by 8
                                           append (loop for x from 0 below 40 by 8
                                                        append (let ((p (best-palette (tile-heap x y) palettes))) (push (+ p 6) which) (tile-bytes x y (nth p palettes)))))))
                         (list (palette-bytes palettes) tiles (nreverse which))))))
;; 400 bytes of tiles, 25 numbers of palettes and 16 bytes of colors
(loop for (key) in *faces* for (colors tiles which) in *face-pictures* do (asset (cons 'face key) (append tiles which colors)))
(defconst +first-face+ (asset-number (cons 'face (car (first *faces*)))))

(defun face-sheet ()
  "Every face as the console shows it, for a look."
  (let* ((n (length *faces*)) (rows (ceiling n 8)) (sheet (make-array (* 320 rows 40) :initial-element 0)))
    (loop for (nil . canvas) in *faces* for k from 0
          do (dotimes (y 40) (dotimes (x 40) (setf (aref sheet (+ (* 40 (mod k 8)) x (* 320 (+ y (* 40 (floor k 8)))))) (aref canvas (+ x (* 40 y)))))))
    (setq *canvas* sheet *wide* 320 *high* (* rows 40))))

(defparameter *speakers* '((kana "KANA") (mika "MIKA") (ren "REN") (kenji "KENJI") (yui "YUI") (natsuki "NATSUKI") (aya "AYA") (pon "OLD PON") (moth "THE UNPICKER")))
(defdata speaker-names (array u8 9 13) (loop for (nil name) in *speakers* append (padded name 13)))
(defdata face-speaker u8 (mapcar (lambda (f) (position (caar f) *speakers* :key #'car :test #'same)) *faces*))
