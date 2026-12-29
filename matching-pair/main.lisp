;;;; main.lisp -- the title, and the course of the game.

(in-package :gb-user)

(defgbmacro picture (name) (asset-number (list 'court (car (assoc name *pictures* :test #'same)))))
(defroutine new-game ()
  (setf chapter 0 yen 1000 area 0 px 5 py 5 way 0 level 0 experience 0 snack 0)
  (dotimes (i 64) (setf (aref owned i) 0))
  (dotimes (i 5) (setf (aref trained i) 1))
  (dotimes (i +slots+) (setf (aref worn i) (aref first-clothes i)) (own (aref worn i))))

(defroutine title () (:returns bool)
  "True to go on with the saved game."
  (fade-out) (show-picture (picture title)) (start-song 1)
  (let ((saved (load-game)) (line u8 0))
    (dotimes (i 20) (letter-at i 16 32) (letter-at i 17 32))
    (at-screen 4 17) (say (message new))
    (when saved (at-screen 4 16) (say (message continue)))
    (unless saved (setf line 1))
    (fade-in)
    (loop
      (letter-at 2 16 (if (= line 0) pointer 32)) (letter-at 2 17 (if (= line 1) pointer 32))
      (wait-frame)
      (random-byte)
      (when (and saved (pressed up down select)) (setf line (- 1 line)) (beep-move))
      (when (pressed a start) (return)))
    (beep-on)
    (= line 0)))

(defroutine need-color ()
  (screen-off) (clear-screen)
  (print-at 3 7 "MATCHING PAIR") (print-at 2 9 "needs a Game Boy") (print-at 7 10 "Color.")
  (screen-on) (loop (wait-frame)))

(defroutine main ()
  (unless color-screen (need-color))
  (double-speed)
  (setf rnr52 #x80 rnr50 #x55 rnr51 #xFF)
  (load-wave)
  (setf buffer (logand (+ (address-of space) 15) #xFFF0))
  (screen-off) (setf rwx 7 rwy 144 rlcdc #x77) (screen-on)
  (loop
    (if (title)
        (town)
        (progn (new-game)
               (enter-area)
               (run-script (script intro))
               (town)))
    ;; after the last page
    (set-brightness 4)
    (at-screen 6 1) (say (message end)) (frames 200) (wait-a)
    (setf area 2 px 5 py 7 way 0)
    (save-game)))
