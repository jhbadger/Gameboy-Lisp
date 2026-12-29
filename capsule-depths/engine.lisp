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

(defsave party (array u8 2))                    ; who goes; which of the two is first is LEAD
(defsave won (array u8 6)) (defsave stage u8)   ; which dungeons are done, and how many
(defsave reached (array u8 6))                  ; the lowest floor one has seen of each
(defsave coins u16) (defsave tea u8) (defsave coffee u8) (defsave lunches u8) (defsave lining u8) (defsave edge u8) (defsave hem u8)
(defsave spoken (array u8 +pairs+))             ; which pairs have had their talk

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; Bank 0 of video memory: 0 to 31 and 144 to 159 the first hero, 32 to 126 letters, 128 to 143 what is below, 160 to 231 small things.
;;; Bank 1: 0 to 127 the cells of the place, 128 to 159 its creatures, 176 to 211 the boss, 216 to 240 a face.  The second hero is at 40 in
;;; a dungeon; in Lantern Row two people are at 128 and the second hero is at 144.
;;; Palettes of the background: 0 words, 1 to 4 the place, 5 to 7 a face.  Of the sprites: 0 to 3 the heroes, 4 and 5 creatures, 6 and 7 things.

(defpalette default "#F8F4E8" "#F0A0B8" "#C04078" "#302040")
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles bar-tile "........" "########" "........" "........" "........" "........" "########" "........"
                   "........" "########" "++......" "++......" "++......" "++......" "########" "........"
                   "........" "########" "++++...." "++++...." "++++...." "++++...." "########" "........"
                   "........" "########" "++++++.." "++++++.." "++++++.." "++++++.." "########" "........"
                   "........" "########" "++++++++" "++++++++" "++++++++" "++++++++" "########" "........")
(deftiles bar-end "........" "#......." "#......." "#......." "#......." "#......." "#......." "........")
(deftiles icons "........" "######.." "#----###" "#++++#.#" "#++++###" ".#++#..." "######.." "........"
                "..#..#.." ".#..#..." "######.." "#++++###" "#++++#.#" "#++++###" "#++++#.." "######.."
                ".###...." "#+++#..." "#+#+####" "#+++++++" "#+#+####" "#+++#+#." ".###.#.." "........"
                "..####.." ".#--++#." "#-+##++#" "#-#-+#+#" "#-#++#+#" "#++##++#" ".#++++#." "..####..")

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
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (wait-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine send-asset ((a u8) (offset u16) (to u16) (blocks u8) (bank u8))
  "The same from an asset."
  (while (> blocks 0)
    (let ((n (min blocks 64)))
      (fetch a offset buffer (* (u16 n) 16)) (send buffer to n bank)
      (incf offset 1024) (incf to 1024) (decf blocks n))))
(defroutine frames ((n u8)) (dotimes (i n) (wait-frame)))
(defroutine fade-out () (when (/= %brightness 0) (dotimes (i 4) (set-brightness (- 3 i)) (frames 2))))
(defroutine fade-in () (dotimes (i 4) (set-brightness (+ i 1)) (frames 2)))
(defroutine put-color ((palette u8) (i u8) (low u8) (high u8))
  "Color I of a palette; those of sprites are numbered from 8."
  (let ((at (+ (* palette 8) (* i 2)))) (setf (aref palette-data at) low (aref palette-data (+ at 1)) high)))

;;; ---- the window, which has the hearts, words and pages; no sprites show from its first line on ----------------------------------------------------------

