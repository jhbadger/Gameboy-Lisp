;;;; town.lisp -- walking about, doors, and people to talk to.

(in-package :gb-user)

;;; Somebody in town has four sprites of 8 by 16, two for each layer, and 8 tiles, which are loaded again for each step.  0 is Kana.

(defconst +folk+ 4)
(defram folk u8)                                ; how many are here
(defram f-who (array u8 +folk+))                ; the figure
(defram f-x (array u8 +folk+)) (defram f-y (array u8 +folk+)) (defram f-way (array u8 +folk+)) ; in cells
(defram f-script (array u8 +folk+))
(defram f-frame (array u8 +folk+))              ; what is loaded: 255 nothing
(defram walk-x u8) (defram walk-y u8)           ; where Kana is, in pixels
(defram stride u8) (defram camera-x u8) (defram camera-y u8)

(defroutine folk-frame ((i u8) (step u8))
  "Load the picture of somebody, if it is another."
  (let* ((way (aref f-way i)) (side (min way 2)) (frame (+ (* side 2) step)))
    (when (/= frame (aref f-frame i))
      (setf (aref f-frame i) frame)
      (let ((who (aref f-who i)) (a u8 +town-figures+))
        (when (>= who 10) (decf who 10) (incf a))
        (fetch a (+ (* (u16 who) 768) (* (u16 frame) 128)) buffer 128))
      (send buffer (+ #x8900 (* (u16 i) 128)) 8 0))))
(defroutine draw-folk ()
  (setf camera-x (if (> walk-x 72) (min (- walk-x 72) 96) 0) camera-y (if (> walk-y 64) (min (- walk-y 64) 112) 0))
  (when (= (aref area-indoors area) 1) (setf camera-x 0 camera-y 0))
  (setf scroll-x camera-x scroll-y camera-y)
  (dotimes (i +folk+)
    (let ((x (- (* (aref f-x i) 16) camera-x)) (y (- (* (aref f-y i) 16) camera-y 4)) (base (* i 16)) (flip (= (aref f-way i) 2)))
      (when (= i 0) (setf x (- walk-x camera-x) y (- walk-y camera-y 4)))
      (dotimes (k 4)
        (let ((at (+ base (* k 4))))
          (setf (aref oam at) (if (or (>= i folk) (and (> y 143) (< y 240)) (and (> x 159) (< x 241))) 0 (+ y 16))
                (aref oam (+ at 1)) (+ x 8 (if (= (logtest k 1) flip) 0 8))
                (aref oam (+ at 2)) (+ 144 (* i 8) (* k 2))
                (aref oam (+ at 3)) (logior (* i 2) (if (< k 2) 0 1) (if flip #x20 0))))))))

(defroutine gather ()
  "Whoever is in this place in this chapter."
  (setf folk 1)
  (dotimes (n +places+)
    (when (and (here-p n) (/= (aref places-who n) 255) (< folk +folk+))
      (setf (aref f-who folk) (+ (aref places-who n) 1) (aref f-x folk) (aref places-at n 1) (aref f-y folk) (aref places-at n 2)
            (aref f-way folk) (aref places-at n 3) (aref f-script folk) (aref places-at n 6) (aref f-frame folk) 255)
      (person-palettes (aref places-who n) (* folk 2) (+ (* folk 2) 1))
      (incf folk))))
(defroutine here-p ((n u8)) (:returns bool)
  (and (= (aref places-at n 0) area) (<= (aref places-at n 4) chapter) (>= (aref places-at n 5) chapter)))

(defroutine enter-area ()
  "Show the place she is in, from the dark."
  (show-picture (aref area-asset area))
  (kana-palettes)
  (setf (aref f-who 0) (kana-figure) (aref f-x 0) px (aref f-y 0) py (aref f-way 0) way (aref f-frame 0) 255 walk-x (* px 16) walk-y (* py 16) stride 0)
  (gather)
  (dotimes (i folk) (folk-frame i 0))
  (draw-folk)
  (setf in-town t)
  (start-song (if (and (>= chapter 8) (< chapter 12)) 6 (if (= (aref area-indoors area) 1) 3 2)))
  (fade-in))

(defroutine ahead-x () (:returns u8) (case way (2 (- px 1)) (3 (+ px 1)) (t px)))
(defroutine ahead-y () (:returns u8) (case way (1 (- py 1)) (0 (+ py 1)) (t py)))
(defroutine somebody-at ((x u8) (y u8)) (:returns u8)
  (dotimes (i folk) (when (and (> i 0) (= (aref f-x i) x) (= (aref f-y i) y)) (return-from somebody-at i)))
  0)

(defroutine walk ()
  "One cell further, if nothing is in the way."
  (let ((x (ahead-x)) (y (ahead-y)))
    (when (or (> x 15) (> y 15) (= (aref solid (+ (* y 16) x)) 1) (/= (somebody-at x y) 0)) (folk-frame 0 0) (draw-folk) (wait-frame) (return-from walk))
    (setf stride (- 1 stride))
    (dotimes (i 8)
      (case way (0 (incf walk-y 2)) (1 (decf walk-y 2)) (2 (decf walk-x 2)) (t (incf walk-x 2)))
      (when (= i 0) (folk-frame 0 (if (= stride 0) 0 1)))
      (when (= i 4) (folk-frame 0 0))
      (draw-folk) (wait-frame))
    (setf px x py y (aref f-x 0) x (aref f-y 0) y)
    (when (= (aref solid (+ (* y 16) x)) 2)
      (dotimes (d +doors+)
        (when (and (= (aref doors d 0) area) (= (aref doors d 1) x) (= (aref doors d 2) y))
          (setf area (aref doors d 3) px (aref doors d 4) py (aref doors d 5) way (aref doors d 6))
          (noise #x43 2)
          (fade-out) (enter-area) (return))))))

(defram old-chapter u8)
(defroutine talk-to ((n u8))
  (setf old-chapter chapter)
  (run-script n)
  (when finished (return-from talk-to))
  (unless in-town (fade-out) (enter-area))
  (when (/= next-match 255) (play-match next-match))
  (when (/= next-drill 255) (play-drill next-drill))
  ;; somebody else may be here now, or have something else to say
  (when (/= chapter old-chapter) (fade-out) (enter-area)))
(defroutine look ()
  "Speak to whoever is ahead, or look at what is there."
  (let* ((x (ahead-x)) (y (ahead-y)) (i (somebody-at x y)))
    ;; one talks over a counter
    (when (= i 0) (when (and (= (aref area-indoors area) 1) (= way 1)) (setf i (somebody-at x (- y 1)))))
    (if (/= i 0)
        (progn (setf (aref f-way i) (logxor way 1)) (folk-frame i 0) (draw-folk) (wait-frame)
               (talk-to (aref f-script i)))
        (dotimes (n +places+)
          (when (and (= (aref places-who n) 255) (here-p n) (= (aref places-at n 1) x) (= (aref places-at n 2) y))
            (talk-to (aref places-at n 6)) (return))))))

(defroutine town ()
  "About town, until the end of the story."
  (setf finished nil)
  (enter-area)
  (loop
    (let ((old way) (go t))
      (cond ((held down) (setf way 0)) ((held up) (setf way 1)) ((held left) (setf way 2)) ((held right) (setf way 3)) (t (setf go nil)))
      (when (/= old way) (setf (aref f-way 0) way) (folk-frame 0 0) (draw-folk))
      (if go (walk) (progn (when (/= (aref f-frame 0) (* (min way 2) 2)) (folk-frame 0 0)) (draw-folk) (wait-frame))))
    (when (pressed a) (look))
    (when finished (return))
    (when (pressed start) (setf in-town nil) (browse 0))
    (unless in-town (fade-out) (enter-area))))
