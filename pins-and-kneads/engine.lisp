;;;; engine.lisp -- memory, what is saved, copying, words, faces, the side of a table, pages and lists.

(in-package :gb-user)

;;; ---- memory in pages of 256 bytes ------------------------------------------------------------------------------------------------------------------------

(defparameter *gap*
  (let ((a #xC000))
    (dolist (o (gb::%game-order gb::*game*)) (unless (or (gb::%object-rom o) (gb::%object-address o) (gb::%object-saved o)) (incf a (gb::%object-bytes o))))
    (mod (- a) 256))
  "What is missing to the next page; so this must be the first file with variables of the game's own.")
(when (> *gap* 0) (gb::%define-ram 'gap (list 'array 'u8 *gap*) nil nil))
;; A table as the ball feels it, in 16 by 32 cells of 8 by 8 pixels.  A scene uses the same memory for its drawing, and a talk for its letters.
(defram cells (array u8 512))                   ; the number of the mask of what is solid in a cell, 0 for nothing
(defram owner (array u8 512))                   ; which part a cell belongs to, from 1 on; 0 for none
(defram masks (array u8 2048))                  ; 8 bytes for each number: up to 159 walls, then parts
(defram space (array u8 1024)) (defconst +letters+ 1024)
(defram band (array u8 160)) (defram band-gap (array u8 96)) (defram one (array u8 160)) (defram paint-row (array u8 16)) (defram view (array u8 128)) (defram row-bytes (array u8 64))
(defgbmacro buffer () '(:%address space))
(defgbmacro letter (i) `(peek (+ (:%address masks) 512 ,i)))
(defgbmacro map-at () '(:%address cells))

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
(defgbmacro talk (name) (talk-number (eval (as-lisp name))))
(defgbmacro bit-of (name) (bit-tile (eval (as-lisp name))))

;;; ---- what is saved ------------------------------------------------------------------------------------------------------------------------------

(defconst +tables+ #.(length *tables*)) (defconst +slots+ 8)
(defsave best-hi (array u16 +tables+ 3)) (defsave best-lo (array u16 +tables+ 3)) ; a score is so many times 10,000 and the rest
(defsave best-who (array u8 +tables+ 9))        ; three letters for each
(defsave own-hi (array u16 +slots+)) (defsave own-lo (array u16 +slots+)) ; and the best on tables of one's own
(defsave stars (array u8 +tables+))
(defsave initials (array u8 3) '(65 65 65))
(defsave met bool) (defsave ended bool)

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; At a table.  Background, bank 0: 1 to 9 signs, 32 to 126 letters, 128 to 199 the side, 200 to 239 the floor.  Bank 1: 2 to 159 walls, which the game makes as
;;; it needs them, from 160 on parts.  Sprites, bank 0: the ball, flippers, the hand; bank 1: heads of friends, eight tiles for each of six.
;;; Palettes: 0 words, 1 to 3 walls, 4 and 5 parts, 6 and 7 a face.  Sprites: 0 ball, 1 flippers and hand, 2 to 7 friends.

(defpalette default "#F8F4E8" "#F0B848" "#C03050" "#181020")
(deftiles signs                                 ; MAIN copies them to 1 and on
  "................................................................#......."
  ".+..............................--------....#...........##......#......."
  ".++#....+++++++.--------........--------...###.........##.......#......."
  ".++++#...+++++..++++++++........--------.#######.#....##........#......."
  ".++#......+++...--------........--------..#####..##..##.........#......."
  ".+.........+....................--------..##.##...####..........#......."
  "................................--------.##...##...##...........#......."
  "................................................................#.......")
(defconst pointer 1) (defconst more-tile 2) (defconst rule-tile 3) (defconst star-tile 6) (defconst tick-tile 7)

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


;;; ---- frames ------------------------------------------------------------------------------------------------------------------------------------------------

(defram caught u8)                              ; buttons since the last TICK, which may take more than one frame
(defroutine next-frame () (:near)
  "WAIT-FRAME, but always from the start of a frame: the interrupt of the window wakes WAIT-FRAME too, and then sprites would be drawn while they are copied."
  (setf %new-frame 0) (wait-frame) (setf caught (logior caught pad-pressed)))
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8)) (:near)
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 149)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine trickle ((from u16) (to u16) (blocks u8)) (:near)
  "The same to bank 0, a block after each line of the picture, without waiting for the next frame."
  (setf rvbk 0 rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (logior 128 (- blocks 1)))
  (while (not (logtest rhdma5 128))))
(defroutine send-asset ((a u8) (offset u16) (to u16) (blocks u8) (bank u8))
  "The same from an asset."
  (while (> blocks 0)
    (let ((n (min blocks 64)))
      (fetch a offset (buffer) (* (u16 n) 16)) (send (buffer) to n bank)
      (incf offset 1024) (incf to 1024) (decf blocks n))))
(defroutine frames ((n u8)) (dotimes (i n) (next-frame)))
(defroutine fade-out () (when (/= %brightness 0) (dotimes (i 4) (set-brightness (- 3 i)) (frames 2))))
(defroutine fade-in () (when (/= %brightness 4) (dotimes (i 4) (set-brightness (+ i 1)) (frames 2))))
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

(defram pen-at u16)                             ; where the next letter goes: in video memory, or in the drawing of a scene, which is in the ordinary one
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine at-scene ((x u8) (y u8)) (setf pen-at (+ (map-at) (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:near) (if (>= pen-at #xC000) (progn (poke pen-at c) (poke (+ pen-at 576) 0)) (:%set-cell pen-at c 0)) (incf pen-at))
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
  (let ((power u16 1) (first t))
    (dotimes (i (- wide 1)) (setf power (* power 10)))
    (dotimes (i wide)
      (let ((d (u8 (truncate n power)))) (setf n (rem n power))
        (when (or (/= d 0) (= i (- wide 1))) (setf first nil))
        (put (if first 32 (+ d 48))))
      (setf power (truncate power 10)))))

;;; ---- scores ----------------------------------------------------------------------------------------------------------------------------------------------

(defram score-hi u16) (defram score-lo u16)
(defroutine put-score ((hi u16) (lo u16)) (if (= hi 0) (progn (put-blank 4) (put-number lo 5)) (progn (put-number hi 5) (let ((d u16 1000)) (dotimes (i 4) (put (+ 48 (u8 (rem (truncate lo d) 10)))) (setf d (truncate d 10)))))))

;; Words of the game itself, in one table: (message NAME)
(defparameter *messages*
  '((play "PLAY A TABLE") (build "THE WORKSHOP") (how "HOW IT WORKS") (stars "THE EIGHT STARS")
    (which "WHICH TABLE?") (ready "START") (apart "TAKE IT APART") (back "BACK") (best "BEST SCORES") (star-at "A STAR AT") (new-star "A STAR!") (yours "YOUR SCORE") (new-best "A NEW BEST!") (again "AGAIN") (leave "LEAVE") (letters-3 "YOUR INITIALS") (host "HOST")
    (paused "PAUSE") (go-on "GO ON") (restart "START AGAIN")
    (whose "A TABLE OF YOUR OWN") (empty "(EMPTY)") (from-what "BEGIN WITH...") (nothing "AN EMPTY TABLE") (simple "ONLY THE BASICS")
    (try "TRY IT") (world "THE WORLD") (looks "LOOKS") (rewards "WIRES") (name "NAME") (undo "UNDO") (save "SAVE") (clear "CLEAR IT ALL") (quit "LEAVE")
    (gravity "GRAVITY") (speed "SPEED") (bounce "BOUNCE") (kick "KICK") (balls "BALLS") (theme "COLORS") (pattern "FLOOR") (emblem "PICTURE") (music "MUSIC")
    (wire-a "WIRE A") (wire-b "WIRE B") (wire-c "WIRE C") (wire-d "WIRE D") (all-lit "WHEN ALL ARE LIT")
    (yes "YES") (no "NO") (sure "ARE YOU SURE?") (unsaved "LEAVE UNSAVED?") (saved "SAVED") (press-a "PRESS A") (change "LEFT/RIGHT CHANGES") (parts "PARTS") (walls "CORNERS") (no-launcher "IT NEEDS A LAUNCHER") (goal "ALL EIGHT!") (of-8 "OF 8")))
(loop for (nil text) in *messages* do (when (> (length text) 20) (error "~S is too long" text)))
(defdata message-words (array u8 #.(length *messages*) 20) (loop for (nil text) in *messages* append (padded text 20)))
(defgbmacro message (name) (or (position name *messages* :key #'car :test #'same) (error "There is no message ~S" name)))
(defroutine say ((n u8)) (put-row message-words n 20))

(defroutine wait-a () (loop (next-frame) (when (pressed a b start) (return))) (beep-move))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 7)))
(defroutine fanfare () (dotimes (k 3) (dotimes (i 4) (tone (+ (case i (0 20) (1 24) (2 27) (t 32)) (* k 2)) 2) (frames 5))) (tone 37 7))

;;; ---- faces in the window ------------------------------------------------------------------------------------------------------------------------------------

(defconst +first-face+ #.(asset-number (cons 'face (car (first *faces*)))))
(defdata speaker-names (array u8 #.(length *speakers*) 14) (loop for s in *speakers* append (padded (second s) 14)))
(defdata face-speaker u8 (loop for ((name nil)) in *faces* collect (position name *speakers* :key #'car :test #'same)))
(defram shown-face u8)
(defram face-part (array u8 25))
(defroutine put-face ((n u8) (x u8) (y u8))
  "A face in the window, its corner at X, Y.  Its colors show below the line of the window, or on a page after PAGE-COLORS."
  (let ((a (+ +first-face+ n)))
    (fetch a 0 (buffer) 400)
    (fetch a 400 (:%address face-part) 25)
    (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (put 32)))
    (send (buffer) #x8D80 25 1)
    (fetch a 425 (:%address face-colors) 16))
  (setf face-on 1)
  (let ((i u8 0)) (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (:%set-cell pen-at (+ 216 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

(defram letter-at u16)
(defconst +first-talk+ #.*first-talk*)
(defroutine open-talk () (when (/= rwy 96) (blank-rows 0 6) (frames 2) (setf shown-face 252) (window-to 96)))
(defroutine close-talk () (when (= rwy 96) (blank-rows 0 6) (window-to 144)) (setf shown-face 252))
(defroutine clear-words () (dotimes (i 5) (at-window 6 (+ i 1)) (put-blank 14)))
(defroutine wait-more () (at-window 19 5) (put more-tile) (wait-a))
(defroutine say-talk ((n u8))
  "A talk, page by page; the window stays."
  (fetch (+ +first-talk+ n) 0 (+ (:%address masks) 512) 1500) (setf letter-at 0)
  (open-talk)
  (loop
    (when (= (letter letter-at) 0) (return))
    (incf letter-at)
    (let ((face (letter letter-at)) (y u8 1))
      (incf letter-at)
      (when (/= face shown-face) (dotimes (i 5) (at-window 0 (+ i 1)) (put-blank 20)) (rule 0) (put-face face 0 1) (setf shown-face face)
        (at-window 6 0) (put 32) (put-row speaker-names (aref face-speaker face) 14) (put 32))
      (clear-words) (at-window 6 1)
      (loop
        (let ((c (letter letter-at)))
          (incf letter-at)
          (cond ((= c 0) (return))
                ((= c 10) (incf y) (at-window 6 y))
                ((= c 12) (wait-more) (clear-words) (setf y 1) (at-window 6 1))
                (t (put c) (when (/= c 32) (unless (held b) (when (logtest frame-count 2) (tone (+ 14 (logand (aref face-speaker face) 15)) 1)) (next-frame))))))))
    (wait-more)))
(defroutine tell ((n u8)) (say-talk n) (close-talk))

;;; ---- pages and lists -------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-page () (hide-sprites) (blank-rows 0 18) (window-to 0) (setf shown-face 252))
(defroutine close-page () (window-to 144) (blank-rows 0 18))
(defroutine rule ((y u8)) (at-window 0 y) (dotimes (i 20) (put rule-tile)))
(defroutine headline ((n u8)) (at-window 1 0) (say n) (rule 1))
(defram line-at u8) (defram top-line u8)
(defram list-of u8) (defram list-from u8)       ; 0 messages from LIST-FROM on, 1 tables, 2 tables of one's own, 3 what a new table begins with
(defroutine own-line ((i u8)) (put (+ i 49)) (put 32) (if (slot-used i) (progn (slot-name i) (put-name (:%address name-line) 1 12)) (say (message empty))))
(defroutine list-line ((i u8))
  (case list-of
    (0 (say (+ list-from i)))
    (1 (if (< i 8) (progn (put (if (/= (aref stars i) 0) star-tile 32)) (put 32) (put-row table-names i 12)) (own-line (- i 8))))
    (2 (own-line i))
    (t (cond ((< i 2) (say (+ (message nothing) i))) (t (put-row table-names (- i 2) 12))))))
(defroutine choose ((n u8) (rows u8) (x u8) (y u8) (wide u8)) (:returns u8)
  "One of N lines, ROWS of which are shown in the window from X, Y on; 255 for none.  It begins at LINE-AT."
  (let ((new t) (all t) (answer u8 255))
    (setf top-line 0)
    (loop
      (when new
        (let ((old top-line))
          (when (< line-at top-line) (setf top-line line-at))
          (when (>= line-at (+ top-line rows)) (setf top-line (+ (- line-at rows) 1)))
          (when (or all (/= old top-line))
            (dotimes (r rows) (at-window x (+ y r)) (put-blank wide) (when (< (+ top-line r) n) (at-window (+ x 1) (+ y r)) (list-line (+ top-line r)))))
          (setf all nil)
          (dotimes (r rows) (at-window x (+ y r)) (put (if (= r (- line-at top-line)) pointer 32))))
        (setf new nil))
      (next-frame)
      (when (pressed up) (setf line-at (- (if (= line-at 0) n line-at) 1) new t))
      (when (pressed down) (incf line-at) (when (= line-at n) (setf line-at 0)) (setf new t))
      (when new (beep-move))
      (when (pressed a start) (setf answer line-at) (return))
      (when (pressed b) (return)))
    (if (= answer 255) (beep-off) (beep-on))
    answer))
(defroutine yes-p ((x u8) (y u8)) (:returns bool)
  (let ((answer nil))
    (loop
      (at-window x y) (put (if answer pointer 32)) (say (message yes)) (put 32) (put (if answer 32 pointer)) (say (message no))
      (next-frame)
      (when (pressed left right) (setf answer (not answer)) (beep-move))
      (when (pressed b) (setf answer nil) (return))
      (when (pressed a) (return)))
    (beep-on)
    answer))

;;; ---- a scene -------------------------------------------------------------------------------------------------------------------------------------

(defdata scene-assets u8 (loop for s in *scene-list* collect (asset-number (list 'scene s))))
(defgbmacro scene (name) (or (position name *scene-list* :test #'same) (error "There is no scene ~S" name)))
(defram scene-asset u8) (defram part-bytes (array u8 8))
(defroutine restore ((x u8) (y u8) (w u8) (h u8))
  "The empty table again."
  (dotimes (r h)
    (let ((from (+ (* (u16 (+ y r)) 20) x)) (to (+ (map-at) (* (u16 (+ y r)) 32) x)))
      (fetch scene-asset (+ 72 from) to w) (fetch scene-asset (+ 432 from) (+ to 576) w))))
(defroutine show () (:near)
  "The drawing appears, all at once, between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (setf rvbk 0 rhdma1 (hi (map-at)) rhdma2 (lo (map-at)) rhdma3 #x18 rhdma4 0 rhdma5 35)
  (setf rvbk 1 rhdma1 (hi (+ (map-at) 576)) rhdma2 (lo (+ (map-at) 576)) rhdma3 #x18 rhdma4 0 rhdma5 35 rvbk 0))
(defroutine open-scene ((s u8))
  "In the dark; what is on the table comes after."
  (fade-out) (hide-sprites) (close-talk) (when (or (/= rwy 144) (/= rwx 7)) (window-to 144)) (setf scroll-x 0 scroll-y 0 scene-asset (aref scene-assets s) )
  (fetch scene-asset 0 (:%address palette-data) 64)
  (fetch scene-asset 64 (:%address part-bytes) 1)
  (send-asset scene-asset 800 #x9000 128 1)
  (when (> (aref part-bytes 0) 2) (send-asset scene-asset 2848 #x8800 128 1))
  (restore 0 0 20 18) (show-palettes))
(defroutine blank-scene ((x u8) (y u8) (n u8)) (at-scene x y) (put-blank n) (at-scene x y))

;;; ---- the side of a table: 18 rows of eight narrow letters --------------------------------------------------------------------------------------------------
;;; They are drawn into tiles, four for each row, so a row costs one short copy however many letters change.

(defram side (array u8 144)) (defram side-new (array u8 18)) (defram side-ink (array u8 18)) ; ink 3 is dark, 2 red
(defcode side-tiles ((from u16) (ink u8))
  ;; eight letters at FROM become 64 bytes in ROW-BYTES
  (ld hl row-bytes) (ld b 64) (xor a) wipe (ld (hl+) a) (dec b) (jr nz wipe)
  (ld de row-bytes) (ld b 4)
  tile (push bc) (push de)
  (ld a (mem from)) (ld l a) (ld a (mem (+ from 1))) (ld h a) (ld a (hl+)) (ld b a) (ld a (hl+)) (ld c a) (ld a l) (ld (mem from) a) (ld a h) (ld (mem (+ from 1)) a)
  (inc de) (inc de) (inc de) (inc de)           ; two rows lower
  (push bc) (ld a b) (call find) (ld b 5)       ; the left one, in the upper half
  left (ld a (hl+)) (swap a) (ld (de) a) (inc de) (inc de) (dec b) (jr nz left)
  (ld a e) (sub 10) (ld e a) (ld a d) (sbc 0) (ld d a)
  (pop bc) (ld a c) (call find) (ld b 5)
  right (ld a (de)) (or (hl)) (inc hl) (ld c a) (ld a (mem ink)) (rra) (ld a c) (jr c low) (xor a) low (ld (de) a) (inc de) (ld a (mem ink)) (and 2) (ld a c) (jr nz high) (xor a) high (ld (de) a) (inc de) (dec b) (jr nz right)
  (pop de) (ld a e) (add 16) (ld e a) (ld a d) (adc 0) (ld d a) (pop bc) (dec b) (jr nz tile)
  (ret)
  find (sub 32) (ld l a) (ld h 0) (ld b h) (ld c l) (add hl hl) (add hl hl) (add hl bc) (ld bc narrow-letters) (add hl bc) (ret))
(defroutine send-side ((r u8)) (side-tiles (+ (:%address side) (* (u16 r) 8)) (aref side-ink r)) (trickle (:%address row-bytes) (+ #x8800 (* (u16 r) 64)) 4) (setf (aref side-new r) 0))
(defram side-next u8)
(defroutine show-side ()
  "At most one row in a frame."
  (dotimes (k 18)
    (incf side-next) (when (>= side-next 18) (setf side-next 0))
    (when (/= (aref side-new side-next) 0) (send-side side-next) (return))))
(defroutine show-all-side () (dotimes (r 18) (when (/= (aref side-new r) 0) (send-side r))))
(defroutine wipe-side ((from u8) (to u8)) (while (< from to) (dotimes (i 8) (setf (aref side (+ (* from 8) i)) 32)) (setf (aref side-new from) 1 (aref side-ink from) 3) (incf from)))
(defroutine side-letter ((r u8) (i u8) (c u8)) (:near) (let ((at (+ (* r 8) i))) (when (/= (aref side at) c) (setf (aref side at) c (aref side-new r) 1))))
(defroutine side-number ((r u8) (from u8) (wide u8) (n u16))
  (dotimes (k wide) (side-letter r (+ from (- wide k 1)) (if (and (= n 0) (> k 0)) 32 (+ 48 (u8 (rem n 10))))) (setf n (truncate n 10))))
(defroutine %side-words ((r u8) (from u16) (bank u8)) (dotimes (i 8) (side-letter r i (:%far-peek bank from)) (incf from)))
(defgbmacro side-row (r table offset) `(%side-words ,r (+ (:%address ,table) ,offset) ,(if (gb::%far-p (gb::%need-object table)) `(:%bank-of ,table) 1)))
(defparameter *side-words* '("SCORE" "BALL" "TIMES" "BONUS" "BEST" "" "TILT!" "SAVED!" "EXTRA" "3 BALLS!" "LOCKED" "GO ON!" "CAPSULE:" "TIMES +1" "SAVER" "BUMP X3" "ALL LIT" "FLOATING" "FASTER!" "LAYER" "HUSH!" "LA LA LA" "SWAPPED!" "HIDING" "SECOND" "WIND" "A STAR!" "WIRE A" "WIRE B" "WIRE C" "WIRE D" "CAKE!" "BONUS +" "THROWN!" "SPARKLE" "HOLD A" "OOPS" "UNDONE" "TOO MANY" "TOO FAR" "ONLY 1" "FRIENDS" "PARTS" "CORNERS" "ONLY 6" "EDGES" "WALLS" "GONE" "NO WIRE" "ONLY 4" "BALL!"))
(defdata side-words (array u8 #.(length *side-words*) 8) (loop for w in *side-words* append (append (map 'list #'char-code w) (loop repeat (- 8 (length w)) collect 32))))
(defgbmacro word-of (w) (or (position w *side-words* :test #'string=) (error "No word ~S" w)))
(defroutine side-word ((r u8) (n u8)) (side-row r side-words (* (u16 n) 8)))
(defroutine open-side ()
  "The window at the right, 32 pixels wide."
  (dotimes (r 18) (at-window 0 r) (dotimes (c 4) (:%set-cell pen-at (+ 128 (* r 4) c) 0) (incf pen-at)))
  (next-frame) (setf face-on 0 rwx 135 rwy 0 rlyc 200))
(defroutine side-colors ((r u8) (n u8) (palette u8)) (while (> n 0) (at-window 0 r) (dotimes (c 4) (:%set-cell pen-at (+ 128 (* r 4) c) palette) (incf pen-at)) (incf r) (decf n)))
(defroutine side-face ((friend u8) (mood u8))
  "In the first four rows; its colors are the palettes 6 and 7."
  (let ((a (+ (known-as *first-small-face*) (* friend 3) mood)))
    (fetch a 0 (buffer) 288) (send (buffer) #x8800 16 0)
    (copy-bytes (+ (buffer) 272) (+ (:%address palette-data) 48) 16)
    (dotimes (r 4) (at-window 0 r) (dotimes (c 4) (:%set-cell pen-at (+ 128 (* r 4) c) (aref space (+ 256 (u16 (+ (* r 4) c))))) (incf pen-at)))
    (show-palettes)))
(defroutine copy-bytes ((from u16) (to u16) (n u16)) (:%near-copy from to n))