(defroutine no-more-sprites () (:interrupt stat) (setf rlcdc (logand rlcdc #xFD)))
(defroutine window-to ((y u8)) (wait-frame) (setf rwx 7 rwy y rlyc (if (= y 144) 200 y)))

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
(defroutine put-bar ((n u8) (of u8) (wide u8))
  "How much is left, as a bar of WIDE tiles."
  (let ((k (u8 (truncate (+ (* (u16 n) wide 4) (- of 1)) of))))
    (dotimes (i wide) (put (+ bar-tile (min k 4))) (setf k (if (> k 4) (- k 4) 0)))
    (put bar-end)))

(deftexts messages "NEW GAME" "CONTINUE" "WHO GOES FIRST?" "WHO GOES WITH THEM?" "A: CHANGE PLACES" "START: GO ON" "MIKA'S WARDROBE" "B: THAT'S ALL" "THROWS" "GENTLE" "BOLD" "HEARTS" "SPEED" "HER WARDROBE"
  "FLOOR" "B: UP TO THE STREET" "LEFT, RIGHT AND A")
(defparameter *message-names* '(new continue who-first who-with change go-on shop all throws gentle bold hearts speed wardrobe floor leave choose))
(defgbmacro message (name) (or (position name *message-names* :test #'same) (error "There is no message ~S" name)))
(defgbmacro start-of (texts n) (list :aref (gb::%text-starts texts) n))
(defroutine say ((n u8)) (put-name (+ (:%address messages) (start-of messages n)) (:%bank-of messages) 20))

(defroutine wait-a () (loop (wait-frame) (when (pressed a b) (return))) (beep-move))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 8)))

;;; ---- somebody speaks ---------------------------------------------------------------------------------------------------------------------------------

(defram letters (array u8 1000)) (defram letter-at u16) ; the script, and where we are in it
(defram shown-face u8)
(defram face-part (array u8 25))
(defroutine show-face ((n u8) (x u8) (y u8))
  "A face with its corner at X, Y of the window."
  (let ((a (+ +first-face+ n)))
    (fetch a 0 buffer 400)
    (fetch a 400 (:%address face-part) 25)
    (fetch a 425 (+ (:%address palette-data) 40) 24))
  (send buffer #x8D80 25 1)
  (show-palettes)
  (let ((i u8 0)) (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (:%set-cell pen-at (+ 216 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

(defroutine next-letter () (:returns u8) (let ((b (aref letters letter-at))) (incf letter-at) b))
(defroutine open-talk ()
  (when (/= rwy 96)
    (at-window 0 0) (dotimes (i 20) (put rule))
    (blank-rows 1 6) (frames 2)
    (window-to 96) (setf shown-face 252)))
(defroutine speak ((asking bool)) (:returns bool)
  "A page of somebody's words; true unless the answer is NO."
  (let ((face (next-letter)) (mood (next-letter)) (y u8 1) (left u8 6))
    (when (= face 254) (setf face (+ (aref hero-face (aref party lead)) mood)))
    (when (= face 253) (setf face (+ (aref hero-face (aref party (- 1 lead))) mood)))
    (open-talk)
    (at-window 0 0) (dotimes (i 20) (put rule))
    (if (= face 255)
        (progn (setf left 1) (blank-rows 1 6))
        (progn (dotimes (i 5) (at-window 5 (+ i 1)) (put-blank 15))
               (when (/= face shown-face) (show-face face 0 1))
               (at-window 6 0) (put 32) (put-row speaker-names (aref face-speaker face) 13) (put 32)))
    (setf shown-face face)
    (at-window left y)
    (loop
      (let ((c (next-letter)))
        (cond ((= c 0) (return))
              ((= c 10) (incf y) (at-window left y))
              (t (put c) (when (/= c 32) (unless (held b) (when (logtest frame-count 2) (tone 20 1)) (wait-frame)))))))
    (if asking
        (let ((answer t))
          (loop
            (at-window 11 0) (put (if answer pointer 32)) (put 89) (put 69) (put 83) (put (if answer 32 pointer)) (put 78) (put 79) (put 32)
            (wait-frame)
            (when (pressed left right) (setf answer (not answer)) (beep-move))
            (when (pressed b) (setf answer nil) (return))
            (when (pressed a) (return)))
          (beep-on)
          answer)
        (progn (at-window 19 5) (put more-tile) (wait-a) t))))

(defram changed bool)                           ; has somebody else joined?
(defroutine run-script ((n u8))
  (fetch (+ +first-script+ n) 0 (:%address letters) 1000)
  (setf letter-at 0)
  (loop
    (case (next-letter)
      (0 (return))
      (1 (speak nil))
      (2 (unless (speak t) (return)))
      (3 (setf (aref party (- 1 lead)) (next-letter) changed t) (jingle))
      (4 (shop))
      (5 (jingle))
      (6 (save-game) (when (/= rwy 96) (return)) (blank-rows 1 6) (at-window 1 2) (put 83) (put 65) (put 86) (put 69) (put 68) (setf shown-face 252) (wait-a))
      (7 (choose-party) (setf changed t))))
  (close-talk))
(defroutine close-talk () (window-to 144) (blank-rows 0 6) (setf hud 3))

;;; ---- pages -----------------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-page () "All of the screen is the window." (blank-rows 0 18) (window-to 0))
(defroutine show-hero ((who u8))
  "Who somebody is and what they can do, on the page."
  (at-window 8 3) (put-blank 12) (at-window 8 3) (put-row speaker-names who 13)
  (at-window 8 5) (say (message hearts)) (at-window 14 5) (put-bar (aref hero-data who 0) 24 4)
  (at-window 8 6) (say (message speed)) (at-window 14 6) (put-bar (aref hero-data who 1) 24 4)
  (blank-rows 8 18)
  (at-window 1 8) (put-row weapon-names who 14)
  (at-window 1 9) (put-row weapon-words who 21)
  (dotimes (bold 2)
    (let ((s (aref spell-of (+ (* who 2) bold))) (y (+ 11 (* bold 3))))
      (at-window 1 y) (put (+ icons bold)) (put 32) (put-row spell-names s 14)
      (dotimes (k 2) (at-window 1 (+ y k 1)) (let ((from (+ (:%address spell-words) (* (u16 s) 44) (* k 22)))) (put-name from (:%bank-of spell-words) 19)))))
  (show-face (+ (aref hero-face who) 1) 1 2))
(defroutine choose-party ()
  "Two of the twelve."
  (open-page)
  (setf lead 0)
  (dotimes (n 2)
    (let ((who (aref party n)) (new t))
      (blank-rows 0 1) (at-window 0 0) (say (+ (message who-first) n))
      (when (and (= n 1) (= who (aref party 0))) (setf who (if (= who 11) 0 (+ who 1))))
      (loop
        (when new (show-hero who) (setf new nil))
        (wait-frame)
        (when (pressed right down) (loop (incf who) (when (= who 12) (setf who 0)) (when (or (= n 0) (/= who (aref party 0))) (return))) (setf new t))
        (when (pressed left up) (loop (setf who (- (if (= who 0) 12 who) 1)) (when (or (= n 0) (/= who (aref party 0))) (return))) (setf new t))
        (when new (beep-move))
        (when (pressed a start) (return)))
      (beep-on)
      (setf (aref party n) who)))
  (setf shown-face 252))

(defroutine shop ()
  (open-page)
  (at-window 1 0) (say (message shop)) (at-window 1 17) (say (message all))
  (let ((line u8 0) (new t))
    (loop
      (when new
        (dotimes (i 6)
          (at-window 1 (+ 3 (* i 2))) (put (if (= i line) pointer 32)) (put-row ware-names i 14)
          (at-window 16 (+ 3 (* i 2)))
          (if (>= (ware-count i) (aref ware-data i 1)) (progn (put 32) (put 45) (put 45)) (put-number (aref ware-data i 0) 3)))
        (at-window 12 1) (put-number coins 5) (put (+ icons 3))
        (at-window 1 15) (put-blank 19) (at-window 1 15) (put-row ware-words line 20)
        (at-window 16 17) (put 120) (put-number (ware-count line) 2)
        (setf new nil))
      (wait-frame)
      (when (pressed down) (incf line) (when (= line 6) (setf line 0)) (setf new t) (beep-move))
      (when (pressed up) (setf line (- (if (= line 0) 6 line) 1) new t) (beep-move))
      (when (pressed a)
        (setf new t)
        (if (or (< coins (aref ware-data line 0)) (>= (ware-count line) (aref ware-data line 1)))
            (beep-off)
            (progn (decf coins (aref ware-data line 0)) (beep-on)
                   (case line (0 (incf tea)) (1 (incf coffee)) (2 (incf lunches)) (3 (incf lining)) (4 (incf edge)) (t (incf hem))))))
      (when (pressed b start) (return))))
  (setf shown-face 252))
(defroutine ware-count ((i u8)) (:returns u8) (case i (0 tea) (1 coffee) (2 lunches) (3 lining) (4 edge) (t hem)))

(defroutine show-picture ((a u8))
  "In the dark."
  (hide-sprites) (window-to 144) (setf scroll-x 0 scroll-y 0)
  (fetch a 0 (+ (:%address palette-data) 8) 56)
  (dotimes (i 4) (fetch a (+ 2368 (* (u16 i) 1024)) buffer 1024) (send buffer (+ #x8000 (* (u16 i) 1024)) 64 1))
  (fetch a 64 buffer 1024) (send buffer #x9800 64 0)
  (fetch a 1088 buffer 1024) (send buffer #x9800 64 1))
