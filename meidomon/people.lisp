;;;; people.lisp -- everybody in the city and outside it: 16 by 16 pixels on the map, and a portrait for those who want a battle.
;;;;
;;;; The heads and bodies on the map and the pen for portraits come from Matching Pair.  Somebody on the map has two layers of sprites, each
;;;; with three colors: K ink, S skin, H hair, and T top, B bottom, W white.  What somebody wears is only a palette.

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


;;; name, hair as on the map, hair, skin, top, bottom, white, cut; then what the portrait has besides: hair in front, behind, and more
(defparameter *people*
  '((robin     band  "#583828" "#F8D0A8" "#E85850" "#3868B0" "#F8F8F8" shorts short nil)
    (wren      tail  "#885030" "#F8D0A8" "#48A0D8" "#384880" "#F8F8F8" shorts tail tail)
    (basil     spiky "#E8B840" "#F8D0A8" "#50A060" "#484058" "#F8F8F8" shorts spiky nil :mood glad :back #xD0F0D0)
    (professor neat  "#A8A0B0" "#F8D0A8" "#F8F8F8" "#786858" "#C8C0D0" shorts neat nil :specs round :old t)
    (mum       bun   "#A06038" "#F8D0A8" "#F0B0C0" "#905878" "#F8F8F8" skirt part bun)
    (hostess   bob   "#E890B0" "#F8D8B8" "#584868" "#584868" "#F8F8F8" skirt bob bob)
    (clerk     cap   "#4878B8" "#F0C8A8" "#4878B8" "#585060" "#F8F8F8" shorts short nil)
    (guard     cap   "#804040" "#E8B088" "#C04848" "#383048" "#F8D850" shorts short nil)
    (boy       spiky "#704830" "#F8D0A8" "#F0A040" "#5878A8" "#F8F8F8" shorts spiky nil :mood glad :back #xF8E8B0)
    (girl      tail  "#D07038" "#F8D0A8" "#78C060" "#D05878" "#F8F8F8" skirt tail tail :mood glad :back #xF8D0D8)
    (lady      long  "#604878" "#F0C8A0" "#9878C8" "#584878" "#F8F8F8" skirt long long :back #xE0D0F0)
    (gent      neat  "#484050" "#E8B088" "#586888" "#383848" "#F8F8F8" shorts neat nil :specs square :back #xD0D8E8)
    (elder     beard "#C8C0C8" "#F0C8A8" "#788858" "#706050" "#F8F8F8" shorts bald nil :beard #xD8D0D8 :old t :back #xE0E8C8)
    (angler    cap   "#D8B060" "#D8A078" "#58A0A8" "#907048" "#F8F8F8" shorts short nil :back #xB8E0F0)
    (climber   band  "#A04830" "#E0A880" "#E87838" "#585868" "#F8E060" shorts short nil :mood glad :back #xE8D8C0)
    (skater    bob   "#90B8E0" "#F8D8C8" "#F8F8F8" "#5878C0" "#F8F8F8" skirt bob bob :back #xD8E8F8)
    (fern      long  "#488848" "#F0C8A0" "#386840" "#785038" "#F8F0C0" skirt long long :mood glad :back #xC8E8B0 :eyes #x386030)
    (marina    long  "#3878C8" "#F8D8B8" "#F8F8F8" "#3060A8" "#90E0F0" skirt part wavy :back #xB0E0F8 :eyes #x2060A0)
    (klaus     beard "#E0E0F0" "#F0C0A8" "#4868A8" "#384058" "#F8F8F8" shorts neat nil :beard #xE8E8F8 :round t :mood stern :back #xC0D0E8 :shoulders 3)
    (vesper    long  "#302048" "#F0E0E8" "#582878" "#281838" "#E080C0" skirt bob long :mood stern :back #x9080C0 :eyes #xB03060 :lips #xA02050)
    (rosalind  bun   "#C03840" "#F8D8B8" "#302838" "#302838" "#F8F8F8" skirt neat bun :mood stern :back #xF8E0A0 :eyes #x308060 :lips #xB02040)
    (grunt     cap   "#706860" "#D8B090" "#908878" "#585048" "#C8C0A0" shorts bob nil :mood stern :back #xB0A898)
    (baron     beard "#403830" "#D8B090" "#605848" "#403830" "#C8B048" shorts spiky nil :beard #x403830 :round t :mood stern :back #x989080 :shoulders 3)))
(defun figure (name) (or (position name *people* :key #'car :test #'same) (error "Nobody is called ~S" name)))
(defun color-of (string) (parse-integer string :start 1 :radix 16))
(defdata people-colors (array u8 24 10)
  (append (loop for p in *people* append (flat (mapcar #'color-bytes (list (fourth p) (third p) (fifth p) (sixth p) (seventh p)))))
          (flat (mapcar #'color-bytes '("#F8D850" "#F8D850" "#F8F8F8" "#E85878" "#F8D850"))))) ; the parcel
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
(defun town-canvas (person cut side step)
  (new-canvas 16 16)
  (let ((head (cdr (assoc (second person) *town-heads* :test #'same))) (body (cdr (assoc cut *town-bodies* :test #'same))))
    (apply #'stamp 0 10 *town-colors* (nth step (if (= side 2) (second body) (first body))))
    (apply #'stamp 0 (if (and (= step 1)) 1 0) *town-colors* (nth side head))
    ;; long hair falls over the shoulders
    (when (and (same (second person) 'long) (= side 1)) (stamp 3 10 '(#\H h) "HHHHHHHHHH" ".HHHHHHHH." "..HHHHHH.."))
    (when (and (same (second person) 'long) (= side 2)) (stamp 3 10 '(#\H h #\K k) "HHHHK" "HHHK.")))
  *canvas*)
(defun town-frame (canvas)
  (setq *canvas* canvas *wide* 16 *high* 16)
  (loop for layer in (list *layer-a* *layer-b*) append (loop for (x y) in '((0 0) (0 8) (8 0) (8 8)) append (layer-bytes x y layer))))

(defparameter *parcel*
  (progn (new-canvas 16 16)
         (stamp 0 0 *town-colors* "................" "................" "....KK....KK...." "...KBBK..KBBK..." "....KBBKKBBK...." "..KKKKKBBKKKKK.." "..KTTTTBBTTTTK.." "..KTTTTBBTTTTK.."
                "..KBBBBBBBBBBK.." "..KBBBBBBBBBBK.." "..KTTTTBBTTTTK.." "..KTTTTBBTTTTK.." "..KTTTTBBTTTTK.." "..KKKKKKKKKKKK.." "................" "................")
         *canvas*))
(defparameter *town-frames*                     ; 128 bytes for each frame, 6 for each figure; the parcel is figure 23
  (append (loop for p in *people* append (loop for side below 3 append (loop for step below 2 collect (town-frame (town-canvas p (eighth p) side step)))))
          (loop repeat 6 collect (town-frame *parcel*))))
(unless (= (length *people*) 23) (error "The parcel is not figure 23"))
(asset 'figures (flat (subseq *town-frames* 0 120))) (asset 'figures-2 (flat (subseq *town-frames* 120)))

;;; ---- portraits ------------------------------------------------------------------------------------------------------------------------------------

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


(defun person-portrait (p)
  "A face of 40 by 40 in a frame, on the page of 56 by 56."
  (destructuring-bind (hair skin top bottom white cut front behind &rest more) (cddr p)
    (declare (ignore cut))
    (let* ((h (color-of hair)) (s (color-of skin))
           (capped (when (same (second p) 'cap) (lambda () (poly *ink* 8 15 10 6 20 2 30 6 32 15) (poly h 10 13 11 7 20 4 29 7 30 13) (box (shade h 0.7) 9 12 23 3) (box (color-of white) 18 6 5 4))))
           (small (apply #'face (append more (list :skin s :shadow (shade s 0.78) :hair (if capped #x504038 h) :gleam (shade h 1.4) :cloth (color-of top) :trim (color-of white) :front front :behind behind :extra capped)))))
      (declare (ignorable bottom))
      (new-canvas 56 56 *paper*)
      (box *ink* 7 7 44 44) (box (color-of top) 8 8 42 42)
      (dotimes (y 40) (dotimes (x 40) (ink-dot (+ x 9) (+ y 9) (aref small (+ x (* 40 y))))))
      *canvas*)))
(defparameter *portraits-each* 18)              ; as many as fit in a vault
(defun portraits (name canvases)
  "Assets NAME 0, 1 ... with 18 portraits in each."
  (loop with all = (mapcar #'portrait-bytes canvases) for n from 0 while all
        do (asset (list name n) (flat (loop repeat *portraits-each* while all collect (pop all))))))
(portraits 'front (loop for l in *looks* collect (apply #'draw-maid nil (cdr l))))
(portraits 'back (loop for l in *looks* collect (apply #'draw-maid t (cdr l))))
(portraits 'person (mapcar #'person-portrait *people*))
