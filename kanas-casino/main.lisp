;;;; main.lisp -- the mirror, going from game to game, the title, and one evening after another.

(in-package :gb-user)

;;; ---- the mirror: how the guest looks ------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *choices* (list '("MAN" "WOMAN") (mapcar #'first *skins*) (mapcar #'second *cuts*) (mapcar #'first *hairs*) (mapcar #'second *outfits*) (mapcar #'first *cloths*)))
(defdata choice-words (array u8 #.(reduce #'+ (mapcar #'length *choices*)) 11) (loop for l in *choices* append (loop for w in l append (padded w 11))))
(defdata choice-first u8 (running *choices*)) (defdata choice-count u8 (mapcar #'length *choices*))
(defroutine portrait-at ((a u8) (tile u8) (y u8) (rows u8))
  "Tiles and their palettes, five in a row."
  (let ((n (* rows 5)) (i u8 0))
    (fetch a 0 buffer (* (u16 n) 16)) (send buffer (+ #x8000 (* (u16 tile) 16)) n 1)
    (fetch a (* (u16 n) 16) (:%address part-bytes) n)
    (dotimes (r rows) (dotimes (c 5) (let ((to (+ map-at (* (u16 (+ y r)) 32) 1 c))) (poke to (+ tile i)) (poke (+ to 576) (+ 9 (aref part-bytes i)))) (incf i)))))
(defroutine draw-portrait ()
  (portrait-at (+ (the-asset '(portrait t short)) (aref look 2) (if (= (aref look 0) 0) 0 8)) 231 3 4)
  (portrait-at (+ (the-asset '(shirt suit)) (aref look 4)) 251 7 1))
(defroutine draw-choices ((at u8))
  (dotimes (i 7)
    (at-table 8 (+ 3 (* i 2))) (put (if (= i at) pointer 32)) (say (+ (message l-body) i))
    (when (< i 6) (dotimes (k 11) (poke (+ map-at 576 (* (u16 (+ 3 (* i 2))) 32) 9 k) 7)))
    (when (< i 6) (blank-table 9 (+ 4 (* i 2)) 11) (put-row choice-words (+ (aref choice-first i) (aref look i)) 11))))
(defdata label-colors u8 (palette-bytes '((#xF8F4E8 #xF0B848 #xC03050 #xC03050))))
(defroutine look-colors () (copy-from label-colors 0 (+ (:%address palette-data) 56) 8) (copy-from guest-colors 0 (+ (:%address palette-data) 64) 16) (put-look (+ (:%address palette-data) 64) t) (put-look (+ (:%address palette-data) 8) nil) (show-palettes))
(defroutine mirror ((new bool))
  (when new (setf (aref look 0) (roll 2) (aref look 1) (roll 6)) (dotimes (i 4) (setf (aref look (+ i 2)) (roll 8))))
  (open-scene (scene mirror)) (load-guest) (look-colors) (at-table 8 1) (say (message who)) (draw-portrait) (draw-choices 0) (show) (fade-in)
  (let ((at u8 0) (dir u8 0) (time u8 0))
    (loop
      (incf time) (when (= time 96) (setf time 0 dir (case dir (0 2) (2 1) (1 3) (t 0))))
      (setf oam-at 0) (draw-guest 20 96 dir (if (logtest time 8) 1 0)) (rest-of-sprites) (next-frame)
      (when (pressed up) (setf at (if (= at 0) 6 (- at 1))) (beep-move) (draw-choices at) (show))
      (when (pressed down) (setf at (if (= at 6) 0 (+ at 1))) (beep-move) (draw-choices at) (show))
      (when (and (= at 6) (pressed a)) (return))
      (when (and (< at 6) (pressed left right a))
        (let ((n (aref choice-count at)) (is (aref look at)))
          (setf (aref look at) (if (pressed left) (if (= is 0) (- n 1) (- is 1)) (if (= (+ is 1) n) 0 (+ is 1)))))
        (beep-move) (draw-choices at) (draw-portrait) (load-guest) (look-colors) (show))
      (when (pressed start) (if (= at 6) (return) (progn (setf at 6) (draw-choices at) (show) (beep-move))))))
  (beep-on) (save-game))

;;; ---- the games ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine play-game ((g u8))
  "The numbers are those of *GAMES*."
  (case g (0 (blackjack)) (1 (roulette)) (2 (craps)) (3 (baccarat)) (4 (bigsix)) (5 (chohan)) ((6 7 8) (bandit (- g 6))) ((9 10 11) (video (- g 6))) (12 (poker nil)) (t (poker t)))
  (save-game))
(unless (equal (mapcar #'string *games*) (mapcar #'string '(blackjack roulette craps baccarat bigsix chohan pie tanuki bars salad capsules starfall jacks deuces))) (error "The games have other numbers"))

;;; ---- evenings ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine at-the-entrance () (setf area 0 px 7 py 10 way 1))
(defroutine new-guest ()
  (dotimes (i 9) (setf (aref sum-hi i) 0 (aref sum-lo i) 0))
  (set-sum +money+ 10000) (set-sum +came-with+ 10000)
  (setf evenings 0 paydays 0 rounds 0 step-of-bet 0 coins 1 lines-of-bet 9 coin-step 0 greeting 3)
  (at-the-entrance))
(defroutine go-home ()
  (unless (broke-p) (tell (if (at-least +money+ +came-with+) (talk 'leave-up) (talk 'leave-down))))
  (start-song (known-as (song 'home))) (evening-page) (at-window 5 16) (say (message the-end)) (wait-a)
  (fade-out) (close-page)
  (incf evenings) (setf greeting 1)
  (when (and (= (aref sum-hi +money+) 0) (< (aref sum-lo +money+) 1000)) (incf paydays) (setf greeting 2) (set-sum +money+ 10000)) ; the next wages
  (copy-sum +came-with+ +money+) (at-the-entrance) (save-game))

(defroutine title ()
  "Ends with a guest at the door."
  (open-scene (scene title)) (start-song (known-as (song 'title)))
  (let ((saved (load-game)) (line u8 0))
    (unless saved (setf line 1))
    (loop
      (blank-table 4 15 14) (when saved (put (if (= line 0) pointer 32)) (say (message continue)))
      (blank-table 4 16 14) (put (if (= line 1) pointer 32)) (say (message new)) (show) (fade-in)
      (loop (next-frame) (chance-byte) (when (/= pad-pressed 0) (return)))
      (when (and saved (pressed up down select)) (setf line (- 1 line)) (beep-move))
      (when (pressed a start) (return)))
    (beep-on)
    (setf newcomer (= line 1))
    (when newcomer (new-guest) (mirror t))))
(defram newcomer bool)
(defroutine need-color ()
  (screen-off) (clear-screen)
  (print-at 3 7 "KANA'S CASINO") (print-at 2 9 "needs a Game Boy") (print-at 7 10 "Color.")
  (screen-on) (loop (next-frame)))

(defroutine main ()
  (unless color-screen (need-color))
  (double-speed)
  (setf rnr52 #x80 rnr50 #x55 rnr51 #xFF)
  (load-wave)
  (setf buffer (logand (+ (:%address space) 15) #xFFF0) map-at (logand (+ (:%address drawing) 15) #xFFF0) shown-face 252 face-on 0)
  (setf chance-x rdiv chance-a 77 chance-b 5 chance-c 200)
  (screen-off)
  (let ((from u16 #x8200)) (while (< from #x8810) (poke (+ from #x1000) (peek from)) (incf from))) ; the letters, where the background looks for them
  (setf rwx 7 rwy 144 rlyc 200 rstat #x40 rlcdc #x67) (screen-on)
  (loop
    (title)
    (setf arrived nil croquettes 0) (dotimes (i #.(length *cast*)) (setf (aref told i) 0))
    (explore)
    (go-home)))
