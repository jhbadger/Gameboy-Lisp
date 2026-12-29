;;;; heroes.lisp -- the twelve who go down, and those who stay above: 16 by 16 pixels each on the ground, and a face of 40 by 40.
;;;;
;;;; The heads and bodies come from Matching Pair and Meidomon, and so does the pen for faces.  Somebody on the ground has two layers of
;;;; sprites, each with three colors: K ink, S skin, H hair, and T top, B bottom, W white.  What somebody wears is only a palette, and
;;;; that is how Kana's magic can change her clothes.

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


;;; name, hair on the ground, hair, skin, top, bottom, white, cut, and what is stamped over the head: from in front, behind, and the side.
;;; Tamsin, Kerensa and Mrs. Pell are catgirls.  Everybody here is grown up: Kana and her friends are nineteen, Tamsin is twenty-nine.
(defparameter *catgirls* '(tamsin kerensa pell))
(defparameter *people*
  '((tim      neat  "#805838" "#F8D0A8" "#4878C8" "#404860" "#F8F8F8" shorts)
    (tamsin   long  "#483848" "#F8D0A8" "#D87030" "#3868C0" "#F8F8F8" skirt)
    (kerensa  spiky "#D04828" "#F8D8B8" "#F0C030" "#308878" "#F8F8F8" shorts)
    (pell     bun   "#A098A8" "#F8D8C0" "#A888D8" "#685888" "#F8F8F8" skirt)
    (sartori  neat  "#787888" "#F0C8A0" "#F8F8F8" "#386070" "#C04048" shorts)
    (fergus   beard "#483028" "#D09868" "#E88030" "#386040" "#F8F8F8" shorts)
    (kana     long  "#684838" "#F8D0A8" "#F898B0" "#D04060" "#F8F8F8" skirt)
    (kenji    spiky "#382830" "#F8D0A8" "#709040" "#485070" "#F8F8F8" shorts)
    (yui      bob   "#383060" "#F8D8C0" "#9078C0" "#484068" "#F8F8F8" skirt)
    (ren      band  "#302830" "#E8B088" "#F8F8F8" "#3068C0" "#F8F8F8" shorts)
    (natsuki  tail  "#D85030" "#F0C098" "#40B0B8" "#E84838" "#F8F8F8" shorts)
    (aya      long  "#E8B840" "#F8D8C0" "#403850" "#C82848" "#F8F8F8" skirt)
    (pon      pon   "#986840" "#E0B880" "#5868A0" "#484058" "#E8C868" skirt)
    (mika     bun   "#885038" "#F8D0A8" "#F8D8E0" "#D870A0" "#F8F8F8" skirt)
    (priya    cap   "#C03848" "#C08858" "#48A8A0" "#385878" "#F8F8F8" shorts)
    (pym      neat  "#C8C0C8" "#906040" "#605868" "#403848" "#F8D850" shorts)
    (kuroda   neat  "#888088" "#F0C8A8" "#F8F8F8" "#486080" "#C8C0D0" shorts)
    (loomis   bob   "#A87850" "#F0C8A8" "#78C0B0" "#F8F8F8" "#F8F8F8" shorts)))
