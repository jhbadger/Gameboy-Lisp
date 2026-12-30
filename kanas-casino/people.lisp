;;;; people.lisp -- Kana, her friends and their guests, on the floor of the casino and when they speak; and the player, who can look like anybody.
;;;;
;;;; On the map somebody is 16 by 32 pixels, four sprites.  A sprite has three colors, so there is one palette for heads (ink, skin, hair) and
;;;; one for bodies (ink, cloth, skin), and each sprite takes whichever suits it better.  The faces come from Hem & Haw; the waistcoats are new.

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
    (kuroda   neat   #x888088 #xF8D0A8 #x506078 trousers)
    (pon      pon    #x986840 #xF0E0B8 #x5070B0 trousers)
    (student  short  #x704830 #xF8D0A8 #x5070B0 trousers)
    (shopper  wavy   #x704830 #xF8D0A8 #x68A858 skirt)
    (salary   short  #x403848 #xF8D0A8 #x506078 trousers)))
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
  "Old Pon, who is not quite a person."
  (declare (ignore cut))
  (let ((y step))
    (box *ink* 5 28 2 3) (box *ink* 9 28 2 3) (oval cloth 7.5 23 6 6) (oval skin 7.5 24 3.4 4) (oval hair 7.5 (+ 13 y) 6 5)
    (unless (= side 1) (oval skin 7.5 (+ 15 y) 3.4 2.6) (box *ink* 4 (+ 12 y) 2 2) (box *ink* 9 (+ 12 y) 2 2) (box *ink* 7 (+ 14 y) 2 1))
    (when (= side 1) (oval hair 7.5 25 3 4))
    (oval #xF0E0B8 7.5 (+ 8 y) 8 2) (box #xF0E0B8 4 (+ 3 y) 8 5)))

(defun map-figure (name side step)
  (destructuring-bind (cut hair skin cloth wears) (cdr (nth (person name) *people*))
    (new-canvas 16 32)
    (if (same cut 'pon)
        (odd-figure cut hair skin cloth side step)
        (progn (when (and (/= side 1) (member cut '(long wavy big) :test #'same)) (poly hair 2 14 (if (= side 0) 13 7) 14 (if (= side 0) 13 6) 21 2 21))
               (map-body wears cloth skin side step step) (map-head cut hair skin side step)))
    (inked) *canvas*))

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

(defun sprite-colors (palettes) (loop for p in palettes append (apply #'color-bytes '(255 255 255) (mapcar #'rgb-list (append p (loop repeat (- 3 (length p)) collect *ink*))))))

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

;; whoever works here wears a black waistcoat and a bow tie of a color of their own
(defun waistcoat (tie)
  (poly #xF8F8F8 13 31 27 31 24 40 16 40) (poly #x302838 3 40 7 34 14 31 18 40) (poly #x302838 37 40 33 34 26 31 22 40)
  (poly *ink* 14 32 20 34 26 32 26 38 20 36 14 38) (poly tie 15 33 20 35 25 33 25 37 20 35 15 37))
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
  :extra (lambda () (waistcoat #xF878A8) (poly *ink* 27 8 36 2 37 12) (poly #xF05878 28 8 35 4 36 11) (poly *ink* 27 8 24 3 21 9) (poly #xF05878 26 8 24 5 22 8) (box #xFFFFFF 26 7 2 2)))
(defface mika (calm laugh sad stern shock smug) :back #xF8E8C0 :front 'long :behind 'bun :hair #x704830 :gleam #xB88058 :cloth #xF8F0F0 :trim #xF898B0
  :extra (lambda () (waistcoat #xF0B848) (loop for (x y) in '((9 37) (30 36) (33 39)) do (box #xF898B0 (- x 1) y 3 1) (box #xF898B0 x (- y 1) 1 3))))
(defface kenji (calm glad shock sad) :back #xD8F0D0 :front 'spiky :hair #x302838 :gleam #x606080 :cloth #x708040 :trim #x485828 :eyes #x503828 :specs 'square
  :extra (lambda () (waistcoat #x88B048)))
(defface yui (calm glad stern) :back #xE0D8F8 :front 'bob :behind 'bob :hair #x302840 :gleam #x7068A0 :cloth #xB0A8B8 :trim #xF8F8F8 :eyes #x5058A0 :specs 'round
  :extra (lambda () (waistcoat #xA080D8)))
(defface ren (calm glad sad) :back #xC8E0F8 :front 'short :hair #x302838 :gleam #x606080 :skin #xE8B088 :shadow #xB87858 :cloth #xF8F8F8 :trim #x3068C0 :eyes #x503828
  :extra (lambda () (waistcoat #x4070D0) (poly #xF8F8F8 9 12 31 11 31 14 9 15) (line *ink* 9 11 31 10)))
(defface natsuki (calm glad sad) :back #xC8F0F0 :front 'tail :behind 'tail :hair #xD85030 :gleam #xF89858 :skin #xF0C098 :cloth #xF8F8F8 :trim #xE84838 :eyes #x308050
  :extra (lambda () (waistcoat #x30B8B8) (line *ink* 9 11 31 11) (loop for x in '(15 25) do (oval *ink* x 10 4 3) (oval #x90E0F0 x 10 3 2) (ink-dot (- x 1) 9 #xFFFFFF))))
(defface aya (calm glad sad smug) :back #xF8C8C8 :front 'part :behind 'wavy :hair #xF0C860 :gleam #xF8F0B0 :cloth #x282030 :trim #xC82848 :eyes #x4078B0 :lips #xD02040
  :extra (lambda () (waistcoat #xD02848) (loop for (x y) in '((13 25) (15 24) (25 24) (27 25)) do (ink-dot x y #xD89878))))
(defface goro (calm glad) :back #xE8D8B8 :front 'short :hair #x604030 :gleam #x906848 :skin #xE8B888 :cloth #x487868 :trim #xF8E060 :beard #x604030 :round t :shoulders 3
  :extra (lambda () (waistcoat #x58A080)))
(defface chouchou (glad shock) :back #xF8C0E0 :front 'neat :hair #x302838 :gleam #x9050A0 :skin #xE8B888 :cloth #xE05898 :trim #xF8F8F8 :shoulders 3
  :extra (lambda () (waistcoat #xE05898) (path *ink* 1 15 24 18 23 20 24 22 23 25 24)))
(defface kiki (laugh calm) :back #xF8F0A0 :front 'long :behind 'big :hair #xF088C0 :gleam #xF8D0E8 :cloth #x70C8E8
  :extra (lambda () (waistcoat #xF088C0) (loop for x in '(9 31) do (box #xF8D020 (- x 1) 25 3 3) (box #xF8D020 x 24 1 5))))
(defface hino (calm shock) :back #xF8D8A0 :front 'neat :behind 'bun :hair #xB0A8B0 :gleam #xF0E8F0 :cloth #x4868A8 :trim #xF8F8F8 :round t :old t
  :extra (lambda () (waistcoat #x4868A8) (box #xF8F8F8 9 9 23 4) (box *ink* 9 13 23 1)))
(defface sato (calm) :back #xD0E8D8 :front 'part :behind 'bun :hair #xD8D0D8 :gleam #xF8F8F8 :cloth #x806090 :trim #xE0D0A0 :old t :specs 'round :round t)
(defface kanzaki (stern glad smug) :back #xD8D8E0 :front 'bob :behind 'bob :hair #xC0C0D0 :gleam #xF8F8F8 :cloth #x282030 :trim #x484058 :eyes #x606880 :lips #xA02040)
(defface kuroda (calm shock) :back #xD8E8C8 :front 'neat :hair #x888088 :gleam #xC8C0C8 :cloth #xF8F8F8 :trim #x486080 :specs 'square)
(defface student (calm glad sad) :back #xD8E0F0 :front 'short :hair #x604030 :gleam #x906848 :cloth #x5070B0 :trim #xF8F8F8)
(defface salary (calm sad glad) :back #xD0D8E0 :front 'neat :hair #x302838 :gleam #x606080 :cloth #x506078 :trim #xF8F8F8 :specs 'square)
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

;;; ---- the player -----------------------------------------------------------------------------------------------------------------------------------------
;;; A head and a body are assets of their own, and the colors of skin, hair and clothes are put into the palettes while the game runs.

(defparameter *cuts* '((short "SHORT") (neat "NEAT") (spiky "SPIKY") (long "LONG") (wavy "WAVY") (bob "BOB") (tail "PONYTAIL") (bun "BUN")))
(defparameter *outfits* '((suit "SUIT" 2) (gown "BALL GOWN" 0) (hoodie "HOODIE" 4) (aloha "ALOHA SHIRT" 1) (kimono "KIMONO" 5) (dress "SUNDRESS" 3) (track "TRACKSUIT" 6) (jacket "BIKER LOOK" 7)))
(defparameter *skins* '(("PORCELAIN" #xF8E0C8) ("LIGHT" #xF8D0A8) ("WARM" #xE8B080) ("OLIVE" #xC89060) ("BROWN" #xA06840) ("DEEP" #x704028)))
(defparameter *hairs* '(("BLACK" #x302838) ("BROWN" #x704830) ("RED" #xC04828) ("BLOND" #xF0C050) ("SILVER" #xC0B8C8) ("PINK" #xF088C0) ("BLUE" #x4878D8) ("GREEN" #x48A060)))
(defparameter *cloths* '(("RED" #xD03048) ("ORANGE" #xF08838) ("NAVY" #x404890) ("YELLOW" #xF0C840) ("GREEN" #x58A868) ("PURPLE" #x9058C0) ("TEAL" #x30A8B0) ("CHARCOAL" #x585068)))
(defparameter *skin-0* #xF8D0A8) (defparameter *hair-0* #x704830) (defparameter *cloth-0* #xF890B0)

(defun player-body (outfit man side step)
  "The lower half: 16 by 16, but drawn as part of 16 by 32."
  (let* ((c *cloth-0*) (s *skin-0*) (y step) (k *ink*) (a (if (= step 0) 4 (if (= side 2) 4 2))) (left (if (= side 2) (if (= step 0) 6 4) 5)) (right (if (= side 2) (if (= step 0) 7 10) 9)) (o (position outfit *outfits* :key #'car :test #'same)))
    (new-canvas 16 32)
    (flet ((leg (color x len) (box color x (- 30 len) 2 len) (box k x 29 (if (= side 2) 3 2) 2))
           (top (sleeve) (if (= side 2)
                             (progn (box c 5 (+ y 16) 6 7) (box sleeve (if (= step 0) 7 9) (+ y 17) 2 4) (box s (if (= step 0) 7 9) (+ y 20) 2 2))
                             (progn (if man (box c 3 (+ y 16) 10 7) (progn (box c 4 (+ y 16) 8 4) (box c 5 (+ y 20) 6 3)))
                                    (dolist (x '(2 12)) (box sleeve x (+ y 16) 2 4) (box s x (+ y 20) 2 2))))))
      (case o
        ((0 6) (leg c left a) (leg c right 4) (top c) (box c (if (= side 2) 5 4) 23 (if (= side 2) 6 8) 4)
         (when (= side 0) (if (= o 0) (progn (box s 7 (+ y 16) 2 2) (box k 7 (+ y 18) 2 3)) (box k 7 (+ y 16) 1 7)))
         (when (= o 6) (if (= side 2) (box s 7 24 1 4) (dolist (x '(5 10)) (box s x 23 1 5)))))
        (1 (top s) (if (= side 2) (poly c 5 22 10 22 12 30 3 30) (poly c 5 22 10 22 14 30 1 30)) (when (= side 0) (box s 6 (+ y 16) 4 1)) (when (= step 1) (box k 7 27 1 4)))
        ((2 7) (leg k left a) (leg k right 4) (top c) (box k (if (= side 2) 5 4) 23 (if (= side 2) 6 8) 4)
         (when (= side 0) (if (= o 7) (progn (box k 7 (+ y 16) 2 7) (box s 7 (+ y 16) 2 1)) (progn (box k 6 (+ y 16) 1 3) (box k 9 (+ y 16) 1 3)))))
        (3 (leg s left a) (leg s right 4) (top c) (box k (if (= side 2) 5 4) 23 (if (= side 2) 6 8) 3) (dolist (p '((5 17) (9 18) (6 21) (10 21))) (box s (first p) (+ y (second p)) 1 1)))
        (4 (top c) (if (= side 2) (box c 5 23 6 7) (box c 4 23 8 7)) (box k (if (= side 2) 5 4) (+ y 20) (if (= side 2) 6 8) 2) (box k 5 30 2 1) (box k 9 30 2 1) (when (= side 0) (box s 7 (+ y 16) 2 1) (box k 7 (+ y 17) 1 3) (box k 8 24 1 6)) (when (and (= step 1) (/= side 0)) (box k 8 25 1 5)))
        (t (leg s left a) (leg s right 4) (top s) (if (= side 2) (poly c 5 22 10 22 12 27 3 27) (poly c 4 22 11 22 14 27 1 27)))))
    (inked) *canvas*))
(defun player-head (cut side step)
  (new-canvas 16 32)
  (when (and (/= side 1) (member cut '(long wavy) :test #'same)) (poly *hair-0* 2 14 (if (= side 0) 13 7) 14 (if (= side 0) 13 6) 21 2 21) (when (= side 0) (loop for y from 16 below 32 do (box nil 4 y 8 1))))
  (map-head cut *hair-0* *skin-0* side step) (when (and (same cut 'neat) (= side 0)) (box *hair-0* 4 (+ 6 step) 8 2)) (inked)
  (loop for y from 23 below 32 do (box nil 0 y 16 1))
  *canvas*)
(defparameter *head-palette* (list *ink* *skin-0* *hair-0*)) (defparameter *body-palette* (list *ink* *skin-0* *cloth-0*))
(dolist (c *cuts*) (asset (list 'head (car c)) (loop for side below 3 append (loop for step below 2 append (values (sprite-bytes (player-head (car c) side step) 16 32 (list *head-palette*)))))))
(dolist (man '(t nil))
  (dolist (o *outfits*)
    (asset (list 'body man (car o))
           (loop for side below 3 append (loop for step below 2 append (nthcdr 64 (sprite-bytes (player-body (car o) man side step) 16 32 (list *body-palette*))))))))

;; the portrait: hair, skin and clothes in two palettes that are known beforehand
(defparameter *portrait-palettes* (list (list #xF8F8F8 *skin-0* *hair-0* *ink*) (list #xF8F8F8 *skin-0* *cloth-0* *ink*)))
(defun repainted (canvas pairs) (map 'vector (lambda (c) (let ((p (assoc c pairs))) (if p (cdr p) c))) canvas))
(defun rows-of (canvas wide from high) (subseq canvas (* wide from) (* wide (+ from high))))
(defun portrait-head (man cut)
  (let ((front (cdr (assoc cut '((short . short) (neat . neat) (spiky . spiky) (long . long) (wavy . part) (bob . bob) (tail . tail) (bun . neat)) :test #'same))) (behind (car (member cut '(long wavy bob tail bun) :test #'same))))
    (face :back #xF8F8F8 :skin *skin-0* :shadow *skin-0* :hair *hair-0* :gleam *hair-0* :eyes *ink* :cloth *skin-0* :trim *skin-0* :front front :behind behind :mood 'glad :round nil
          :extra (lambda () (loop for (x y) in '((4 5) (35 9) (3 24) (37 31)) do (box #xF8F8F8 (- x 1) y 3 3))
                   (box *ink* 17 27 6 1) (path *ink* 1 14 31 16 33) (path *ink* 1 26 31 24 33)
                   (if man (progn (path *ink* 1 17 30 22 30) (line *hair-0* 11 13 16 13 2) (line *hair-0* 23 13 28 13 2))
                       (progn (line *ink* 10 16 12 18) (line *ink* 29 16 27 18) (box *ink* 18 28 4 1)))))
    (rows-of (repainted *canvas* '((#xF0A0A0 . #xF8D0A8) (#xE87078 . #xF8F8F8))) 40 0 32)))
(defun portrait-shirt (o)
  (drawn 40 8
    (poly *ink* 1 8 5 2 13 0 27 0 35 2 39 8) (poly *cloth-0* 3 8 7 2 14 0 26 0 33 2 37 8)
    (case (position o *outfits* :key #'car :test #'same)
      (0 (poly #xF8F8F8 13 0 26 0 20 9) (poly *ink* 18 0 22 0 23 8 17 8))
      (1 (poly *skin-0* 9 0 31 0 24 5 16 5)) (2 (box *ink* 15 1 1 6) (box *ink* 24 1 1 6) (poly *skin-0* 15 0 25 0 20 3))
      (3 (poly *skin-0* 14 0 26 0 20 5) (loop for (x y) in '((8 4) (12 6) (28 3) (32 6) (25 6)) do (box #xF8F8F8 x y 2 2)))
      (4 (poly #xF8F8F8 12 0 28 0 20 7) (poly *skin-0* 14 0 26 0 20 5) (line *ink* 27 0 17 8))
      (5 (poly *skin-0* 11 0 29 0 26 4 14 4) (box *cloth-0* 11 0 2 5) (box *cloth-0* 27 0 2 5)) (6 (box *ink* 20 0 1 8) (box #xF8F8F8 13 0 4 2) (box #xF8F8F8 24 0 4 2)) (t (poly #xF8F8F8 15 0 25 0 22 8 18 8) (poly *ink* 11 0 15 0 18 6) (poly *ink* 25 0 29 0 22 6)))))
