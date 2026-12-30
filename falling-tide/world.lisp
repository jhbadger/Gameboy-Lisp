;;;; world.lisp -- the island and its rooms, which scroll; the hours, the tide and the light; the people one meets; walking about.

(in-package :gb-user)

;;; ---- the map ----------------------------------------------------------------------------------------------------------------------------------------
;;; The player stands at 64, 64 on the screen, so that ten by eight cells show.  A new row or column is drawn before each step.  The whole map is in
;;; memory, and what grows, floats or is moored is written into it.

(defram world (array u8 2048))
(defram area u8) (defram px u8) (defram py u8) (defram way u8) ; 0 down, 1 up, 2 left, 3 right
(defram map-wide u8) (defram map-high u8) (defram map-edge u8)
(defram low bool) (defram phase u8)             ; is it low tide; tens of minutes since high water, 0 to 74
(defroutine world-index ((x u8) (y u8)) (:returns u16) (+ (* (u16 y) map-wide) x))
(defroutine cell-of ((x u8) (y u8)) (:returns u8)
  (if (or (>= x map-wide) (>= y map-high))
      map-edge
      (let ((c (aref world (world-index x y)))) (when (and low (or (= c (cell-is flat-wet)) (= c (cell-is bed-wet)))) (incf c)) c)))
