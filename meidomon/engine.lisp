;;;; engine.lisp -- what is saved, copying, portraits, words, and lists to choose from.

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

;; A meidomon is 14 bytes: who, level, experience (2), heart, what is wrong with her, four moves, and how often each can still be used.
(defconst +record+ 14)
(defsave area u8) (defsave px u8) (defsave py u8) (defsave way u8)
(defsave rest-area u8) (defsave rest-x u8) (defsave rest-y u8) ; where she wakes up after losing
(defsave look u8) (defsave rival u8)            ; which of two the player is, and which line Basil has
(defsave coins u16) (defsave repel u8)
(defsave team (array u8 6 +record+)) (defsave team-size u8)
(defsave chest (array u8 30 +record+)) (defsave chest-size u8)
(defsave bag (array u8 +things+))
(defsave flags (array u8 128))
(defsave known (array u8 +species+))            ; 1 seen, 2 had

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; Bank 0 of video memory: 0 to 17 what flies in a battle, 32 to 126 letters, 128 to 143 what is below, 144 to 175 the player and three
;;; others.  Bank 1: the cells of the place, or two portraits.

(defpalette default "#F8F4E8" "#F0A0B8" "#C04078" "#302040")
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles heart-tile "........" ".++.++.." "+++++++." "+++++++." ".+++++.." "..+++..." "...+...." "........")
(deftiles bar-tile "........" "########" "........" "........" "........" "........" "########" "........"
                   "........" "########" "++......" "++......" "++......" "++......" "########" "........"
                   "........" "########" "++++...." "++++...." "++++...." "++++...." "########" "........"
                   "........" "########" "++++++.." "++++++.." "++++++.." "++++++.." "########" "........"
                   "........" "########" "++++++++" "++++++++" "++++++++" "++++++++" "########" "........")
(deftiles bar-end "........" "#......." "#......." "#......." "#......." "#......." "#......." "........")
(deftiles level-tile "........" "#......." "#......." "#...#.#." "#...#.#." "####.#.." "........" "........")
(deftiles bell-tile "...#...." "..#+#..." ".#+++#.." ".#+++#.." "#+++++#." "#######." "...#...." "........")
;; two for sprites, which are 8 by 16 and begin at an even number
(deftiles alert-tile "..####.." "..#..#.." "..#..#.." "..#..#.." "..####.." "..#..#.." "..####.." "........" "........" "........" "........" "........" "........" "........" "........" "........")
(deftiles here-tile ".####..." "#++++#.." "#+--+#.." "#+--+#.." "#++++#.." ".####..." "........" "........" "........" "........" "........" "........" "........" "........" "........" "........")
;;; ---- copying -------------------------------------------------------------------------------------------------------------------------------------

(defgbmacro copy-from (table offset to n)
  "Copy N bytes of a table, wherever it is, from OFFSET on."
  (if (gb::%far-p (gb::%need-object table))
      (list :%far-copy (list :%bank-of table) (list :+ (list :%address table) offset) to n)
      (list :%near-copy (list :+ (list :%address table) offset) to n)))
(defgbmacro from-vault ()
  `(case (aref asset-vault a)
     ,@(loop for i below 12 collect `(,i (copy-from ,(intern (format nil "VAULT-~D" i) :keyword) from to n)))
     (t (copy-from vault-12 from to n))))
(defroutine fetch ((a u8) (offset u16) (to u16) (n u16))
  "N bytes of the asset A."
  (let ((from (+ (aref asset-offset a) offset))) (from-vault)))

(defram space (array u8 1296)) (defram buffer u16) ; 1280 bytes from a multiple of 16 on
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (wait-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine frames ((n u8)) (dotimes (i n) (wait-frame)))
(defroutine fade-out () (dotimes (i 4) (set-brightness (- 3 i)) (frames 2)))
(defroutine fade-in () (dotimes (i 4) (set-brightness (+ i 1)) (frames 2)))

(defroutine put-color ((palette u8) (i u8) (low u8) (high u8))
  "Color I of a palette; those of sprites are numbered from 8."
  (let ((at (+ (* palette 8) (* i 2)))) (setf (aref palette-data at) low (aref palette-data (+ at 1)) high)))

