;;;; figures.lisp -- everybody from head to foot: on the court, near by and seen from behind or far off and seen from in front, and in town.
;;;;
;;;; A figure is drawn in six colors that stand for something else: K ink, S skin, H hair, T top, B bottom, W white.  The console shows
;;;; three colors in a sprite, so there are two layers of sprites over each other: K S H, and T B W.  What somebody wears is only a palette.

(in-package :gb-user)

(defparameter *parts* '(k s h t* b w))
(defparameter *layer-a* '(nil k s h))
(defparameter *layer-b* '(nil t* b w))
(defun layer-bytes (x y layer)
  "The tile at X, Y, only what is in the colors of LAYER."
  (loop for j below 8
        append (let ((low 0) (high 0))
                 (dotimes (i 8)
                   (let* ((c (at (+ x i) (+ y j))) (n (if c (or (position c layer) 0) 0))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1)))))
                 (list low high))))

;;; name, hair as in the town, hair color, skin, top, bottom, white, bottom's cut, bulk
(defparameter *people*
  '((kana     long  "#604048" "#F8D0A8" "#F898B0" "#4870C0" "#F8F8F8" skirt)
    (ren      band  "#383048" "#E8B088" "#F8F8F8" "#3068C0" "#F8F8F8" shorts)
    (kenji    spiky "#302838" "#F8D0A8" "#789048" "#485868" "#F8F8F8" shorts)
    (yui      bob   "#403858" "#F8D8B8" "#B0A8D0" "#584880" "#F8F8F8" skirt)
    (mika     bun   "#985840" "#F8D0A8" "#F8F0F0" "#F07898" "#F8F8F8" skirt)
    (natsuki  tail  "#E05830" "#F0C098" "#F8F8F8" "#E84838" "#90E0F0" shorts)
    (aya      long  "#F0C048" "#F8D0A8" "#C82848" "#302838" "#F8F8F8" skirt)
    (goro     beard "#704830" "#E8B888" "#488878" "#705840" "#F8E060" shorts wide)
    (chouchou neat  "#383048" "#E8B888" "#E05898" "#583870" "#F8F8F8" shorts wide)
    (second   spiky "#885830" "#F0C098" "#80B8F0" "#3068C0" "#F8F8F8" shorts)
    (junior   neat  "#404048" "#F0C098" "#80B8F0" "#3068C0" "#F8F8F8" shorts)
    (pon      pon   "#986840" "#F0E0B8" "#C09058" "#986840" "#E8C868" shorts wide)
    (kiki     long  "#F080B8" "#F8D0A8" "#70C8E8" "#F8E060" "#F8F8F8" skirt)
    (hino     bun   "#A8A0A8" "#F8D0A8" "#4868A8" "#F8F8F8" "#F8F8F8" skirt wide)
    (sato     bun   "#C8C0C8" "#F0C8A8" "#806090" "#584868" "#F8F8F8" skirt)
    (kanzaki  bob   "#B8B8C8" "#F8D0A8" "#302838" "#302838" "#A02040" skirt)
    (kuroda   neat  "#888088" "#F0C8A8" "#F8F8F8" "#F8F8F8" "#486080" skirt)
    (moe      bob   "#887060" "#F8D0A8" "#30A060" "#404858" "#F8F8F8" skirt)
    (saeki    neat  "#484050" "#E0A880" "#384058" "#384058" "#F8F8F8" shorts)
    (tanaka   cap   "#30A060" "#F0C8A8" "#30A060" "#585060" "#F8F8F8" shorts wide)))
