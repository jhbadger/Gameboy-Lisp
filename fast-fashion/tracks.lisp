;;;; tracks.lisp -- the sixteen tracks, and the four cups they belong to.
;;;;
;;;; A track is a list of pieces: how many steps, how sharp the bend (-11 to 11, left to right), how the slope changes (up is positive), and what is
;;;; on the way, a letter for each step:
;;;;   b  four gift boxes    l c r  a button on the left, in the middle, on the right    L C R  a pad that throws one forward
;;;;   1 2 3  a puddle, left, middle, right    < >  signs for a bend    .  whatever stands beside the road
;;;; A step takes about a third of a second.  A lap ends where it began, whatever its bends and slopes add up to: nobody will measure it.

(in-package :gb-user)

(defparameter *tracks*
  '((avenue-1 "CHERRY AVENUE" avenue day
     (12 0 0 "....ccc.b") (10 5 0 ">.rr") (8 0 0 "lcr") (10 -5 0 "<.ll") (6 0 3 "..C") (6 0 -4 "") (8 0 0 "b") (12 7 0 ">..rr.rr") (10 0 0 "2..lcr") (10 -6 0 "<..l.l") (6 0 0 "R"))
    (river-1 "RIVERSIDE" river day
     (10 0 0 "...lll..b") (14 -4 0 "<..ll..ll") (8 0 4 "ccc") (8 0 -5 "") (12 6 0 ">..r.r.R") (8 -6 0 "<.l.l") (10 0 0 "b.1.3") (12 -8 0 "<...ll.l") (8 0 3 "C") (6 4 -4 "") (10 4 0 "rrr"))
    (shops-1 "LANTERN ROW" shops day
     (10 0 0 "...rrr.b") (8 8 0 ">..rr") (6 0 0 "..2") (8 8 0 ">..r.r") (12 0 0 "lcrcl..C") (8 -9 0 "<..l.l") (8 0 0 "b") (6 6 0 ">") (6 -6 0 "<") (6 6 0 ">.rr") (6 -6 0 "<.ll") (10 0 0 "1.3") (8 8 0 ">..R"))
    (laundry-1 "WASHING LINE HILL" laundry day
     (10 0 0 "...ccc.b") (8 0 6 "") (8 0 -7 "c.c") (8 5 6 ">") (8 5 -7 "rr") (10 0 0 "C.lcr") (8 -7 5 "<.ll") (8 -7 -6 "") (8 0 0 "b.2") (8 0 7 "C") (10 0 -8 "ccc") (12 8 0 ">..rr.r"))

    (alley-1 "TANUKI ALLEY" alley day
     (10 0 0 "...1.3.b") (8 9 0 ">..r") (6 -9 0 "<.l") (8 0 0 "2.1.3") (10 9 0 ">..rr") (8 0 0 "b..C") (6 -8 0 "<") (6 8 0 ">") (8 -8 0 "<..ll") (12 0 0 "1.2.3.lcr") (10 -10 0 "<...l.L") (10 0 0 "ccc"))
    (arcade-1 "GALAXY ARCADE" arcade day
     (12 0 0 "...LCR..b") (12 6 5 ">..rrr") (8 0 -6 "C") (12 -8 0 "<..lll") (8 0 5 "") (8 0 -6 "ccc") (8 0 0 "b") (10 10 0 ">..r.r") (10 -10 0 "<..l.l") (8 0 0 "LCR") (12 7 0 ">.rr.rr"))
    (avenue-2 "AFTER LECTURES" avenue dusk
     (10 0 0 "...lcr.b") (10 -7 0 "<..ll") (6 0 5 "") (8 0 -6 "2") (8 9 0 ">..rr") (10 -5 0 "<.l.l.l") (8 0 0 "b.C") (12 9 0 ">...r.r") (6 0 0 "1.3") (14 -6 3 "<..ll.ll") (10 0 -4 "ccc.C") (8 5 0 "rr"))
    (river-2 "THE OLD BRIDGE" river dusk
     (12 0 0 "....ccc..b") (8 0 7 "C") (8 0 -8 "") (10 8 0 ">..rr") (10 8 0 "r.R") (8 0 0 "2.2") (10 -9 0 "<..ll") (6 0 6 "b") (8 0 -7 "") (12 -6 0 "<..l.l.l") (8 7 0 ">.r") (8 -7 0 "<.l") (8 0 0 "lcr"))

    (laundry-2 "THE LAST PEG" laundry dusk
     (10 0 0 "...lcr.b") (8 6 7 ">.r") (8 6 -8 "r") (8 -6 7 "<.l") (8 -6 -8 "l") (8 0 0 "1.3.C") (8 9 0 ">..rr") (6 0 8 "b") (10 0 -9 "c.c.c") (12 -10 0 "<...ll.L") (8 0 6 "2") (8 0 -7 "ccc") (8 7 0 ">.rr"))
    (shops-2 "MIDNIGHT ROW" shops night
     (10 0 0 "...LCR.b") (8 -9 0 "<..ll") (8 -9 0 "l.l") (8 0 0 "1.3.2") (6 8 0 ">") (6 -8 0 "<") (6 8 0 ">.r") (6 -8 0 "<.l") (10 0 0 "b..C") (10 10 0 ">...rr") (10 0 5 "lcr") (8 0 -6 "") (12 9 0 ">..rr.R") (8 -5 0 "ll"))
    (lanterns-1 "LANTERN RIVER" lanterns day
     (12 0 0 "....rrr..b") (12 -6 4 "<..ll.ll") (8 0 -5 "C") (12 7 0 ">..rr.rr") (8 -9 0 "<..l") (8 0 0 "b.2") (10 9 5 ">..r.r") (10 0 -6 "ccc") (10 -8 0 "<..l.L") (8 0 0 "1.3") (12 6 0 ">..r.r.r"))
    (alley-2 "TWO IN THE MORNING" alley night
     (10 0 0 "...2.2.b") (8 10 0 ">..rr") (8 -10 0 "<..ll") (6 0 0 "1.3") (8 10 0 ">..R") (6 0 6 "") (8 0 -7 "2") (10 -11 0 "<...l.l") (8 0 0 "b.C") (6 9 0 ">") (6 -9 0 "<") (6 9 0 ">.r") (10 0 0 "1.2.3") (12 -9 0 "<..ll.L"))

    (avenue-3 "SNOW IN APRIL" avenue snow
     (12 0 0 "...lcrcl.b") (10 9 0 ">..rr") (8 0 7 "2") (8 0 -8 "C") (10 -10 0 "<..ll") (10 7 5 ">.r.r") (8 7 -6 "r") (8 0 0 "b.1.3") (12 -9 0 "<..l.l.L") (8 0 0 "ccc") (8 10 0 ">..rr") (10 -7 0 "<.l.l"))
    (arcade-2 "HIGH SCORE" arcade dusk
     (10 0 0 "...LCR.b") (10 10 6 ">..rr") (8 0 -8 "C") (10 -10 6 "<..ll") (8 0 -8 "C") (8 0 0 "2.lcr") (8 11 0 ">..rr") (8 -11 0 "<..ll") (8 0 8 "b") (10 0 -9 "c.c.c") (12 9 0 ">..r.r.R") (10 -8 0 "<.ll"))
    (lanterns-2 "THE NEXT FULL MOON" lanterns snow
     (12 0 0 "....lll..b") (10 -9 5 "<..ll") (10 -9 -6 "l.L") (8 0 0 "1.2.3") (10 11 0 ">..rr") (8 0 8 "") (10 0 -9 "ccc.C") (8 -8 0 "<..l") (8 8 0 ">..r") (8 -8 0 "<..l") (8 0 0 "b") (12 10 0 ">..rr.R") (8 0 0 "lcr"))
    (capsule-1 "INSIDE THE CAPSULE" capsule day
     (12 0 0 "...LCRcccb") (12 9 7 ">..rr.r") (10 0 -9 "C.ccc") (12 -10 7 "<..ll.l") (10 0 -9 "C.2") (8 11 0 ">..rr") (8 -11 0 "<..ll") (8 0 0 "b.1.3") (8 0 9 "lcr") (10 0 -10 "ccc") (14 -10 0 "<..ll.ll.L") (8 8 0 ">..R"))))
