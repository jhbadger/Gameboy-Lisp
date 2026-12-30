;;;; things.lisp -- what one meets on the way: trees and lamps, boxes, buttons, pads and puddles, and what gets thrown.
;;;;
;;;; Beside the road, things have three colors that belong to the place: K ink, A and B.  On the road all of them have K, R red and W cream.
;;;; The tiles for sprites in the first bank of video memory: 0 to 51 what stands beside the road, 52 to 127 the small things; 128 to 133 a flag.
;;;; In the second bank: 0 to 59 whoever is driven, 60 to 249 the five others, 250 to 255 smoke and sparks.

(in-package :gb-user)

(defparameter *place-layer* '(nil k a b)) (defparameter *thing-layer* '(nil k r w))
(defun outlined () (inked 'k))

(defparameter *beside*
  ;; for each place the colors A and B, the large thing, and the lesser one
  (list
   (list 'avenue "#F090B8" "#F8D0E0"
         (lambda () (poly 'k 13 32 14 18 18 18 19 32) (oval 'a 16 11 14 9) (oval 'a 16 7 9 6) (oval 'b 11 8 5 3) (oval 'b 20 6 4 2) (oval 'b 22 12 4 2) (outlined))
         (lambda () (box 'k 15 8 3 24) (box 'b 12 3 9 7) (outlined) (box 'a 11 1 11 2) (box 'k 13 30 7 2)))
   (list 'river "#50A048" "#A0D870"
         (lambda () (poly 'k 14 32 15 14 18 14 19 32) (oval 'a 16 9 13 8) (loop for x in '(3 6 10 14 18 22 26 28) for h in '(20 24 22 18 19 23 25 21) do (line 'a x 9 x h 2)) (oval 'b 12 6 6 3) (line 'b 7 10 7 19) (line 'b 23 10 23 20) (outlined))
         (lambda () (oval 'a 16 23 12 9) (oval 'b 12 19 5 3) (outlined)))
   (list 'shops "#E04038" "#F8E8A0"
         (lambda () (box 'k 15 2 3 30) (box 'k 6 3 20 2) (oval 'a 8 12 5 7) (oval 'b 8 12 2.4 5) (oval 'a 24 12 5 7) (oval 'b 24 12 2.4 5) (outlined) (box 'k 5 5 7 1) (box 'k 21 5 7 1))
         (lambda () (box 'a 6 4 20 28) (box 'b 9 7 11 13) (loop for x in '(9 13 17) do (box 'k x 9 3 4) (box 'a x 15 3 4)) (box 'k 9 23 14 5) (box 'b 22 9 2 4) (outlined)))
   (list 'arcade "#F040B8" "#40E0F0"
         (lambda () (box 'k 14 14 5 18) (box 'b 15 14 2 18) (poly 'a 16 0 28 9 16 18 4 9) (poly 'k 16 4 23 9 16 14 9 9) (poly 'b 16 6 20 9 16 12 12 9) (outlined))
         (lambda () (poly 'a 8 2 25 2 25 32 8 32) (box 'k 10 4 13 3) (box 'b 10 9 13 9) (box 'k 13 11 3 3) (box 'k 18 14 3 2) (box 'k 8 20 17 4) (box 'b 11 21 2 2) (box 'b 18 21 2 2) (box 'k 13 26 7 4) (outlined)))
   (list 'laundry "#F85878" "#F8F8F8"
         (lambda () (box 'k 3 4 2 28) (box 'k 27 4 2 28) (box 'k 3 5 26 1) (box 'b 6 6 9 13) (box 'a 17 6 9 9) (box 'a 6 9 9 2) (box 'a 6 14 9 2) (poly 'a 17 14 25 14 27 20 15 20) (outlined))
         (lambda () (poly 'a 6 18 26 18 23 32 9 32) (loop for x in '(10 15 20) do (box 'b x 20 2 10)) (oval 'b 12 15 6 4) (oval 'b 21 16 5 4) (outlined)))
   (list 'alley "#A87048" "#D8A870"
         (lambda () (box 'a 2 16 16 16) (box 'b 4 18 12 2) (line 'b 4 29 14 21 2) (box 'a 15 18 15 14) (box 'k 15 18 1 14) (box 'b 18 20 10 2) (box 'a 8 2 15 14) (box 'b 10 4 11 2) (line 'b 10 13 19 7 2) (outlined))
         (lambda () (oval 'a 16 14 13 11) (box nil 0 15 32 12) (box 'k 15 13 2 17) (box 'k 17 29 3 2) (line 'b 9 13 14 5) (line 'b 22 13 18 5) (outlined)))
   (list 'lanterns "#F88830" "#F8F0A0"
         (lambda () (box 'k 15 1 3 31) (box 'a 8 3 17 17) (box 'b 11 6 11 11) (box 'k 16 3 1 17) (box 'k 8 11 17 1) (outlined) (box 'k 7 1 19 2))
         (lambda () (box 'a 9 16 14 13) (box 'b 12 18 8 9) (box 'k 8 29 16 3) (outlined)))
   (list 'capsule "#F05878" "#F8F8F8"
         (lambda () (oval 'b 16 17 14 14) (dotimes (y 15) (dotimes (x 32) (when (at x (+ y 17)) (ink-dot x (+ y 17) 'a)))) (box 'k 2 16 29 2) (oval 'a 11 9 3 2) (outlined))
         (lambda () (box 'b 15 14 3 18) (oval 'a 16 9 8 8) (oval 'b 16 9 5 5) (oval 'a 16 9 2.4 2.4) (outlined)))))
(defun drawn (draw) (new-canvas 32 32) (funcall draw) (copy-seq *canvas*))
(defun sizes-of (canvas sizes layer &optional (w 32) (h 32)) (loop for (a b) in sizes append (progn (shrunk canvas w h a b) (sprite-bytes layer))))
(dolist (b *beside*)
  (asset (list 'beside (first b)) (append (sizes-of (drawn (fourth b)) '((32 32) (24 24) (16 16) (8 8)) *place-layer*) (sizes-of (drawn (fifth b)) '((24 24) (16 16) (8 8)) *place-layer*))))
(defdata beside-colors (array u8 8 6) (loop for b in *beside* append (color-bytes (rgb-list *ink*) (second b) (third b))) :near t)

;;; ---- on the road, 32 by 32 -------------------------------------------------------------------------------------------------------------------------

(defun gift () (box 'w 4 6 24 24) (box 'r 4 6 24 5) (box 'r 13 6 6 24) (outlined) (box 'k 4 11 24 1) (box 'w 14 14 4 2) (poly 'r 15 6 6 0 5 5) (poly 'r 17 6 26 0 27 5) (outlined))
(defun big-button () (oval 'k 16 16 15.5) (oval 'r 16 16 14) (oval 'w 16 16 10.4) (oval 'r 16 16 9) (loop for (x y) in '((12 12) (20 12) (12 20) (20 20)) do (oval 'k x y 2.2)))
(defun pad () (poly 'k 0 32 5 20 27 20 32 32) (poly 'r 2 31 6 21 26 21 30 31) (poly 'w 16 21 22 26 18 26 16 24 14 26 10 26) (poly 'w 16 26 23 31 19 31 16 29 13 31 9 31))
(defun puddle () (oval 'k 16 27 16 5) (oval 'w 16 27 14 3.6) (oval 'k 18 28 10 2.2) (box 'w 8 25 5 1))
(defun sock () (poly 'w 10 4 20 4 20 18 28 23 26 30 12 30 10 22) (box 'r 10 4 11 4) (box 'r 10 11 11 3) (poly 'r 22 20 28 23 26 30 21 30) (outlined))
(defun needle () (path 'w 2 22 3 9 28) (oval 'w 22 5 3) (ink-dot 22 5 'k) (ink-dot 23 5 'k) (outlined) (path 'r 2 22 5 28 12 20 18 27 26) )
(defun turn-sign () (box 'k 7 20 3 12) (box 'k 22 20 3 12) (box 'k 0 2 32 20) (box 'w 2 4 28 16) (poly 'r 6 5 13 5 20 12 13 19 6 19 13 12) (poly 'r 16 5 21 5 28 12 21 19 16 19 23 12))
(defun flag () (box 'k 3 0 3 32) (box 'w 6 1 26 16) (dotimes (j 4) (dotimes (i 6) (when (oddp (+ i j)) (box 'k (+ 6 (* i 4)) (+ 1 (* 4 j)) 4 4)))) (box 'k 6 17 24 1) (box 'k 30 1 1 17))
(defun umbrella () (oval 'r 16 16 15 13) (box nil 0 17 32 15) (poly 'w 12 16 16 3 20 16) (box 'k 15 0 2 4) (outlined) (box 'k 15 17 2 14))
(defun puff-of-smoke () (oval 'w 16 18 12 11) (oval 'k 16 18 6 5) (oval 'w 16 18 5 4))
(defun spark () (poly 'w 16 0 20 12 32 16 20 20 16 32 12 20 0 16 12 12) (oval 'r 16 16 5))
(defun twinkle () (poly 'r 16 0 21 11 32 12 23 20 26 32 16 25 6 32 9 20 0 12 11 11) (oval 'w 16 17 6))
(defparameter *thing-sheet* nil)
(defparameter *things*
  ;; name, how it is drawn, how large: the widths and heights of its sizes
  '((box gift ((24 24) (16 16) (8 8))) (button big-button ((16 16) (8 8))) (pad pad ((32 32) (16 16) (8 8))) (puddle puddle ((32 32) (16 16) (8 8)))
    (sock sock ((16 16) (8 8))) (needle needle ((16 16) (8 8))) (sign turn-sign ((16 16))) (umbrella umbrella ((16 16)))))
(defun flat-sizes (canvas sizes)
  "Things that lie on the road are as wide as others, but only 16 rows high."
  (let ((low (make-array (* 32 16) :initial-element nil))) (dotimes (i 512) (setf (aref low i) (aref canvas (+ i 512))))
    (loop for (w nil) in sizes append (progn (shrunk low 32 16 w (floor w 2)) (sprite-bytes *thing-layer*)))))
(let ((bytes nil) (at 52) (starts nil))
  (loop for (name draw sizes) in *things*
        do (let* ((canvas (drawn draw)) (b (if (member name '(pad puddle)) (flat-sizes canvas sizes) (sizes-of canvas sizes *thing-layer*))))
             (push (copy-seq canvas) *thing-sheet*)
             (push (list name at) starts) (setq bytes (append bytes b)) (incf at (floor (length b) 16))))
  (face-aside) (setq bytes (append bytes (sprite-bytes *thing-layer*))) (push (list 'face at) starts) (incf at 4)
  (format t "~&small things: up to tile ~D~%" at)
  (when (> at 128) (error "The small things need ~D tiles" at))
  (defparameter *thing-tiles* starts)
  (asset 'things (append bytes (loop repeat (* 16 (- 128 at)) collect 0) (sizes-of (drawn 'flag) '((16 16) (8 8)) *thing-layer*))))
(defun tile-of (name) (or (second (assoc name *thing-tiles* :test #'same)) (error "There is no thing ~S" name)))
(asset 'sparks (loop for d in '(puff-of-smoke spark twinkle) append (sizes-of (drawn d) '((8 8)) *thing-layer*)))

;;; ---- the eight things one can be given ---------------------------------------------------------------------------------------------------------------
;;; Each is a picture of 16 by 16 below the road, in the colors of the small things on cream.

(defparameter *gifts* '(coffee button needle sock umbrella wash ribbon swap))
(defun gift-number (name) (or (position name *gifts* :test #'same) (error "There is no gift ~S" name)))
(defun can () (box 'r 8 5 16 24) (box 'w 8 11 16 9) (outlined) (box 'k 8 4 16 3) (oval 'k 16 15 4 3) (box 'w 11 3 10 2) (oval 'r 16 15 2))
(defun washer () (box 'w 3 2 26 28) (outlined) (box 'k 3 7 26 1) (oval 'k 16 19 10) (oval 'r 16 19 8) (oval 'w 13 21 4 3) (box 'r 6 4 3 2) (box 'k 22 4 4 2))
(defun bow () (poly 'r 16 14 2 4 2 25) (poly 'r 16 14 30 4 30 25) (poly 'r 14 16 18 16 24 31 18 28) (poly 'r 14 16 18 16 8 31 13 28) (oval 'w 16 14 4) (outlined))
(defun ball () (oval 'k 16 16 14.6) (oval 'w 16 16 13) (dotimes (y 14) (dotimes (x 32) (when (eq (at x (+ y 17)) 'w) (ink-dot x (+ y 17) 'r)))) (box 'k 3 15 27 3) (path 'k 1 11 9 18 6 21 11) (path 'w 1 11 23 14 27 21 22))
(asset 'gifts (loop for d in '(can big-button needle sock umbrella washer bow ball)
                    append (let ((c (drawn d))) (push (copy-seq c) *thing-sheet*) (shrunk c 32 32 16 16)
                             (loop for (x y) in '((0 0) (8 0) (0 8) (8 8)) append (layer-bytes x y 8 *thing-layer*)))))
(defun thing-sheet ()
  (let ((beside (loop for b in *beside* append (list (drawn (fourth b)) (drawn (fifth b))))) (things (reverse *thing-sheet*)))
    (sheet-of (append beside things) 32 32 16 (lambda (q n) (let ((p (nth (floor n 2) *beside*))) (case q (k *ink*) (a (color-of (second p))) (b (color-of (third p))) (r #xF04868) (t #xF8E8C8)))))))