(defroutine does-at ((x u8) (y u8)) (:returns u8) (aref cell-does (cell-of x y)))
(defroutine draw-cell ((x u8) (y u8))
  (let ((c (cell-of x y)) (at (+ #x9800 (* (u16 (logand y 15)) 64) (* (logand x 15) 2))))
    (:%set-cell at (aref cell-tiles c 0) (aref cell-tiles c 4))
    (:%set-cell (+ at 1) (aref cell-tiles c 1) (aref cell-tiles c 5))
    (:%set-cell (+ at 32) (aref cell-tiles c 2) (aref cell-tiles c 6))
    (:%set-cell (+ at 33) (aref cell-tiles c 3) (aref cell-tiles c 7))))
(defroutine draw-column ((x u8)) (dotimes (i 9) (draw-cell x (+ (- py 4) i))))
(defroutine draw-row ((y u8)) (dotimes (i 10) (draw-cell (+ (- px 4) i) y)))
(defroutine draw-map-again () (dotimes (i 9) (draw-row (+ (- py 4) i))))
(defroutine put-in-world ((x u8) (y u8) (c u8))
  "Change a cell of the island for good, and on the screen."
  (setf (aref world (world-index x y)) c) (draw-cell x y))
(defroutine put-on-island ((x u8) (y u8) (c u8)) (setf (aref world (world-index x y)) c))

(defroutine plot-cell ((i u8)) (:returns u8)
  "What a plot of the field looks like."
  (let ((p (aref plot i)) (k u8 0))
    (case p
      (0 (cell-is plot)) (1 (cell-is weeds))
      (t (when (> p 2)
           (let ((full (aref crop-rules (- p 3) 1)) (a (aref age i)))
             (setf k (cond ((= a 0) 1) ((>= a full) (+ p 1)) ((< (+ a a) full) 2) (t 3)))))
         (+ (cell-is hoed) k k (aref wet i))))))
(defroutine season () (:returns u8) (truncate day 14))
(defroutine moor ((there bool))
  "The mail boat, three by two cells, beside the pier."
  (dotimes (i 6) (put-on-island (+ 29 (rem i 3)) (+ 36 (truncate i 3)) (if there (+ (cell-is boat-1) i) (cell-is water)))))
(defroutine island-now ()
  "Everything on the island that changes."
  (dotimes (i +plots+) (put-on-island (+ +field-x+ (rem i 10)) (+ +field-y+ (truncate i 10)) (plot-cell i)))
  (dotimes (i 8) (when (/= (aref pot-state i) 0) (setf (aref world (aref pot-at i)) (if (= (aref pot-state i) 3) (cell-is buoy-full) (cell-is buoy)))))
  (dotimes (i +beds+) (when (/= (aref bed-taken i) 0) (setf (aref world (aref oyster-beds i)) (cell-is flat-wet))))
  (when (/= fed 0) (put-on-island 36 7 (cell-is trough-full)))
  (when (/= eggs 0) (put-on-island 37 5 (cell-is nest-egg)))
  (when (flagged planted) (put-on-island 38 13 (cond ((< tree-age 4) (cell-is shoot)) ((< tree-age 10) (cell-is sapling)) (t (cell-is peachtree)))))
  (boat-comes) (moor (flagged boat-in)))
(defroutine boat-comes () (set-flag boat-in (if (and (>= clock 75) (< clock 93) (/= weather 4)) 1 0)))

(defroutine light () (:returns u8) (cond ((>= clock 117) 3) ((>= clock 105) 2) ((or (= weather 2) (= weather 4)) 1) (t 0)))
(defroutine room-colors ()
  (if (= area 0)
      (fetch (known-as (asset-number 'outside-colors)) (* (u16 (+ (* (season) 4) (light))) 40) (+ (:%address palette-data) 8) 40)
      (fetch (known-as (asset-number '(cells 1))) 0 (+ (:%address palette-data) 8) 40))
  (show-palettes))
(defroutine load-tiles-of-place ()
  (let ((a (if (= area 0) (known-as (asset-number '(cells 0))) (known-as (asset-number '(cells 1)))))) (send-asset a 64 #x9000 128 1) (send-asset a 2112 #x8800 88 1)))
(defroutine load-place ()
  "In the dark."
  (setf map-wide (aref area-wide area) map-high (aref area-high area) map-edge (if (= area 0) (cell-is water) (cell-is void)))
  (fetch (+ (known-as (asset-number '(map island))) area) 0 (:%address world) (* (u16 map-wide) map-high))
  (when (= area 0) (island-now))
  (load-tiles-of-place) (room-colors))

;;; ---- people ----------------------------------------------------------------------------------------------------------------------------------------
;;; Number 0 is the player; 1 to 5 are whoever is near, 255 in WHO for nobody.  Each has a palette for ink, skin and hair and one for clothes.  The
;;; children share the one for their clothes, and so the whole family fits into one kitchen.

(defram f-who (array u8 6)) (defram f-x (array u8 6)) (defram f-y (array u8 6)) (defram f-way (array u8 6)) (defram f-figure (array u8 6))
(defram f-a (array u8 6)) (defram f-b (array u8 6)) (defram owner (array u8 8))
(defram me-x u8) (defram me-y u8) (defram stride u8) ; the player, in pixels, of which only the last byte matters
(defram fx-tile u8) (defram fx-x u8) (defram fx-y u8) ; a small thing on the screen, 255 none

(defroutine some-palette ((code u8)) (:returns u8)
  "The palette for CODE, a figure, or 32 more for its clothes; loaded if nobody has it yet."
  (let ((free u8 7) (from u8 0))
    (dotimes (p 6)
      (let ((q (+ p 2)) (used nil))
        (dotimes (i 5) (when (and (/= (aref f-who (+ i 1)) 255) (or (= (aref f-a (+ i 1)) q) (= (aref f-b (+ i 1)) q))) (setf used t)))
        (when (= (aref owner q) code) (return-from some-palette q))
        (unless used (setf free q))))
    (setf (aref owner free) code)
    (paint free code)
    free))
(defroutine paint ((p u8) (code u8))
  "Sprite palette P in the colors of CODE."
  (let ((who (logand code 31)) (c (+ 8 p)))
    (if (< code 32)
        (progn (put-color c 1 #x43 #x10) (dotimes (k 2) (put-color c (+ k 2) (aref people-colors who (* k 2)) (aref people-colors who (+ (* k 2) 1)))))
        (dotimes (k 3) (put-color c (+ k 1) (aref people-colors who (+ (* k 2) 4)) (aref people-colors who (+ (* k 2) 5)))))))
(defroutine clothes-code ((who u8)) (:returns u8) (+ 32 (if (and (>= who +kids+) (< who (+ +kids+ 3))) +kids+ who)))
(defroutine folk-picture ((i u8))
  "Load how somebody stands."
  (let ((who (aref f-figure i)) (a u8 (known-as (asset-number 'figures))))
    (when (>= who 14) (decf who 14) (incf a))
    (send-asset a (+ (* (u16 who) 768) (* (u16 (min (aref f-way i) 2)) 256)) (+ #x8300 (* (u16 (- i 1)) 128)) 8 1)))
(defroutine dress-me ((figure u8))
  "All that the player does, if it is another figure."
  (when (/= (aref f-figure 0) figure)
    (setf (aref f-figure 0) figure)
    (let ((a u8 (known-as (asset-number 'figures))) (who figure)) (when (>= who 14) (decf who 14) (incf a)) (send-asset a (* (u16 who) 768) #x8000 48 1))
    (paint 0 figure) (paint 1 (+ figure 32)) (show-palettes)))
(defroutine person ((x u8) (y u8) (base u8) (flip bool) (a u8) (b u8))
  (when (and (or (< y 132) (> y 240)) (or (< x 160) (> x 240)))
    (let ((l (if flip (+ x 8) x)) (r (if flip x (+ x 8))) (f (if flip #x28 8)))
      (obj l y base (logior f a)) (obj r y (+ base 2) (logior f a)) (obj l y (+ base 4) (logior f b)) (obj r y (+ base 6) (logior f b)))))
(defroutine draw-all ()
  (setf oam-at 0)
  (when (/= fx-tile 255) (obj fx-x fx-y fx-tile 1))
  (person (- me-x scroll-x) (- (- me-y scroll-y) 4) (+ (* (min way 2) 16) (if (logtest stride 1) 8 0)) (= way 2) 0 1)
  (dotimes (k 5)
    (let ((i (+ k 1)))
      (when (/= (aref f-who i) 255)
        (person (- (ash (aref f-x i) 4) scroll-x) (- (- (ash (aref f-y i) 4) scroll-y) 4) (+ 48 (* k 8)) (= (aref f-way i) 2) (aref f-a i) (aref f-b i)))))
  (when (and (= area 0) (>= weather 2))
    (dotimes (i 9)
      (let ((y (logand (+ (* i 29) (if (= weather 3) (ash frame-count -1) (* frame-count 5))) 127)))
        (obj (- (+ (* i 19) (logand (* i 7) 15)) (ash y -2)) y (if (= weather 3) (shape-tile snow) (shape-tile rain)) 1))))
  (rest-of-sprites))
(defroutine near-p ((x u8) (y u8)) (:returns bool) (and (< (+ (- x px) 6) 13) (< (+ (- y py) 5) 11)))
(defroutine there-p ((n u8)) (:returns bool)
  "Is number N of the cast about at the moment?"
  (let ((after (aref cast n 8)) (before (aref cast n 9)))
    (and (>= clock (aref cast n 6)) (< clock (aref cast n 7)) (or (= after 255) (/= (aref flags after) 0)) (or (= before 255) (= (aref flags before) 0)))))
(defroutine gather ()
  "Let go of those who are far away or have left, and find those who are near."
  (dotimes (k 5)
    (let ((i (+ k 1))) (when (/= (aref f-who i) 255) (unless (and (near-p (aref f-x i) (aref f-y i)) (there-p (aref f-who i))) (setf (aref f-who i) 255)))))
  (let ((n (aref cast-from area)) (new nil))
    (while (< n (aref cast-from (+ area 1)))
      (let ((x (aref cast n 1)) (y (aref cast n 2)))
        (when (near-p x y)
          (when (and (/= (aref cast n 4) 255) (there-p n) (not (here-p n)) (not (and (= x px) (= y py))))
            (let ((i u8 1) (who (aref cast n 4)))
              (while (and (< i 5) (/= (aref f-who i) 255)) (incf i))
              (setf (aref f-who i) 255)
              (let ((a (some-palette who)))
                (setf (aref f-a i) a (aref f-b i) a (aref f-who i) n)
                (setf (aref f-b i) (some-palette (clothes-code who))))
              (setf (aref f-x i) x (aref f-y i) y (aref f-way i) (aref cast n 3) (aref f-figure i) who new t)
              (folk-picture i)))))
      (incf n))
    (when new (show-palettes))))
(defroutine here-p ((n u8)) (:returns bool) (dotimes (i 5) (when (= (aref f-who (+ i 1)) n) (return-from here-p t))) nil)
(defroutine somebody-at ((x u8) (y u8)) (:returns u8)
  (dotimes (k 5) (let ((i (+ k 1))) (when (and (/= (aref f-who i) 255) (= (aref f-x i) x) (= (aref f-y i) y)) (return-from somebody-at i))))
  0)

(defroutine enter-area ()
  "Show the place where the player is."
  (fade-out)
  (setf oam-at 0 fx-tile 255) (rest-of-sprites)
  (load-place)
  (setf scroll-x (- (* px 16) 64) scroll-y (- (* py 16) 64) me-x (* px 16) me-y (* py 16) stride 0)
  (draw-map-again)
  (dotimes (k 5) (setf (aref f-who (+ k 1)) 255))
  (dress-me role)
  (gather) (room-song) (show-hud) (window-to 128)
  (draw-all) (fade-in))
(defroutine room-song () (start-song (cond ((/= area 0) 5) ((>= clock 117) 6) (t (+ (season) 1)))))

;;; ---- the lines below the picture -------------------------------------------------------------------------------------------------------------------------

(defram hud-left u8)                            ; frames until a notice in the second line goes away
(defram hud-new bool)
(defroutine put-time ((c u8)) (put-number (u16 (truncate c 6)) 2) (put 58) (put (+ 48 (rem c 6))) (put 48))
(defroutine put-price ((n u16)) (put 36) (let ((from pen-at)) (put-number n 5) (setf pen-at (+ from 5))))
(defroutine season-line ()
  (put-blank 7) (decf pen-at 7) (say (+ (message spring) (season))))
(defroutine show-hud ()
  (setf hud-new nil)
  (at-window 0 0) (season-line)
  (at-window 7 0) (let ((d (rem day 14))) (put-number (u16 (+ d 1)) 2) (at-window 9 0) (put 32) (say (+ (message monday) (rem d 7))))
  (at-window 13 0) (put (+ sky-tile (if (= weather 0) (if (>= clock 117) 1 0) (min weather 4))))
  (at-window 14 0) (put-time clock) (at-window 19 0) (put (+ tide-tile (if (< phase 37) 1 0)))
  (when (= hud-left 0)
    (at-window 0 1) (put-blank 10)
    (at-window 0 1) (put-row tool-names tool 8)
    (when (> tool 2) (at-window 8 1) (put-number (u16 (aref have (if (= tool 3) (item-is pot) (- tool 4)))) 2))
    (at-window 10 1) (put-bar pep +most-pep+ 4)
    (at-window 15 1) (put-number coins 5)))
(defparameter *tools* '("HOE" "CAN" "ROD" "CRABPOT" "PEAS" "BERRIES" "POTATO" "TOMATO" "CORN" "MELON" "SWEETS" "PUMPKIN" "KALE"))
(defdata tool-names (array u8 13 8) (loop for n in *tools* append (padded n 8)))
(defroutine notice ((m u8))
  "Something short in the second line, for a while."
  (at-window 0 1) (put-blank 20) (at-window 0 1) (say m) (setf hud-left 70))
(defroutine notice-item ((m u8) (i u8)) (notice m) (put 32) (put-row item-names i 16))
(defroutine close-talk () (blank-rows 0 6) (setf hud-left 0 shown-face 250) (show-hud) (window-to 128) (unless in-picture (room-colors)))
(defram in-picture bool)                       ; the end is showing, and not a place
(defroutine tell ((m u8))
  "In the window, until it is read."
  (open-talk) (at-window 0 0) (dotimes (i 20) (put rule-tile)) (blank-rows 1 6) (at-window 1 2) (say m) (setf shown-face 255) (at-window 19 5) (put more-tile) (wait-a) (close-talk))

;;; ---- the hours -----------------------------------------------------------------------------------------------------------------------------------------------

(defram ticks u8)
(defconst +ten-minutes+ 150)                    ; frames
(defroutine set-tide () (:returns bool)
  "True if the flats have come up or gone under."
  (setf phase (u8 (rem (+ (* (u16 day) 70) clock) 75)))
  (let ((was low)) (setf low (and (>= phase 26) (<= phase 48))) (/= (if was 1 0) (if low 1 0))))
(defroutine time-passes ()
  "Ten minutes, out of doors."
  (incf clock) (setf hud-new t)
  (when (or (= clock 105) (= clock 117)) (room-colors) (room-song))
  (when (or (= clock 75) (= clock 93)) (boat-comes) (moor (flagged boat-in)) (draw-map-again) (tone 13 7))
  (when (set-tide)
    (when (and (not low) (= (does-at px py) 4)) (setf px 25 py 34) (enter-area) (tell (message tide-up)))
    (draw-map-again))
  (when (= (rem clock 3) 0) (gather)))
(defroutine tick ()
  "One frame of being about."
  (draw-all) (next-frame)
  (when (/= hud-left 0) (decf hud-left) (when (= hud-left 0) (at-window 0 1) (put-blank 20) (setf hud-new t)))
  (when (= area 0) (incf ticks) (when (>= ticks +ten-minutes+) (setf ticks 0) (time-passes)))
  (when hud-new (show-hud)))

;;; ---- walking ----------------------------------------------------------------------------------------------------------------------------------------

(defroutine ahead-x () (:returns u8) (case way (2 (- px 1)) (3 (+ px 1)) (t px)))
(defroutine ahead-y () (:returns u8) (case way (1 (- py 1)) (0 (+ py 1)) (t py)))
(defroutine walk ()
  (let* ((x (ahead-x)) (y (ahead-y)) (what (does-at x y)) (by u8 2))
    (when (or (/= (somebody-at x y) 0) (= what 1) (and (>= what 3) (<= what 6))) (setf stride 0) (tick) (return-from walk))
    (if (and (= what 7) (flagged cart) (= (does-at px py) 7)) (progn (setf by 4) (dress-me (+ +cart+ role))) (dress-me role))
    (case way (0 (draw-row (+ py 5))) (1 (draw-row (- py 5))) (2 (draw-column (- px 5))) (t (draw-column (+ px 6))))
    (dotimes (k (truncate 16 by))
      (case way (0 (incf me-y by)) (1 (decf me-y by)) (2 (decf me-x by)) (t (incf me-x by)))
      (setf scroll-x (- me-x 64) scroll-y (- me-y 64))
      (when (= (logand k 3) 0) (incf stride))
      (when (= (+ k 1) (truncate 16 by)) (setf px x py y))
      (tick))
    (if (= what 2) (through-door) (gather))))
(defroutine through-door ()
  (dotimes (d 12)
    (when (and (= (aref doors d 0) area) (= (aref doors d 1) px) (= (aref doors d 2) py))
      (setf area (aref doors d 3) px (aref doors d 4) py (aref doors d 5) way (aref doors d 6))
      (noise #x43 2) (enter-area) (return))))
