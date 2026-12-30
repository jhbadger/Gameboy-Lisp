;;;; people.lisp -- Kana, Mika and everybody else: on the map, in a battle, and their faces when they speak.
;;;;
;;;; On the map somebody is 16 by 32 pixels, four sprites.  A sprite has three colors, so there is one palette for heads (ink, skin, hair) and
;;;; one for bodies (ink, cloth, skin), and each sprite takes whichever suits it better.

(in-package :gb-user)

(defparameter *ink* #x181020)
(defun shade (c by) (flet ((part (n) (min 255 (floor (* by (logand (ash c (- n)) 255)))))) (logior (ash (part 16) 16) (ash (part 8) 8) (part 0))))

;;; name, how the hair is cut, hair, skin, cloth, what is worn
(defparameter *people*
  '((kana     long   #x704830 #xF8D0A8 #xF890B0 skirt)
    (mika     bun    #x704830 #xF8D0A8 #xF0E8D8 skirt)
    (kenji    spiky  #x403848 #xF8D0A8 #x789048 trousers)
    (yui      bob    #x403848 #xF8D0A8 #xA890C8 skirt)
    (ren      neat   #x403848 #xE8B088 #xF8F8F8 trousers)
    (natsuki  tail   #xD85030 #xE8B088 #x48C0C0 shorts)
    (aya      wavy   #xF0C050 #xF8D0A8 #xC82848 skirt)
    (goro     beard  #x704830 #xE8B088 #x487868 trousers)
    (chouchou neat   #x403848 #xE8B088 #xF060A0 trousers)
    (kiki     big    #xF088C0 #xF8D0A8 #x50A8E8 skirt)
    (hino     bun    #xB0A8B0 #xF8D0A8 #x4868A8 skirt)
    (sato     bun    #xB0A8B0 #xF8D0A8 #x806090 skirt)
    (kanzaki  bob    #xB0A8B0 #xF8D0A8 #x404050 skirt)
    (kuroda   neat   #x888088 #xF8D0A8 #xF8F8F8 trousers)
    (pon      pon    #x986840 #xF0E0B8 #x5070B0 trousers)
    (haber    stand  #xA06030 #xF8F0E0 #x7048A0 stand)
    (baroness crown  #xF0C050 #xF8F0E0 #xA02870 gown)
    (sock     sock   #xE05050 #xF8F0E0 #xE05050 sock)
    (king     sock   #x4078D0 #xF8F0E0 #x4078D0 sock)
    (queen    sock   #x9048B0 #xF8E8B0 #x9048B0 sock)
    (duck     duck   #xF0B030 #xF8F8F8 #xF8F8F8 duck)
    (cat      cat    #xE89848 #xF8F0E0 #xE89848 cat)
    (student  short  #x704830 #xF8D0A8 #x5070B0 trousers)
    (shopper  wavy   #x704830 #xF8D0A8 #x68A858 skirt)))
(defun person (name) (or (position name *people* :key #'car :test #'same) (error "Nobody is called ~S" name)))

;;; ---- on the map -----------------------------------------------------------------------------------------------------------------------------------

(defun map-head (cut hair skin side y)
  "SIDE is 0 down, 1 up, 2 to the right; Y moves it down."
  (flet ((h (cx cy rx ry) (oval hair cx (+ cy y) rx ry)) (s (cx cy rx ry) (oval skin cx (+ cy y) rx ry)) (p (c &rest pts) (apply #'poly c (loop for (a b) on pts by #'cddr append (list a (+ b y))))))
    (case (position cut '(bun spiky big tail) :test #'same)
      (0 (h (if (= side 2) 5 7.5) 3 2.8 2.6))
      (1 (loop for x in '(2 5 8 11) do (p hair x 6 (+ x 1.5) 0 (+ x 3) 6)))
      (2 (h 3 11 3 5) (h 12 11 3 5))
      (3 (if (= side 2) (p hair 4 7 0 9 0 17 3 13) (h 13 11 2 4))))
    (h 7.5 9.5 6 5.6)
    (when (member cut '(long wavy big) :test #'same) (case side (2 (p hair 2 9 8 9 6 21 2 21)) (1 (p hair 1 9 14 9 14 21 1 21)) (t (p hair 1 9 14 9 14 15 1 15))))
    (when (same cut 'bob) (p hair 1 9 14 9 14 15 1 15))
    (case side
      (0 (s 7.5 11.6 4.6 3.9)
       (unless (same cut 'neat) (p hair 3 8 12 8 11 10 9 9 7 11 5 9 4 11))
       (box *ink* 5 (+ y 11) 1 3) (box *ink* 10 (+ y 11) 1 3)
       (when (same cut 'beard) (p hair 3 13 12 13 10 17 5 17) (box *ink* 6 (+ y 14) 4 1)))
      (1 (when (member cut '(neat short spiky beard) :test #'same) (box skin 5 (+ y 14) 6 1)))
      (t (s 9.6 11.6 3.6 3.8) (p hair 6 7 12 7 12 9 9 10 8 13 6 12) (box *ink* 10 (+ y 11) 1 3)
         (when (same cut 'beard) (p hair 7 13 13 13 11 17 8 17))))))

(defun map-body (cut cloth skin side step y)
  (flet ((leg (c x len) (box c x (- 30 len) 2 len) (box *ink* x 29 (if (= side 2) 3 2) 2)))
    (let* ((a (if (= step 0) 4 (if (= side 2) 4 2))) (c (if (same cut 'trousers) #x383050 skin)) (left (if (= side 2) (if (= step 0) 6 4) 5)) (right (if (= side 2) (if (= step 0) 7 10) 9)))
      (leg c left a) (leg c right 4)
      (if (= side 2)
          (progn (box cloth 5 (+ y 16) 6 7) (box skin (if (= step 0) 7 9) (+ y 18) 2 4))
          (progn (box cloth 4 (+ y 16) 8 7) (box cloth 2 (+ y 16) 2 3) (box cloth 12 (+ y 16) 2 3) (box skin 2 (+ y 19) 2 3) (box skin 12 (+ y 19) 2 3)))
      (case (position cut '(skirt shorts trousers) :test #'same)
        (0 (if (= side 2) (poly cloth 5 22 10 22 12 26 3 26) (poly cloth 4 22 11 22 13 26 2 26)))
        (1 (box cloth 4 23 8 3))
        (t (box #x383050 (if (= side 2) 5 4) 23 (if (= side 2) 6 8) 5))))))

(defun odd-figure (cut hair skin cloth side step)
  "Those who are not quite people."
  (let ((y step))
    (case (position cut '(stand gown sock duck cat pon) :test #'same)
      (0 (box hair 7 4 2 24) (loop for (x h) in '((2 6) (12 6) (3 10) (11 10)) do (line hair 7 (+ h 4) x h 2)) (oval hair 7.5 4 2 2)
       (poly cloth 4 (+ 14 y) 11 (+ 14 y) 13 25 2 25) (line hair 7 27 3 30 2) (line hair 8 27 11 30 2)
       (unless (= side 1) (box skin 5 16 6 4) (box *ink* 6 17 1 2) (box *ink* 9 17 1 2)))
      (1 (oval skin 7.5 (+ 9 y) 4.6 5) (poly hair 3 (+ 6 y) 3 (+ 1 y) 5 (+ 4 y) 7 (+ 0 y) 10 (+ 4 y) 12 (+ 1 y) 12 (+ 6 y))
       (poly cloth 5 (+ 15 y) 10 (+ 15 y) 15 30 0 30) (box skin 2 (+ 18 y) 2 3) (box skin 12 (+ 18 y) 2 3)
       (case side (0 (box *ink* 5 (+ 9 y) 1 2) (box *ink* 9 (+ 9 y) 1 2) (box #xA02870 7 (+ 12 y) 2 1)) (2 (box *ink* 10 (+ 9 y) 1 2))))
      (2 (box cloth 4 (+ 10 y) 8 15) (oval cloth 7.5 (+ 11 y) 4 3) (poly cloth 4 22 (if (= side 2) 15 13) 25 (if (= side 2) 15 13) 30 4 30) (box skin 4 (+ 10 y) 8 2) (box skin 4 (+ 14 y) 8 1)
       (unless (= side 1) (box skin 5 (+ 17 y) 3 3) (box skin 9 (+ 17 y) 3 3) (box *ink* 6 (+ 18 y) 1 2) (box *ink* 10 (+ 18 y) 1 2)))
      (3 (oval cloth 7 25 6 4) (oval cloth (if (= side 2) 10 7.5) (+ 18 y) 3.4 3.4) (unless (= side 1) (box hair (if (= side 2) 13 6) (+ 19 y) 3 2)) (box *ink* (if (= side 2) 11 5) (+ 17 y) 1 1) (when (= side 0) (box *ink* 9 (+ 17 y) 1 1)) (box hair 5 29 2 2) (box hair 9 29 2 2))
      (4 (oval cloth 7.5 26 5 4) (oval cloth 7.5 (+ 19 y) 5 4) (poly cloth 3 (+ 18 y) 3 (+ 13 y) 7 (+ 16 y)) (poly cloth 12 (+ 18 y) 12 (+ 13 y) 8 (+ 16 y))
       (unless (= side 1) (oval skin 7.5 (+ 21 y) 2.6 1.6) (box *ink* 5 (+ 18 y) 1 2) (box *ink* 10 (+ 18 y) 1 2) (box *ink* 7 (+ 20 y) 2 1)) (line cloth 13 28 15 22 1))
      (t (box *ink* 5 28 2 3) (box *ink* 9 28 2 3) (oval cloth 7.5 23 6 6) (oval skin 7.5 24 3.4 4) (oval hair 7.5 (+ 13 y) 6 5)
         (unless (= side 1) (oval skin 7.5 (+ 15 y) 3.4 2.6) (box *ink* 4 (+ 12 y) 2 2) (box *ink* 9 (+ 12 y) 2 2) (box *ink* 7 (+ 14 y) 2 1))
         (when (= side 1) (oval hair 7.5 25 3 4))
         (oval #xF0E0B8 7.5 (+ 8 y) 8 2) (box #xF0E0B8 4 (+ 3 y) 8 5)))))

(defun map-figure (name side step)
  (destructuring-bind (cut hair skin cloth wears) (cdr (nth (person name) *people*))
    (new-canvas 16 32)
    (if (member cut '(stand crown sock duck cat pon) :test #'same)
        (odd-figure (if (same cut 'crown) 'gown cut) hair skin cloth side step)
        (progn (when (and (/= side 1) (member cut '(long wavy big) :test #'same)) (poly hair 2 14 (if (= side 0) 13 7) 14 (if (= side 0) 13 6) 21 2 21))
               (map-body wears cloth skin side step step) (map-head cut hair skin side step)))
    (inked) *canvas*))

;;; ---- in a battle ----------------------------------------------------------------------------------------------------------------------------------
;;; 24 by 32, facing right.  A pose is where the head, hands and feet are.

(defparameter *poses*
  ;; name, head x and y, hands, feet, face
  '((idle  11 10 (5 23) (17 22) (8 30) (15 30) open)   (idle2 11 11 (5 24) (17 23) (8 30) (15 30) open)
    (run   13 10 (4 20) (19 20) (4 27) (19 29) open)   (run2  13 11 (6 24) (17 24) (9 30) (13 27) open)
    (jump  12 9 (3 14) (21 13) (8 26) (16 25) glad)    (fall  12 10 (2 17) (21 17) (9 31) (14 31) open)
    (wind  9 10 (2 15) (6 14) (7 30) (15 30) stern)    (strike 14 11 (21 20) (22 18) (5 30) (17 30) stern)
    (hurt  8 11 (3 18) (18 16) (11 30) (18 28) hurt)   (cheer 12 9 (3 12) (20 11) (8 30) (15 30) glad)
    (lift  12 11 (7 14) (17 14) (7 30) (17 30) stern)  (speech 11 10 (5 23) (21 15) (8 30) (15 30) glad)
    (down  0 0 nil nil nil nil hurt) (folded 0 0 nil nil nil nil open)))
(defun pose (name) (or (position name *poses* :key #'car :test #'same) (error "There is no pose ~S" name)))

(defun fighter-face (hair skin x y how)
  (oval skin (+ x 2) (+ y 1.8) 4.6 4.2)
  (poly hair (- x 5) (- y 3) (+ x 6) (- y 3) (+ x 6) (- y 0.4) (+ x 3) (- y 2) (+ x 1) (+ y 0.4) (- x 2) (- y 1) (- x 3) (+ y 3) (- x 5) (+ y 3))
  (loop for e in '(1 5)
        do (if (same how 'hurt) (progn (ink-dot (+ x e -1) y *ink*) (ink-dot (+ x e) (+ y 1) *ink*) (ink-dot (+ x e -1) (+ y 2) *ink*)) (box *ink* (+ x e) (if (same how 'glad) (+ y 1) y) 1 (if (same how 'glad) 2 3))))
  (case (position how '(glad stern hurt) :test #'same)
    (0 (box *ink* (+ x 2) (+ y 4) 3 2)) (1 (box *ink* (+ x 2) (+ y 4) 3 1)) (2 (box *ink* (+ x 2) (+ y 4) 2 2)) (t (box *ink* (+ x 3) (+ y 4) 1 1))))
(defun fighter (name pose)
  (destructuring-bind (cut hair skin cloth wears) (cdr (nth (person name) *people*))
    (declare (ignore wears))
    (destructuring-bind (what hx hy hand-1 hand-2 foot-1 foot-2 how) (nth (pose pose) *poses*)
      (new-canvas 24 32)
      (cond ((same what 'down)
             (poly cloth 9 24 18 22 18 30 9 30) (box skin 18 24 5 2) (box skin 18 28 5 2) (oval hair 6 26 6 5) (fighter-face hair skin 5 25 'hurt))
            ((same what 'folded)                ; a shirt, on a shelf
             (box cloth 2 19 20 12) (oval hair 12 20 7 5) (fighter-face hair skin 11 20 'open) (box cloth 2 25 20 6) (box *ink* 2 27 20 1) (box *ink* 12 25 1 2))
            (t (let ((bx (floor (+ hx 11) 2)))
                 (line skin bx 25 (first foot-1) (- (second foot-1) 2) 2) (line skin (+ bx 2) 25 (first foot-2) (- (second foot-2) 2) 2)
                 (box *ink* (first foot-1) (- (second foot-1) 1) 4 2) (box *ink* (first foot-2) (- (second foot-2) 1) 4 2)
                 (line skin (- bx 2) 17 (first hand-1) (second hand-1) 2)
                 (poly cloth (- bx 3) 16 (+ bx 4) 16 (+ bx 5) 22 (+ bx 7) 26 (- bx 6) 26 (- bx 4) 22)
                 (if (same cut 'bun) (progn (box *ink* (- bx 3) 21 8 1)) (box *ink* (- bx 5) 25 0 1))
                 ;; the head
                 (if (same cut 'bun) (oval hair (- hx 4) (- hy 7) 3.4 3) (poly hair (- hx 7) hy (- hx 1) hy (- hx 2) (+ hy 12) (- hx 8) (+ hy 11)))
                 (oval hair hx hy 6.8 6.4) (fighter-face hair skin hx hy how)
                 (unless (same cut 'bun) (poly cloth (- hx 4) (- hy 6) (- hx 9) (- hy 9) (- hx 9) (- hy 3)) (poly cloth (- hx 4) (- hy 6) (+ hx 0) (- hy 9) (+ hx 0) (- hy 4)))
                 (line skin (+ bx 2) 17 (first hand-2) (second hand-2) 2))))
      (inked) *canvas*)))

;;; ---- sprites in palettes ----------------------------------------------------------------------------------------------------------------------------

(defun sprite-heaps (canvas wide high)
  (setq *canvas* canvas *wide* wide *high* high)
  (loop for y from 0 below high by 16 append (loop for x from 0 below wide by 8 collect (add-heaps (tile-heap x y) (tile-heap x (+ y 8))))))
(defun sprite-bytes (canvas wide high palettes)
  "The tiles of a figure in sprites of 8 by 16, row by row, and the palette of each."
  (let* ((which (loop for h in (sprite-heaps canvas wide high) collect (if h (best-palette h palettes) 0))) (rest which))
    (values (loop for y from 0 below high by 16
                  append (loop for x from 0 below wide by 8
                               append (let ((p (cons nil (nth (pop rest) palettes)))) (append (tile-bytes x y p) (tile-bytes x (+ y 8) p)))))
            which)))

;; the sisters have the first three sprite palettes to themselves, wherever they are
(defparameter *sister-palettes* (list (list *ink* #xF8D0A8 #x704830) (list *ink* #xF8D0A8 #xF890B0) (list *ink* #xF8D0A8 #xF0E8D8)))
(defun sprite-colors (palettes) (loop for p in palettes append (apply #'color-bytes '(255 255 255) (mapcar #'rgb-list (append p (loop repeat (- 3 (length p)) collect *ink*))))))

;;; An asset for each sister: 6 frames on the map with 4 palettes each, and 14 poses with 6.
(dolist (who '(kana mika))
  (let ((own (if (same who 'kana) (list (first *sister-palettes*) (second *sister-palettes*)) (list (first *sister-palettes*) (third *sister-palettes*)))) (n (if (same who 'kana) 1 2)))
    (flet ((pack (canvases wide high key)
             (let ((tiles nil) (flags nil))
               (dolist (c canvases) (multiple-value-bind (b w) (sprite-bytes c wide high own) (push b tiles) (push (mapcar (lambda (p) (if (= p 0) 0 n)) w) flags)))
               (asset (list key who) (append (flat (reverse tiles)) (flat (reverse flags)))))))
      (pack (loop for side below 3 append (loop for step below 2 collect (map-figure who side step))) 16 32 'walk)
      (pack (loop for p in *poses* collect (fighter who (car p))) 24 32 'fight))))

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


(defface kana (calm glad sad stern shock smug) :front 'long :behind 'long :hair #x704830 :gleam #xA87858 :cloth #xF898B0 :eyes #x805030
  :extra (lambda () (poly *ink* 27 8 36 2 37 12) (poly #xF05878 28 8 35 4 36 11) (poly *ink* 27 8 24 3 21 9) (poly #xF05878 26 8 24 5 22 8) (box #xFFFFFF 26 7 2 2)))
(defface mika (calm laugh sad stern shock smug) :back #xF8E8C0 :front 'long :behind 'bun :hair #x704830 :gleam #xB88058 :cloth #xF8F0F0 :trim #xF898B0
  :extra (lambda () (loop for (x y) in '((9 37) (30 36) (33 39)) do (box #xF898B0 (- x 1) y 3 1) (box #xF898B0 x (- y 1) 1 3))))
(defface kenji (calm glad shock) :back #xD8F0D0 :front 'spiky :hair #x302838 :gleam #x606080 :cloth #x708040 :trim #x485828 :eyes #x503828 :specs 'square)
(defface yui (calm glad) :back #xE0D8F8 :front 'bob :behind 'bob :hair #x302840 :gleam #x7068A0 :cloth #xB0A8B8 :trim #xF8F8F8 :eyes #x5058A0 :specs 'round)
(defface ren (calm glad) :back #xC8E0F8 :front 'short :hair #x302838 :gleam #x606080 :skin #xE8B088 :shadow #xB87858 :cloth #xF8F8F8 :trim #x3068C0 :eyes #x503828
  :extra (lambda () (poly #xF8F8F8 9 12 31 11 31 14 9 15) (line *ink* 9 11 31 10)))
(defface natsuki (calm glad shock) :back #xC8F0F0 :front 'tail :behind 'tail :hair #xD85030 :gleam #xF89858 :skin #xF0C098 :cloth #xF8F8F8 :trim #xE84838 :eyes #x308050
  :extra (lambda () (line *ink* 9 11 31 11) (loop for x in '(15 25) do (oval *ink* x 10 4 3) (oval #x90E0F0 x 10 3 2) (ink-dot (- x 1) 9 #xFFFFFF))))
(defface aya (calm glad stern) :back #xF8C8C8 :front 'part :behind 'wavy :hair #xF0C860 :gleam #xF8F0B0 :cloth #x282030 :trim #xC82848 :eyes #x4078B0 :lips #xD02040
  :extra (lambda () (loop for (x y) in '((13 25) (15 24) (25 24) (27 25)) do (ink-dot x y #xD89878))))
(defface goro (calm glad) :back #xE8D8B8 :front 'short :hair #x604030 :gleam #x906848 :skin #xE8B888 :cloth #x487868 :trim #xF8E060 :beard #x604030 :round t :shoulders 3)
(defface chouchou (glad shock) :back #xF8C0E0 :front 'neat :hair #x302838 :gleam #x9050A0 :skin #xE8B888 :cloth #xE05898 :trim #xF8F8F8 :shoulders 3
  :extra (lambda () (path *ink* 1 15 24 18 23 20 24 22 23 25 24)))
(defface kiki (laugh) :back #xF8F0A0 :front 'long :behind 'big :hair #xF088C0 :gleam #xF8D0E8 :cloth #x70C8E8
  :extra (lambda () (loop for x in '(9 31) do (box #xF8D020 (- x 1) 25 3 3) (box #xF8D020 x 24 1 5))))
(defface hino (calm shock) :back #xF8D8A0 :front 'neat :behind 'bun :hair #xB0A8B0 :gleam #xF0E8F0 :cloth #x4868A8 :trim #xF8F8F8 :round t :old t
  :extra (lambda () (box #xF8F8F8 9 9 23 4) (box *ink* 9 13 23 1)))
(defface sato (calm) :back #xD0E8D8 :front 'part :behind 'bun :hair #xD8D0D8 :gleam #xF8F8F8 :cloth #x806090 :trim #xE0D0A0 :old t :specs 'round :round t)
(defface kanzaki (stern glad) :back #xD8D8E0 :front 'bob :behind 'bob :hair #xC0C0D0 :gleam #xF8F8F8 :cloth #x282030 :trim #x484058 :eyes #x606880 :lips #xA02040)
(defface kuroda (calm shock) :back #xD8E8C8 :front 'neat :hair #x888088 :gleam #xC8C0C8 :cloth #xF8F8F8 :trim #x486080 :specs 'square)
(defface baroness (smug stern shock sad glad) :back #xC890C0 :skin #xF8F0E8 :shadow #xC8B0B8 :front 'part :behind 'big :hair #xF0F0F0 :gleam #xF8D860 :cloth #xA02870 :trim #xF8D860 :eyes #xA02870 :lips #xC02050
  :extra (lambda () (poly *ink* 10 7 9 0 14 3 20 -1 26 3 31 0 30 7) (poly #xF8D060 11 6 11 2 15 5 20 1 25 5 29 2 29 6) (box #xE03058 19 4 3 2)
                    (box *ink* 20 9 1 4) (box #xFFFFFF 2 30 13 8) (rim *ink* 2 30 13 8) (box #xC02050 4 32 9 1) (box #xC02050 4 35 6 1)))
(defun draw-haber (mood)
  "A coat stand with a hat, and what he thinks is a face."
  (new-canvas 40 40 #xC8C0E8)
  (loop for (x0 y0 x1 y1) in '((20 12 5 4) (20 12 35 4) (20 16 7 13) (20 16 33 13)) do (line *ink* x0 y0 x1 y1 4) (line #xB87840 (+ x0 1) (+ y0 1) (+ x1 1) (+ y1 1) 2))
  (loop for (x y) in '((6 4) (36 4)) do (oval *ink* x y 3 3) (oval #xE0A860 x y 2 2))
  (box *ink* 17 4 7 36) (box #xB87840 18 5 5 35)
  (poly *ink* 5 40 8 30 32 30 35 40) (poly #x7048A0 6 40 9 31 31 31 34 40) (poly #xF8D860 15 31 20 37 25 31)
  (box *ink* 8 14 24 15) (box #xF8F8F0 9 15 22 13)
  (loop for x in '(12 23) do (if (same mood 'glad) (path *ink* 1 x 21 (+ x 2) 18 (+ x 4) 21) (progn (box *ink* (+ x 1) 18 3 4) (box #xFFFFFF (+ x 1) 18 1 1) (if (= x 12) (line *ink* 12 16 16 17) (line *ink* 27 16 23 17)))))
  (case (position mood '(glad shock) :test #'same) (0 (poly *ink* 15 23 25 23 22 27 18 27)) (1 (oval *ink* 20 25 2.6 2)) (t (path *ink* 1 14 25 17 24 20 25 23 24 26 25)))
  (poly *ink* 9 9 13 1 27 1 31 9) (poly #x504070 11 8 14 2 26 2 29 8) (box *ink* 6 9 28 2) (box #xF8D860 13 6 15 2)
  *canvas*)
(dolist (m '(stern glad shock)) (setq *faces* (append *faces* (list (cons (list 'haber m) (draw-haber m))))))
(defun draw-sock-face (cloth stripe crown mood)
  (new-canvas 40 40 #xB8E0D8)
  (shape *ink* '(10 6 30 6 31 40 9 40) 1) (poly cloth 10 6 30 6 31 40 9 40) (box stripe 10 6 21 3) (box stripe 10 11 21 2) (box stripe 9 33 23 2)
  (loop for x in '(12 22) do (oval *ink* (+ x 3) 20 4.6 5) (oval #xFFFFFF (+ x 3) 20 3.6 4) (box *ink* (+ x 3) 19 2 4))
  (case (position mood '(sad glad) :test #'same) (0 (path *ink* 1 16 30 20 28 24 30)) (t (poly *ink* 15 27 25 27 22 31 18 31)))
  (when crown (poly *ink* 9 8 8 -1 14 3 20 -2 26 3 32 -1 31 8) (poly #xF8D060 10 7 10 1 15 5 20 0 25 5 30 1 30 7))
  *canvas*)
(setq *faces* (append *faces* (list (cons '(king calm) (draw-sock-face #x4078D0 #xF8F0E0 t 'sad)) (cons '(king glad) (draw-sock-face #x4078D0 #xF8F0E0 t 'glad)) (cons '(queen calm) (draw-sock-face #x9048B0 #xF8D060 t 'sad)) (cons '(queen glad) (draw-sock-face #x9048B0 #xF8D060 t 'glad))
                                    (cons '(sock calm) (draw-sock-face #xE05050 #xF8F0E0 nil 'sad)) (cons '(sock glad) (draw-sock-face #xE05050 #xF8F0E0 nil 'glad)))))
(defface student (calm glad) :back #xD8E0F0 :front 'short :hair #x604030 :gleam #x906848 :cloth #x5070B0 :trim #xF8F8F8)
(defface shopper (calm shock) :back #xE0F0D0 :front 'part :behind 'wavy :hair #x604030 :gleam #x906848 :cloth #x68A858 :trim #xF8F8F8)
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


(defconst +faces+ (length *faces*))
(defun face-number (name &optional mood)
  (or (position-if (lambda (f) (and (same (caar f) name) (or (null mood) (same (cadar f) mood)))) *faces*) (error "~S has no face ~S" name mood)))
;; 400 bytes of tiles, 25 numbers of palettes and 16 bytes of colors
(loop for (key . canvas) in *faces*
      do (setq *canvas* canvas *wide* 40 *high* 40)
         (let* ((palettes (some-palettes (picture-heaps 40 40) 2)) (which nil)
                (tiles (loop for y from 0 below 40 by 8
                             append (loop for x from 0 below 40 by 8 append (let ((p (best-palette (tile-heap x y) palettes))) (push (+ p 6) which) (tile-bytes x y (nth p palettes)))))))
           (asset (cons 'face key) (append tiles (nreverse which) (palette-bytes palettes)))))

(defun sheet (canvases wide high across)
  "Many small canvases on a large one, for a look."
  (let* ((n (length canvases)) (sheet-wide (* wide across)) (sheet (make-array (* sheet-wide high (ceiling n across)) :initial-element nil)))
    (loop for c in canvases for k from 0
          do (dotimes (y high) (dotimes (x wide) (setf (aref sheet (+ (* wide (mod k across)) x (* sheet-wide (+ y (* high (floor k across)))))) (aref c (+ x (* wide y)))))))
    (setq *canvas* sheet *wide* sheet-wide *high* (* high (ceiling n across)))))
