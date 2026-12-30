;;;; engine.lisp -- what is saved, copying, words, faces, and lists to choose from.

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
(defgbmacro the-flag (name) (flag (eval (as-lisp name))))
(defgbmacro the-asset (name) (asset-number (eval (as-lisp name))))
(defgbmacro script (name) (funcall 'script (as-lisp name)))      ; the number of a script that has a name

;;; ---- what is saved ------------------------------------------------------------------------------------------------------------------------------
;;; Of the sisters, Kana is number 0 and Mika number 1, and so is the button of each.

(defsave flags (array u8 200))
(defsave area u8) (defsave px u8) (defsave py u8) (defsave way u8)
(defsave rest-area u8) (defsave rest-x u8) (defsave rest-y u8) ; where they wake up after losing
(defsave buttons u16) (defsave yarn u8)
(defsave bag (array u8 27))                     ; how many there are of each thing
(defsave level (array u8 2)) (defsave learned (array u16 2)) (defsave hearts (array u8 2))
(defsave outfit (array u8 2)) (defsave pin (array u8 2))
(defsave extra (array u8 2 5))                  ; what the wheel has added: hearts, power, guard, speed, flair
(defsave worn-in (array u8 10))                 ; battles that Mika has worn each outfit in
(defsave acts (array u8 7))
(defsave played u16) (defsave clock-in u16)     ; minutes, and frames of the present one

(defgbmacro flag-p (n) `(/= (aref flags ,n) 0))

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; The background takes its tiles 0 to 127 from the third part of video memory and the sprites from the first, so each has 128 of its own; 128 to
;;; 255 are for both.
;;; Walking.  Bank 0: sprites 0 to 95 the sisters; letters 32 to 126; 128 to 143 what is below; 144 on small things.  Bank 1: sprites 0 to 111
;;; seven others; the cells of the place from 0 on, a face 216 to 240.  Palettes of sprites: 0 to 2 the sisters, 3 to 7 the others.
;;; Battles.  Bank 0: sprites 0 to 23 the sisters, 32 to 127 small things.  Bank 1: sprites 0 to 47 foes on the run, 48 on more small things; the
;;; scene from 0 on, the foes 128 to 255.
;;; Palettes of the background: 0 words, 1 to 7 the place; 6 and 7 are lent to a face below the line where a window begins.

(defpalette default "#F8F4E8" "#F0B070" "#B04868" "#302040")
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule-tile "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles bar-tile "........" "########" "........" "........" "........" "........" "########" "........"
                   "........" "########" "++......" "++......" "++......" "++......" "########" "........"
                   "........" "########" "++++...." "++++...." "++++...." "++++...." "########" "........"
                   "........" "########" "++++++.." "++++++.." "++++++.." "++++++.." "########" "........"
                   "........" "########" "++++++++" "++++++++" "++++++++" "++++++++" "########" "........")
(deftiles bar-end "........" "#......." "#......." "#......." "#......." "#......." "#......." "........")
(deftiles heart-tile "........" ".++.++.." "+++++++." "+++++++." ".+++++.." "..+++..." "...+...." "........")
(deftiles lane-tile "........" "........" "........" "--------" "--------" "........" "........" "........")
(deftiles button-tile "..####.." ".#----#." "#-#--#-#" "#------#" "#-#--#-#" "#------#" ".#----#." "..####..")
(deftiles yarn-tile "..####.." ".#+-++#." "#+-++-+#" "#-++-++#" "#++-++-#" ".#-++-#." "..####.#" "......#.")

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
  (setf %new-frame 0) (wait-frame)
  (setf caught (logior caught pad-pressed))
  (incf clock-in) (when (>= clock-in 3584) (setf clock-in 0) (incf played)))
(defram caught u8)                              ; buttons since the last TICK or STAGE, which may take more than one frame
(defgbmacro tapped (who) (case who (0 '(pressed a)) (1 '(pressed b)) (t `(if (= ,who 0) (pressed a) (pressed b)))))
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 149)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine send-asset ((a u8) (offset u16) (to u16) (blocks u8) (bank u8))
  "The same from an asset."
  (while (> blocks 0)
    (let ((n (min blocks 64)))
      (fetch a offset buffer (* (u16 n) 16)) (send buffer to n bank)
      (incf offset 1024) (incf to 1024) (decf blocks n))))
