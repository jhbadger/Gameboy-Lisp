;;;; ball.lisp -- how a ball moves.
;;;;
;;;; A ball is round and has a radius of 4 pixels.  After every short step, sixteen points on its rim ask whether they are inside something solid; the
;;;; sum of those that are points away from the wall, whatever shape the wall has, and the ball is thrown back in the opposite direction.  Flippers are
;;;; computed instead: they are lines that turn, and what they hit gets the speed they have at that place.

(in-package :gb-user)

(defconst +balls+ 3)
(defram ball-on (array u8 +balls+))             ; 0 not there, 1 rolls, 2 on the launcher, 3 held by a part, 4 on its way out
(defram ball-x (array ufix +balls+)) (defram ball-y (array ufix +balls+)) (defram ball-vx (array fix +balls+)) (defram ball-vy (array fix +balls+))
(defram ball-in (array u8 +balls+))             ; the part it is over, 0 none
(defram ball-wait (array u8 +balls+)) (defram ball-lazy (array u8 +balls+)) ; how long it is held; how long it has hardly moved
(defram rest-x (array u8 +balls+)) (defram rest-y (array u8 +balls+)) ; where it was when it began to do so
(defram b u8) (defram bx ufix) (defram by ufix) (defram vx fix) (defram vy fix) ; the one being moved
(defram speed-of-hit fix)                       ; how hard the last thing was hit

(defdata wind-x fix (loop for i below 64 collect (cos (* i (/ 3.14159265 32)))) :near t)
(defdata wind-y fix (loop for i below 64 collect (sin (* i (/ 3.14159265 32)))) :near t)
(defdata away u8                                ; for a sum of points, Y and X from -16 to 15, the direction opposite to it
  (loop for y from -16 below 16 append (loop for x from -16 below 16 collect (if (= 0 x y) 48 (mod (+ 32 (round (* 32 (/ (atan y x) 3.14159265)))) 64)))))
