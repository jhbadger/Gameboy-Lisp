;;;; engine.lisp -- what is saved, copying, pictures, words, and somebody speaking.  Most of it comes from Kana's Dream.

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

(defsave clock u8)                              ; tens of minutes since midnight, 36 to 144
(defsave day u8) (defsave year u8)              ; the day of the year, 0 to 55
(defsave role u8)                               ; 0 Tamsin, 1 Tim
(defsave weather u8) (defsave tomorrow u8)      ; 0 fair, 1 wind, 2 rain, 3 snow, 4 a storm
(defsave coins u16) (defsave earned u16) (defsave crate u16)         ; and what is in the crate for the mail boat
(defsave pep u8)
(defsave have (array u8 +items+))
(defsave tool u8) (defsave seed u8) (defsave in-hand u8) ; what B does, which seeds, and what one holds for somebody, 255 none
(defsave plot (array u8 +plots+))               ; 0 grass, 1 weeds, 2 hoed, and from 3 on a crop
(defsave age (array u8 +plots+)) (defsave wet (array u8 +plots+))
(defsave pot-at (array u16 8)) (defsave pot-state (array u8 8)) ; where in the map; 0 none, 1 empty, 2 baited, 3 full
(defsave float-n u8) (defsave float-soft u8)    ; peelers in the shedding float, and those that are soft
(defsave hens u8) (defsave fed u8) (defsave eggs u8)
(defsave bed-taken (array u8 +beds+))
(defsave hearts (array u8 +friends+)) (defsave spoken (array u8 +friends+)) (defsave given (array u8 +friends+))
(defsave flags (array u8 +flags+))
(defsave done (array u8 8))                     ; how much of each of the eight layers
(defsave fish-seen (array u8 6)) (defsave dish-seen (array u8 +recipes+)) (defsave sold-today (array u8 +recipes+))
(defsave tree-age u8) (defsave tree-wet u8)
(defsave order-item u8) (defsave order-who u8) (defsave order-n u8) (defsave order-left u8) ; 255 none
(defconst +most-pep+ 100)

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; The background takes its tiles 0 to 127 from the third part of video memory and the sprites from the first, so each has 128 of its own; 128 to
;;; 255 are for both.  Bank 0: letters 32 to 126, 128 to 143 what is below, and for the sprites 0 to 31 small things.  Bank 1: the cells of the
;;; place, or the small pictures of a page, 0 to 215, and 216 to 240 a face; for the sprites 0 to 47 the player, 48 to 87 five others.
;;; Palettes of the background: 0 words, 1 to 5 the place, 6 and 7 a face.  Of the sprites: 0 and 1 the player, 2 to 7 whoever is near.

(defpalette default "#F8F4E8" "#A0C8E0" "#3870A8" "#282038")
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule-tile "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles bar-tile "........" "########" "........" "........" "........" "........" "########" "........"
                   "........" "########" "++......" "++......" "++......" "++......" "########" "........"
                   "........" "########" "++++...." "++++...." "++++...." "++++...." "########" "........"
                   "........" "########" "++++++.." "++++++.." "++++++.." "++++++.." "########" "........"
                   "........" "########" "++++++++" "++++++++" "++++++++" "++++++++" "########" "........")
(deftiles bar-end "........" "#......." "#......." "#......." "#......." "#......." "#......." "........")
(deftiles tide-tile "...##..." "..####.." ".######." "########" "...##..." "...##..." "...##..." "........"
                    "...##..." "...##..." "...##..." "########" ".######." "..####.." "...##..." "........")