(defroutine frames ((n u8)) (dotimes (i n) (next-frame)))
(defroutine fade-out () (when (/= %brightness 0) (dotimes (i 4) (set-brightness (- 3 i)) (frames 2))))
(defroutine fade-in () (when (/= %brightness 4) (dotimes (i 4) (set-brightness (+ i 1)) (frames 2))))
(defroutine put-color ((palette u8) (i u8) (low u8) (high u8))
  "Color I of a palette; those of sprites are numbered from 8."
  (let ((at (+ (* palette 8) (* i 2)))) (setf (aref palette-data at) low (aref palette-data (+ at 1)) high)))

;;; ---- the window: words in the lower rows, or a page; no sprites show from its first line on -----------------------------------------------------------

(defram face-on u8) (defram face-colors (array u8 16)) ; the palettes 6 and 7 below the line
(defcode below-the-line ()
  (ld a (mem rlcdc)) (and #xFD) (ld (mem rlcdc) a)
  (ld a (mem face-on)) (or a) (ret z)
  (ld a #xB0) (ld (mem rbcps) a) (ld hl face-colors) (ld b 16)
  next (ld a (mem rstat)) (and 2) (jr nz next) (ld a (hl+)) (ld (mem rbcpd) a) (dec b) (jr nz next)
  (ret))
(defcode above-the-line ()                      ; and those of the place again, between two frames
  (ld a (mem face-on)) (or a) (ret z) (ld a (mem %brightness)) (cp 4) (ret nz)
  (ld a #xB0) (ld (mem rbcps) a) (ld hl (+ palette-data 48)) (ld b 16)
  next (ld a (hl+)) (ld (mem rbcpd) a) (dec b) (jr nz next)
  (ret))
(defroutine at-the-line () (:interrupt stat) (below-the-line))
(defroutine window-to ((y u8)) (when (= y 144) (setf face-on 0)) (next-frame) (setf rwx 7 rwy y rlyc (if (= y 96) 94 200)))

(defram pen-at u16)                             ; where in video memory the next letter goes
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine at-screen ((x u8) (y u8)) (setf pen-at (+ #x9800 (* (u16 y) 32) x)))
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
(defroutine put-bar ((n u16) (of u16) (wide u8))
  "How much is left, as a bar of WIDE tiles."
  (let ((k (u8 (truncate (+ (* n wide 4) (- of 1)) of))))
    (dotimes (i wide) (put (+ bar-tile (min k 4))) (setf k (if (> k 4) (- k 4) 0)))
    (put bar-end)))

;; Words of the game itself, in one table: (message NAME)
(defparameter *messages*
  '((new "NEW GAME") (continue "CONTINUE") (kana "KANA") (mika "MIKA")
    (m-sisters "SISTERS") (m-clothes "CLOTHES") (m-bag "BAG") (m-duo "DUO ACTS") (m-where "WHERE TO") (m-save "SAVE")
    (c-hop "HOP") (c-tool "NEEDLE") (c-duo "DUO ACT") (c-bag "BAG") (c-run "RUN") (c-tape "TAPE")
    (s-hearts "HEARTS") (s-power "POWER") (s-guard "GUARD") (s-speed "SPEED") (s-flair "FLAIR")
    (hello "HELLO, KANA + MIKA!") (level "LEVEL") (next "NEXT") (saved "Saved. Labeled, too.") (nothing-here "Nothing at all.") (wearing "WEARING") (matching "A MATCHING SET!")
    (worn "Mika has worn it in.") (not-worn "New. Mika goes first.") (a-kana "A KANA    B MIKA") (b-mika "A WEAR    B MIKA") (b-done "A WEAR    B DONE") (shop "WHAT WILL IT BE?") (sold "Here you are!") (poor "Not enough buttons.") (full "You have plenty.")
    (have "HAVE") (buttons "BUTTONS") (you-get "You get") (learn "A new DUO ACT!") (win "YOU DID IT!") (xp "EXPERIENCE") (level-up "IS NOW LEVEL") (wheel "WHAT GETS MORE?") (stop "STOP THE WHEEL!")
    (turn "'S TURN") (who "ON WHOM?") (no-yarn "Not enough yarn.") (no-both "It takes two.") (no-reach "It's too high up!") (ouch "It's prickly!") (away "You leg it!") (no-away "They're faster!") (no-run "Not from a boss!")
    (nice "NICE!") (great "GREAT!") (lucky "LUCKY!") (counter "COUNTER!") (asleep "Zzz...") (naps "It has a nap.") (chair "CHAIR. She can't move.") (backwards "BACKWARDS! A is B!") (peeled "Peeled off!") (perfect "PERFECT!") (up-again "She's up again!")
    (lost "You've come undone...") (again "TRY AGAIN?") (yes "YES") (no "NO") (thanks "THANK YOU FOR") (thanks-2 "PLAYING!") (rested "Rested, and saved.") (wakes "It has woken up.") (guarded "Room for two!") (surprise "They got you first!") (first "First strike!")
    (time "MINUTES") (the-end "THE END") (drops "It leaves:") (nods "They nod off.") (yarn "YARN") (press "PRESS IN THE RING!")))
(loop for (nil text) in *messages* do (when (> (length text) 22) (error "~S is too long" text)))
(defdata message-words (array u8 #.(length *messages*) 22) (loop for (nil text) in *messages* append (padded text 22)))
(defgbmacro message (name) (or (position name *messages* :key #'car :test #'same) (error "There is no message ~S" name)))
(defroutine say ((n u8)) (put-row message-words n 22))

(defroutine wait-a () (loop (next-frame) (when (pressed a b) (return))) (beep-move))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 8)))

;;; ---- faces ---------------------------------------------------------------------------------------------------------------------------------------------

(defconst +first-face+ #.(asset-number (cons 'face (car (first *faces*)))))
(defdata speaker-names (array u8 #.(length *speakers*) 13) (loop for s in *speakers* append (padded (second s) 13)))
(defdata face-speaker u8 (loop for ((name nil)) in *faces* collect (position name *speakers* :key #'car :test #'same)))
(defram shown-face u8)
(defram face-part (array u8 25))
(defroutine put-face ((n u8) (x u8) (y u8))
  "A face in the window, its corner at X, Y.  Its colors show below the line of the window, or on a page after PAGE-COLORS."
  (let ((a (+ +first-face+ n)))
    (fetch a 0 buffer 400)
    (fetch a 400 (:%address face-part) 25)
    (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (put 32)))
    (send buffer #x8D80 25 1)
    (fetch a 425 (:%address face-colors) 16))
  (setf face-on 1)
  (let ((i u8 0)) (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (:%set-cell pen-at (+ 216 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

;;; ---- pages and lists -------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-page () (hide-sprites) (blank-rows 0 18) (window-to 0) (setf shown-face 252))
(defroutine page-colors () (dotimes (i 16) (setf (aref palette-data (+ 48 i)) (aref face-colors i))) (show-palettes))
(defroutine rule ((y u8)) (at-window 0 y) (dotimes (i 20) (put rule-tile)))
(defroutine headline ((n u8)) (at-window 1 0) (say n) (rule 1))

(defram line-at u8) (defram top-line u8)
(defram shelf (array u8 28)) (defram on-shelf u8) ; the numbers of the things in a list
(defram in-battle bool)                         ; then lists are on the screen and not in the window
(defroutine at-place ((x u8) (y u8)) (if in-battle (at-screen x y) (at-window x y)))
(defram list-of u8)                             ; what the list is of: 0 the menu, 1 things of the bag, 2 clothes, 3 a shop, 4 acts, 5 commands, 6 what can be raised
(defroutine list-line ((i u8) (x u8) (y u8))
  (case list-of
    (0 (say (+ (message m-sisters) i)))
    (1 (put-row thing-names (aref shelf i) 15) (at-place (+ x 16) y) (put-number (aref bag (aref shelf i)) 2))
    (2 (put-row thing-names (aref shelf i) 15) (when (or (= (aref shelf i) (+ 8 (aref outfit who-at))) (= (aref shelf i) (+ 18 (aref pin who-at)))) (at-place (+ x 16) y) (put heart-tile)))
    (3 (put-row thing-names (aref shelf i) 15) (at-place (+ x 15) y) (put-number (aref thing-price (aref shelf i)) 3))
    (4 (put-row act-names (aref shelf i) 15) (at-place (+ x 16) y) (put-number (act-cost (aref shelf i)) 2))
    (5 (say (if (and (= i 1) (= who-at 1)) (message c-tape) (+ (message c-hop) i))))
    (t (say (+ (message s-hearts) i)) (at-place (+ x 9) y) (put-number (stat who-at i) 3))))
(defram who-at u8)                              ; which sister it is about
(defroutine describe ((i u8))
  (case list-of
    (1 (at-place 1 17) (put-blank 18) (at-place 1 17) (put-row thing-words (aref shelf i) 17))
    (2 (describe-wear (aref shelf i)))
    (3 (blank-rows 13 15) (at-window 1 13) (put-row thing-words (aref shelf i) 17) (at-window 1 14) (say (message have)) (put-number (aref bag (aref shelf i)) 3))
    (4 (at-place 1 17) (put-blank 18) (at-place 1 17) (put-row act-words (aref shelf i) 18))
    (t)))
(defroutine choose ((n u8) (rows u8) (x u8) (y u8) (wide u8)) (:returns u8)
  "One of N lines, ROWS of which are shown from X, Y on; 255 for none.  It begins at LINE-AT.  Whose button it was is in CHOSEN-BY."
  (let ((new t) (all t) (answer u8 255))
    (setf top-line 0)
    (when (>= line-at n) (setf line-at 0))
    (loop
      (when new
        (let ((old top-line))
          (when (< line-at top-line) (setf top-line line-at))
          (when (>= line-at (+ top-line rows)) (setf top-line (+ (- line-at rows) 1)))
          (when (or all (/= old top-line))
            (dotimes (r rows)
              (at-place x (+ y r)) (put-blank wide)
              (when (< (+ top-line r) n) (at-place (+ x 1) (+ y r)) (list-line (+ top-line r) (+ x 1) (+ y r)))))
          (setf all nil)
          (dotimes (r rows) (at-place x (+ y r)) (put (if (= r (- line-at top-line)) pointer 32)))
          (describe line-at))
        (setf new nil))
      (if in-battle (stage) (next-frame))
      (when (pressed up) (setf line-at (- (if (= line-at 0) n line-at) 1) new t))
      (when (pressed down) (incf line-at) (when (= line-at n) (setf line-at 0)) (setf new t))
      (when new (beep-move))
      (when (pressed a) (setf chosen-by 0 answer line-at))
      (when (pressed b) (setf chosen-by 1 answer line-at))
      (if in-battle
          (progn (when (pressed select) (setf answer 255) (return))
                 (when (/= answer 255) (when (and (/= chosen-by who-at) (/= list-of 1)) (setf answer 255)) (return)))
          (progn (when (or (pressed start select) (and (pressed b) (/= list-of 1))) (setf answer 255) (return))
                 (when (/= answer 255) (return)))))
    (if (= answer 255) (beep-off) (beep-on))
    answer))
(defram chosen-by u8)
(defroutine yes-p ((x u8) (y u8)) (:returns bool)
  (let ((answer t))
    (loop
      (at-place x y) (put (if answer pointer 32)) (put 89) (put 69) (put 83) (put (if answer 32 pointer)) (put 78) (put 79) (put 32)
      (if in-battle (stage) (next-frame))
      (when (pressed left right) (setf answer (not answer)) (beep-move))
      (when (pressed b) (setf answer nil) (return))
      (when (pressed a) (return)))
    (beep-on)
    answer))

(defroutine show-picture ((a u8))
  "In the dark."
  (hide-sprites) (window-to 144) (setf scroll-x 0 scroll-y 0)
  (fetch a 0 (+ (:%address palette-data) 8) 56) (show-palettes)
  (dotimes (i 4) (fetch a (+ 2368 (* (u16 i) 1024)) buffer 1024) (send buffer (case i (0 #x9000) (1 #x9400) (2 #x8800) (t #x8C00)) 64 1))
  (fetch a 64 buffer 1024) (send buffer #x9800 64 0)
  (fetch a 1088 buffer 1024) (send buffer #x9800 64 1))
