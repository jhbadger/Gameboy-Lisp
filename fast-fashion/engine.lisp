;;;; engine.lisp -- what is saved, copying, pictures, words, and scripts.

(in-package :gb-user)

(let ((packed (pack-vaults)))
  (loop for bytes in (first packed) for i from 0 do (gb::%define-data (intern (format nil "VAULT-~D" i) :keyword) :u8 bytes))
  (defparameter *asset-places* (second packed)))
(defdata asset-vault u8 (mapcar #'first *asset-places*))
(defdata asset-offset u16 (mapcar #'second *asset-places*))

(defun as-lisp (form)
  "FORM with the symbols of this package, whatever package the game is compiled from."
  (cond ((consp form) (cons (as-lisp (car form)) (as-lisp (cdr form)))) ((and form (symbolp form)) (intern (symbol-name form) :gb-user)) (t form)))
(defgbmacro known-as (form) "A number that Lisp works out while the game is built." (eval (as-lisp form)))

;;; ---- what is saved ------------------------------------------------------------------------------------------------------------------------------

(defsave purse u16)                             ; buttons
(defsave have (array u8 12))                    ; 1 for each thing of the wardrobe that one has
(defsave outside u8) (defsave underneath u8)    ; what is worn
(defsave medals (array u8 3 4))                 ; for each speed and cup: 0 nothing, 1 to 3 bronze to gold
(defsave records (array u16 16))                ; the best time for a race on each track, in 30ths of a second; 0 none
(defsave own-driver u8)

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; The background takes its tiles 0 to 127 from the third part of video memory and the sprites from the first, so each has 128 of its own; 128 to
;;; 255 are for both.  Bank 0: of the background 0 to 31 the eight gifts, 32 to 126 letters; sprites 0 to 127 see things.lisp; 128 to 143 small
;;; things for the window and the flag; 144 to 255 the horizon.  Bank 1: the background's 0 to 127 have the road or a picture; the sprites are the drivers.
;;; Palettes of the background: 0 words, 1 and 2 the road, 3 to 6 the horizon, 7 a gift; faces have 6 and 7.  Of the sprites: 0 to 5 the six who
;;; drive, 6 what stands beside the road, 7 small things.

(defpalette default "#F8F4E8" "#F0A0B8" "#C04078" "#302040")
(deftiles flag-space "........" "........" "........" "........" "........" "........" "........" "........"
  "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........"
  "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........" "........"
  "........" "........" "........" "........" "........" "........" "........" "........")
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule-tile "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles button-tile "..+++#.." ".+++++#." "++#+#++#" "+++++++#" "++#+#++#" ".+++++#." "..+++#.." "........")
(deftiles full-tile "........" "########" "########" "########" "########" "########" "########" "........")
(deftiles empty-tile "........" "########" "#......#" "#......#" "#......#" "#......#" "########" "........")
(deftiles medal-tile "+.+.+.+." ".+.+.+.." "..+++..." ".#####.." "#######." "#######." ".#####.." "..###...")

;;; ---- copying -------------------------------------------------------------------------------------------------------------------------------------

(defgbmacro copy-from (table offset to n)
  "Copy N bytes of a table, wherever it is, from OFFSET on."
  (if (gb::%far-p (gb::%need-object table))
      (list :%far-copy (list :%bank-of table) (list :+ (list :%address table) offset) to n)
      (list :%near-copy (list :+ (list :%address table) offset) to n)))
(defparameter *vaults* (1+ (reduce #'max (mapcar #'first *asset-places*))))
(defgbmacro from-vault ()
  `(case (aref asset-vault a)
     ,@(loop for i below *vaults* collect `(,(if (= i (1- *vaults*)) t i) (copy-from ,(intern (format nil "VAULT-~D" i) :keyword) from to n)))))
(defroutine fetch ((a u8) (offset u16) (to u16) (n u16))
  "N bytes of the asset A."
  (let ((from (+ (aref asset-offset a) offset))) (from-vault)))

(defram space (array u8 1040)) (defram buffer u16) ; 1024 bytes from a multiple of 16 on
(defcode lend ()
  ;; Give the palette of the horizon's last colors to the face, in the first line of the window, eight bytes, when the console lets us.
  wait (ld a (mem rly)) (cp 97) (jr nz wait)
  (di) (ld a #xB0) (ld (mem rbcps) a) (ld hl (+ %shown 48)) (ld b 8)
  next (ld a (mem rstat)) (and 2) (jr nz next) (ld a (hl+)) (ld (mem rbcpd) a) (dec b) (jr nz next)
  (ei) (ret))
(defroutine next-frame () (wait-frame) (when (and lending (= rwy 96)) (lend)))
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (setf %new-frame nil) (wait-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine send-asset ((a u8) (offset u16) (to u16) (blocks u8) (bank u8))
  "The same from an asset."
  (while (> blocks 0)
    (let ((n (min blocks 64)))
      (fetch a offset buffer (* (u16 n) 16)) (send buffer to n bank)
      (incf offset 1024) (incf to 1024) (decf blocks n))))
(defroutine frames ((n u8)) (dotimes (i n) (next-frame)))
(defroutine fade-out () (when (/= %brightness 0) (dotimes (i 4) (set-brightness (- 3 i)) (frames 2))))
(defroutine fade-in () (dotimes (i 4) (set-brightness (+ i 1)) (frames 2)))
;;; ---- the window, which has words, faces and pages, and in a race the two rows below the road -----------------------------------------------------------------

(defroutine window-to ((y u8)) (next-frame) (setf rwx 7 rwy y))

(defram pen-at u16)                             ; where in video memory the next letter goes
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:%set-cell pen-at c 0) (incf pen-at))
(defroutine put-blank ((n u8)) (dotimes (i n) (put 32)))
(defroutine blank-rows ((from u8) (to u8)) (while (< from to) (at-window 0 from) (put-blank 20) (incf from)))
(defroutine put-name ((from u16) (bank u8) (n u8))
  "Letters up to a zero, at most N."
  (dotimes (i n) (let ((c (:%far-peek bank from))) (when (= c 0) (return)) (put c)) (incf from)))
(defgbmacro put-row (table i n)
  "Row I of a table of letters."
  (let ((from `(+ (:%address ,table) (* (u16 ,i) ,n)))) `(put-name ,from ,(if (gb::%far-p (gb::%need-object table)) `(:%bank-of ,table) 1) ,n)))
(defroutine put-number ((n u16) (wide u8))
  "N at the right of WIDE letters."
  (incf pen-at wide)
  (let ((first t) (at (- pen-at 1)))
    (dotimes (i wide)
      (:%set-cell at (if (or first (/= n 0)) (+ 48 (u8 (rem n 10))) 32) 0)
      (setf n (truncate n 10) first nil)
      (decf at))))
(defroutine letters-of ((from u16)) (put-name from 1 20))
(defgbmacro words (text) `(letters-of ,text))
(defroutine wait-a () (loop (next-frame) (when (pressed a b start) (return))) (beep-move))

;;; ---- somebody speaks ---------------------------------------------------------------------------------------------------------------------------------

(defram letters (array u8 600)) (defram letter-at u16) ; the script, and where we are in it
(defram shown-face u8)
(defram face-part (array u8 25))
(defroutine show-face ((n u8) (row u8))
  "In the window, from ROW on."
  (let ((a (+ +first-face+ n)))
    (fetch a 0 buffer 400)
    (fetch a 400 (:%address face-part) 25)
    (fetch a 425 (+ (:%address palette-data) 48) 16))
  (send buffer #x9670 25 1)                     ; the last tiles of the background's own in the second bank
  (show-palettes)
  (let ((i u8 0)) (dotimes (r 5) (at-window 0 (+ row r)) (dotimes (c 5) (:%set-cell pen-at (+ 103 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

(defroutine next-letter () (:returns u8) (let ((b (aref letters letter-at))) (incf letter-at) b))
(defroutine speak ()
  "A page of somebody's words."
  (let ((face (next-letter)) (y u8 1))
    (when (/= rwy 96) (blank-rows 0 6) (frames 2) (window-to 96) (setf shown-face 252))
    (at-window 0 0) (dotimes (i 20) (put rule-tile))
    (dotimes (i 5) (at-window 5 (+ i 1)) (put-blank 15))
    (when (/= face shown-face) (show-face face 1))
    (at-window 6 0) (put 32) (put-row speaker-names (aref face-speaker face) 13) (put 32)
    (setf shown-face face)
    (at-window 6 y)
    (loop
      (let ((c (next-letter)))
        (cond ((= c 0) (return))
              ((= c 10) (incf y) (at-window 6 y))
              (t (put c) (when (/= c 32) (unless (held b) (when (logtest frame-count 2) (tone 20 1)) (next-frame)))))))
    (at-window 19 5) (put more-tile) (wait-a)))
(defroutine run-script ((n u8))
  (fetch (+ +first-script+ n) 0 (:%address letters) 600) (setf letter-at 0)
  (while (/= (next-letter) 0) (speak))
  (blank-rows 0 6) (setf shown-face 252))

(defroutine show-picture ((a u8))
  "In the dark."
  (flat-picture) (setf rlcdc #xE3) (hide-sprites) (window-to 144)
  (fetch a 0 (+ (:%address palette-data) 8) 56)
  (dotimes (i 4) (fetch a (+ 2368 (* (u16 i) 1024)) buffer 1024) (send buffer (case i (0 #x9000) (1 #x9400) (2 #x8800) (t #x8C00)) 64 1))
  (fetch a 64 buffer 1024) (send buffer #x9800 64 0)
  (fetch a 1088 buffer 1024) (send buffer #x9800 64 1))
