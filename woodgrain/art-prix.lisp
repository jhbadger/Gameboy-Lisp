;;;; art-prix.lisp -- four courses, the racers from behind, paper lanterns, and all of it once more in smaller sizes.
;;;;
;;;; A course is a scene of 256 by 208: 48 rows of sky and hills, 80 rows of road, and the same road again in other colors.  While the console draws,
;;;; prix.lisp says for each line how far to push the picture, and which of the two roads it shows; so the road bends and comes nearer.

(in-package :gb-user)

(defun around (c x y w h) "A box that goes round the back." (dotimes (j h) (dotimes (i w) (ink-dot (mod (+ x i) 256) (+ y j) c))))
(defun both-halves (body) "BODY is called with an X to add, for the left half and the right." (funcall body 0) (funcall body 128))
(defun road-picture (y ground kerb road line)
  (loop for d from 1 to 80
        do (dotimes (i 256)
             (let ((x (abs (- i 127.5))))
               (ink-dot i (+ y d -1) (cond ((and line (< x (max 0.6 (/ d 30.0)))) line) ((< x (* d 0.92)) road) ((< x (+ (* d 1.06) 0.6)) kerb) (t ground)))))))
(defun course (n ground kerb road sky)
  "GROUND, KERB and ROAD have two colors each.  From light to dark, the kerb comes before the ground, and the ground before the road."
  (new-canvas 256 208 #x000000)
  (both-halves (lambda (x) (funcall sky x)))
  (road-picture 48 (first ground) (first kerb) (first road) #xF8F8F8) (road-picture 128 (second ground) (second kerb) (second road) nil)
  (make-scene (intern (format nil "PRIX-~D" n)) (copy-seq *canvas*) nil :wide 256 :high 208
              :like (list (list #xF8F8F8 (first kerb) (first ground) (first road)) (list #xF8F8F8 (second kerb) (second ground) (second road)))))
(defun hill-line (c x base high n p) (dotimes (i 128) (let ((h (round (+ high (* 0.6 high (sin (+ p (/ (* 2 pi n i) 128)))))))) (box c (+ x i) (- base h) 1 h))))
(course 0 '(#x389048 #x287838) '(#xF8E8C0 #xE86848) '(#x505068 #x484860)
  (lambda (x)                                   ; a town at dusk
    (loop for y below 48 by 8 for c in '(#x503080 #x703888 #xA04888 #xD86078 #xF08868 #xF8B070) do (box c x y 128 8) (when (> y 0) (loop for i from 0 below 128 by 2 do (ink-dot (+ x i) y (nth (1- (floor y 8)) '(#x503080 #x703888 #xA04888 #xD86078 #xF08868))))))
    (loop for i below 128 by 32 for h in '(18 26 14 22) do (box #x302050 (+ x i 2) (- 48 h) 28 h) (poly #x201438 (+ x i) (- 48 h) (+ x i 31) (- 48 h) (+ x i 24) (- 43 h) (+ x i 7) (- 43 h))
          (loop for wy from (- 52 h) below 44 by 8 do (loop for wx from 5 below 28 by 8 do (box #xF8D068 (+ x i wx) wy 3 4))))))
(course 1 '(#xE0C890 #xD0B878) '(#xF8F0E0 #x48C8C8) '(#x807868 #x787060)
  (lambda (x)                                   ; the shore
    (box #x60B8F0 x 0 128 24) (box #x90D0F8 x 24 128 8) (box #x2878B8 x 32 128 12) (box #x48A0D0 x 36 128 1) (box #xF0E0B0 x 44 128 4)
    (loop for (cx cy) in '((24 10) (88 18)) do (oval #xF8F8F8 (+ x cx) cy 11 3) (oval #xF8F8F8 (+ x cx -3) (- cy 3) 5 3))
    (box #xF8F8F8 (+ x 108) 14 7 30) (box #xE85048 (+ x 108) 20 7 6) (box #xE85048 (+ x 108) 32 7 6) (box #x304060 (+ x 107) 11 9 3) (box #xF8E068 (+ x 109) 8 5 3)
    (poly #x487848 (+ x 40) 34 (+ x 52) 26 (+ x 70) 28 (+ x 80) 34)))
(course 2 '(#xD0E0F0 #xB8D0E8) '(#xF8F8F0 #xE8E860) '(#x587090 #x506888)
  (lambda (x)                                   ; the hills behind Twinbrook, in the snow
    (box #x7088B8 x 0 128 24) (box #x90A8D0 x 24 128 24)
    (hill-line #x5870A0 x 48 16 2 0) (hill-line #xE0ECF8 x 48 9 3 1.5)
    (loop for i from 6 below 128 by 16 for h in '(12 9 14 10 8 13 11 9) do (poly #x284858 (+ x i -5) 47 (+ x i) (- 47 h) (+ x i 5) 47))
    (dotimes (i 14) (ink-dot (+ x (chance 128)) (chance 26) #xF8F8F8))))
(course 3 '(#x282850 #x202040) '(#xF070D0 #x48D8E8) '(#x181828 #x10101C)
  (lambda (x)                                   ; the city at night
    (box #x100C28 x 0 128 48) (oval #xF8F0C0 (+ x 30) 12 7) (oval #x100C28 (+ x 34) 10 6)
    (loop for i below 128 by 16 for h in '(22 34 16 28 38 20 30 14) for c in '(#x303868 #x283058) do (box (if (evenp (floor i 16)) #x303868 #x202850) (+ x i) (- 48 h) 15 h)
          (loop for wy from (- 51 h) below 46 by 4 do (loop for wx from 2 below 14 by 4 do (when (< (chance 5) 3) (box (if (evenp (floor i 16)) #xF8D868 #x68D8F0) (+ x i wx) wy 2 2)))))
    (dotimes (i 12) (ink-dot (+ x 60 (chance 60)) (chance 9) #xF8F8F8))))

;;; ---- who drives --------------------------------------------------------------------------------------------------------------------------------------------------------
(defun racer (car light hair cut &optional (lean 0))
  "32 by 32, from behind."
  (new-canvas 32 32)
  (let ((h (+ 15 lean)))
    (poly car 9 14 22 14 25 24 6 24)
    (oval hair h 8.5 6 6)
    (case cut (long (box hair (- h 5) 9 11 9) (box light (- h 5) 5 11 2) (loop for x in '(-3 0 3) do (box #xC89020 (+ h x) 10 1 8))) (tail (oval hair (+ h 2) 14 2.4 6) (box *w* (- h 1) 7 5 2)) (spiky (loop for (dx dy) in '((-6 -5) (-1 -8) (5 -5)) do (poly hair (+ h dx) (+ 8 dy) (- h 3) 8 (+ h 4) 8))) (ears (poly hair (- h 6) 0 (- h 6) 6 (- h 1) 4) (poly hair (+ h 6) 0 (+ h 6) 6 (+ h 1) 4) (box hair (- h 5) 9 11 7))
      (hat (box light (- h 9) 8 19 3) (oval light h 6 6 4)))
    (poly car 5 22 26 22 28 28 3 28) (box light 7 23 18 2) (box *ink* 10 26 12 2) (box #xF8E060 6 26 3 2) (box #xF8E060 23 26 3 2)
    (inked)
    (loop for x in '(0 25) do (box *ink* x (+ 20 (if (= x 0) (- (floor lean 2)) (floor lean 2))) 7 12) (box #x787890 (+ x 2) 24 1 5) (box #x787890 (+ x 4) 24 1 5)))
  *canvas*)
(defun shrunk (canvas from-w from-h w h &optional (width (* 8 (ceiling w 8))) (height (* 16 (ceiling h 16))))
  "CANVAS made W by H, in the middle of the bottom of a canvas that sprites of 8 by 16 can make up."
  (let ((new (make-array (* width height) :initial-element nil)) (x0 (floor (- width w) 2)) (y0 (- height h)))
    (dotimes (j h)
      (dotimes (i w)
        (let ((counts nil))
          (loop for y from (floor (* j from-h) h) below (max (1+ (floor (* j from-h) h)) (floor (* (1+ j) from-h) h))
                do (loop for x from (floor (* i from-w) w) below (max (1+ (floor (* i from-w) w)) (floor (* (1+ i) from-w) w))
                         do (let ((c (aref canvas (+ x (* from-w y))))) (incf (getf counts (or c 'none) 0) (cond ((null c) 1.0) ((eql c *ink*) 0.8) (t 1.25))))))
          (let ((best nil) (most 0)) (loop for (c v) on counts by #'cddr do (when (> v most) (setq best c most v)))
            (setf (aref new (+ x0 i (* width (+ y0 j)))) (if (eq best 'none) nil best))))))
    (setq *canvas* new *wide* width *high* height)
    new))
(defun sizes-of (name canvas w h sizes)
  "Figures (NAME 0), (NAME 1) and so on, each smaller."
  (loop for s in sizes for i from 0
        do (let ((nw (max 2 (round (* w s)))) (nh (max 2 (round (* h s))))) (let ((*canvas* nil) (*wide* 0) (*high* 0)) (shrunk canvas w h nw nh) (push (list (append name (list i)) *canvas* *wide* *high*) *figures*)))))
(defparameter *prix-sizes* '(1 0.75 0.5 0.35 0.2))
(loop for lean in '(0 3) for i from 0 do (figure (list 'prix-own i) 32 32 (racer #xE02848 #xF88890 #xF8D048 'long lean)))
(loop for (car light hair cut) in '((#x28A0A0 #x88E0D8 #xE87030 tail) (#x4858C8 #x98B0F8 #xE87030 ears) (#x58A840 #xB8E088 #x584870 spiky) (#xE89020 #xF8D880 #x684030 hat)) for k from 0
      do (sizes-of (list 'prix-car k) (racer car light hair cut) 32 32 *prix-sizes*))
(defparameter *lantern-canvas* (drawn 24 48 (box #x604030 11 0 3 48) (box #x604030 4 2 14 2) (oval #xE83838 5.5 12 5 7) (oval #xF89048 5.5 12 2.4 6) (box #x604030 3 4 6 2) (box #x604030 3 18 6 2) (oval #xE83838 18 12 4.6 7) (oval #xF89048 18 12 2 6) (box #x604030 15 4 6 2) (box #x604030 15 18 6 2) (inked)))
(sizes-of '(prix-lantern) *lantern-canvas* 24 48 *prix-sizes*)
(make-sheet 'prix)
(defun cover-prix ()
  (destructuring-bind (nil c nil nil) (assoc 'prix-0 *looks-of-scenes* :test #'same)
    (dotimes (y 96) (dotimes (x 160) (ink-dot x y (let ((up (if (and (> y 48) (evenp (floor 700 (- y 47)))) 80 0))) (aref c (+ (mod (+ x 48 (if (> y 48) (- (floor (expt (- 96 y) 2) 80)) 0)) 256) (* 256 (+ y up)))))))))
  (put-figure '(prix-own 1) 30 46) (put-figure '(prix-car 1 1) 78 38) (put-figure '(prix-car 0 2) 72 34) (put-figure '(prix-car 3 3) 100 34) (put-figure '(prix-lantern 1) 132 14) (put-figure '(prix-lantern 1) 6 14) (put-figure '(prix-lantern 2) 118 32))
