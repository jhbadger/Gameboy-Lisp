;;;; engine.lisp -- memory, what is saved, copying, the picture of each frame, words, faces, pages, scores, and what the ten games share.

(in-package :gb-user)

;;; ---- memory in pages of 256 bytes ------------------------------------------------------------------------------------------------------------------------

(defparameter *gap*
  (let ((a #xC000))
    (dolist (o (gb::%game-order gb::*game*)) (unless (or (gb::%object-rom o) (gb::%object-address o) (gb::%object-saved o)) (incf a (gb::%object-bytes o))))
    (mod (- a) 256))
  "What is missing to the next page; so this must be the first file with variables of the game's own.")
(when (> *gap* 0) (gb::%define-ram 'gap (list 'array 'u8 *gap*) nil nil))
(defram sprites-b (array u8 160))               ; the sprites have two tables; OAM is the other
(defram face-part (array u8 32)) (defram few (array u8 64))
(defram space (array u8 1024))                  ; for copying; and LINES, how far each line of the screen is pushed: two lists of 256 sideways, then up
(defram cells (array u8 1536))                  ; a map of 16 rows of 32, their attributes, and 512 bytes that games call GRID; or the letters of a talk
(defgbmacro buffer () '(:%address space))
(defgbmacro map-at () '(:%address cells))
(defgbmacro letter (i) `(peek (+ (:%address cells) ,i)))
(defgbmacro grid (i) `(peek (+ (:%address cells) 1024 ,i)))
(defgbmacro wide-grid (i) `(peek16 (+ (:%address cells) 1024 (* (u16 ,i) 2))))

(let ((packed (pack-vaults)))
  (loop for bytes in (first packed) for i from 0 do (gb::%define-data (intern (format nil "VAULT-~D" i) :keyword) :u8 bytes))
  (defparameter *asset-places* (second packed)))
(when (> (length *assets*) 255) (error "Too many assets"))
(defdata asset-vault u8 (mapcar #'first *asset-places*))
(defdata asset-offset u16 (mapcar #'second *asset-places*))

(defun as-lisp (form)
  "FORM with the symbols of this package, whatever package the game is compiled from."
  (cond ((consp form) (cons (as-lisp (car form)) (as-lisp (cdr form)))) ((and form (symbolp form)) (intern (symbol-name form) :gb-user)) (t form)))
(defgbmacro known-as (form) "A number that Lisp works out while the game is built." (eval (as-lisp form)))
(defgbmacro the-asset (name) (asset-number (eval (as-lisp name))))
(defgbmacro talk (name) (talk-number (eval (as-lisp name))))

;;; ---- what is saved ------------------------------------------------------------------------------------------------------------------------------

(defconst +games+ 10)
(defsave best-hi (array u16 10 3) (loop for g in *games* append (loop for (nil n) in (third g) collect (floor n 10000)))) ; a score is so many times 10,000 and the rest
(defsave best-lo (array u16 10 3) (loop for g in *games* append (loop for (nil n) in (third g) collect (mod n 10000))))
(defsave best-who (array u8 10 9) (loop for g in *games* append (loop for (who) in (third g) append (map 'list #'char-code who))))
(defsave own-best (array u8 10))                ; 1 if the best score is the player's
(defsave known (array u8 10))                   ; 1 when the rules have been heard
(defsave plays (array u16 10))
(defsave initials (array u8 3) '(65 65 65))
(defsave met bool) (defsave ended bool)

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; Background, bank 0: 1 to 15 signs, 32 to 126 letters.  Bank 1: up to 256 tiles of a scene, or the tiles 216 to 240 a face.  Sprites: 0 to 127 of
;;; both banks, and 128 to 255 of bank 0.  Palette 0 has the words; a face has 6 and 7.

(defpalette default "#281810" "#A85828" "#F89830" "#F8F0D8")
(deftiles signs                                 ; MAIN copies them to 1 and on
  "........" ".#......" ".###...." ".#####.." ".###...." ".#......" "........" "........"   ; a pointer
  "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........"   ; more to read
  "........" "........" "--------" "++++++++" "--------" "........" "........" "........"   ; a rule
  "........" ".##.##.." "+++++++." "+++++++." ".+++++.." "..+++..." "...+...." "........"   ; a heart
  "........" "........" "#..#..#." "#.###.#." "#######." "+++++++." "#######." "........")  ; a crown
(defconst pointer 1) (defconst more-tile 2) (defconst rule-tile 3) (defconst heart-tile 4) (defconst crown-tile 5)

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
(defram front u8) (defram next-front u8)        ; the page of the lines that are shown, 0 for none; and from the next frame on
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
;; After every line of the picture, or at one line.  The Tool Kit would save everything and look after the banks before it calls an interrupt routine, and
;; then the next line has already begun.  Its vector jumps to the label LINES.entry, and what gets that label last keeps it: this table, which is an
;; instruction, a jump to memory at DC00.  MAIN puts another jump there, to LINE-WORK, which must be in the first 16 KB.
(defdata |LINES.entry| u8 '(#xC3 #x00 #xDC) :near t)
(defcode line-work ()
  (push af) (ld a (mem front)) (or a) (jr z once) (push hl) (ld h a) (ld a (mem rly)) (ld l a)
  (ld a (hl)) (ld (mem rscx) a) (inc h) (ld a (hl)) (ld (mem rscy) a) (pop hl) (pop af) (reti)
  once (push bc) (push hl) (call below-the-line) (pop hl) (pop bc) (pop af) (reti))
(defroutine lines () (:interrupt stat) (line-work))
(defcode line-vector () (ld a #xC3) (ld (mem #xDC00) a) (ld hl line-work) (ld a l) (ld (mem #xDC01) a) (ld a h) (ld (mem #xDC02) a) (ret))
(defroutine window-to ((y u8)) (when (= y 144) (setf face-on 0)) (next-frame) (setf rwx 7 rwy y rlyc (case y (96 94) (128 126) (t 200))))

(defram pen-at u16)                             ; where the next letter goes in video memory
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine at-scene ((x u8) (y u8)) (setf pen-at (+ #x9800 (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:near) (:%set-cell pen-at c 0) (incf pen-at))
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

(defroutine put-score ((hi u16) (lo u16))
  "Seven letters wide."
  (if (= hi 0) (progn (put-blank 2) (put-number lo 5)) (progn (put-number hi 3) (let ((d u16 1000)) (dotimes (i 4) (put (+ 48 (u8 (rem (truncate lo d) 10)))) (setf d (truncate d 10)))))))

;; Words of the game itself, in one table: (message NAME)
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
  (fetch (+ +first-talk+ n) 0 (:%address cells) 1500) (setf letter-at 0)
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
(defroutine tell-talk ((n u8)) (say-talk n) (close-talk))

;;; ---- pages and lists -------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-page () (hide-sprites) (blank-rows 0 18) (window-to 0) (setf shown-face 252))
(defroutine close-page () (window-to 144) (blank-rows 0 18))
(defroutine rule ((y u8)) (at-window 0 y) (dotimes (i 20) (put rule-tile)))
(defroutine headline ((n u8)) (at-window 1 0) (say n) (rule 1))

;;; ---- scenes and their parts -------------------------------------------------------------------------------------------------------------------------------

(defdata scene-assets u8 (loop for s in *scene-list* collect (asset-number (list 'scene s))))
(defdata sheet-assets u8 (loop for s in *sheet-list* collect (asset-number (list 'sheet s))))
(defgbmacro scene (name) (or (position name *scene-list* :test #'same) (error "There is no scene ~S" name)))
(defgbmacro sheet (name) (or (position name *sheet-list* :test #'same) (error "There is no sheet ~S" name)))
(defgbmacro part (scene name) (part-number scene name))
(defram scene-asset u8)
(defroutine no-lines () "The background stays where it is again." (setf next-front 0) (next-frame) (next-frame) (setf rstat #x40 scroll-x 0 scroll-y 0))
(defroutine open-scene ((s u8))
  "In the dark."
  (fade-out) (hide-sprites) (no-lines) (when (or (/= rwy 144) (/= rwx 7)) (window-to 144)) (setf scene-asset (aref scene-assets s))
  (fetch scene-asset 0 (:%address palette-data) 64)
  (fetch scene-asset 64 (:%address few) 3)
  (let* ((blocks (aref few 0)) (w (aref few 1)) (h (aref few 2)) (n (* (u16 w) h)) (tiles (+ 72 (* n 2))))
    (send-asset scene-asset tiles #x9000 (if (> blocks 1) 128 64) 1)
    (when (> blocks 2) (send-asset scene-asset (+ tiles 2048) #x8800 (if (= blocks 3) 64 128) 1))
    ;; the numbers of the tiles, then their attributes; a picture as wide as the screen has nothing beside it
    (dotimes (bank 2)
      (dotimes (part 2)
        (let ((from (* part 16)))
          (dotimes (i 512) (setf (aref space i) 0))
          (dotimes (r 16) (when (< (+ from r) h) (fetch scene-asset (+ 72 (* (u16 bank) n) (* (u16 (+ from r)) w)) (+ (buffer) (* (u16 r) 32)) w)))
          (when (and (= part 0) (<= w 32)) (:%near-copy (buffer) (+ (map-at) (* (u16 bank) 512)) 512))
          (send (buffer) (+ #x9800 (* (u16 part) 512)) 32 bank)))))
  (show-palettes))
(defroutine show-map () (:near)
  "The 16 rows of CELLS appear, all at once, between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 147)) (return)))
  (setf rvbk 0 rhdma1 (hi (map-at)) rhdma2 0 rhdma3 #x18 rhdma4 0 rhdma5 31)
  (setf rvbk 1 rhdma1 (hi (+ (map-at) 512)) rhdma2 0 rhdma3 #x18 rhdma4 0 rhdma5 31 rvbk 0))
(defroutine fresh-map ()
  "The scene as it was, in CELLS, without its parts; for a scene as wide as the screen."
  (dotimes (r 16)
    (let ((from (* (u16 r) 20)) (to (+ (map-at) (* (u16 r) 32)))) (fetch scene-asset (+ 72 from) to 20) (fetch scene-asset (+ 432 from) (+ to 512) 20))))
(defroutine load-part ((p u8))
  "The numbers and attributes of a part of the scene to FEW from 4 on, its size before them; up to 28 cells."
  (fetch (+ scene-asset 1) (* (u16 p) 4) (:%address few) 4)
  (fetch (+ scene-asset 1) (+ (aref few 2) (* 256 (u16 (aref few 3)))) (+ (:%address few) 4) (* (u16 (* (aref few 0) (aref few 1))) 2)))
(defroutine map-part ((p u8) (x u8) (y u8))
  "A part goes into CELLS, for SHOW-MAP."
  (load-part p)
  (let* ((w (aref few 0)) (h (aref few 1)) (n (* w h)) (i u8 4) (to (+ (map-at) (* (u16 y) 32) x)))
    (dotimes (r h) (dotimes (c w) (poke (+ to c) (aref few i)) (poke (+ to c 512) (aref few (+ i n))) (incf i)) (incf to 32))))
(defroutine set-part ((p u8) (x u8) (y u8))
  "A part appears on the screen."
  (load-part p)
  (let* ((w (aref few 0)) (h (aref few 1)) (n (* w h)) (i u8 4))
    (dotimes (r h) (at-scene x (+ y r)) (dotimes (c w) (:%set-cell pen-at (aref few i) (aref few (+ i n))) (incf pen-at) (incf i)))))
(defroutine open-sheet ((s u8))
  "The sprites of a game, in the dark."
  (let ((a (aref sheet-assets s)))
    (fetch a 0 (+ (:%address palette-data) 64) 64) (fetch a 64 (:%address few) 3)
    (let ((n0 (aref few 0)) (n1 (aref few 1)) (n2 (aref few 2)))
      (send-asset a 72 #x8000 (* n0 2) 0) (when (> n1 0) (send-asset a 2120 #x8000 (* n1 2) 1)) (when (> n2 0) (send-asset a 4168 #x8800 (* n2 2) 0))))
  (show-palettes))

;;; ---- the picture of a frame ----------------------------------------------------------------------------------------------------------------------------------
;;; (BEGIN-PICTURE), then DRAW for every figure, those in front first, then (END-PICTURE), which waits for the next frame.  The sprites are made in one
;;; table while the hardware copies the other, so a frame that takes too long is late but never torn.

(defram sprite-page u8) (defram sprite-end u8)
(defdata shapes u8
  (let* ((all (reverse *shapes*)) (starts (running all)) (head (* 2 (length all)))) (append (loop for s in starts append (list (logand (+ s head) 255) (ash (+ s head) -8))) (flat all))))
(defgbmacro image (name) (list :u16 (figure-number (eval (as-lisp name)))))
(defcode %draw ((bank u8) (base u16) (n u16) (x i16) (y u8) (flags u8))
  (ld a (mem %bank)) (push af) (ld a (mem bank)) (ld (mem %bank) a) (ld (mem #x2000) a)
  (ld a (mem base)) (ld e a) (ld a (mem (+ base 1))) (ld d a)
  (ld a (mem n)) (ld l a) (ld a (mem (+ n 1))) (ld h a) (add hl hl) (add hl de) (ld a (hl+)) (ld h (hl)) (ld l a) (add hl de)
  (ld a (mem sprite-page)) (ld d a) (ld a (mem sprite-end)) (ld e a)
  (ld a (hl+)) (ld b a) (ld a (hl+)) (ld c a) (ld a b) (or a) (jr z full)
  piece (ld a e) (cp 160) (jr nc full)
  (ld a (mem y)) (add (hl)) (add 16) (ld (de) a) (inc hl) (inc e)
  (ld a (mem flags)) (and #x20) (ld a (hl+)) (jr z straight) (cpl) (inc a) (add c)
  straight (push bc) (ld c a) (ld a (mem x)) (add c) (ld c a) (ld a (mem (+ x 1))) (adc 0) (ld b a)
  (ld a c) (add 8) (ld c a) (ld a b) (adc 0) (jr nz away) (ld a c) (or a) (jr z away) (cp 168) (jr nc away)
  (ld (de) a) (pop bc) (inc e) (ld a (hl+)) (ld (de) a) (inc e) (ld a (mem flags)) (xor (hl)) (inc hl) (ld (de) a) (inc e) (jr next)
  away (pop bc) (dec e) (inc hl) (inc hl)
  next (dec b) (jr nz piece)
  full (ld a e) (ld (mem sprite-end) a) (pop af) (ld (mem %bank) a) (ld (mem #x2000) a) (ret))
(defroutine draw ((n u16) (x i16) (y u8) (flags u8)) (:near)
  "A figure with its corner at X, Y.  FLAGS is 32 to turn it round."
  (%draw (:%bank-of shapes) (:%address shapes) n x y flags))
(defcode no-more-sprites ()
  (ld a (mem sprite-page)) (ld h a) (ld a (mem sprite-end)) (ld l a)
  next (ld a l) (cp 160) (ret nc) (ld (hl) 0) (add 4) (ld l a) (jr next))
(defgbmacro page-of (name) `(hi (:%address ,name)))
(defroutine begin-picture () (:near)
  (setf sprite-page (if (= sprite-page (page-of oam)) (page-of sprites-b) (page-of oam)) sprite-end 0))
(defroutine end-picture () (:near)
  (no-more-sprites) (poke #xFF81 sprite-page) (next-frame)) ; the routine of the Tool Kit that has the sprites copied is at FF80
(defroutine plain-sprites () "Back to the one table that the Tool Kit knows." (hide-sprites) (poke #xFF81 (page-of oam)) (setf sprite-page (page-of oam)))

;;; ---- a list of lines --------------------------------------------------------------------------------------------------------------------------------------------
;;; Entry N - 1 is for line N of the screen, sideways in the first page and up in the second.
(defram back u8)
(defroutine begin-lines () (setf back (if (= next-front (page-of space)) (+ (page-of space) 2) (page-of space))))
(defroutine end-lines () (:near) (setf next-front back))
(defroutine band ((from u8) (to u8) (sideways u8) (up u8)) (:near)
  "The lines from FROM up to TO all alike."
  (when (= from 0) (setf scroll-x sideways scroll-y up) (incf from))
  (let ((at (+ (* (u16 back) 256) (- from 1))))
    (while (< from to) (poke at sideways) (poke (+ at 256) up) (incf at) (incf from))))

;;; ---- scores --------------------------------------------------------------------------------------------------------------------------------------------------------

(defram score-hi u16) (defram score-lo u16) (defram game u8)
(defram hud (array u8 40)) (defram hud-shown (array u8 40)) (defram hud-next u8) ; two rows below the picture; letters are put there, and go to the screen by and by
(defram lives u8) (defram over bool)
(defram message-time u8)
(defroutine hud-put ((i u8) (c u8)) (:near) (setf (aref hud i) c))
(defroutine hud-number ((i u8) (wide u8) (n u16)) (:near)
  (let ((k wide) (first t)) (while (> k 0) (decf k) (hud-put (+ i k) (if (or first (/= n 0)) (+ 48 (u8 (rem n 10))) 32)) (setf n (truncate n 10) first nil))))
(defroutine hud-zeros ((i u8) (wide u8) (n u16)) (:near) (let ((k wide)) (while (> k 0) (decf k) (hud-put (+ i k) (+ 48 (u8 (rem n 10)))) (setf n (truncate n 10)))))
(defroutine hud-score-at ((i u8) (hi u16) (lo u16)) (if (= hi 0) (hud-number i 6 lo) (progn (hud-number i 2 hi) (hud-zeros (+ i 2) 4 lo))))
(defroutine %hud-words ((i u8) (from u16) (bank u8) (n u8)) (let ((ended nil)) (dotimes (k n) (let ((c (if ended 32 (:%far-peek bank (+ from k))))) (when (= c 0) (setf c 32 ended t)) (hud-put (+ i k) c)))))
(defroutine hud-say ((i u8) (m u8) (n u8)) "The first N letters of a message." (%hud-words i (+ (:%address message-words) (* (u16 m) 20)) (:%bank-of message-words) n))
(defroutine tell ((m u8)) "A message in the lower row, for a while." (hud-say 27 m 13) (setf message-time 120))
(defroutine better ((hi1 u16) (lo1 u16) (hi2 u16) (lo2 u16)) (:returns bool) (or (> hi1 hi2) (and (= hi1 hi2) (> lo1 lo2))))
(defroutine hud-scores ()
  (hud-score-at 0 score-hi score-lo)
  (if (better score-hi score-lo (aref best-hi game 0) (aref best-lo game 0)) (hud-score-at 14 score-hi score-lo) (hud-score-at 14 (aref best-hi game 0) (aref best-lo game 0))))
(defroutine points ((n u16)) (incf score-lo n) (while (>= score-lo 10000) (decf score-lo 10000) (when (< score-hi 99) (incf score-hi))) (hud-scores))
(defroutine hud-lives () (dotimes (i 6) (hud-put (+ 20 i) (if (< i lives) heart-tile 32))))
(defroutine show-hud () (:near)
  "A few letters in each frame."
  (when (> message-time 0) (decf message-time) (when (= message-time 0) (dotimes (i 13) (hud-put (+ 27 i) 32))))
  (when (> %queued 20) (return-from show-hud))
  (dotimes (k 14)
    (let ((i hud-next))
      (incf hud-next) (when (>= hud-next 40) (setf hud-next 0))
      (when (/= (aref hud i) (aref hud-shown i))
        (setf (aref hud-shown i) (aref hud i))
        (:%set-cell (+ #x9C00 (u16 (if (< i 20) i (+ i 12)))) (aref hud i) 0)))))
(defroutine open-hud ()
  "In the dark, below the picture of a game that begins."
  (blank-rows 0 2)
  (dotimes (i 40) (setf (aref hud i) 32 (aref hud-shown i) 32))
  (hud-put 13 crown-tile) (hud-scores) (hud-lives) (setf message-time 0 over nil) (window-to 128) (dotimes (i 3) (show-hud)))
(defroutine lose-life () "OVER is true after the last one." (when (> lives 0) (decf lives)) (when (= lives 0) (setf over t)) (hud-lives))
(defroutine more-life () (when (< lives 6) (incf lives) (hud-lives) (tone 32 5) (tell (message extra))))

(defroutine frame ()
  "The end of a frame of a game: the picture is shown, and START makes a pause, in which SELECT gives up."
  (end-picture) (show-hud)
  (when (pressed start)
    (let ((old song))
      (start-song 0) (beep-on)
      (dotimes (i 13) (setf (aref few (+ 50 i)) (aref hud (+ 27 i))))
      (hud-say 27 (message paused) 13)
      (loop (next-frame) (show-hud) (when (pressed start a) (return)) (when (pressed select) (setf over t) (return)))
      (dotimes (i 13) (hud-put (+ 27 i) (aref few (+ 50 i))))
      (start-song old))))

;;; ---- what moves in a game -------------------------------------------------------------------------------------------------------------------------------------------
;;; Every game has the same 24 places for whatever moves.  Positions and speeds are in sixteenths of a pixel.

(defconst +actors+ 24)
(defram ax (array i16 24)) (defram ay (array i16 24)) (defram vx (array i16 24)) (defram vy (array i16 24))
(defram ak (array u8 24)) (defram at (array u8 24)) (defram as (array u8 24)) (defram af (array u8 24)) ; kind, 0 for nobody; time; state; flags for DRAW
(defgbmacro px (i) `(ash (aref ax ,i) -4))
(defgbmacro py (i) `(ash (aref ay ,i) -4))
(defroutine move ((i u8)) (:near) (incf (aref ax i) (aref vx i)) (incf (aref ay i) (aref vy i)))
(defroutine no-actors () (dotimes (i +actors+) (setf (aref ak i) 0 (aref at i) 0 (aref as i) 0 (aref af i) 0 (aref vx i) 0 (aref vy i) 0)))
(defroutine new-actor ((from u8) (to u8) (kind u8) (x i16) (y i16)) (:returns u8)
  "In the first free place from FROM up to TO, at a pixel; 255 if there is none."
  (while (< from to)
    (when (= (aref ak from) 0)
      (setf (aref ak from) kind (aref ax from) (* x 16) (aref ay from) (* y 16) (aref vx from) 0 (aref vy from) 0 (aref at from) 0 (aref as from) 0 (aref af from) 0)
      (return-from new-actor from))
    (incf from))
  255)
(defroutine near-p ((a u8) (b u8) (w u8) (h u8)) (:returns bool) (:near)
  "Are the corners of two of them less than W and H pixels apart?"
  (let ((d (- (px a) (px b)))) (when (< d 0) (setf d (- d))) (when (>= d (i16 w)) (return-from near-p nil))
    (setf d (- (py a) (py b))) (when (< d 0) (setf d (- d))) (< d (i16 h))))
(defroutine far-apart ((a i16) (b i16)) (:returns u16) (:near) (if (> a b) (u16 (- a b)) (u16 (- b a))))
(defdata sine i8 (loop for i below 64 collect (round (* 127 (sin (/ (* 2 pi i) 64))))) :near t)
(defroutine sine-of ((a u8) (r u8)) (:returns i16) (:near)
  "R times the sine of A, of which 64 are a turn."
  (ash (* (i16 (aref sine (logand a 63))) (i16 r)) -7))
(defram ticks u8) (defram long-ticks u16)
(defgbmacro every (n) "True in one of N frames, a power of two." `(= (logand ticks ,(1- n)) 0))
(defroutine wait-picture ((n u8)) "The same picture for N frames." (dotimes (i n) (next-frame) (show-hud)))
