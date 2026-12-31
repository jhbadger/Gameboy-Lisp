;;;; engine.lisp -- copying, chance, frames, sprites, words, pages and lists.  Most of it comes from Kana's Casino.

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
(defgbmacro the-asset (name) (asset-number (eval (as-lisp name))))
(defgbmacro bit-of (name) (bit-tile (as-lisp name)))

;;; ---- words -------------------------------------------------------------------------------------------------------------------------------------------
;;; A routine made with DEFACT may write (SAY "WORDS"), (FLASH "WORDS") or (PICK X Y WIDE ROWS "ONE" "TWO" ...); the words go into one table, which
;;; words.lisp makes when all routines are known, so that they need no room in the first bank.

(defparameter *messages* nil)                   ; the last one first
(defun message-number (text)
  (when (> (length text) 20) (error "~S is too long" text))
  (let ((tail (member text *messages* :test #'equal))) (if tail (1- (length tail)) (progn (push text *messages*) (1- (length *messages*))))))
(defun list-number (texts) "They get numbers that follow each other." (prog1 (length *messages*) (dolist (l texts) (when (> (length l) 20) (error "~S is too long" l)) (push l *messages*))))
(defun with-words (form)
  (cond ((atom form) form)
        ((and (symbolp (car form)) (stringp (second form)) (member (car form) '(say flash words sorry-words) :test #'same))
         (list* (cdr (assoc (car form) '((say . put-message) (flash . flash-message) (words . progn) (sorry-words . sorry-message)) :test #'same)) (message-number (second form)) (with-words (cddr form))))
        ((and (symbolp (car form)) (same (car form) 'pick))
         (destructuring-bind (x y wide rows &rest texts) (cdr form) (list 'choose (length texts) rows x y wide (list-number texts))))
        (t (loop for rest = form then (cdr rest) while (consp rest) collect (with-words (car rest)) into new finally (return (if rest (nconc new rest) new))))))
(defmacro defact (name arguments &body body) `(defroutine ,name ,arguments ,@(if (stringp (car body)) (cons (car body) (with-words (cdr body))) (with-words body))))

;;; ---- tiles for words and pages ------------------------------------------------------------------------------------------------------------------------------
;;; The background takes its tiles 0 to 127 from the third part of video memory and the sprites from the first, so each has 128 of its own; 128 to
;;; 255 are for both.
;;; Bank 0: sprites 0 to 71 the fielders, 72 to 119 the pitcher; letters 32 to 126; 128 on what is below; 160 on the catcher; 224 on ball and shadow.
;;; Bank 1: sprites 0 to 127 the batter, or 0 to 71 the runners; 0 on the ground; a face 216 to 240.

(defpalette default "#182048" "#F8D050" "#F07048" "#F8F8F0")
(deftiles pointer "........" ".+......" ".++-...." ".++++-.." ".++-...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule-tile "........" "........" "........" "--------" "--------" "........" "........" "........")
(deftiles bar-0 "........" "........" "........" "++.++.++" "........" "........" "........" "........")
(deftiles bar-1 "........" "--......" "--......" "--.++.++" "--......" "--......" "........" "........")
(deftiles bar-2 "........" "--.--..." "--.--..." "--.--.++" "--.--..." "--.--..." "........" "........")
(deftiles bar-3 "........" "--.--.--" "--.--.--" "--.--.--" "--.--.--" "--.--.--" "........" "........")
(deftiles lamp-off "........" "..####.." ".#....#." ".#....#." ".#....#." ".#....#." "..####.." "........")
(deftiles lamp-on "........" "..----.." ".------." ".------." ".------." ".------." "..----.." "........")
(deftiles base-off "...##..." "..#..#.." ".#....#." "#......#" "#......#" ".#....#." "..#..#.." "...##...")
(deftiles base-on "...--..." "..----.." ".------." "--------" "--------" ".------." "..----.." "...--...")
(deftiles top-half "........" "...##..." "..####.." ".######." "########" "........" "........" "........")
(deftiles bottom-half "........" "........" "........" "########" ".######." "..####.." "...##..." "........")

(defdata page-colors u8 (palette-bytes '((#x182048 #xF8D050 #xF07048 #xF8F8F0) (#x182048 #xF8D050 #xF07048 #xF8D050) (#xF8D050 #x182048 #x182048 #x182048) (#x205830 #xF8D050 #xF07048 #xF8F8F0) (#x182048 #xF8D050 #xF07048 #x8090C0) (#x182048 #xF8D050 #xF07048 #xF89060) (#x182048 #xF8D050 #xF07048 #xF8F8F0) (#x182048 #xF8D050 #xF07048 #xF8F8F0))))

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

;;; ---- chance --------------------------------------------------------------------------------------------------------------------------------------------

(defram chance-x u8) (defram chance-a u8) (defram chance-b u8) (defram chance-c u8)
(defroutine chance-byte () (:returns u8) (:near)
  (incf chance-x)
  (setf chance-a (logxor (logxor chance-a chance-c) chance-x))
  (incf chance-b chance-a)
  (setf chance-c (logxor (+ chance-c (ash chance-b -1)) chance-a))
  chance-c)
(defroutine stir () (:near) (setf chance-a (logxor chance-a rdiv)) (chance-byte))
(defroutine roll ((n u8)) (:returns u8) (:near)
  "0 to N - 1, all equally likely."
  (let ((mask u8 1) (r u8 0))
    (while (< mask (- n 1)) (setf mask (+ mask mask 1)))
    (loop (setf r (logand (chance-byte) mask)) (when (< r n) (return)))
    r))

;;; ---- frames ------------------------------------------------------------------------------------------------------------------------------------------------

(defram space (array u8 1040)) (defram buffer u16) ; 1024 bytes from a multiple of 16 on
(defram clock u8)                               ; one more in every frame that the game sees
(defroutine next-frame () (:near)
  "WAIT-FRAME, but always from the start of a frame: the interrupt of the window wakes WAIT-FRAME too, and then sprites would be drawn while they are copied."
  (setf %new-frame 0) (wait-frame) (incf clock) (when (/= pad-pressed 0) (stir)))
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
(defroutine dark () (when (/= %brightness 0) (set-brightness 0) (frames 2)))
(defroutine bright () (when (/= %brightness 4) (set-brightness 4) (frames 1)))

;;; ---- sprites ----------------------------------------------------------------------------------------------------------------------------------------------------

(defram oam-at u8)                              ; the next free place in the table of sprites
(defcode obj ((x u8) (y u8) (tile u8) (attributes u8))
  (ld a (mem oam-at)) (cp 160) (ret nc) (ld l a) (ld h #xC0)
  (ld a (mem y)) (add 16) (ld (hl+) a) (ld a (mem x)) (add 8) (ld (hl+) a) (ld a (mem tile)) (ld (hl+) a) (ld a (mem attributes)) (ld (hl+) a)
  (ld a l) (ld (mem oam-at) a) (ret))
(defroutine rest-of-sprites () (while (< oam-at 160) (setf (aref oam oam-at) 0) (incf oam-at 4)))

;;; ---- the window: two lines below the game, or a page; no sprites show from its first line on -----------------------------------------------------------

(defcode below-the-line () (ld a (mem rlcdc)) (and #xFD) (ld (mem rlcdc) a) (ret))
(defroutine at-the-line () (:interrupt stat) (below-the-line))
(defroutine window-to ((y u8)) (next-frame) (setf rwx 7 rwy y rlyc (if (= y 128) 127 200)))

(defram pen-at u16) (defram ink u8)             ; where the next letter goes, and its palette
(defroutine at-window ((x u8) (y u8)) (:near) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine at-ground ((x u8) (y u8)) (setf pen-at (+ #x9800 (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:near) (:%set-cell pen-at c ink) (incf pen-at))
(defroutine put-blank ((n u8)) (dotimes (i n) (put 32)))
(defroutine blank-rows ((from u8) (to u8)) (while (< from to) (at-window 0 from) (put-blank 20) (incf from)))
(defroutine put-name ((from u16) (bank u8) (n u8)) (:returns u8)
  "Letters up to a zero, at most N; how many there were."
  (let ((k u8 0))
    (dotimes (i n) (let ((c (:%far-peek bank from))) (when (= c 0) (return)) (put c)) (incf from) (incf k))
    k))
(defgbmacro put-row (table i n)
  "Row I of a table of letters."
  (let ((from `(+ (:%address ,table) (* (u16 ,i) ,n)))) `(put-name ,from ,(if (gb::%far-p (gb::%need-object table)) `(:%bank-of ,table) 1) ,n)))
(defroutine put-message ((n u16)) (put-row message-words n 20))
(defroutine put-number ((n u16) (wide u8))
  "N at the right of WIDE letters."
  (let ((power u16 1) (first t))
    (dotimes (i (- wide 1)) (setf power (* power 10)))
    (dotimes (i wide)
      (let ((d (u8 (truncate n power)))) (setf n (rem n power))
        (when (or (/= d 0) (= i (- wide 1))) (setf first nil))
        (put (if first 32 (+ d 48))))
      (setf power (truncate power 10)))))
(defroutine put-average ((hits u16) (times u16))
  "As .312"
  (while (> times 60) (setf hits (ash hits -1) times (ash times -1)))
  (let ((n (if (= times 0) 0 (truncate (* hits 1000) times))))
    (if (>= n 1000) (progn (put 49) (put 46) (put 48) (put 48))
        (progn (put 46) (put (+ 48 (u8 (truncate n 100)))) (put (+ 48 (u8 (rem (truncate n 10) 10)))) (put (+ 48 (u8 (rem n 10))))))))
(defroutine put-bar ((n u8))
  "A number from 0 to 15 as five tiles."
  (dotimes (i 5) (put (+ bar-0 (min n 3))) (setf n (if (> n 3) (- n 3) 0))))

(defroutine wait-a () (loop (next-frame) (when (pressed a b start) (return))) (beep-move))
(defroutine wait-some ((n u8)) "Until a button, or two times N frames." (dotimes (i n) (next-frame) (when (pressed a b start) (return)) (next-frame) (when (pressed a b start) (return))))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 7)))

;;; ---- pages and lists -------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-page ()
  "An empty page, in the dark; FADE-IN shows it."
  (fade-out) (hide-sprites) (setf ink 0 scene 0) (blank-rows 0 18) (copy-from page-colors 0 (:%address palette-data) 64) (show-palettes) (window-to 0))
(defram scene u8)                               ; 0 a page, 1 behind the plate, 2 the park, 3 the title
(defroutine rule ((y u8)) (at-window 0 y) (dotimes (i 20) (put rule-tile)))
(defroutine bar-row ((y u8)) "A green row, where the next words go." (setf ink 3) (at-window 0 y) (put-blank 20) (at-window 1 y))
(defram line-at u8) (defram names-in (array u8 16)) ; people to choose from, when FIRST is 65535
(defroutine choose ((n u8) (rows u8) (x u8) (y u8) (wide u8) (first u16)) (:returns u8)
  "One of N messages from FIRST on, in ROWS rows of the window from X, Y; 255 for none.  It begins at LINE-AT."
  (let ((new t) (all t) (answer u8 255) (top u8 0) (was u8 0))
    (when (>= line-at n) (setf line-at 0))
    (loop
      (when new
        (let ((old top))
          (when (< line-at top) (setf top line-at))
          (when (>= line-at (+ top rows)) (setf top (+ (- line-at rows) 1)))
          (when (/= old top) (setf all t)))
        (dotimes (r rows)
          (let ((here (= (+ top r) line-at)))
            (when (or all here (= (+ top r) was))
              (setf ink (if here 2 0)) (at-window x (+ y r)) (put (if here pointer 32))
              (let ((k (if (= first 65535) (put-person (aref names-in (+ top r))) (put-row message-words (+ first top r) 20)))) (when (< k (- wide 1)) (put-blank (- (- wide 1) k)))))))
        (setf new nil all nil ink 0 was line-at))
      (next-frame)
      (when (pressed up) (setf line-at (- (if (= line-at 0) n line-at) 1) new t))
      (when (pressed down) (incf line-at) (when (= line-at n) (setf line-at 0)) (setf new t))
      (when new (beep-move))
      (when (pressed a) (setf answer line-at) (return))
      (when (pressed b) (return)))
    (if (= answer 255) (beep-off) (beep-on))
    answer))

;;; ---- faces ---------------------------------------------------------------------------------------------------------------------------------------------------------

(defconst +first-face+ #.(asset-number '(face 0)))
(defram face-part (array u8 41))
(defroutine put-face ((n u8) (x u8) (y u8))
  "A face on a page, its corner at X, Y: 0 to 47 free agents, 48 on the clubs.  The shirts of your players have the color of your club."
  (let ((a (+ +first-face+ n)))
    (fetch a 0 buffer 400)
    (fetch a 400 (:%address face-part) 41)
    (when (<= n 48)
      (let ((i u8 25))
        (dotimes (k 8)
          (when (and (= (aref face-part i) (known-as (first (color-bytes '(240 112 72))))) (= (aref face-part (+ i 1)) (known-as (second (color-bytes '(240 112 72))))))
            (setf (aref face-part i) (aref shirt-colors (* club-color 2)) (aref face-part (+ i 1)) (aref shirt-colors (+ (* club-color 2) 1))))
          (incf i 2))))
    (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (put 32)))
    (send buffer #x8D80 25 1)
    (dotimes (i 16) (setf (aref palette-data (+ 48 i)) (aref face-part (+ 25 i)))) (show-palettes))
  (let ((i u8 0)) (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (:%set-cell pen-at (+ 216 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

;;; ---- grounds -------------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-ground ((a u8))
  "In the dark."
  (hide-sprites) (window-to 144)
  (fetch a 0 (:%address palette-data) 64) (fetch a 64 (:%address face-part) 1)
  (let ((blocks (* (u16 (aref face-part 0)) 16)))
    (send-asset a 2128 #x9000 (u8 (min blocks 128)) 1)
    (when (> blocks 128) (send-asset a 4176 #x8800 (u8 (- blocks 128)) 1)))
  (send-asset a 80 #x9800 64 0) (send-asset a 1104 #x9800 64 1))