(defram portrait (array u8 73))
(defroutine show-portrait ((set u8) (n u8) (x u8) (y u8) (tile u8) (palette u8))
  "One of the portraits that begin with the asset SET, its corner at X, Y, in 49 tiles of the second bank and three palettes."
  (while (>= n 18) (decf n 18) (incf set))
  (let ((offset (* (u16 n) 857)))
    (fetch set offset (address-of portrait) 73)
    (fetch set (+ offset 73) buffer 784))
  (dotimes (i 24) (setf (aref palette-data (+ (* palette 8) i)) (aref portrait i)))
  (send buffer (+ #x8000 (* (u16 tile) 16)) 49 1)
  (show-palettes) (wait-frame)
  (let ((i u8 0))
    (dotimes (r 7) (dotimes (c 7)
      (set-colored-tile (+ x c) (+ y r) (+ tile i) (logior 8 (+ palette (aref portrait (+ i 24)))))
      (incf i)))))
(defgbmacro portraits-of (what) (asset-number (list (as-lisp what) 0)))

;;; ---- words ---------------------------------------------------------------------------------------------------------------------------------------

(defram pen-at u16)                             ; where in video memory the next letter goes
(defram page u16)                               ; #x9800 for the page, #x9C00 for the window
(defroutine at-screen ((x u8) (y u8)) (setf pen-at (+ page (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:%set-cell pen-at c 0) (incf pen-at))
(defroutine put-blank ((n u8)) (dotimes (i n) (put 32)))
(defroutine put-name ((from u16) (bank u8) (n u8))
  "Letters up to a zero, at most N."
  (dotimes (i n) (let ((c (:%far-peek bank from))) (when (= c 0) (return)) (put c)) (incf from)))
(defgbmacro put-row (table i n)
  "Row I of a table of letters."
  (let ((from `(+ (:%address ,table) (* (u16 ,i) ,n))))
    `(put-name ,from ,(if (gb::%far-p (gb::%need-object table)) `(:%bank-of ,table) 1) ,n)))
(defroutine put-number ((n u16) (wide u8))
  "N at the right of WIDE letters."
  (incf pen-at wide)
  (let ((first t) (at (- pen-at 1)))
    (dotimes (i wide)
      (:%set-cell at (if (or first (/= n 0)) (+ 48 (u8 (rem n 10))) 32) 0)
      (setf n (truncate n 10) first nil)
      (decf at))))
(defroutine blank-rows ((from u8) (to u8)) (while (< from to) (at-screen 0 from) (put-blank 32) (incf from)))
(defroutine blank-page ()
  "An empty page, in the dark."
  (hide-sprites) (setf rwy 144 scroll-x 0 scroll-y 0 page #x9800)
  (blank-rows 0 18) (blank-rows 31 32))

(deftexts messages
  "" "TEACUP CITY" "NEW GAME" "CONTINUE" "MEIDOMON" "BAG" "ALBUM" "MAP" "SAVE" "BATTLE" "RUN" "TAKE ONE OUT" "LEAVE ONE HERE" "LOOK AT HER" "LET HER LEAD"
  "A wild $t|is here!" "$r|wants a battle!" "$r|sends out|$t!" "Your turn,|$a!" "$a uses|$m!" "But she misses!" "Nothing happens."
  "Just the thing:|very strong!" "She hardly minds." "Spotless hit!" "$t is|scorched!" "$t falls|asleep." "$t is|flustered!"
  "$a rolls up|her sleeves." "$a looks|sturdier." "$t loses|heart." "$t is off|her guard." "$a feels|better." "$a hurts|herself, too."
  "$a is fast|asleep." "$a|wakes up!" "$a is too|flustered to move." "The scorch hurts|$a." "$a has|fainted." "$a gains|$n experience."
  "$a is now|level $n!" "$a learns|$m!" "$a wants|to learn $m|but knows four moves.|Which one goes?" "$a does not|learn $m." "You win|$n coins!" "Nobody is left|to battle..."
  "You run back to|the tea room." "You got away!" "You can't get away!" "One can't run from|a trainer!" "You ring the|$i..." "She says no." "Almost! She was|humming along." "She answers!|$t comes|with you!"
  "She waits for you|in the trunk." "That won't help." "You get|$i x$n." "$a feels|better." "$a, are you|ready?|She gets a new|headdress..." "She is promoted to|$t!"
  "Saved." "Not enough coins." "Anything else?" "Your meidomon are|fresh and rested." "She is with you|already." "She has fainted." "You need at least|one with you." "Ding! Wild ones|keep away." "The lavender has|worn off."
  "HEART" "STRENGTH" "GUARD" "SPEED" "NEXT" "SEEN" "WITH YOU" "THE END" "Take $t,|the $k|meidomon?" "THANK YOU FOR|PLAYING!" "NEEDS COLOR" "THE CHAMPION'S|HOUSEHOLD"
  "You get|$n coins." "How will you look?" "ROBIN" "WREN" "$t joins|you!" "BASIL takes|$t!" "Thank you for the|coins you dropped.")
(defparameter *message-names*
  '(nothing city new continue meidomon bag album map save battle run take leave look lead
    wild wants sends your-turn uses misses nothing-happens strong weak spotless scorched sleeps flustered brace guard dishearten expose mend recoil
    asleep wakes fluster scorch-hurts fainted gains level learns forget not-learn win nobody go-back away no-away no-trainer ring no almost answers
    trunk useless got better promote promoted saved poor more rested already she-fainted at-least-one lavender lavender-over
    heart strength guards speed next seen with-you end choose thanks color household purse look-question robin wren joins basil-takes dropped))
(unless (= (length *message-names*) 88) (error "~D names" (length *message-names*)))
(defgbmacro message (name) (or (position name *message-names* :test #'same) (error "There is no message ~S" name)))

;; what stands for $a, $t, $m, $n, $i, $r and $k in a message
(defram who-acts u8) (defram who-else u8) (defram foe-acts u8) (defram the-move u8) (defram the-number u16) (defram the-thing u8) (defram the-trainer u8)
(defram slowly bool)                            ; letter by letter?
(defroutine say ((n u8))
  "A message at PEN-AT; a | begins the next line below."
  (let ((from (+ (:%address messages) (start-of messages n))) (start pen-at))
    (loop
      (let ((c (:%far-peek (:%bank-of messages) from)))
        (incf from)
        (cond ((= c 0) (return))
              ((= c 124) (setf start (+ start 32) pen-at start))
              ((= c 36)
               (setf c (:%far-peek (:%bank-of messages) from)) (incf from)
               (case c
                 (97 (put-row species-names who-acts 10))
                 (116 (put-row species-names who-else 10))
                 (109 (put-row move-names the-move 10))
                 (105 (put-row thing-names the-thing 13))
                 (114 (put-row trainer-names the-trainer 20))
                 (107 (put-row kind-names (aref species-data who-else 0) 6))
                 (t (put-number the-number (if (> the-number 999) 5 (if (> the-number 99) 3 (if (> the-number 9) 2 1)))))))
              (t (put c) (when slowly (unless (held a b) (when (logtest frame-count 2) (tone 20 1)) (wait-frame)))))))))
(defgbmacro start-of (texts n) (list :aref (gb::%text-starts texts) n))

(defroutine open-window ()
  "Six rows at the bottom."
  (setf page #x9C00)
  (at-screen 0 0) (dotimes (i 20) (put rule))
  (blank-rows 1 6)
  (when (/= rwy 96)
    (frames 3)
    (setf rwx 7 rwy 96)
    (dotimes (i 40) (let ((at (* i 4))) (when (> (aref oam at) 96) (setf (aref oam at) 0))))))
(defroutine close-window () (setf rwy 144 page #x9800))
(defroutine wait-a ()
  (when (= page #x9C00) (at-screen 19 5) (put more-tile))
  (loop (wait-frame) (when (pressed a b) (return))) (beep-move)
  (when (= page #x9C00) (at-screen 19 5) (put 32)))
(defroutine show-message ((n u8)) (open-window) (at-screen 1 1) (setf slowly t) (say n) (setf slowly nil))
(defroutine tell ((n u8)) "A message in the window, until the player has read it." (show-message n) (wait-a))
(defroutine flash-message ((n u8)) "The same, but it goes on by itself." (show-message n) (dotimes (i 34) (wait-frame) (when (pressed a b) (return))))
(defroutine yes-p () (:returns bool)
  "YES or NO?  In the window."
  (let ((answer t))
    (loop
      (at-screen 10 0) (put (if answer pointer 32)) (put 89) (put 69) (put 83) (put 32) (put (if answer 32 pointer)) (put 78) (put 79) (put 32)
      (wait-frame)
      (when (pressed left right) (setf answer (not answer)) (beep-move))
      (when (pressed b) (setf answer nil) (return))
      (when (pressed a) (return)))
    (beep-on)
    answer))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 8)))

;;; ---- lists ----------------------------------------------------------------------------------------------------------------------------------------

(defram line-at u8)                             ; the line the pointer is on
(defram top-line u8)
(defroutine put-bar ((n u8) (of u8) (wide u8))
  "How much heart is left, as a bar of WIDE tiles."
  (let ((k (u8 (truncate (+ (* (u16 n) wide 4) (- of 1)) of))))
    (dotimes (i wide) (put (+ bar-tile (min k 4))) (setf k (if (> k 4) (- k 4) 0)))
    (put bar-end)))
(defgbmacro start-line () '(+ page (logand (- pen-at page) #xFFE0)))
(defroutine column ((x u8)) (setf pen-at (+ (start-line) x)))

(defroutine list-line ((what u8) (i u8))
  "Line I of a list; the pen is after the pointer."
  (progn
    (case what
      (0 (say (+ (message meidomon) i)))        ; the menu in the field
      (1 (say (case i (0 (message battle)) (1 (message meidomon)) (2 (message bag)) (t (message run)))))
      (2 (let ((m (aref fight 0 (+ 6 i))))      ; the moves of the one who fights
           (when (/= m 255)
             (put-row move-names m 10) (column 16) (put-number (aref fight 0 (+ 10 i)) 2))))
      (3 (let ((who (aref team i 0)) (level (aref team i 1)))
           (put-row species-names who 10) (column 11) (put level-tile) (put-number level 2)
           (column 14)
           (if (= (aref team i 4) 0) (progn (put 45) (put 45) (put 45) (put 45)) (put-bar (aref team i 4) (sum-of who 0 level) 4))
           (column 19) (put (case (aref team i 5) (0 32) (1 83) (2 90) (t 63)))))
      (4 (put-row thing-names (aref shelf i) 13) (column 15) (put 120) (put-number (aref bag (aref shelf i)) 2))
      (5 (put-row thing-names i 13) (column 15) (put-number (aref thing-price i) 3))
      (6 (put-row species-names (aref chest i 0) 10) (column 13) (put level-tile) (put-number (aref chest i 1) 2))
      (7 (put-number (+ i 1) 2) (column 4)
         (if (= (aref known i) 0) (dotimes (k 6) (put 45)) (put-row species-names i 10)) (column 16) (put (if (= (aref known i) 2) bell-tile 32)))
      (8 (let ((m (aref fresh (+ 6 i)))) (when (/= m 255) (put-row move-names m 10))))
      (9 (say (+ (message take) i)))
      (10 (say (+ (message look) i)))
      (11 (put-row species-names (* i 3) 10))
      (12 (say (+ (message new) i)))
      (t (say (+ (message robin) i))))))
(defram shelf (array u8 +things+)) (defram on-shelf u8)
(defram fresh (array u8 +record+))              ; the one that is being made, or looked at

(defroutine choose ((what u8) (n u8) (rows u8) (x u8) (y u8) (wide u8)) (:returns u8)
  "One of N lines, ROWS of which are shown from X, Y on; 255 for none.  It begins at LINE-AT."
  (let ((new t) (answer u8 255))
    (setf top-line 0)
    (when (>= line-at n) (setf line-at 0))
    (loop
      (when new
        (let ((old top-line))
          (when (< line-at top-line) (setf top-line line-at))
          (when (>= line-at (+ top-line rows)) (setf top-line (+ (- line-at rows) 1)))
          (when (or drawn-new (/= old top-line))
            (dotimes (r rows)
              (at-screen x (+ y r)) (put-blank wide)
              (when (< (+ top-line r) n) (at-screen (+ x 1) (+ y r)) (list-line what (+ top-line r)))))
          (setf drawn-new nil)
          (dotimes (r rows) (at-screen x (+ y r)) (put (if (= r (- line-at top-line)) pointer 32)))
          (when (= what 2)                     ; the kind of the move, in the line above
            (at-screen 12 0) (put-blank 7) (at-screen 12 0)
            (when (/= (aref fight 0 (+ 6 line-at)) 255) (put-row kind-names (aref move-data (aref fight 0 (+ 6 line-at)) 0) 6)))
          (when (= what 4) (describe-thing (aref shelf line-at)))
          (when (= what 5) (describe-thing line-at)))
        (when (/= %brightness 4) (fade-in))
        (setf new nil))
      (wait-frame)
      (when (pressed up) (setf line-at (- (if (= line-at 0) n line-at) 1) new t))
      (when (pressed down) (incf line-at) (when (= line-at n) (setf line-at 0)) (setf new t))
      (when new (beep-move))
      (when (pressed a) (beep-on) (setf answer line-at) (return))
      (when (pressed b start) (beep-off) (return)))
    (setf drawn-new t)
    answer))
(defram drawn-new bool t)
(defroutine describe-thing ((n u8))
  "Two lines at the bottom of the page."
  (blank-rows 14 17)
  (at-screen 0 14) (put-words-far n))
(defgbmacro say-from (texts n)
  `(put-lines (:%bank-of ,texts) (+ (:%address ,texts) (start-of ,texts ,n))))
(defroutine put-lines ((bank u8) (from u16))
  (let ((start pen-at))
    (loop (let ((c (:%far-peek bank from))) (incf from)
            (cond ((= c 0) (return)) ((= c 124) (setf start (+ start 32) pen-at start)) (t (put c)))))))
(defroutine put-words-far ((n u8)) (say-from thing-words n))
