;;;; main.lisp -- the title, and the course of the game.

(in-package :gb-user)

(defroutine new-game ()
  "Everything as it is in the morning."
  (dotimes (i 128) (setf (aref flags i) 0))
  (dotimes (i +species+) (setf (aref known i) 0))
  (dotimes (i +things+) (setf (aref bag i) 0))
  (setf team-size 0 chest-size 0 coins 500 repel 0 rival 0 area 1 px 3 py 2 way 0 rest-area 1 rest-x 4 rest-y 4)
  (fade-out) (blank-page)
  (show-portrait (portraits-of person) 0 2 2 0 2) (show-portrait (portraits-of person) 1 11 2 64 5)
  (at-screen 1 11) (say (message look-question))
  (setf line-at 0)
  (loop (let ((i (choose 13 2 2 5 13 8))) (when (/= i 255) (setf look i) (return)))))

(defroutine title () (:returns bool)
  "True to go on with the saved game."
  (fade-out) (show-picture (known-as (asset-number 'title))) (start-song 6)
  (let ((saved (load-game)) (i u8 255))
    (setf line-at (if saved 1 0))
    (dotimes (y 3) (dotimes (x 20) (set-colored-tile x (+ y 15) 32 0)))
    (while (= i 255) (setf i (choose 12 (if saved 2 1) 2 5 15 10)))
    (= i 1)))

(defroutine need-color ()
  (screen-off) (clear-screen)
  (print-at 6 7 "MEIDOMON") (print-at 2 9 "needs a Game Boy") (print-at 7 10 "Color.")
  (screen-on) (loop (wait-frame)))

(defroutine main ()
  (unless color-screen (need-color))
  (double-speed)
  (setf rnr52 #x80 rnr50 #x55 rnr51 #xFF)
  (load-wave)
  (setf buffer (logand (+ (:%address space) 15) #xFFF0) page #x9800)
  (screen-off) (setf rwx 7 rwy 144 rlcdc #x77) (screen-on)
  (fetch (known-as (asset-number 'flying)) 0 buffer 288) (send buffer #x8000 18 0)
  (unless (title) (new-game) (fade-out))
  (explore))