(deftiles heart-tile "........" ".##.##.." "#++#++#." "#+++++#." ".#+++#.." "..#+#..." "...#...." "........")
(deftiles sky-tile "...#...." ".#...#.." "...##..." "#.####.#" "..####.." ".#.##.#." "...#...." "........"
                   "........" "..##...." ".#..##.." "#.....#." "#......#" ".######." "........" "........"
                   "..###..." ".#...##." "#......#" ".######." "........" ".+..+..+" "+..+..+." "........"
                   "...#...." ".#.#.#.." "..###..." "#######." "..###..." ".#.#.#.." "...#...." "........"
                   "..###..." ".#...##." "#......#" ".######." "...##..." "..##...." "...##..." "...#....")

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
(defroutine next-frame ()
  "WAIT-FRAME, but always from the start of a frame: the interrupt of the window wakes WAIT-FRAME too, and then sprites would be drawn while they are copied."
  (setf %new-frame 0) (wait-frame))
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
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
(defroutine put-color ((palette u8) (i u8) (low u8) (high u8))
  "Color I of a palette; those of sprites are numbered from 8."
  (let ((at (+ (* palette 8) (* i 2)))) (setf (aref palette-data at) low (aref palette-data (+ at 1)) high)))

;;; ---- the window, which has the hearts, words and pages; no sprites show from its first line on ----------------------------------------------------------