(defconst +people+ (length *people*))
(defun person-number (name) (or (position name *people* :key #'car :test #'same) (error "Nobody is called ~S" name)))
(defun person (name) (nth (person-number name) *people*))

;;; ---- on the court -------------------------------------------------------------------------------------------------------------------------------
;;; 24 by 32 pixels, the feet at the bottom.  A pose is: lean, how far the body sinks, left foot, right foot, the hand with the racket,
;;; the middle of the racket, the other hand.

(defparameter *poses*
  '((ready    0 1  (8 30) (16 30)  (14 18) (17 12)  (11 18))
    (run-1    1 1  (6 27) (15 30)  (18 18) (20 13)  (7 15))
    (run-2    1 0  (10 30) (18 27) (17 19) (20 15)  (8 18))
    (back     1 1  (7 30) (17 29)  (19 14) (20 7)   (7 14))
    (hit     -1 1  (6 30) (16 30)  (17 17) (20 18)  (6 17))
    (toss     0 0  (8 30) (15 30)  (17 20) (19 25)  (7 4))
    (smash    1 -1 (8 29) (15 30)  (17 7)  (19 4)   (7 17))
    (win      0 -1 (8 28) (16 28)  (18 7)  (20 4)   (5 5))
    (lose     0 3  (8 30) (15 30)  (17 24) (19 27)  (7 24))))
(defconst +poses+ (length *poses*))
(defun pose-number (name) (or (position name *poses* :key #'car :test #'same) (error "There is no pose ~S" name)))

(defun limb (c x0 y0 x1 y1 w) (line c (round x0) (round y0) (round x1) (round y1) w))
(defun court-figure (person pose near &optional (cut (eighth person)))
  "NEAR is seen from behind and full size; the others from in front, a little smaller."
  (destructuring-bind (nil lean sink foot-l foot-r hand racket other) (find pose *poses* :key #'car :test #'same)
    (new-canvas 24 32)
    (let* ((k (if near 1.0 0.84)) (hair (if (same (first person) 'kana) 'tail (second person))) ; she ties it up to play
           (wide (if (member 'wide person :test #'same) 1 0)))
      (labels ((x (v) (+ 12 (* k (- v 12)))) (y (v) (- 31 (* k (- 31 v))))
               (o (c cx cy rx ry) (oval c (x cx) (y cy) (* k rx) (* k ry)))
               (p (c &rest points) (apply #'poly c (loop for (a b) on points by #'cddr append (list (x a) (y b))))))
        (let* ((cx (+ 12 lean)) (hx (+ 12 (* 1.5 lean))) (hy (+ 8 sink)) (sy (+ 14 sink)) (by (+ 21 sink)) (arm (if near 2 2)))
          ;; what hangs behind them when they face us
          (unless near
            (case (position hair '(long tail bun) :test #'same)
              (0 (p 'h (- hx 5.5) (- hy 1) (+ hx 5) (- hy 1) (+ hx 5.5) (+ hy 9) (- hx 6) (+ hy 9)))
              (1 (p 'h (+ hx 3) (- hy 4) (+ hx 8) (- hy 3) (+ hx 7) (+ hy 6)))
              (2 (o 'h (+ hx 2) (- hy 5.5) 3 2.5))))
          ;; legs
          (loop for (fx fy) in (list foot-l foot-r) for hip in (list (- cx 2.5) (+ cx 1.5))
                do (limb 's (x hip) (y by) (x fx) (y (- fy 2)) 2) (box 'w (floor (x (- fx 1))) (floor (y (- fy 1))) 4 2) (ink-dot (floor (x fx)) (floor (y (- fy 3))) 'w))
          ;; the arm without the racket, the body, what is worn below
          (limb 's (x (- cx 4)) (y (+ sy 1)) (x (first other)) (y (second other)) arm)
          (p 't* (- cx 4 wide) sy (+ cx 3 wide) sy (+ cx 3 wide) by (- cx 3 wide) by)
          (if (same cut 'skirt)
              (p 'b (- cx 3) (- by 1) (+ cx 3) (- by 1) (+ cx 6) (+ by 4) (- cx 6) (+ by 4))
              (progn (p 'b (- cx 4 wide) (- by 1) (+ cx 3 wide) (- by 1) (+ cx 4 wide) (+ by 4) (+ cx 1) (+ by 4) cx (+ by 2) (- cx 1) (+ by 4) (- cx 4 wide) (+ by 4))))
          (limb 't* (x (- cx 4)) (y (+ sy 1)) (x (/ (+ cx cx -8 (first other)) 3)) (y (/ (+ sy sy 2 (second other)) 3)) 2)
          ;; the head
          (o (if near 'h 's) hx hy 4.7 5)
          (cond ((same hair 'pon) (o 'h (- hx 4) (- hy 3) 2 2) (o 'h (+ hx 4) (- hy 3) 2 2) (o (if near 'h 's) hx hy 5 4.6) (o 'w hx (- hy 4) 7 1.4) (o 'w hx (- hy 5) 3.6 2.4))
                (near
                 (case (position hair '(long bob tail bun band cap) :test #'same)
                   (0 (p 'h (- hx 5) (- hy 1) (+ hx 4) (- hy 1) (+ hx 5) (+ hy 10) (- hx 5) (+ hy 10)))
                   (1 (p 'h (- hx 5) (- hy 1) (+ hx 5) (- hy 1) (+ hx 5) (+ hy 5) (- hx 5) (+ hy 5)))
                   (2 (p 'h (- hx 1) (- hy 2) (+ hx 2) (- hy 2) (+ hx 3) (+ hy 9) (- hx 1) (+ hy 9)))
                   (3 (o 'h hx (- hy 5) 3 2.5))
                   (4 (box 'w (round (- hx 4)) (round (- hy 2)) 9 2)))
                 (unless (member hair '(long bob) :test #'same) (box 's (round (- hx 2)) (round (+ hy 5)) 4 1)))
                (t (let ((l (round (x (- hx 4)))) (e (round (y hy))) (m (round (x hx))))
                     (p 'h (- hx 5) (- hy 0) (- hx 5) (- hy 3) (- hx 2) (- hy 5.5) (+ hx 2) (- hy 5.5) (+ hx 5) (- hy 3) (+ hx 5) hy (+ hx 3) (- hy 2) (- hx 2) (- hy 2))
                     (case (position hair '(bob beard spiky band cap) :test #'same)
                       (0 (box 'h l (- e 2) 1 6) (box 'h (+ l 7) (- e 2) 1 6))
                       (1 (p 'h (- hx 5) (+ hy 1) (+ hx 5) (+ hy 1) (+ hx 3) (+ hy 7) (- hx 3) (+ hy 7)))
                       (2 (dolist (d '(-4 -1 2)) (ink-dot (+ m d) (- e 6) 'h)))
                       (3 (box 'w l (- e 3) 8 1))
                       (4 (box 'w (- m 1) (- e 4) 3 1)))
                     (ink-dot (- m 2) e 'k) (ink-dot (+ m 2) e 'k) (ink-dot (- m 2) (+ e 1) 'k) (ink-dot (+ m 2) (+ e 1) 'k))))
          ;; the arm with the racket is on top
          (limb 's (x (+ cx 3)) (y (+ sy 1)) (x (first hand)) (y (second hand)) arm)
          (limb 't* (x (+ cx 3)) (y (+ sy 1)) (x (/ (+ cx cx 6 (first hand)) 3)) (y (/ (+ sy sy 2 (second hand)) 3)) 2)
          (when (and (not near) (same hair 'beard)) (o 'h hx (+ hy 5) 3 2.5))
          (inked 'k)
          ;; the racket
          (let ((rx (x (first racket))) (ry (y (second racket))))
            (limb 'k (x (first hand)) (y (second hand)) rx ry 1)
            (loop for i below 20 for a = (* i 0.314) do (ink-dot (round (+ rx (* k 3 (cos a)))) (round (+ ry (* k 3.8 (sin a)))) 'h))
            (loop for i below 26 for a = (* i 0.2417) do (let ((px (round (+ rx (* k 4 (cos a))))) (py (round (+ ry (* k 4.8 (sin a)))))) (unless (at px py) (ink-dot px py 'k))))
            (ink-dot (round rx) (round ry) 's) (ink-dot (round (+ rx 1)) (round (- ry 1)) 's) (ink-dot (round (- rx 1)) (round (+ ry 1)) 's)))))
    *canvas*))

;; 24 by 32 pixels as sprites of 8 by 16: six for K S H, and four for T B W, which are only on the 16 pixels in the middle
(defun court-frame (canvas)
  (setq *canvas* canvas *wide* 24 *high* 32)
  (append (loop for (x y) in '((0 0) (8 0) (16 0) (0 16) (8 16) (16 16)) append (layer-bytes x y *layer-a*) append (layer-bytes x (+ y 8) *layer-a*))
          (loop for (x y) in '((4 0) (12 0) (4 16) (12 16)) append (layer-bytes x y *layer-b*) append (layer-bytes x (+ y 8) *layer-b*))))
(defun frame-mask (bytes)
  "A bit for each of the ten sprites that isn't empty, as two bytes."
  (let ((mask 0)) (dotimes (i 10) (when (some #'plusp (subseq bytes (* i 32) (* (1+ i) 32))) (setq mask (logior mask (ash 1 i))))) mask))
(defparameter *court-figures*
  ;; who, near or far, cut.  The first two are Kana.
  '((kana near shorts) (kana near skirt) (ren near) (ren far) (kenji far) (yui far) (mika far) (natsuki far) (aya far) (goro far) (chouchou far) (second far) (junior far) (pon far)))
(defun far-figure (name) (or (position-if (lambda (f) (and (same (first f) name) (same (second f) 'far))) *court-figures*) (error "~S does not play" name)))
(defparameter *court-frames*
  (loop for (name where cut) in *court-figures* for p = (person name)
        collect (loop for (pose) in *poses* collect (court-frame (court-figure p pose (same where 'near) (or cut (eighth p)))))))
(loop for figure in *court-figures* for frames in *court-frames* do (asset (list 'court-figure figure) (flat frames))) ; 320 bytes for each frame
(defconst +first-court-figure+ (asset-number (list 'court-figure (first *court-figures*))))
(defdata court-masks (array u16 14 9) (loop for f in *court-frames* append (mapcar #'frame-mask f)))
(unless (= (length *court-figures*) 14) (error "COURT-MASKS has 14 figures"))

(defun color-of (string) (parse-integer string :start 1 :radix 16))
(defun person-colors (p) "Twelve bytes: skin, hair, and top, bottom, white." (flat (mapcar #'color-bytes (list (fourth p) (third p) (fifth p) (sixth p) (seventh p)))))
(defdata people-colors (array u8 +people+ 10) (flat (mapcar #'person-colors *people*)) :near t)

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
(defparameter *town-figures* (cons '(kana shorts) (mapcar (lambda (p) (list (car p) (eighth p))) *people*))) ; so person N is figure N+1, and Kana in shorts is 0
(defparameter *town-frames*
  (loop for (name cut) in *town-figures*
        append (loop for side below 3 append (loop for step below 2 collect (town-frame (town-canvas (person name) cut side step))))))
(asset 'town-figures (flat (subseq *town-frames* 0 60))) (asset 'town-figures-2 (flat (subseq *town-frames* 60))) ; 128 bytes for each frame, 6 for each figure
(defconst +town-figures+ (asset-number 'town-figures))

(defun figure-sheet ()
  (let* ((sheet (make-array (* 336 (* 32 16)) :initial-element nil)))
    (flet ((paste (canvas w h px py p)
             (dotimes (y h) (dotimes (x w)
               (let ((c (aref canvas (+ x (* w y)))))
                 (when c (setf (aref sheet (+ px x (* 336 (+ py y)))) (case (position c *parts*) (0 #x181020) (1 (color-of (fourth p))) (2 (color-of (third p))) (3 (color-of (fifth p))) (4 (color-of (sixth p))) (t (color-of (seventh p)))))))))))
      (loop for (name where cut) in *court-figures* for row from 0 for p = (person name)
            do (loop for (pose) in *poses* for i from 0 do (paste (court-figure p pose (same where 'near) (or cut (eighth p))) 24 32 (* i 24) (* row 32) p)))
      (loop for (name cut) in *town-figures* for row from 0 for p = (person name)
            do (dotimes (side 3) (dotimes (step 2) (paste (town-canvas p cut side step) 16 16 (+ 224 (* 16 (+ step (* 2 side)))) (* row 17) p)))))
    (setq *canvas* sheet *wide* 336 *high* 512)))
