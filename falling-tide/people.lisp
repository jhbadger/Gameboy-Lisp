;;;; people.lisp -- everybody on the island: 16 by 16 pixels each on the ground, and a face of 40 by 40.
;;;;
;;;; The heads, the bodies and the pen for faces come from Capsule Depths and its sisters.  Somebody on the ground has two layers of sprites with
;;;; three colors each: K ink, S skin, H hair, and T top, B bottom, W white.
;;;;
;;;; THE TRIPLETS are the first thing below.  They are about six.  In story.lisp $1, $2 and $3 stand for their names, so that a name changed here
;;;; changes everywhere.

(in-package :gb-user)

(defparameter *triplets*
  ;; name (at most 8 letters), hair on the ground, hair, its gleam, hair on the face, behind it, top
  '(("DALE"     neat "#D85028" "#F89058" short nil  #x3878D0)    ; a boy, red-haired and quite human; he measures things
    ("BEA"      bob  "#383040" "#686078" bob   bob  #xF8F8F8)    ; black hair and black ears, and shy
    ("MORWENNA" long "#483848" "#706080" long  long #xE07030)))  ; a calico like her mother, with the ears the other way round; mischief
(defun triplet-name (n) (first (nth n *triplets*)))

(defparameter *layer-a* '(nil k s h))
(defparameter *layer-b* '(nil t* b w))
(defun layer-bytes (x y layer)
  "The tile at X, Y, only what is in the colors of LAYER."
  (loop for j below 8
        append (let ((low 0) (high 0))
                 (dotimes (i 8)
                   (let* ((c (at (+ x i) (+ y j))) (n (if c (or (position c layer) 0) 0))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1)))))
                 (list low high))))



;;; name, hair on the ground, hair, skin, top, bottom, white, cut.  Those with ears are cat-folk, as a third of the island is.
(defparameter *cat-folk* '(tamsin kerensa pell loveday nell wick tam-cart kid-2 kid-3))
(defparameter *people*
  (append
   '((tamsin   long  "#483848" "#F8D0A8" "#D87030" "#3868C0" "#F8F8F8" skirt)
     (tim      neat  "#805838" "#F8D0A8" "#4878C8" "#404860" "#F8F8F8" shorts))
   (loop for (nil head hair) in *triplets* for n from 1 collect (list (intern (format nil "KID-~D" n) :gb-user) head hair "#F8D8B8" "#D87030" "#3878D0" "#F8F8F8" n))
   '((loveday  bun   "#888090" "#F0C098" "#D87030" "#487858" "#F8F8F8" skirt)
     (elwood   cap   "#385888" "#D89868" "#E8E0D0" "#486080" "#F8F8F8" shorts)
     (evans    bun   "#D8D0D8" "#F0C8A8" "#B878B0" "#B878B0" "#F8F8F8" skirt)
     (tull     neat  "#584048" "#A06840" "#383848" "#383848" "#F8F8F8" shorts)
     (wick     beard "#C86830" "#F0C098" "#58A060" "#584838" "#F8F8F8" shorts)
     (nell     tail  "#B05028" "#F8D0A8" "#F8F0D0" "#C84860" "#F8F8F8" skirt)
     (jesse    spiky "#E0B050" "#F0C098" "#D84840" "#405880" "#F8F8F8" shorts)
     (marsh    cap   "#E8E8F0" "#A06840" "#284878" "#284878" "#F8D850" shorts)
     (kerensa  spiky "#D04828" "#F8D8B8" "#F0C030" "#308878" "#F8F8F8" shorts)
     (sartori  neat  "#787888" "#F0C8A0" "#F8F8F8" "#386070" "#C04048" shorts)
     (pell     bun   "#A098A8" "#F8D8C0" "#A888D8" "#685888" "#F8F8F8" skirt)
     (fergus   beard "#483028" "#D09868" "#E88030" "#386040" "#F8F8F8" shorts)
     (tam-cart long  "#483848" "#F8D0A8" "#D87030" "#58B878" "#F8F8F8" cart)
     (tim-cart neat  "#805838" "#F8D0A8" "#4878C8" "#58B878" "#F8F8F8" cart)
     (ginger   cat   "#E89040" "#F8E0B8" "#E89040" "#E89040" "#F8F8F8" cat)
     (tabby    cat   "#888898" "#E8E8F0" "#888898" "#888898" "#F8F8F8" cat)
     (hen      hen   "#C87840" "#F0C880" "#E04838" "#E8A030" "#F8F8F8" hen)
     (heron    heron "#7898B8" "#E8F0F8" "#E8A030" "#7898B8" "#F8F8F8" heron))))
(defun figure (name) (or (position name *people* :key #'car :test #'same) (error "Nobody is called ~S" name)))
(defconst +kids+ (figure 'kid-1))
(defconst +cart+ (figure 'tam-cart))
(defun color-of (string) (parse-integer string :start 1 :radix 16))
(defdata people-colors (array u8 23 10) (loop for p in *people* append (flat (mapcar #'color-bytes (list (fourth p) (third p) (fifth p) (sixth p) (seventh p))))))

;;; ---- on the ground: 16 by 16, down, up and to the side, standing and walking -------------------------------------------------------------------------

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
(defparameter *beasts*
  ;; whole pictures: from in front, from behind, from the side; the second picture of a walk is the first, a little higher
  '((cat   ("................" "................" "................" "...KK....KK....." "..KHHK..KHHK...." "..KHHHKKHHHK...." "..KHHHHHHHHK...." "..KHKHHHHKHK...." "..KHKHSSHKHK.K.." "...KHSSSSHK.KHK." "....KHHHHK..KHK." "...KHHSSHHK.KHK." "...KHHSSHHKKHK.." "...KHHSSHHHHK..." "...KSSKKSSKK...." "....KK..KK......")
          ("................" "................" "................" "...KK....KK....." "..KHHK..KHHK...." "..KHHHKKHHHK...." "..KHHHHHHHHK...." "..KHHHHHHHHK...." "..KHHHHHHHHK...." "...KHHHKHHK....." "....KHKHKK......" "...KHHKHKHK....." "...KHHKHKHK....." "...KHHHKHHK....." "...KSSKKSSK....." "....KK..KK......")
          ("................" "................" "................" "........K....K.." ".KK.....KHK.KHK." "KHHK....KHHKHHK." "KHKK....KHHHHHK." "KHK.....KHHKHKK." "KHK.....KHHHHSSK" ".KHKKKKKKHHHSSK." ".KHHHHHHHHHKKK.." "..KHHHHHHHHK...." "..KHHHHHHSHK...." "..KHKHKKHKHK...." "..KSKSKKSKSK...." "...K.K..K.K....."))
    (hen   ("................" "................" "......KKK......." ".....KTTTK......" ".....KHHHK......" "....KHHHHHK....." "....KKHBHKK....." "....KHHBHHK....." "...KHHHTHHHK...." "..KHHHHHHHHHK..." "..KHSHHHHHSHK..." "..KHSSHHHSSHK..." "...KHSSSSSHK...." "....KKHHHKK....." ".....BKKKB......" ".....BB.BB......")
           ("................" "................" "......KKK......." ".....KTTTK......" ".....KHHHK......" "....KHHHHHK....." "....KHHHHHK....." "....KHHHHHK....." "...KHHKKKHHK...." "..KHHKHHHKHHK..." "..KHHHKKKHHHK..." "..KHSHHHHHSHK..." "...KHSSSSSHK...." "....KKHHHKK....." ".....BKKKB......" ".....BB.BB......")
           ("................" "................" "..........KKK..." ".........KTTTK.." "..KK.....KHHHK.." ".KHHK...KHKHHBB." ".KHHHK..KHHHHK.." ".KHHHHKKHHHTK..." "..KHHHHHHHHTK..." "..KHHSSSHHHHK..." "..KHHHSSSHHHK..." "...KHHHHHHHK...." "....KKHHHKK....." "......KBKB......" "......BB.BB....." "................"))
    (heron ("......KKK......." ".....KHHHK......" ".....KHKHK......" "......KTK......." "......KTK......." "......KSK......." "......KSK......." ".....KSSSK......" "....KHSSSHK....." "...KHHSSSHHK...." "...KHHHSHHHK...." "....KHHHHHK....." ".....KKKKK......" "......T.T......." "......T.T......." ".....TT.TT......")
           ("......KKK......." ".....KHHHK......" ".....KHHHK......" "......KSK......." "......KSK......." "......KSK......." "......KSK......." ".....KHHHK......" "....KHHHHHK....." "...KHHHHHHHK...." "...KHHKHKHHK...." "....KHHKHHK....." ".....KKKKK......" "......T.T......." "......T.T......." ".....TT.TT......")
           ("........KKK....." ".......KHHHK...." ".......KSKSKTTTT" ".......KSSSKK..." "........KSSK...." ".........KSK...." "........KSSK...." "...KKKKKSSK....." "..KHHHHHSSK....." ".KHHHHHHHSK....." ".KHHKKHHHK......" "..KKHHHHK......." "....KKKK........" ".....T.T........" ".....T.T........" ".....TT.TT......"))))
(defparameter *cart-bodies*
  '(("..KKKKKKKKKKKK.." ".KBBBBBBBBBBBBK." ".KBWWBBBBBBWWBK." ".KBBBBBBBBBBBBK." ".KKKKKKKKKKKKKK." "..KKK......KKK..")
    ("..KKKKKKKKKKKK.." ".KBBBBBBBBBBBBK." ".KBBBBBBBBBBBBK." ".KTTBBBBBBBBTTK." ".KKKKKKKKKKKKKK." "..KKK......KKK..")
    (".KTTKKKKKKKKKK.." ".KBBBBBBBBBBWBK." ".KBBBBBBBBBBBBBK" ".KBKKBBBBBBKKBBK" ".KKWWKKKKKKWWKK." "...KK......KK...")))
(defun check-rows (name rows n) (unless (and (= (length rows) n) (every (lambda (r) (= (length r) 16)) rows)) (error "~S is not 16 by ~D: ~S" name n rows)))
(dolist (e *beasts*) (dolist (rows (cdr e)) (check-rows (car e) rows 16)))
(dolist (rows *cart-bodies*) (check-rows 'cart rows 6))
(defun adorn (name side)
  "What makes somebody themselves: ears, a copper streak and a white one, a collar."
  (flet ((st (x y &rest rows) (apply #'stamp x y *town-colors* rows)))
    (when (member name *cat-folk* :test #'same)
      (if (= side 2) (st 4 0 ".KK..." "KHHK.." "KHHHK.") (progn (st 2 0 ".KK......KK." "KHHK....KHHK" "KHHHK..KHHHK"))))
    (case (position name '(tamsin tam-cart loveday sartori tull kerensa kid-3) :test #'same)
      ((0 1) (case side (0 (st 3 1 "TT") (st 3 2 "TT") (st 3 3 "TT") (st 3 4 "TT") (st 3 5 "T") (st 3 6 "T") (st 3 7 "T") (st 3 8 "T") (st 7 3 "WW") (st 7 4 "WW") (st 8 5 "W"))
             (1 (st 11 1 "TT") (st 11 2 "TT") (dotimes (i 6) (st 11 (+ 3 i) "TT"))) (t (st 9 3 "WW") (st 10 4 "W"))))
      (2 (when (= side 0) (st 3 1 "TT") (st 3 2 "TT") (st 4 3 "TT") (st 9 3 "WW")))
      (3 (case side (0 (st 4 6 "KKK..KKK") (st 4 7 "KSKKKKSK") (st 4 8 "KKK..KKK")) (2 (st 8 6 "KKK") (st 8 7 "KSK") (st 8 8 "KKK"))))
      (4 (when (= side 0) (st 7 10 "WW")))
      (5 (when (= side 0) (st 3 9 "T") (st 12 9 "T")))
      (6 (case side (0 (st 11 1 "TT") (st 11 2 "TT") (st 11 3 "TT") (st 11 4 "TT") (st 12 5 "T") (st 12 6 "T") (st 12 7 "T") (st 12 8 "T") (st 7 3 "WW") (st 7 4 "WW") (st 7 5 "W"))
           (1 (st 3 1 "TT") (st 3 2 "TT") (dotimes (i 6) (st 3 (+ 3 i) "TT"))) (t (st 5 1 "TT") (st 5 2 "TTT") (st 5 3 "TT") (st 9 3 "WW") (st 10 4 "W")))))))
(defun kid-canvas (person side step)
  "A child: the same head, lower down, and less below it.  All three share the palette of their clothes, each with another top."
  (let* ((n (eighth person)) (top (nth (1- n) '(b w t*))) (below (nth (1- n) '(w b b))) (colors (list #\K 'k #\S 's #\T top #\B below #\W below)))
    (new-canvas 16 16)
    (apply #'stamp 0 0 *town-colors* (nth side (cdr (assoc (second person) *town-heads* :test #'same))))
    (adorn (first person) side)
    (setq *canvas* (shifted *canvas* 0 3))
    (apply #'stamp 0 12 colors (if (= side 2)
                                   (if (= step 0) '("....KTSTTK......" "....KTSTTK......" "....KBBBBK......" ".....KKKK.......") '("....KTTTTK......" "...KSTTTTSK....." "...KBBKKBBK....." "....KK..KK......"))
                                   (if (= step 0) '("....KTTTTTTK...." "...KSTTTTTTSK..." "....KBBKKBBK...." ".....KK..KK.....") '("....KTTTTTTK...." "...KSTTTTTTSK..." "....KBBKKBBK...." ".....KK........."))))
    (when (and (same (second person) 'long) (= side 1)) (stamp 4 12 '(#\H h) "HHHHHHHH" ".HHHHHH."))
    *canvas*))
(defun town-canvas (person cut side step)
  (cond
    ((numberp cut) (kid-canvas person side step))
    ((assoc cut *beasts* :test #'same)
     (new-canvas 16 16) (apply #'stamp 0 0 *town-colors* (nth side (cdr (assoc cut *beasts* :test #'same))))
     (when (= step 1) (setq *canvas* (shifted *canvas* 0 -1)))
     *canvas*)
    (t
     (new-canvas 16 16)
     (let ((head (cdr (assoc (second person) *town-heads* :test #'same))) (body (cdr (assoc cut *town-bodies* :test #'same))))
       (if (same cut 'cart)
           (progn (apply #'stamp 0 10 *town-colors* (nth side *cart-bodies*)))
           (apply #'stamp 0 10 *town-colors* (nth step (if (= side 2) (second body) (first body)))))
       (apply #'stamp 0 0 *town-colors* (nth side head))
       (unless (same cut 'cart)
         (when (and (same (second person) 'long) (= side 1)) (stamp 3 10 '(#\H h) "HHHHHHHHHH" ".HHHHHHHH." "..HHHHHH.."))
         (when (and (same (second person) 'long) (= side 2)) (stamp 3 10 '(#\H h #\K k) "HHHHK" "HHHK.")))
       (adorn (first person) side))
     *canvas*)))
(defun town-frame (canvas)
  (setq *canvas* canvas *wide* 16 *high* 16)
  (loop for layer in (list *layer-a* *layer-b*) append (loop for (x y) in '((0 0) (0 8) (8 0) (8 8)) append (layer-bytes x y layer))))
;; 128 bytes for each frame, 6 frames for each: down, up and to the right, standing and walking
(asset 'figures (loop for p in *people* for n from 0 when (< n 14) append (loop for side below 3 append (loop for step below 2 append (town-frame (town-canvas p (eighth p) side step))))))
(asset 'figures-2 (loop for p in *people* for n from 0 when (>= n 14) append (loop for side below 3 append (loop for step below 2 append (town-frame (town-canvas p (eighth p) side step))))))

(defun figure-sheet ()
  (let* ((n (length *people*)) (w (* 16 n)) (sheet (make-array (* w 96) :initial-element #x90B090)))
    (loop for p in *people* for n from 0
          do (dotimes (f 6) (let ((c (town-canvas p (eighth p) (floor f 2) (mod f 2))))
               (dotimes (y 16) (dotimes (x 16) (let ((q (aref c (+ x (* 16 y))))) (when q
                 (setf (aref sheet (+ (* 16 n) x (* w (+ y (* 16 f))))) (if (eq q 'k) #x181020 (color-of (nth (+ 2 (position q '(h s t* b w))) p)))))))))))
    (setq *canvas* sheet *wide* w *high* 96)))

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
(loop for (nil nil hair gleam front behind cloth) in *triplets* for name in '(kid-1 kid-2 kid-3) for back in '(#xD0E8C8 #xE0D8F0 #xF8E0C0)
      do (dolist (m '(calm glad))
           (setq *faces* (append *faces* (list (cons (list name m)
                                                     (face :mood m :back back :hair (color-of hair) :gleam (color-of gleam) :front front :behind behind :cloth cloth :trim #xF8F8F8 :eyes (if (eq name 'kid-1) #x486890 #x309060)
                                                           :round t :shoulders -5
                                                           :extra (lambda ()
                                                                    (case name
                                                                      (kid-1 (loop for (x y) in '((13 24) (15 23) (25 23) (27 24)) do (ink-dot x y #xD89878)))
                                                                      (kid-2 (cat-ears #x383040 #x383040))
                                                                      (t (cat-ears #x383040 #xD87030) (poly #xD87030 32 14 27 7 25 9 29 17 30 30 33 32) (poly #xF8F8F8 21 5 16 6 17 14 20 11)))))))))))
(defface loveday (calm glad) :back #xF8E8C0 :front 'part :behind 'bun :hair #x888090 :gleam #xC8C0D0 :skin #xF0C098 :shadow #xC88868 :cloth #x487858 :trim #xF8F8F8 :eyes #x309060 :old t :round t :shoulders 2
  :extra (lambda () (cat-ears #xD87030 #x888090) (poly #xF8F8F8 20 5 25 6 23 13 21 10)))
(defface elwood (calm glad) :back #xC0E0F0 :front 'bald :hair #xC8C0C0 :gleam #xF8F8F8 :skin #xD89868 :shadow #xA06840 :cloth #x486080 :trim #xE8E0D0 :eyes #x3080E0
  :extra (lambda () (poly *ink* 8 14 9 4 14 0 27 0 32 4 33 14) (poly #x385888 9 12 10 5 15 1 26 1 31 5 32 12) (box *ink* 6 12 28 3) (box #x6888B8 7 13 26 1) (box #xF8F8F8 17 5 7 4) (box *ink* 19 6 3 2) (path #xA06840 1 13 25 12 29) (path #xA06840 1 28 25 29 29)))
(defface evans (calm laugh) :back #xE8D8F0 :front 'part :behind 'bun :hair #xD8D0D8 :gleam #xF8F8F8 :skin #xF0C8A8 :shadow #xC89080 :cloth #xB878B0 :trim #xF8F0F8 :old t :specs 'round)
(defface tull (calm glad) :back #xF0E0B0 :front 'neat :hair #x383038 :gleam #x706068 :skin #xA06840 :shadow #x784828 :cloth #x383848 :trim #x383848 :eyes #x382818
  :extra (lambda () (box #xF8F8F8 17 32 7 4)))
(defface wick (calm laugh) :back #xD8F0D0 :front 'short :hair #xC86830 :gleam #xF0A060 :skin #xF0C098 :cloth #x58A060 :trim #xF8F8F8 :beard #xC86830 :round t :shoulders 3
  :extra (lambda () (cat-ears #xC86830 #xC86830)))
(defface nell (calm glad) :back #xF8D8C8 :front 'tail :behind 'tail :hair #xB05028 :gleam #xE08850 :cloth #xF8F0D0 :trim #xC84860 :eyes #x707030
  :extra (lambda () (cat-ears #xB05028 #xB05028)))
(defface jesse (calm glad) :back #xC8E8E8 :front 'spiky :hair #xE0B050 :gleam #xF8E098 :skin #xF0C098 :cloth #xD84840 :trim #xF8F8F8 :eyes #x4878B0)
(defface marsh (calm glad) :back #xB8D8F8 :front 'bob :behind 'bob :hair #x302830 :gleam #x685868 :skin #xA06840 :shadow #x784828 :cloth #x284878 :trim #xF8D850 :eyes #x382818
  :extra (lambda () (poly *ink* 7 12 7 4 13 0 28 0 33 4 33 12) (poly #xF8F8F8 8 9 8 5 14 1 27 1 32 5 32 9) (box *ink* 6 10 28 4) (box #x284878 8 11 24 2) (box #xF8D850 18 4 5 4)))
(defface kerensa (calm glad) :back #xC8F0E0 :front 'spiky :behind 'bob :hair #xD04828 :gleam #xF89058 :cloth #xF0C030 :trim #xF8F0B0 :eyes #x309060
  :extra (lambda () (cat-ears #xD04828 #xD04828) (loop for x in '(8 32) do (oval #xF8D850 x 27 2.4) (oval #xC8F0E0 x 27 1))))
(defface sartori (stern glad) :back #xD0E8E8 :front 'neat :behind 'bob :hair #x707080 :gleam #xB8B8C8 :skin #xF0C8A0 :cloth #xF8F8F8 :trim #x386070 :eyes #x503828 :specs 'square
  :extra (lambda () (rim *ink* 11 6 7 5) (rim *ink* 22 6 7 5) (box *ink* 18 8 4 1) (path #xC04048 1 13 34 16 39) (path #xC04048 1 27 34 24 39)))
(defface pell (calm glad) :back #xE8D8F8 :front 'part :behind 'bun :hair #xA8A0B0 :gleam #xE0D8E8 :cloth #xA888D8 :trim #xF8F8F8 :old t :round t
  :extra (lambda () (cat-ears #xA8A0B0 #x787080)))
(defface fergus (calm laugh) :back #xF0E0B8 :front 'short :hair #x483028 :gleam #x806048 :skin #xD09868 :shadow #xA06840 :cloth #xE88030 :trim #x386040 :beard #x483028 :round t :shoulders 3)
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

(defparameter *speakers*
  `((tim "TIM") (tamsin "TAMSIN") (kid-1 ,(triplet-name 0)) (kid-2 ,(triplet-name 1)) (kid-3 ,(triplet-name 2)) (loveday "LOVEDAY") (elwood "ELWOOD") (evans "MISS EVANS") (tull "REV. TULL")
    (wick "WICK TYLER") (nell "NELL TYLER") (jesse "JESSE") (marsh "CAPT. MARSH") (kerensa "KERENSA") (sartori "DR. SARTORI") (pell "MRS. PELL") (fergus "FERGUS")))
(defdata speaker-names (array u8 17 13) (loop for (nil name) in *speakers* append (padded name 13)))
(defdata face-speaker u8 (mapcar (lambda (f) (position (caar f) *speakers* :key #'car :test #'same)) *faces*))