(defroutine no-more-sprites () (:interrupt stat) (setf rlcdc (logand rlcdc #xFD)))
(defroutine window-to ((y u8)) (next-frame) (setf rwx 7 rwy y rlyc (if (= y 144) 200 y)))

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

(defparameter *messages*
 '((new "NEW YEAR") (continue "CONTINUE") (spring "SPRING") (summer "SUMMER") (fall "FALL") (winter "WINTER")
    (monday "MON") (tuesday "TUE") (wednesday "WED") (thursday "THU") (friday "FRI") (saturday "SAT") (sunday "SUN")
 
    (fair "Fair.") (windy "Windy.") (rain "Rain.") (snow "Snow.") (storm "Storm.")
    (menu-bag "THE BAG") (menu-book "TIDE BOOK") (menu-friends "PEOPLE") (menu-layers "EIGHT LAYERS") 
 (hold "A HOLD ") (eat "SELECT EAT") (sell "A one, SELECT all")
 (crate "FOR THE MAIL BOAT") (kitchen "WHAT TO BAKE") (seeds-goods "SEED, GOODS") (larger "BIG THINGS")
 (tamsin "TAMSIN") (tim "TIM") (who "WHO GOES OUT FIRST?") (press "A over the full bar") (perfect "Let go by itself!") (all-right "Good. More salt.") (gull "The gull has it.")
 (bite "A BITE! A!") (cast "...") (away "It got away.") (caught "You got") (got "You have") (made "You get")
 (tired "Too tired. Eat!") (no-more "Not enough coins.") (not-now "It won't grow now.") (empty-pot "Needs bait.") (baited "Baited. Tomorrow.") (pots-out "Eight pots are out.") (in-pot "In it:")
 (tide-up "The tide's back in!") (remarks "Remarks") (high "HIGH") (low "LOW") (sold "By mail boat") 
 (order-wants "wants") (order-pays "and pays") (order-ask "HAND IT OVER?") (no-order "Nothing on it yet.") (thanks "Paid, with thanks.")
 (days-left "days left") (year "YEAR") (give-ask "GIVE THIS?") (tomorrow "Tomorrow:") (weeds "Weeds. Good riddance") ))
(gb::%define-texts 'messages (mapcar #'second *messages*))
(defparameter *message-names* (mapcar #'first *messages*))
(defgbmacro message (name) (or (position name *message-names* :test #'same) (error "There is no message ~S" name)))
(defgbmacro start-of (texts n) (list :aref (gb::%text-starts texts) n))
(defroutine say ((n u8)) (put-name (+ (:%address messages) (start-of messages n)) (:%bank-of messages) 20))

(defroutine wait-a () (loop (next-frame) (when (pressed a b) (return))) (beep-move))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 8)))

;;; ---- somebody speaks ---------------------------------------------------------------------------------------------------------------------------------

(defram letters (array u8 1060)) (defram letter-at u16) ; the script, and where we are in it
(defram shown-face u8)
(defram face-part (array u8 25))
(defroutine show-face ((n u8))
  (let ((a (+ +first-face+ n)))
    (fetch a 0 buffer 400)
    (fetch a 400 (:%address face-part) 25)
    (fetch a 425 (+ (:%address palette-data) 48) 16))
  (send buffer #x8D80 25 1)
  (show-palettes)
  (let ((i u8 0)) (dotimes (r 5) (at-window 0 (+ 1 r)) (dotimes (c 5) (:%set-cell pen-at (+ 216 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

(defroutine next-letter () (:returns u8) (let ((b (aref letters letter-at))) (incf letter-at) b))
(defroutine open-talk ()
  (when (/= rwy 96)
    (blank-rows 0 6) (frames 2)
    (window-to 96) (setf shown-face 250)))
(defroutine yes-or-no () (:returns bool)
  (let ((answer t))
    (loop
      (at-window 11 0) (put (if answer pointer 32)) (put 89) (put 69) (put 83) (put (if answer 32 pointer)) (put 78) (put 79) (put 32)
      (next-frame)
      (when (pressed left right) (setf answer (not answer)) (beep-move))
      (when (pressed b) (setf answer nil) (return))
      (when (pressed a) (return)))
    (beep-on)
    answer))
(defdata own-face u8                            ; 251 and 252 whom one plays, calm and glad; 253 and 254 the other
  (list (face-number 'tamsin 'calm) (face-number 'tamsin 'glad) (face-number 'tim 'calm) (face-number 'tim 'glad)
        (face-number 'tim 'calm) (face-number 'tim 'glad) (face-number 'tamsin 'calm) (face-number 'tamsin 'glad)))
(defroutine speak ((asking bool)) (:returns bool)
  "A page of somebody's words; true unless the answer is NO."
  (let ((face (next-letter)) (y u8 1) (left u8 6))
    (when (and (>= face 251) (/= face 255)) (setf face (aref own-face (+ (- face 251) (* role 4)))))
    (open-talk)
    (at-window 0 0) (dotimes (i 20) (put rule-tile))
    (if (= face 255)
        (progn (setf left 1) (blank-rows 1 6))
        (progn (dotimes (i 5) (at-window 5 (+ i 1)) (put-blank 15))
               (when (/= face shown-face) (show-face face))
               (at-window 6 0) (put 32) (put-row speaker-names (aref face-speaker face) 13) (put 32)))
    (setf shown-face face)
    (at-window left y)
    (loop
      (let ((c (next-letter)))
        (cond ((= c 0) (return))
              ((= c 10) (incf y) (at-window left y))
              (t (put c) (when (/= c 32) (unless (held b) (when (logtest frame-count 2) (tone 20 1)) (next-frame)))))))
    (if asking (yes-or-no) (progn (at-window 19 5) (put more-tile) (wait-a) t))))

(defroutine show-picture ((a u8))
  "In the dark."
  (hide-sprites) (window-to 144) (setf scroll-x 0 scroll-y 0)
  (fetch a 0 (+ (:%address palette-data) 8) 56)
  (dotimes (i 4) (fetch a (+ 2368 (* (u16 i) 1024)) buffer 1024) (send buffer (case i (0 #x9000) (1 #x9400) (2 #x8800) (t #x8C00)) 64 1))
  (fetch a 64 buffer 1024) (send buffer #x9800 64 0)
  (fetch a 1088 buffer 1024) (send buffer #x9800 64 1))

;;; ---- sprites ------------------------------------------------------------------------------------------------------------------------------------------------

(defram oam-at u8)                              ; the next free place in the table of sprites
(defcode obj ((x u8) (y u8) (tile u8) (attributes u8))
  (ld a (mem oam-at)) (cp 160) (ret nc) (ld l a) (ld h #xC0)
  (ld a (mem y)) (add 16) (ld (hl+) a) (ld a (mem x)) (add 8) (ld (hl+) a) (ld a (mem tile)) (ld (hl+) a) (ld a (mem attributes)) (ld (hl+) a)
  (ld a l) (ld (mem oam-at) a) (ret))
(defroutine rest-of-sprites () (while (< oam-at 160) (setf (aref oam oam-at) 0) (incf oam-at 4)))
(defgbmacro shape-tile (name) (* 2 (or (position name *shapes* :key #'car :test #'same) (error "No shape ~S" name))))