(defconst +heroes+ 12)
(defun figure (name) (or (position name *people* :key #'car :test #'same) (error "Nobody is called ~S" name)))
(defun color-of (string) (parse-integer string :start 1 :radix 16))
(defdata people-colors (array u8 18 10) (loop for p in *people* append (flat (mapcar #'color-bytes (list (fourth p) (third p) (fifth p) (sixth p) (seventh p))))))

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
  "What makes somebody themselves: ears, glasses, a bow."
  (flet ((st (x y &rest rows) (apply #'stamp x y *town-colors* rows)))
    (when (member name *catgirls* :test #'same)
      (if (= side 2) (st 4 0 ".KK..." "KHHK.." "KHHHK.") (progn (st 2 0 ".KK......KK." "KHHK....KHHK" "KHHHK..KHHHK"))))
    (case (position name '(tamsin kenji sartori yui kana kerensa pym) :test #'same)
      (0 (case side (0 (st 3 1 "TT") (st 3 2 "TT") (st 3 3 "TT") (st 3 4 "TT") (st 3 5 "T") (st 3 6 "T") (st 3 7 "T") (st 3 8 "T") (st 7 3 "WW") (st 7 4 "WW") (st 8 5 "W"))
           (1 (st 11 1 "TT") (st 11 2 "TT") (dotimes (i 6) (st 11 (+ 3 i) "TT"))) (t (st 9 3 "WW") (st 10 4 "W"))))
      ((1 2 3) (case side (0 (st 4 6 "KKK..KKK") (st 4 7 "KSKKKKSK") (st 4 8 "KKK..KKK")) (2 (st 8 6 "KKK") (st 8 7 "KSK") (st 8 8 "KKK"))))
      (4 (case side (0 (st 9 0 "BB.BB" "BBBBB" "BB.BB")) (1 (st 2 0 "BB.BB" "BBBBB" "BB.BB")) (t (st 5 0 "BB.BB" "BBBBB" "BB.BB"))))
      (5 (when (= side 0) (st 3 9 "T") (st 12 9 "T")))
      (6 (when (= side 0) (st 6 10 "WWKKWW"))))))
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
(asset 'figures (loop for p in *people* append (loop for side below 3 append (loop for step below 2 append (town-frame (town-canvas p (eighth p) side step))))))

(defun figure-sheet ()
  (let ((sheet (make-array (* 288 96) :initial-element #x90B090)))
    (loop for p in *people* for n from 0
          do (dotimes (f 6) (let ((c (town-canvas p (eighth p) (floor f 2) (mod f 2))))
               (dotimes (y 16) (dotimes (x 16) (let ((q (aref c (+ x (* 16 y))))) (when q
                 (setf (aref sheet (+ (* 16 n) x (* 288 (+ y (* 16 f))))) (if (eq q 'k) #x181020 (color-of (nth (+ 2 (position q '(h s t* b w))) p)))))))))))
    (setq *canvas* sheet *wide* 288 *high* 96)))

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

(defun cat-ears (left right &optional (inside #xF0A0A0))
  (loop for (x c) in (list (list 8 left) (list 32 right)) for s in '(1 -1)
        do (poly *ink* (- x (* 3 s)) 13 (- x (* 2 s)) 0 (+ x (* 8 s)) 7) (poly c (- x (* 2 s)) 12 (- x (* 1 s)) 2 (+ x (* 6 s)) 7) (poly inside (- x (* 0 s)) 10 (- x (* 0 s)) 5 (+ x (* 3 s)) 8)))
(defface tim (calm glad) :back #xC8D8F0 :front 'short :hair #x805838 :gleam #xB88858 :cloth #x4878C8 :trim #xF8F8F8 :eyes #x486890
  :extra (lambda () (path #x305898 1 9 36 14 33) (path #x305898 1 31 36 26 33)))
(defface tamsin (calm glad) :back #xF8E0C0 :front 'long :behind 'long :hair #x383040 :gleam #x685870 :cloth #x3868C0 :trim #xF8F8F8 :eyes #x309060
  :extra (lambda () (cat-ears #xD87030 #x383040) (poly #xD87030 8 14 13 7 15 9 11 17 10 30 7 32) (poly #xF8F8F8 19 5 24 6 23 14 20 11)))
(defface kerensa (calm glad) :back #xC8F0E0 :front 'spiky :behind 'bob :hair #xD04828 :gleam #xF89058 :cloth #xF0C030 :trim #xF8F0B0 :eyes #x309060
  :extra (lambda () (cat-ears #xD04828 #xD04828) (loop for x in '(8 32) do (oval #xF8D850 x 27 2.4) (oval #xC8F0E0 x 27 1))))
(defface pell (calm glad) :back #xE8D8F8 :front 'part :behind 'bun :hair #xA8A0B0 :gleam #xE0D8E8 :cloth #xA888D8 :trim #xF8F8F8 :old t :round t
  :extra (lambda () (cat-ears #xA8A0B0 #x787080)))
(defface sartori (stern glad) :back #xD0E8E8 :front 'neat :behind 'bob :hair #x707080 :gleam #xB8B8C8 :skin #xF0C8A0 :cloth #xF8F8F8 :trim #x386070 :eyes #x503828 :specs 'square
  :extra (lambda () (rim *ink* 11 6 7 5) (rim *ink* 22 6 7 5) (box *ink* 18 8 4 1) (path #xC04048 1 13 34 16 39) (path #xC04048 1 27 34 24 39)))
(defface fergus (calm laugh) :back #xF0E0B8 :front 'short :hair #x483028 :gleam #x806048 :skin #xD09868 :shadow #xA06840 :cloth #xE88030 :trim #x386040 :beard #x483028 :round t :shoulders 3)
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
(defface priya (glad) :back #xD8F0F0 :front 'short :behind 'tail :hair #x302028 :gleam #x685060 :skin #xC08858 :shadow #x906038 :cloth #x48A8A0 :trim #xF8F8F8 :eyes #x503020
  :extra (lambda () (poly *ink* 8 14 10 6 20 2 30 6 32 14) (poly #xC03848 10 13 11 7 20 4 29 7 30 13) (oval *ink* 20 3 4) (oval #xF8F8F8 20 3 3) (box #xF8F8F8 9 11 23 3)))
(defface pym (calm) :back #xE0D8C8 :front 'bald :hair #xD0C8D0 :gleam #xF8F8F8 :skin #x906040 :shadow #x683820 :cloth #x605868 :trim #xF8F8F8 :old t :specs 'round
  :extra (lambda () (poly #xF8D850 20 34 14 31 14 38) (poly #xF8D850 20 34 26 31 26 38)))
(defface kuroda (calm) :back #xD8E8C8 :front 'neat :hair #x888088 :gleam #xC8C0C8 :cloth #xF8F8F8 :trim #x486080 :specs 'square)
(defface loomis (sad) :back #xD8E8D8 :front 'bob :behind 'bob :hair #xA87850 :gleam #xD8B080 :cloth #x78C0B0 :trim #xF8F8F8)
;; and those who are met below
(defun draw-machine-face ()
  (new-canvas 40 40 #x302848)
  (shape *ink* '(5 40 5 8 10 3 30 3 35 8 35 40) 1) (poly #xF080B0 5 40 5 8 10 3 30 3 35 8 35 40) (box #xF8D0E0 8 6 24 2)
  (box *ink* 8 10 24 16) (box #xC0E8F8 9 11 22 14)
  (loop for (x y c) in '((13 21 #xE84858) (20 22 #xF8D050) (27 21 #x58A8E8) (16 16 #xF8F8F8) (24 16 #x70C070)) do (oval *ink* x y 3.6) (oval c x y 2.6))
  (loop for x in '(14 24) do (box *ink* x 14 3 5) (box #xFFFFFF x 14 1 2))
  (oval *ink* 20 32 5 4) (oval #xF8D050 20 32 4 3) (box *ink* 17 32 7 1)
  *canvas*)
(setq *faces* (append *faces* (list (cons '(machine calm) (draw-machine-face)))))
(defconst +faces+ (length *faces*))
(defun face-number (name &optional mood)
  (or (position-if (lambda (f) (and (same (caar f) name) (or (null mood) (same (cadar f) mood)))) *faces*) (error "~S has no face ~S" name mood)))
(defparameter *face-pictures*
  (loop for (nil . canvas) in *faces*
        collect (progn (setq *canvas* canvas *wide* 40 *high* 40)
                       (let* ((palettes (some-palettes (picture-heaps 40 40) 3)) (which nil)
                              (tiles (loop for y from 0 below 40 by 8
                                           append (loop for x from 0 below 40 by 8
                                                        append (let ((p (best-palette (tile-heap x y) palettes))) (push (+ p 5) which) (tile-bytes x y (nth p palettes)))))))
                         (list (palette-bytes palettes) tiles (nreverse which))))))
;; 400 bytes of tiles, 25 numbers of palettes and 24 bytes of colors
(loop for (key) in *faces* for (colors tiles which) in *face-pictures* do (asset (cons 'face key) (append tiles which colors)))
(defconst +first-face+ (asset-number (cons 'face (car (first *faces*)))))

(defun face-sheet ()
  "Every face as the console shows it, for a look."
  (let* ((n (length *faces*)) (rows (ceiling n 8)) (sheet (make-array (* 320 rows 40) :initial-element 0)))
    (loop for (nil . canvas) in *faces* for k from 0
          do (dotimes (y 40) (dotimes (x 40) (setf (aref sheet (+ (* 40 (mod k 8)) x (* 320 (+ y (* 40 (floor k 8)))))) (aref canvas (+ x (* 40 y)))))))
    (setq *canvas* sheet *wide* 320 *high* (* rows 40))))

(defparameter *speakers* '((tim "TIM") (tamsin "TAMSIN") (kerensa "KERENSA") (pell "MRS. PELL") (sartori "SARTORI") (fergus "FERGUS") (kana "KANA") (kenji "KENJI") (yui "YUI") (ren "REN") (natsuki "NATSUKI") (aya "AYA")
                           (pon "OLD PON") (mika "MIKA") (priya "PRIYA") (pym "MR. PYM") (kuroda "PROF. KURODA") (loomis "MS. LOOMIS") (machine "THE MACHINE")))
(defdata speaker-names (array u8 19 13) (loop for (nil name) in *speakers* append (padded name 13)))
(defdata face-speaker u8 (mapcar (lambda (f) (position (caar f) *speakers* :key #'car :test #'same)) *faces*))
(defdata hero-face u8 (loop for p in *people* repeat 12 collect (face-number (car p))))
