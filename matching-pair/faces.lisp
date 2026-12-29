;;;; faces.lisp -- everybody who speaks, 40 by 40 pixels each, after the portraits in the book.
;;;;
;;;; A face is drawn in layers: hair behind, shoulders, head, eyes, mouth, hair in front, and what they are never seen without.

(in-package :gb-user)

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

(defface kana (calm glad sad) :front 'long :behind 'long :hair #x604048 :gleam #xA07880 :cloth #xF898B0 :eyes #x805030
  :extra (lambda () (poly *ink* 27 8 36 2 37 12) (poly #xF05878 28 8 35 4 36 11) (poly *ink* 27 8 24 3 21 9) (poly #xF05878 26 8 24 5 22 8) (box #xFFFFFF 26 7 2 2)))
(defface ren (calm glad sad) :back #xC8E0F8 :front 'short :hair #x302838 :gleam #x606080 :skin #xE8B088 :shadow #xB87858 :cloth #xF8F8F8 :trim #x3068C0 :eyes #x503828
  :extra (lambda () (poly #xF8F8F8 9 12 31 11 31 14 9 15) (line *ink* 9 11 31 10) (path #x302838 2 15 12 14 17 18 12)))
(defface kenji (calm glad sad) :back #xD8F0D0 :front 'spiky :hair #x302838 :gleam #x606080 :cloth #x708040 :trim #x485828 :eyes #x503828 :specs 'square)
(defface yui (calm glad sad) :back #xE0D8F8 :front 'bob :behind 'bob :hair #x302840 :gleam #x7068A0 :cloth #xB0A8B8 :trim #xF8F8F8 :eyes #x5058A0 :specs 'round)
(defface mika (calm laugh sad) :back #xF8E8C0 :front 'long :behind 'bun :hair #x885038 :gleam #xC88858 :cloth #xF8F0F0 :trim #xF898B0
  :extra (lambda () (loop for (x y) in '((9 37) (30 36) (33 39)) do (box #xF898B0 (- x 1) y 3 1) (box #xF898B0 x (- y 1) 1 3))))
(defface natsuki (calm glad stern) :back #xC8F0F0 :front 'tail :behind 'tail :hair #xD85030 :gleam #xF89858 :skin #xF0C098 :cloth #xF8F8F8 :trim #xE84838 :eyes #x308050
  :extra (lambda () (line *ink* 9 11 31 11) (loop for x in '(15 25) do (oval *ink* x 10 4 3) (oval #x90E0F0 x 10 3 2) (ink-dot (- x 1) 9 #xFFFFFF))))
(defface aya (calm glad sad) :back #xF8C8C8 :front 'part :behind 'wavy :hair #xF0C860 :gleam #xF8F0B0 :cloth #x282030 :trim #xC82848 :eyes #x4078B0 :lips #xD02040
  :extra (lambda () (loop for (x y) in '((13 25) (15 24) (25 24) (27 25)) do (ink-dot x y #xD89878))))
(defface goro (calm) :back #xE8D8B8 :front 'short :hair #x604030 :gleam #x906848 :skin #xE8B888 :cloth #x487868 :trim #xF8E060 :beard #x604030 :round t :shoulders 3
  :extra (lambda () (path #xF8E060 2 12 33 15 40) (path #xF8E060 2 28 33 25 40)))
(defface chouchou (glad) :back #xF8C0E0 :front 'neat :hair #x302838 :gleam #x9050A0 :skin #xE8B888 :cloth #xE05898 :trim #xF8F8F8 :shoulders 3
  :extra (lambda () (path *ink* 1 15 25 18 24 20 25 22 24 25 25) (poly #xF8E060 20 34 14 31 14 38) (poly #xF8E060 20 34 26 31 26 38) (box *ink* 20 32 1 5)))
(defface kiki (laugh) :back #xF8F0A0 :front 'long :behind 'big :hair #xF088C0 :gleam #xF8D0E8 :cloth #x70C8E8
  :extra (lambda () (loop for x in '(9 31) do (box #xF8D020 (- x 1) 25 3 3) (box #xF8D020 x 24 1 5))))
(defface hino (calm) :back #xF8D8A0 :front 'neat :behind 'bun :hair #xB0A8B0 :gleam #xF0E8F0 :cloth #x4868A8 :trim #xF8F8F8 :round t :old t
  :extra (lambda () (box #xF8F8F8 9 9 23 4) (box *ink* 9 13 23 1)))
(defface sato (calm) :back #xD0E8D8 :front 'part :behind 'bun :hair #xD8D0D8 :gleam #xF8F8F8 :cloth #x806090 :trim #xE0D0A0 :old t :specs 'round :round t)
(defface kanzaki (stern) :back #xD8D8E0 :front 'bob :behind 'bob :hair #xC0C0D0 :gleam #xF8F8F8 :cloth #x282030 :trim #x484058 :eyes #x606880 :lips #xA02040)
(defface kuroda (calm) :back #xD8E8C8 :front 'neat :hair #x888088 :gleam #xC8C0C8 :cloth #xF8F8F8 :trim #x486080 :specs 'square)
(defface moe (sad) :back #xE0F0D8 :front 'bob :behind 'long :hair #x887060 :gleam #xB8A090 :cloth #x30A060 :trim #xF8F8F8)
(defface saeki (stern) :back #xC8C8D8 :front 'neat :hair #x484050 :gleam #x888090 :skin #xE0A880 :cloth #x384058 :trim #xF8F8F8
  :extra (lambda () (box #x903040 19 35 3 5)))
(defface tanaka (calm) :back #xD0E8F0 :front 'bald :hair #x807078 :gleam #xF8F8F8 :cloth #x30A060 :trim #xF8F8F8 :round t :old t
  :extra (lambda () (poly *ink* 8 14 10 6 20 3 30 6 32 14) (poly #x30A060 10 13 11 7 20 4 29 7 30 13) (box #xF8F8F8 17 7 7 4)))
(defface second (stern) :back #xC8E0F8 :front 'spiky :hair #x805830 :gleam #xB89058 :cloth #xF8F8F8 :trim #x3068C0)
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