(defdata probe-points i8 '(4 0 4 2 3 3 2 4 0 4 -2 4 -3 3 -4 2 -4 0 -4 -2 -3 -3 -2 -4 0 -4 2 -4 3 -3 4 -2) :near t)
(defdata pull fix '(0.012 0.02 0.029 0.038 0.048 0.06 0.076 0.096) :near t)
(defdata give fix '(0.1 0.2 0.3 0.4 0.5 0.6 0.72 0.85) :near t)
(defdata kicks fix '(1.2 1.8 2.3 2.8 3.3 3.8 4.4 5.2) :near t)
(defdata paces u8 '(4 5 6 7 8 9 10 11) :near t) ; steps in eight frames
(defram gravity fix) (defram bouncy fix) (defram kicky fix)

;;; ---- walls ------------------------------------------------------------------------------------------------------------------------------------------------
(defram cx u8) (defram cy u8) (defram feel-x i8) (defram feel-y i8) (defram feel-n u8) (defram felt u8) ; the part that was felt, 0 none
(defcode feel ()
  (xor a) (ld (mem feel-x) a) (ld (mem feel-y) a) (ld (mem feel-n) a) (ld (mem felt) a) (ld hl probe-points) (ld b 16)
  next (ld a (hl+)) (ld e a) (ld a (hl+)) (ld d a) (push hl) (push bc)
  (ld a (mem cx)) (add e) (ld c a) (cp 128) (jr nc edge) ; beyond the sides
  (ld a (mem cy)) (add d) (ld b a) (cp 240) (jr c inside) (ld a (mem cy)) (cp 16) (jr c edge) ; and beyond the top
  inside
  (ld a b) (and #x78) (add a) (ld l a) (ld a c) (srl a) (srl a) (srl a) (or l) (ld l a) (ld a b) (rlca) (and 1) (add (hi cells)) (ld h a)
  (ld a (hl)) (or a) (jr z clear) (push hl)
  (ld l a) (ld h 0) (add hl hl) (add hl hl) (add hl hl) (ld a b) (and 7) (or l) (ld l a) (ld a h) (add (hi masks)) (ld h a) (ld l (hl))
  (ld a c) (and 7) (jr z there) shift (sla l) (dec a) (jr nz shift)
  there (bit 7 l) (pop hl) (jr z clear)
  (inc h) (inc h) (ld a (hl)) (or a) (jr z edge) (ld (mem felt) a)
  edge (ld a (mem feel-x)) (add e) (ld (mem feel-x) a) (ld a (mem feel-y)) (add d) (ld (mem feel-y) a) (ld a (mem feel-n)) (inc a) (ld (mem feel-n) a)
  clear (pop bc) (pop hl) (dec b) (jp nz next) (ret))
(defcode set-gates ((shut u8))
  ;; bit 0 those that let up, bit 1 those to the left, bit 2 those to the right; a gate that isn't shut isn't there
  (ld de gate-mask) (ld c 0)
  gate (ld hl gate-tile) (ld b 0) (add hl bc) (ld a (hl)) (ld l a) (ld h 0) (add hl hl) (add hl hl) (add hl hl) (ld a h) (add (hi masks)) (ld h a)
  (push hl) (ld hl gate-way) (add hl bc) (ld a (hl)) (pop hl) (ld b a) (ld a (mem shut)) (inc b) turn (dec b) (jr z turned) (srl a) (jr turn) turned (and 1) (jr z open)
  (ld b 8) copy (ld a (de)) (ld (hl+) a) (inc de) (dec b) (jr nz copy) (jr done)
  open (ld b 8) empty (ld (hl+) a) (inc de) (dec b) (jr nz empty)
  done (inc c) (ld a c) (cp +gate-tiles+) (jr nz gate) (ret))

(defroutine heading ((x i8) (y i8)) (:returns u8) (:near)
  "The direction away from X, Y."
  (while (or (> x 15) (< x -15) (> y 15) (< y -15)) (setf x (ash x -1) y (ash y -1)))
  (aref away (+ (* (u16 (u8 (+ y 16))) 32) (u8 (+ x 16)))))
(defroutine rebound ((n u8) (e fix) (kick fix)) (:near)
  "The ball meets something that faces the direction N, which gives back E of its speed and adds a KICK."
  (let* ((nx (aref wind-x n)) (ny (aref wind-y n)) (v (+ (* vx nx) (* vy ny))) (j fix 0))
    (setf speed-of-hit 0)
    (when (< v 0)
      (setf v (- v) speed-of-hit v j (if (> v 0.3) (+ v (* v e)) v)))
    (when (> kick 0) (setf j (+ speed-of-hit (max kick (* speed-of-hit 0.8)))))
    (when (> j 0) (incf vx (* nx j)) (incf vy (* ny j)))))
(defroutine shove ((n u8) (far fix)) (:near) (incf bx (* (aref wind-x n) far)) (incf by (* (aref wind-y n) far)))
(defdata depths fix (loop for n from 0 to 16 collect (cond ((<= n 1) 0.12) ((<= n 3) 0.3) ((<= n 5) 0.7) ((<= n 7) 1.2) (t 2))) :near t)

;;; ---- flippers ------------------------------------------------------------------------------------------------------------------------------------------------
(defconst +flippers+ 4)
(defram flip-count-on u8) (defram flip-top u8) (defram flip-right (array bool +flippers+)) (defram flip-px (array u8 +flippers+)) (defram flip-py (array u8 +flippers+)) ; axles
(defram flip-at (array u8 +flippers+)) (defram flip-up (array bool +flippers+)) (defram flip-part (array u8 +flippers+)) ; which of the five pictures; is it on its way up
(defdata flip-cos fix (loop for a in *flip-angles* collect (cos (* a (/ 3.14159265 180)))) :near t) (defdata flip-sin fix (loop for a in *flip-angles* collect (sin (* a (/ 3.14159265 180)))) :near t)
(defdata flip-face u8 (loop for a in *flip-angles* collect (mod (round (- (* 64 (/ a 360)) 16)) 64)) :near t) ; which way the upper side of a left one looks
(defconst +flip-long+ *flip-long*) (defconst +reach+ 6.8)
(defroutine meet-flipper ((f u8)) (:returns bool) (:near)
  (let* ((dx i16 (- (i16 (u16 (int bx))) (i16 (u16 (aref flip-px f))))) (dy i16 (- (i16 (u16 (int by))) (i16 (u16 (aref flip-py f))))))
    (when (or (> dx 29) (< dx -29) (> dy 19) (< dy -19)) (return-from meet-flipper nil))
    (let* ((right (aref flip-right f)) (k (aref flip-at f)) (c (aref flip-cos k)) (s (aref flip-sin k))
           (fx (fix (- bx (ufix (aref flip-px f))))) (fy (fix (- by (ufix (aref flip-py f))))))
      (when right (setf fx (- fx)))             ; as if it were a left one
      (let ((along (+ (* fx c) (* fy s))) (over (- (* fx s) (* fy c))) (n u8 0) (deep fix 0) (v fix 0))
        (cond ((and (>= along 0) (<= along +flip-long+))
               (cond ((aref flip-up f) (when (or (> over +reach+) (< over -7)) (return-from meet-flipper nil)) (setf n (aref flip-face k) deep (- +reach+ over) v (* along 0.24)))
                     ((> over 0) (when (> over +reach+) (return-from meet-flipper nil)) (setf n (aref flip-face k) deep (- +reach+ over)))
                     (t (when (< over -6.8) (return-from meet-flipper nil)) (setf n (logand (+ (aref flip-face k) 32) 63) deep (+ over +reach+)))))
              ((> along 0)
               (let* ((ex (- fx (* c +flip-long+))) (ey (- fy (* s +flip-long+))))
                 (when (or (> (abs ex) 6.5) (> (abs ey) 6.5)) (return-from meet-flipper nil)) ; also because the squares would not fit
                 (when (> (+ (* ex ex) (* ey ey)) 42) (return-from meet-flipper nil))
                 (setf n (logand (+ (heading (i8 ex) (i8 ey)) 32) 63) deep 0.8)
                 (when (aref flip-up f) (setf v 4.2))))
              (t (return-from meet-flipper nil)))
        (when right (setf n (logand (- 32 n) 63)))
        (shove n (min deep 5))
        ;; seen from the flipper, the ball comes with its own speed and that of the flipper
        (let ((nx (aref wind-x n)) (ny (aref wind-y n)))
          (decf vx (* nx v)) (decf vy (* ny v))
          (rebound n (if (> v 0) 0.3 (* bouncy 0.7)) 0)
          (incf vx (* nx v)) (incf vy (* ny v)))
        t))))
(defroutine move-flippers ((left bool) (right bool)) (:near)
  (dotimes (f flip-count-on)
    (let ((on (if (aref flip-right f) right left)) (k (aref flip-at f)))
      (setf (aref flip-up f) nil)
      (if on (when (< k 4) (setf (aref flip-at f) (+ k 1) (aref flip-up f) t)) (when (> k 0) (setf (aref flip-at f) (- k 1)))))))

;;; ---- one step of the ball B ----------------------------------------------------------------------------------------------------------------------------------------
(defconst +fastest+ 7.4)
(defroutine take-ball ((i u8)) (:near) (setf b i bx (aref ball-x i) by (aref ball-y i) vx (aref ball-vx i) vy (aref ball-vy i)))
(defroutine put-ball () (:near) (setf (aref ball-x b) bx (aref ball-y b) by (aref ball-vx b) vx (aref ball-vy b) vy))
(defroutine roll-ball () (:near)
  (incf vy gravity)
  (when (/= magnet-count 0) (feel-magnets))
  (decf vx (ash vx -9)) (decf vy (ash vy -9))   ; a little friction
  (setf vx (max (min vx +fastest+) (- +fastest+)) vy (max (min vy +fastest+) (- +fastest+)))
  (when gates (set-gates (logior (logior (if (>= vy 0) 1 0) (if (> vx 0) 2 0)) (if (< vx 0) 4 0))))
  (let* ((v (max (abs vx) (abs vy))) (steps u8 (cond ((< v 1.9) 1) ((< v 3.8) 2) (t 4))))
    (dotimes (i steps)
      (incf bx (case steps (1 vx) (2 (ash vx -1)) (t (ash vx -2)))) (incf by (case steps (1 vy) (2 (ash vy -1)) (t (ash vy -2))))
      (when (> (int bx) 124) (if (> (int bx) 190) (setf bx 3) (setf bx 124)))
      (setf cx (int bx) cy (int by))
      (when (and (> cy 246) (< (int by) 254) (> vy 0)) (setf (aref ball-on b) 0) (return)) ; it is gone
      (when (and (> cy 246) (< vy 0)) (setf by 3 cy 3))
      (feel)
      (when (/= feel-n 0)
        (let ((n (heading feel-x feel-y)))
          (shove n (aref depths feel-n))
          (if (= felt 0) (progn (rebound n bouncy 0) (when (> speed-of-hit 1) (knock))) (hit-part (- felt 1) n))))
      (when (>= cy flip-top) (dotimes (f flip-count-on) (meet-flipper f)))
      (let ((o (cell-owner (cell-of (ash (int bx) -3) (ash (int by) -3)))))
        (when (or (/= o 0) (/= (aref ball-in b) 0)) (over-part o)))
      (when (/= (aref ball-on b) 1) (return)))))
