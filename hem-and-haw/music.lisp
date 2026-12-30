;;;; music.lisp -- the tunes, written for the game, and the player: a tune, chords, a bass and drums.  The player comes from Kana's Dream, and
;;;; before that from Bellwarden, an example of the Game Boy Tool Kit in NeoGenera.

(in-package :gb-user)

(defun chord-tones (name)
  "Semitones above C of the root, third and fifth; AM is a minor and A is major."
  (let* ((minor (char= (char name (1- (length name))) #\m)) (root (string-right-trim "m" name))
         (base (+ (cdr (assoc (char root 0) '((#\c . 0) (#\d . 2) (#\e . 4) (#\f . 5) (#\g . 7) (#\a . 9) (#\b . 11)))) (if (find #\# root) 1 0))))
    (list base (+ base (if minor 3 4)) (+ base 7))))
(defparameter *songs*
  '(
    ;; home
    (11 "e5:2 g5:1 e5:1 c5:2 g4:2|a4:2 c5:1 a4:1 g4:4|f4:1 a4:1 c5:2 b4:1 d5:1 f5:2|e5:6 r:2|e5:2 g5:1 e5:1 c5:2 g4:2|a4:2 c5:2 e5:3 d5:1|c5:1 a4:1 f4:2 g4:2 b4:2|c5:6 r:2"
        "c f f c c am f c" ((0 0 4) (2 0 4)) ((0 1 1) (1 1 1) (2 1 1) (1 1 1) (0 1 1) (1 1 1) (2 1 1) (1 1 1)) "K...H...")
    ;; street
    (7 "g4:1 r:1 g4:1 a4:1 b4:2 d5:2|c5:1 b4:1 a4:2 g4:2 r:2|e4:1 g4:1 a4:1 c5:1 b4:2 g4:2|a4:4 d5:3 r:1|g4:1 r:1 g4:1 a4:1 b4:2 d5:2|e5:1 d5:1 c5:2 b4:2 r:2|c5:1 e5:1 d5:1 b4:1 a4:2 f#4:2|g4:4 r:4|e5:2 e5:1 d5:1 e5:2 g5:2|d5:2 b4:2 g4:4|c5:1 r:1 c5:1 b4:1 c5:2 e5:2|d5:4 f#5:3 r:1|e5:1 g5:1 e5:1 d5:1 b4:2 g4:2|a4:1 c5:1 e5:1 c5:1 a4:4|b4:1 d5:1 g5:2 f#5:1 e5:1 d5:2|g5:4 r:4"
        "g c em d g c d g c g am d em am d g" ((0 0 1) (r 0 1) (2 0 1) (r 0 1) (0 0 1) (r 0 1) (2 0 1) (r 0 1)) ((r 0 1) (1 1 1) (r 0 1) (2 1 1) (r 0 1) (1 1 1) (r 0 1) (2 1 1)) "K.S.K.SH")
    ;; shop
    (9 "c5:1 e5:1 a5:2 g5:1 e5:1 c5:2|d5:1 f5:1 a5:2 g5:4|e5:1 g5:1 b5:2 a5:1 g5:1 e5:2|f5:2 d5:2 b4:4|c5:1 e5:1 a5:2 g5:1 e5:1 c5:2|a4:1 c5:1 f5:2 e5:2 d5:2|b4:1 d5:1 g5:1 f5:1 e5:2 d5:2|c5:6 r:2"
        "am dm em g c f g c" ((0 0 3) (0 0 1) (2 0 2) (0 0 2)) ((r 0 1) (1 1 1) (2 1 1) (r 0 1) (r 0 1) (1 1 1) (2 1 2)) "K..HS.H.")
    ;; cellar
    (9 "e4:1 r:1 e4:1 g4:1 r:1 f#4:1 e4:2|d#4:1 r:1 d#4:1 f#4:1 r:1 e4:1 d#4:2|e4:1 r:1 g4:1 b4:1 r:1 a4:1 g4:2|f#4:4 b4:3 r:1|c5:1 r:1 c5:1 b4:1 r:1 a4:1 g4:2|a4:1 r:1 a4:1 g4:1 r:1 f#4:1 e4:2|d#4:1 f#4:1 a4:1 c5:1 b4:2 d#4:2|e4:6 r:2"
        "em b em b c am b em" ((0 0 1) (r 0 1) (0 0 1) (r 0 1) (2 0 1) (r 0 1) (0 0 2)) ((r 0 1) (1 1 1) (2 1 1) (r 0 1) (r 0 1) (1 1 1) (2 1 2)) "K..H.KH.")
    ;; campus
    (8 "d5:2 a4:1 d5:1 f#5:3 e5:1|d5:2 b4:2 g4:4|e5:2 b4:1 e5:1 g5:3 f#5:1|e5:2 c#5:2 a4:4|d5:2 a4:1 d5:1 f#5:2 a5:2|b5:3 a5:1 g5:4|f#5:1 e5:1 d5:2 e5:2 c#5:2|d5:6 r:2|b4:1 d5:1 g5:2 f#5:2 d5:2|a4:1 d5:1 f#5:2 e5:4|g5:1 f#5:1 e5:2 d5:2 b4:2|c#5:4 a4:3 r:1"
        "d g em a d g a d g d em a" ((0 0 2) (2 0 2) (0 0 2) (2 0 2)) ((0 1 1) (1 1 1) (2 1 1) (1 1 1) (0 1 1) (1 1 1) (2 1 1) (1 1 1)) "K.H.S.HH")
    ;; lab
    (7 "a4:1 c5:1 e5:1 c5:1 g#4:1 c5:1 e5:1 c5:1|g4:1 c5:1 e5:1 c5:1 f#4:1 a4:1 d5:1 a4:1|f4:1 a4:1 c5:1 a4:1 e4:1 a4:1 c5:1 a4:1|d4:1 f4:1 b4:1 f4:1 e4:4|a4:1 r:1 a5:1 r:1 g#5:1 r:1 e5:2|g5:1 r:1 f#5:1 r:1 f5:1 r:1 e5:2|d5:1 f5:1 a5:1 f5:1 g#5:1 e5:1 b4:1 e5:1|a5:4 r:4"
        "am c f e am c dm am" ((0 0 1) (0 0 1) (0 0 1) (2 0 1) (0 0 1) (0 0 1) (0 0 1) (2 0 1)) ((r 0 1) (1 1 1) (r 0 1) (2 1 1) (r 0 1) (1 1 1) (r 0 1) (2 1 1)) "K.H.K.HS")
    ;; river
    (8 "c5:3 d5:1 e5:2 g5:2|a5:3 g5:1 e5:4|f5:3 e5:1 d5:2 c5:2|d5:6 r:2|c5:3 d5:1 e5:2 g5:2|c6:3 b5:1 a5:4|g5:1 a5:1 g5:1 e5:1 d5:2 b4:2|c5:6 r:2|a5:2 a5:1 b5:1 c6:2 a5:2|g5:2 e5:2 c5:4|f5:1 e5:1 f5:1 a5:1 g5:2 e5:2|d5:4 g5:3 r:1"
        "c f f g c f g c f c dm g" ((0 0 3) (0 0 1) (2 0 2) (0 0 2)) ((0 1 1) (1 1 1) (2 1 1) (1 1 1) (0 1 1) (1 1 1) (2 1 1) (1 1 1)) "K..KS..H")
    ;; socks
    (9 "g5:1 e5:1 c5:1 r:1 g5:1 e5:1 c5:1 r:1|a5:1 f5:1 c5:1 r:1 a5:2 g5:2|f5:1 d5:1 b4:1 r:1 f5:1 d5:1 b4:1 r:1|g5:1 e5:1 c5:1 e5:1 g5:4|g#5:1 f5:1 c5:1 r:1 g#5:1 f5:1 c5:1 r:1|g5:1 e5:1 c5:1 r:1 a5:2 e5:2|d5:1 e5:1 f5:1 g5:1 a5:1 b5:1 g5:2|c6:2 g5:2 c5:2 r:2"
        "c f g c fm c g c" ((0 0 1) (r 0 1) (2 0 1) (r 0 1) (0 0 1) (r 0 1) (2 0 1) (r 0 1)) ((r 0 1) (1 1 1) (2 1 1) (r 0 1) (r 0 1) (1 1 1) (2 1 2)) "K.H.S.H.")
    ;; palace
    (8 "c5:2 g4:1 c5:1 d#5:2 d5:1 c5:1|g#4:2 c5:1 d#5:1 g5:4|f5:2 d5:1 f5:1 g#5:2 g5:1 f5:1|d5:2 b4:2 g4:4|c5:2 g4:1 c5:1 d#5:2 g5:2|c6:3 a#5:1 g#5:4|g5:1 f5:1 d#5:1 d5:1 c5:2 b4:2|c5:6 r:2|g#5:1 g5:1 f5:1 d#5:1 c5:4|a#4:1 d5:1 f5:2 d#5:4|d5:1 d#5:1 f5:1 g5:1 g#5:2 f5:2|g5:4 b4:3 r:1"
        "cm g# fm g cm g# g cm g# a# fm g" ((0 0 2) (2 0 2) (0 0 2) (2 0 2)) ((0 1 1) (1 1 1) (2 1 1) (1 1 1) (0 1 1) (1 1 1) (2 1 1) (1 1 1)) "K.S.K.SS")
    ;; throne
    (12 "d5:4 a4:4|a#4:4 g4:4|e5:4 c#5:4|d5:6 r:2|f5:4 d5:4|g5:3 f5:1 e5:4|d5:2 e5:2 c#5:2 a4:2|d5:6 r:2"
        "dm gm a dm dm gm a dm" ((0 0 4) (2 0 4)) ((r 0 2) (1 1 2) (r 0 2) (2 1 2)) "K.....S.")
    ;; battle
    (6 "a4:1 a4:1 c5:1 a4:1 e5:2 d5:1 c5:1|d5:1 d5:1 f5:1 d5:1 a5:2 g5:1 f5:1|e5:1 g5:1 e5:1 c5:1 d5:1 f5:1 d5:1 b4:1|c5:2 e5:2 a5:3 r:1|a5:1 g5:1 e5:1 c5:1 a5:1 g5:1 e5:1 c5:1|f5:1 e5:1 c5:1 a4:1 f5:1 e5:1 c5:1 a4:1|g4:1 b4:1 d5:1 f5:1 e5:1 d5:1 b4:1 g#4:1|a4:4 r:2 e4:1 g4:1|c5:2 g4:1 c5:1 e5:2 c5:1 e5:1|g5:3 e5:1 d5:4|f5:2 c5:1 f5:1 a5:2 g5:1 f5:1|e5:3 g#5:1 b5:4"
        "am dm g am am f e am c g f e" ((0 0 1) (0 0 1) (0 0 1) (2 0 1) (0 0 1) (0 0 1) (0 0 1) (2 0 1)) ((0 1 1) (2 1 1) (1 1 1) (2 1 1) (0 1 1) (2 1 1) (1 1 1) (2 1 1)) "KHSHKKSH")
    ;; boss
    (6 "e5:1 e5:1 r:1 f5:1 r:1 e5:1 d#5:1 e5:1|g5:2 f#5:1 e5:1 d#5:2 b4:2|e5:1 e5:1 r:1 g5:1 r:1 a5:1 a#5:1 a5:1|b5:4 f#5:3 r:1|c6:1 b5:1 a5:1 g5:1 c6:1 b5:1 a5:1 g5:1|a5:1 g5:1 f#5:1 e5:1 a5:1 g5:1 f#5:1 e5:1|d#5:1 f#5:1 a5:1 c6:1 b5:1 a5:1 f#5:1 d#5:1|e5:4 r:4|e4:1 g4:1 b4:1 e5:1 g4:1 b4:1 e5:1 g5:1|f4:1 a4:1 c5:1 f5:1 a4:1 c5:1 f5:1 a5:1|g4:1 b4:1 d5:1 g5:1 b4:1 d5:1 g5:1 b5:1|a5:2 g5:2 f#5:2 d#5:2"
        "em b em b c am b em em f g b" ((0 0 1) (0 0 1) (0 0 1) (2 0 1) (0 0 1) (0 0 1) (0 0 1) (2 0 1)) ((0 1 1) (2 1 1) (1 1 1) (2 1 1) (0 1 1) (2 1 1) (1 1 1) (2 1 1)) "KKSHKKSS")
    ;; final
    (5 "c5:1 d#5:1 g5:1 c6:1 b5:1 g5:1 d#5:1 b4:1|c5:1 d#5:1 g#5:1 c6:1 a#5:1 g#5:1 f5:1 d#5:1|d5:1 f5:1 g#5:1 b5:1 g#5:1 f5:1 d5:1 b4:1|c5:2 g5:2 d#5:3 r:1|c6:2 c6:1 b5:1 c6:2 g5:2|g#5:2 g#5:1 g5:1 g#5:2 d#5:2|f5:2 g5:1 g#5:1 b5:2 g5:2|c6:4 r:4|g5:3 g#5:1 g5:2 d#5:2|f5:3 g5:1 f5:2 d5:2|d#5:3 f5:1 d#5:2 c5:2|d5:2 g4:2 b4:2 d5:2|g5:3 g#5:1 a#5:2 g5:2|c6:3 b5:1 c6:4|g#5:1 g5:1 f5:1 d#5:1 d5:1 c5:1 b4:1 d5:1|c5:4 r:4"
        "cm g# g cm cm g# g cm cm a# g# g d# g# g cm" ((0 0 1) (0 0 1) (0 0 1) (2 0 1) (0 0 1) (0 0 1) (0 0 1) (2 0 1)) ((0 1 1) (2 1 1) (1 1 1) (2 1 1) (0 1 1) (2 1 1) (1 1 1) (2 1 1)) "KHSHKHSK")
    ;; win
    (7 "g5:1 g5:1 g5:1 r:1 c6:4|a5:1 a5:1 b5:1 r:1 c6:4|g5:2 e5:2 c5:2 e5:2|d5:2 g5:2 g5:3 r:1|e5:1 g5:1 c6:2 b5:1 a5:1 g5:2|a5:1 g5:1 f5:2 e5:2 d5:2|c5:1 e5:1 g5:1 e5:1 d5:2 g4:2|c5:4 r:4"
        "c f c g c f g c" ((0 0 1) (r 0 1) (2 0 1) (r 0 1) (0 0 1) (r 0 1) (2 0 1) (r 0 1)) ((0 1 1) (1 1 1) (2 1 1) (1 1 1) (0 1 1) (1 1 1) (2 1 1) (1 1 1)) "K.SHK.SS")
    ;; sweet
    (14 "g4:2 c5:2 e5:3 d5:1|c5:2 b4:2 g4:4|a4:2 c5:2 f5:3 e5:1|d5:6 r:2|g4:2 c5:2 e5:3 g5:1|a5:2 g5:2 e5:4|f5:2 e5:1 d5:1 c5:2 b4:2|c5:6 r:2|e5:3 f5:1 g5:2 e5:2|a5:4 e5:4|f5:3 g5:1 a5:2 f5:2|g5:6 r:2"
        "c em f g c am g c c am f g" ((0 0 4) (2 0 4)) ((0 1 1) (1 1 1) (2 1 1) (1 1 1) (0 1 1) (1 1 1) (2 1 1) (1 1 1)) "........")
    ;; title
    (7 "c5:1 r:1 e5:1 g5:1 r:1 a5:1 g5:2|e5:1 r:1 c5:1 d5:1 r:1 e5:1 d5:2|c5:1 r:1 e5:1 g5:1 r:1 c6:1 b5:2|a5:2 f#5:2 d5:3 r:1|f5:1 r:1 a5:1 c6:1 r:1 a5:1 f5:2|e5:1 r:1 g5:1 c6:1 r:1 g5:1 e5:2|d5:1 e5:1 f5:1 a5:1 g5:2 b4:2|c5:4 r:4|e4:1 e4:1 g4:1 e4:1 a4:1 a4:1 c5:1 a4:1|d5:1 d5:1 f5:1 d5:1 g5:4|e5:1 e5:1 g5:1 e5:1 a5:1 a5:1 c6:1 a5:1|b5:2 a5:1 g5:1 f5:1 e5:1 d5:2"
        "c g c d f c g c am dm am g" ((0 0 1) (r 0 1) (2 0 1) (r 0 1) (0 0 1) (r 0 1) (2 0 1) (r 0 1)) ((r 0 1) (1 1 1) (2 1 1) (r 0 1) (r 0 1) (1 1 1) (2 1 2)) "K.SHK.SH")
    )
  "For each song the frames of an eighth, the tune (a bar to each |), a chord for each bar, the bass and the chords as (tone octave length) with the
tones 0, 1 and 2 of the chord and R for a rest, and the drums of a bar: K, S and H, one for each eighth.  Their names are in story.lisp.")
(unless (= (length *songs*) (1- (length *song-names*))) (error "~D songs" (length *songs*)))

(defun note (word)
  "The number of a note and its length: C3 is 1, a rest 0."
  (let* ((colon (position #\: word)) (length (parse-integer word :start (1+ colon))))
    (if (eql (char word 0) #\r)
        (list 0 length)
        (let ((sharp (eql (char word 1) #\#)))
          (list (+ 1 (cdr (assoc (char word 0) '((#\c . 0) (#\d . 2) (#\e . 4) (#\f . 5) (#\g . 7) (#\a . 9) (#\b . 11)))) (if sharp 1 0)
                   (* 12 (- (digit-char-p (char word (if sharp 2 1))) 3)))
                length)))))
(defun notes (text) (append (flat (mapcar #'note (words-of (substitute #\Space #\| text)))) (list 255)))
(defun accompaniment (chords pattern)
  (append (loop for c in (words-of chords)
                append (loop for (tone octave length) in pattern
                             append (list (if (numberp tone) (let ((n (+ 1 (nth tone (chord-tones c)) (* 12 octave)))) (if (> n 24) (- n 12) n)) 0) length)))
          (list 255)))
(loop for (nil tune nil nil nil drums) in *songs*
      do (loop for bar in (loop with start = 0 for end = (position #\| tune :start start) collect (subseq tune start end) while end do (setq start (1+ end)))
               do (unless (= (length drums) (reduce #'+ (mapcar (lambda (w) (second (note w))) (words-of bar)))) (error "The bar ~S doesn't have ~D eighths" bar (length drums)))))
(defparameter *voices*
  (loop for (nil tune chords bass harmony) in *songs*
        append (let ((voices (list (notes tune) (accompaniment chords bass) (accompaniment chords harmony))))
                 (flet ((len (v) (loop for (nil n) on (butlast v) by #'cddr sum n)))
                   (unless (= (len (first voices)) (len (second voices)) (len (third voices))) (error "The voices of ~S have ~S eighths" (subseq tune 0 12) (mapcar #'len voices))))
                 voices)))
(defdata score-notes u8 (flat *voices*))
(defdata voice-start (array u16 17 3) (append '(0 0 0) (running *voices*)) :near t)
(defdata song-tempo u8 (cons 1 (mapcar #'first *songs*)) :near t)
(defdata song-bar u8 (cons 1 (mapcar (lambda (s) (length (sixth s))) *songs*)) :near t)
(defdata song-drums (array u8 17 8) (append (loop repeat 8 collect 0) (loop for s in *songs* append (loop for i below 8 collect (if (< i (length (sixth s))) (position (char (sixth s) i) ".KSH") 0)))) :near t)
(defdata pitch u16 (cons 0 (loop for i below 40 collect (round (- 2048 (/ 131072 (* 130.81 (expt 2 (/ i 12)))))))) :near t)
(defdata wave u8 '(#x02 #x46 #x8A #xCE #xEF #xFF #xFE #xDC #xBA #x98 #x76 #x54 #x32 #x21 #x10 #x00) :near t)

(defram song u8) (defram beat u8) (defram step u8)
(defram voice-at (array u16 3)) (defram voice-left (array u8 3))
(defram effect u8)                              ; frames for which a sound has the first voice and the drums to itself

(defroutine start-song ((n u8))
  (when (/= n song)
    (asm (di))
    (setf song n beat 0 step 0)
    (dotimes (v 3) (setf (aref voice-at v) (aref voice-start n v) (aref voice-left v) 0))
    (setf rnr22 0 rnr24 #x80 rnr30 0 rnr12 0 rnr14 #x80)
    (asm (ei))))

(defroutine next-note ((v u8))
  (let ((n (aref score-notes (aref voice-at v))))
    (when (= n 255)
      (setf (aref voice-at v) (aref voice-start song v))
      (setf n (aref score-notes (aref voice-at v))))
    (setf (aref voice-left v) (aref score-notes (+ (aref voice-at v) 1)))
    (incf (aref voice-at v) 2)
    (when (> n 0)
      (let ((f (aref pitch n)))
        (case v
          (0 (setf rnr21 #x80 rnr22 #x83 rnr23 (lo f) rnr24 (logior #x80 (hi f))))
          (1 (setf rnr30 #x80 rnr31 0 rnr32 #x40 rnr33 (lo f) rnr34 (logior #x80 (hi f))))
          (t (when (= effect 0) (setf rnr10 0 rnr11 #x40 rnr12 #x31 rnr13 (lo f) rnr14 (logior #x80 (hi f))))))))))

(defroutine every-frame () (:interrupt vblank)
  "Whatever else the game is doing."
  (above-the-line)
  (setf rlcdc (logior rlcdc 2))
  (when (> effect 0) (decf effect))
  (when (/= song 0)
    (if (> beat 0)
        (decf beat)
        (progn
          (setf beat (- (aref song-tempo song) 1))
          (when (= effect 0)
            (case (aref song-drums song step)
              (1 (setf rnr41 0 rnr42 #x91 rnr43 #x57 rnr44 #x80))
              (2 (setf rnr41 0 rnr42 #x71 rnr43 #x42 rnr44 #x80))
              (3 (setf rnr41 0 rnr42 #x31 rnr43 #x11 rnr44 #x80))))
          (incf step) (when (= step (aref song-bar song)) (setf step 0))
          (dotimes (v 3)
            (when (= (aref voice-left v) 0) (next-note v))
            (decf (aref voice-left v)))))))

(defroutine load-wave ()
  (setf rnr30 0)
  (dotimes (i 16) (poke (+ #xFF30 (u16 i)) (aref wave i))))

;;; ---- sounds --------------------------------------------------------------------------------------------------------------------------------------

(defroutine tone ((n u8) (decay u8))
  "Note N of the scale in PITCH."
  (let ((f (aref pitch n))) (setf effect 10 rnr10 0 rnr11 #x80 rnr12 (logior #xC0 decay) rnr13 (lo f) rnr14 (logior #x80 (hi f)))))
(defroutine noise ((kind u8) (decay u8)) (setf effect 10 rnr41 0 rnr42 (logior #xD0 decay) rnr43 kind rnr44 #x80))
(defroutine beep-move () (tone 29 1))
(defroutine beep-on () (tone 34 2))
(defroutine beep-off () (tone 22 2))