(defparameter *cups* '("BUTTON CUP" "RIBBON CUP" "LANTERN CUP" "MOON CUP"))
(defun track (name) (or (position name *tracks* :key #'car :test #'same) (error "There is no track ~S" name)))

(defparameter *patterns*
  ;; what a step has on it: up to four things, (kind side); 1 the large thing beside the road, 2 the lesser, 3 a box, 4 a button, 5 a pad, 6 a puddle, 7 and 8 signs, 9 a flag
  '(()
    ((1 -100) (2 96)) ((1 100) (2 -96)) ((1 -100) (1 100))
    ((3 -45) (3 -15) (3 15) (3 45)) ((4 -38)) ((4 0)) ((4 38))
    ((5 -36)) ((5 0)) ((5 36)) ((6 -36)) ((6 0)) ((6 36))
    ((7 -88) (7 88)) ((8 -88) (8 88)) ((9 -78) (9 78))))
(defdata pattern-kind (array u8 17 4) (loop for p in *patterns* append (loop for i below 4 collect (or (first (nth i p)) 0))) :near t)
(defdata pattern-side (array i8 17 4) (loop for p in *patterns* append (loop for i below 4 collect (or (second (nth i p)) 0))) :near t)

(defun signed-level (n) (unless (<= -11 n 11) (error "~D is too sharp" n)) (if (minusp n) (+ 128 (- n)) n))
(defparameter *track-lengths*
  (loop for (name nil nil nil . pieces) in *tracks*
        collect (let* ((n (loop for p in pieces sum (first p))) (bends nil) (slopes nil) (things nil))
                  (when (> n 160) (error "~A has ~D steps" name n))
                  (loop for (steps bend slope letters) in pieces
                        do (when (> (length letters) steps) (error "~A: ~S is longer than ~D" name letters steps))
                           (dotimes (i steps)
                             ;; a bend begins and ends gently
                             (push (signed-level (if (and (or (= i 0) (= i (1- steps))) (> (abs bend) 4)) (round bend 2) bend)) bends)
                             (push (signed-level slope) slopes)
                             (let ((c (if (< i (length letters)) (char letters i) #\.)))
                               (push (if (char= c #\.) (nth (mod (length things) 4) '(1 0 2 0)) (+ 4 (or (position c "blcrLCR123<>") (error "~A: what is ~S?" name c)))) things))))
                  (setq bends (nreverse bends) slopes (nreverse slopes) things (nreverse things))
                  (setf (first things) 16)
                  (flet ((round-and-round (l) (loop for i below 256 collect (nth (mod i n) l))))
                    (asset (list 'track name) (append (round-and-round bends) (round-and-round slopes) (round-and-round things))))
                  n)))
(defdata track-length u8 *track-lengths* :near t)
(defdata track-place u8 (mapcar (lambda (tr) (place (third tr))) *tracks*) :near t)
(defdata track-light u8 (mapcar (lambda (tr) (or (position (fourth tr) *lights* :key #'car :test #'same) (error "What light is ~S?" (fourth tr)))) *tracks*) :near t)
(defdata track-names (array u8 16 20) (flat (mapcar (lambda (tr) (padded (second tr) 20)) *tracks*)))

;;; ---- how a bend looks ----------------------------------------------------------------------------------------------------------------------------------
;;; Row 1 is the horizon and row 84 the bottom of the picture.  Going up the rows, the road leans over by a little more in each, and the farther
;;; away the more.  For each sharpness there are 128 bytes, how much more in 256ths of a pixel, so that sharpness 10 moves the horizon 100 pixels.

(asset 'bends
       (loop for level below 12
             append (let* ((shape (loop for d below 128 collect (if (<= 1 d 84) (min 1.0 (/ 44.0 (* d d))) 0)))
                           (all (let ((x 0) (dx 0)) (loop for d from 84 downto 1 do (incf dx (nth d shape)) (incf x dx)) x)) (left 0.0))
                      (reverse (loop for d from 127 downto 0
                                     collect (let* ((w (+ left (/ (* (nth d shape) level 10 256) all))) (n (round w))) (setq left (- w n)) (when (> n 255) (error "Too steep: ~D" n)) (max n 0)))))))
;;; How far away a row is, in 256ths of a step from whoever is driven, who is in row 72; and the other way round.
(defparameter *deep* 8192) (defparameter *own-row* 72)
(let ((far (loop for d below 128 collect (if (= d 0) 8000 (- (round *deep* d) (round *deep* *own-row*))))))
  (asset 'distances (append (loop for z in far collect (logand z 255)) (loop for z in far collect (logand (ash z -8) 255)))))
(defdata near-row u8 (loop for z below 256 collect (round *deep* (+ z (/ *deep* *own-row*)))) :near t)
(defdata far-row u8 (loop for z below 256 collect (round *deep* (+ (* 16 z) 8 (/ *deep* *own-row*)))) :near t)
