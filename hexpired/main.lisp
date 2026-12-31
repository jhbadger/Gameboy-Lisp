;;;; main.lisp -- the hand and the verbs, scripts, the endings, the title, and the beginning of everything.

(in-package :gb-user)

;;; ---- what can be pointed at ----------------------------------------------------------------------------------------------------------------------------

(defram seen (array u8 #.*most-things*)) (defram on-view u8) ; the things that are here now, as numbers of THING-DATA
(defram spots (array u8 #.*most-things* 4))     ; and where they are
(defram pointed u8)                             ; one of these, or 255
(defram verb u8) (defram holding u8)            ; 0 to 7, and with USE and CAST what
(defram told u8)                                ; which of the three things to say comes next
(defgbmacro thing-byte (n k) `(aref thing-data (+ (* (u16 ,n) 64) ,k)))

(defroutine gather ()
  (setf on-view 0)
  (dotimes (i (aref place-count place))
    (let* ((n (+ (aref place-first place) i)) (when-flag (thing-byte n 4)) (unless-flag (thing-byte n 5)) (here t))
      (when (/= when-flag 255) (unless (flag-p when-flag) (setf here nil)))
      (when (/= unless-flag 255) (when (flag-p unless-flag) (setf here nil)))
      (when here (setf (aref seen on-view) n) (dotimes (k 4) (setf (aref spots on-view k) (thing-byte n k))) (incf on-view)))))
(defroutine find-pointed () (:returns u8)
  "The last one under the hand."
  (let ((found u8 255))
    (dotimes (i on-view)
      (when (and (>= hand-x (aref spots i 0)) (>= hand-y (aref spots i 1)) (< (- hand-x (aref spots i 0)) (aref spots i 2)) (< (- hand-y (aref spots i 1)) (aref spots i 3))) (setf found i)))
    found))
(defroutine scene-now () (:returns u8)
  "The version of the picture that goes with the flags."
  (let ((a (aref place-scene place)) (bit u8 1))
    (dotimes (i 3) (let ((f (aref place-flags place i))) (when (/= f 255) (when (flag-p f) (incf a bit)))) (setf bit (+ bit bit)))
    a))
(defroutine look-again () (let ((a (scene-now))) (when (/= a shown) (show-scene a nil))) (gather))

(defroutine show-hand ()
  (dotimes (i 4) (put-sprite i (+ (- hand-x 2) (if (logtest i 1) 8 0)) (+ (- hand-y 1) (if (logtest i 2) 8 0)) (+ hand i) 0)))
(defroutine show-command ()
  "What would happen now, in the first two rows."
  (blank-rows 0 2) (at-window 0 0) (say (+ (message d-look) verb))
  (when (or (= verb 3) (= verb 6)) (put 32) (put-row carry-names holding 14) (put 32) (say (message on)))
  (show-target))
(defroutine show-target () (at-window 1 1) (put-blank 19) (at-window 1 1) (if (= pointed 255) (say (message nothing)) (put-row thing-names (aref seen pointed) 19)))
(defroutine show-verbs ((at u8))
  "With a sign at one of them."
  (dotimes (i 8) (at-window (* (logand i 3) 5) (+ 3 (ash i -2))) (put (if (= i at) pointer 32)) (say (+ (message v-look) i))))
(defroutine show-panel ()
  (blank-rows 0 6) (rule 2) (show-verbs verb)
  (at-window 0 5) (put-row place-titles place 14) (at-window 15 5) (put 49) (put 49) (put 58) (put-two minutes)
  (setf pointed (find-pointed)) (show-command))

;;; ---- the bag and the book --------------------------------------------------------------------------------------------------------------------------------

(defroutine fill-bag () (setf list-of 0 on-shelf 0) (dotimes (i +items+) (when (flag-p i) (setf (aref shelf on-shelf) i) (incf on-shelf))))
(defroutine choose-carried ((headline u8)) (:returns u8)
  (open-page headline) (rule 13) (at-window 12 17) (say (message b-back))
  (let ((i (choose 11 2))) (blank-rows 0 18) (window-to 96) (if (= i 255) i (aref shelf i))))
(defroutine hint ()
  (dotimes (i #.(length *hints*))
    (let ((f (aref hint-data i 0)) (this t))
      (when (/= f 255) (when (flag-p f) (setf this nil)))
      (when this (write-words (aref hint-data i 1) (+ (aref hint-data i 2) (ash (u16 (aref hint-data i 3)) 8)) nil) (return)))))

(defroutine choose-verb ()
  "In the panel."
  (let ((at verb) (new t))
    (hide-sprites)
    (loop
      (when new (show-verbs at) (setf new nil))
      (next-frame)
      (when (pressed left) (setf at (logior (logand at 4) (logand (- at 1) 3)) new t))
      (when (pressed right) (setf at (logior (logand at 4) (logand (+ at 1) 3)) new t))
      (when (pressed down) (when (< at 4) (incf at 4) (setf new t)))
      (when (pressed up) (if (>= at 4) (progn (decf at 4) (setf new t)) (return)))
      (when (pressed b) (return))
      (when new (beep-move))
      (when (pressed a)
        (beep-on)
        (case at
          (3 (fill-bag) (setf line-at 0)
             (if (= on-shelf 0) (tell-place *no-things-place*) (let ((n (choose-carried (message use-what)))) (when (/= n 255) (setf verb 3 holding n)))))
          (6 (setf list-of 0 on-shelf 3 line-at 0) (dotimes (i 3) (setf (aref shelf i) (+ +items+ i)))
             (if (flag-p (known-as (flag 'has-book))) (let ((n (choose-carried (message cast-what)))) (when (/= n 255) (setf verb 6 holding n))) (tell-place *no-spells-place*)))
          (t (setf verb at)))
        (return)))
    (show-panel)))

;;; ---- scripts ----------------------------------------------------------------------------------------------------------------------------------------------

(defram script-at u16) (defram go-to u8) (defram the-end u8) ; where a script leads: 255 for nowhere
(defroutine next-byte () (:returns u8) (let ((b (aref script-bytes script-at))) (incf script-at) b))
(defroutine next-word () (:returns u16) (let ((l (next-byte))) (+ (u16 l) (ash (u16 (next-byte)) 8))))
(defroutine run-script ((at u16))
  (hide-sprites) (setf script-at at)
  (loop
    (case (next-byte)
      (0 (return))
      (1 (let ((part (next-byte))) (write-words part (next-word) nil)))
      (2 (let ((n (next-byte)) (yes t))
           (dotimes (i n) (let ((c (next-byte))) (if (>= c 128) (when (flag-p (- c 128)) (setf yes nil)) (unless (flag-p c) (setf yes nil)))))
           (let ((else (next-word))) (unless yes (setf script-at else)))))
      (3 (setf (aref flags (next-byte)) 1) (look-again))
      (4 (setf (aref flags (next-byte)) 0) (look-again))
      (5 (let ((i (next-byte))) (setf (aref flags i) 1 (aref flags (+ i +items+)) 1) (setf minutes (min 57 (+ minutes 3)))) (look-again) (jingle))
      (6 (let ((i (next-byte))) (setf (aref flags i) 0) (when (and (= verb 3) (= holding i)) (setf verb 0))) (look-again))
      (7 (setf go-to (next-byte)) (return))
      (8 (setf the-end (next-byte)) (return))
      (9 (let ((part (next-byte)) (n u8 0) (first u8 0))
           (write-words part (next-word) t)
           (setf n (next-byte) first (next-byte) on-shelf n list-of 3 line-at 0)
           (dotimes (i n) (setf (aref shelf i) (+ first i)))
           (let ((i (choose 3 3)))
             (when (= i 255) (setf i (- n 1)))  ; the last answer is the careful one
             (incf script-at (+ i i)) (setf script-at (next-word)))))
      (10 (setf script-at (next-word)))
      (11 (sparkle)) (12 (flash)) (13 (hint)) (14 (beep-on))
      (t (return)))))

(defroutine do-it ()
  "The verb, to what the hand points at."
  (let ((at u16 0) (row verb))
    (if (= pointed 255)
        (when (= verb 0) (tell-row place-intro place) (return-from do-it))
        (let ((n (aref seen pointed)))
          (if (or (= verb 3) (= verb 6))
              (let ((k (if (= verb 3) (+ 16 holding) (+ 48 (- holding +items+)))) (i u8 22))
                (when (= verb 6) (setf row (+ 8 (- holding +items+))))
                (while (< i 64) (when (= (thing-byte n i) k) (setf at (+ (u16 (thing-byte n (+ i 1))) (ash (u16 (thing-byte n (+ i 2))) 8))) (return)) (incf i 3)))
              (setf at (+ (u16 (thing-byte n (+ 6 verb verb))) (ash (u16 (thing-byte n (+ 7 verb verb))) 8))))))
    (if (/= at 0)
        (run-script at)
        (progn (hide-sprites) (when (= verb 6) (sparkle)) (tell-row default-words (+ (* row 3) told)) (setf told (if (= told 2) 0 (+ told 1)))))))

;;; ---- endings ---------------------------------------------------------------------------------------------------------------------------------------------

(defroutine tell-ending ((n u8) (k u8)) (write-words (aref ending-words n k 0) (+ (aref ending-words n k 1) (ash (u16 (aref ending-words n k 2)) 8)) nil))
(defroutine endings-seen () (:returns u8) (let ((n u8 0)) (dotimes (i +endings+) (when (/= (aref album i) 0) (incf n))) n))
(defroutine ending ((n u8)) (:returns u8)
  "0 to try again, 1 for the title."
  (setf (aref album n) 1) (save-game)
  (blank-rows 0 6)
  (if (= (aref ending-half n) 255)
      (progn (tell-ending n 0) (fade-out) (show-scene (aref ending-scene n) t) (start-song (if (>= n 12) (known-as (song 'happy)) (known-as (song 'oops)))) (fade-in))
      (progn
        (start-song (known-as (song 'change)))
        (noise #x57 7) (white-out) (show-scene (aref ending-half n) t) (white-in)
        (dotimes (i 100) (sparks-at 76 44 (* i 3) (if (< i 20) 1 (if (< i 40) 2 3))) (next-frame))
        (hide-sprites) (tell-ending n 0)
        (noise #x47 7) (white-out) (show-scene (aref ending-scene n) t) (start-song (known-as (song 'oops))) (white-in)))
  (frames 30)
  (tell-ending n 1) (tell-ending n 2) (tell-ending n 3)
  (blank-rows 0 6) (at-window 0 0) (put-row ending-names n 19) (at-window 0 1) (say (message found)) (put 32) (put-two (endings-seen)) (put 47) (put-two +endings+) (rule 2)
  (shelf-messages (message again) 2)
  (choose 2 3))
(defroutine album-page ()
  "Those that have been seen can be seen again."
  (let ((at u8 0) (old song))
    (loop
      (open-page (message endings)) (at-window 14 0) (put-two (endings-seen)) (put 47) (put-two +endings+)
      (setf list-of 1 on-shelf +endings+ line-at at) (dotimes (i +endings+) (setf (aref shelf i) i))
      (at-window 12 17) (say (message b-back)) (fade-in)
      (let ((n (choose 14 2)))
        (when (= n 255) (return))
        (setf at n)
        (when (/= (aref album n) 0)
          (fade-out) (blank-rows 0 18) (window-to 96)
          (when (/= (aref ending-half n) 255) (show-scene (aref ending-half n) t) (fade-in) (tell-ending n 0) (fade-out))
          (show-scene (aref ending-scene n) t) (start-song (if (>= n 12) (known-as (song 'happy)) (known-as (song 'oops)))) (fade-in)
          (tell-ending n 1) (tell-ending n 2) (tell-ending n 3) (fade-out) (start-song old))))
    (fade-out) (blank-rows 0 18) (window-to 96)))

;;; ---- a place ------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine come-in ()
  (fade-out) (blank-rows 0 6) (hide-sprites)
  (show-scene (scene-now) t) (gather) (start-song (aref place-song place))
  (fade-in)
  (when (= (aref visited place) 0) (setf (aref visited place) 1) (tell-row place-intro place))
  (setf verb 0 hand-x 80 hand-y 48) (save-game)
  (show-panel))
(defroutine pause () (:returns bool)
  "True for the title."
  (let ((answer nil))
    (open-page (message menu)) (rule 14) (at-window 0 15) (say (message saved)) (at-window 0 16) (say (message saved-2))
    (shelf-messages (message m-hint) 5)
    (let ((i (choose 5 3)))
      (blank-rows 0 18)
      (case i
        (0 (window-to 96) (hint))
        (1 (fill-bag) (setf line-at 0) (if (= on-shelf 0) (progn (window-to 96) (tell-place *no-things-place*)) (choose-carried (message in-bag))))
        (2 (fade-out) (album-page) (show-scene (scene-now) t) (start-song (aref place-song place)) (show-panel) (fade-in))
        (3 (setf answer t))
        (t)))
    (blank-rows 0 18) (window-to 96)
    answer))
(defroutine next-thing ()
  "The hand goes to the middle of another thing.  Walls and skies are left out."
  (let ((i (if (= pointed 255) 0 pointed)))
    (dotimes (tries on-view)
      (incf i) (when (>= i on-view) (setf i 0))
      (when (< (aref spots i 2) 100) (setf hand-x (+ (aref spots i 0) (ash (aref spots i 2) -1)) hand-y (+ (aref spots i 1) (ash (aref spots i 3) -1))) (return)))))
(defroutine play ()
  (setf go-to 255 the-end 255)
  (come-in)
  (let ((since u8 0))
    (loop
      (show-hand) (next-frame) (random-byte)
      (if (held left right up down) (when (< since 40) (incf since)) (setf since 0))
      (let ((step (if (< since 8) 1 (if (< since 24) 2 3))) (down-to nil))
        (when (held left) (setf hand-x (if (> hand-x step) (- hand-x step) 0)))
        (when (held right) (setf hand-x (min 159 (+ hand-x step))))
        (when (held up) (setf hand-y (if (> hand-y step) (- hand-y step) 0)))
        (when (held down) (when (and (= hand-y 95) (pressed down)) (setf down-to t)) (setf hand-y (min 95 (+ hand-y step))))
        (when (pressed select) (next-thing) (beep-move))
        (let ((p (find-pointed))) (when (/= p pointed) (setf pointed p) (show-target)))
        (cond ((or down-to (pressed b)) (beep-on) (choose-verb) (setf since 0))
              ((pressed start) (beep-on) (when (pause) (return)) (show-panel))
              ((pressed a)
               (beep-on) (do-it)
               (when (/= the-end 255) (let ((i (ending the-end))) (setf the-end 255 go-to 255) (when (= i 1) (return)) (come-in)))
               (if (/= go-to 255) (progn (setf place go-to go-to 255) (noise #x34 3) (come-in)) (show-panel))))))))

;;; ---- the title --------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine new-game ()
  (dotimes (i 100) (setf (aref flags i) 0)) (dotimes (i 16) (setf (aref visited i) 0))
  (setf place 0 minutes 5 begun 1)
  (fade-out) (blank-rows 0 18) (show-scene (the-scene letter-scene) t) (start-song (known-as (song 'home))) (fade-in)
  (known-as-intro))
(defgbmacro known-as-intro () `(progn ,@(loop for p in *intro-places* collect `(write-words ,(first p) ,(+ (second p) (* 256 (third p))) nil))))
(defroutine title ()
  (loop
    (fade-out) (hide-sprites) (blank-rows 0 18) (window-to 96)
    (show-scene (the-scene title) t) (start-song (known-as (song 'title))) (fade-in)
    (if (/= begun 0) (shelf-messages (message continue) 3) (shelf-messages (message new) 2))
    (let ((i (choose 3 1)))
      (when (/= i 255)
        (let ((what (aref shelf i)))
          (cond ((= what (message continue)) (return))
                ((= what (message new)) (new-game) (return))
                (t (fade-out) (album-page))))))))
(defroutine need-color ()
  (screen-off) (clear-screen)
  (print-at 6 7 "HEXPIRED") (print-at 2 9 "needs a Game Boy") (print-at 7 10 "Color.")
  (screen-on) (loop (next-frame)))

(defroutine main ()
  (unless color-screen (need-color))
  (double-speed)
  (setf rnr52 #x80 rnr50 #x55 rnr51 #xFF)
  (load-wave)
  (setf buffer (logand (+ (:%address space) 15) #xFFF0))
  (screen-off)
  (let ((from u16 #x8200)) (while (< from #x8800) (poke (+ from #x1000) (peek from)) (incf from))) ; the letters, where the background looks for them
  (setf rwx 7 rwy 96 rlcdc #x63) (screen-on)
  (number-cells)
  (load-game)
  (loop (title) (play)))
