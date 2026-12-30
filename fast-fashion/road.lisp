;;;; road.lisp -- the road, drawn line by line.
;;;;
;;;; Twice, in turn, there is a list of what each line of the screen shows: how far the background is pushed sideways and up.  ROAD-ROWS makes one while
;;;; the other is on the screen, and an interrupt after every line passes the next pair on.  The rows of the road are numbered 84 to 1, from the
;;;; bottom of the picture to the horizon.

(in-package :gb-user)

;;; ---- memory in pages of 256 bytes ------------------------------------------------------------------------------------------------------------------------

(defparameter *gap*
  (let ((a #xC000))
    (dolist (o (gb::%game-order gb::*game*)) (unless (or (gb::%object-rom o) (gb::%object-address o) (gb::%object-saved o)) (incf a (gb::%object-bytes o))))
    (mod (- a) 256))
  "What is missing to the next page; so this must be the first file with variables of the game's own.")
(when (> *gap* 0) (gb::%define-ram 'gap (list 'array 'u8 *gap*) nil nil))
(defram lines-a (array u8 512)) (defram lines-b (array u8 512)) ; sideways, then up; for line N at N - 1
(defram bend-at (array u8 256)) (defram slope-at (array u8 256)) (defram thing-at (array u8 256)) ; of the track, for each step
(defram row-x (array i8 128)) (defram row-y (array u8 128)) ; the middle of the road in each row, and its line on the screen; 255 behind a hill
(defram bends (array u8 1536)) (defram distances (array u8 256))
(defram sprites-b (array u8 160))               ; the sprites have two tables too; OAM is the other
(defram front u8) (defram back u8)              ; the pages of the lists
(defram sprite-page u8) (defram sprite-end u8)  ; where the next sprite goes
(defram turned bool) (defram ticks-shown u8)    ; the new picture waits to be shown; frames since the last one

;;; ---- after every line --------------------------------------------------------------------------------------------------------------------------------------
;;; The Tool Kit would save everything and look after the banks before it calls an interrupt routine, and then the next line has already begun.  The
;;; vector jumps to the label LINES.entry.  A routine of that name, further on in the ROM, gets the label, and has 37 cycles to do it in.
;;; It must be in the first 16 KB, which is why it is the last thing that MAIN calls: the Tool Kit then puts it first.

(defcode |LINES.entry| ()
  (push af) (push hl)
  (ld a (mem rly)) (ld l a) (ld a (mem front)) (ld h a)
  (ld a (hl)) (ld (mem rscx) a) (inc h) (ld a (hl)) (ld (mem rscy) a)
  (pop hl) (pop af) (reti))
(defroutine lines () (:interrupt stat) (|LINES.entry|))

;;; ---- a list -------------------------------------------------------------------------------------------------------------------------------------------------

(defcode road-rows ((at u16) (shear i16) (side i16) (sky u8) (dx i16) (x i16) (dy i16) (y i16) (line u8))
  ;; AT is where we are, SHEAR what row after row adds to SIDE, both in 256ths of a pixel; LINE begins at 128, and DX, X, DY and Y with 0.
  (ld b 84)
  row
  ;; which step of the track is that?  It goes to E; bit 7 of D says which stripe
  (ld h (hi distances)) (ld l b) (ld a (mem at)) (add (hl)) (ld d a) (set 7 l) (ld a (mem (+ at 1))) (adc (hl)) (ld e a)
  ;; the bend
  (ld l a) (ld h (hi bend-at)) (ld a (hl)) (or a) (jr z straight)
  (ld c a) (and 15) (ld l b) (srl a) (jr nc even) (set 7 l) even (add (hi bends)) (ld h a) (ld l (hl)) (ld h 0)
  (bit 7 c) (jr z right)
  (xor a) (sub l) (ld l a) (sbc a) (ld h a)
  right (ld a (mem dx)) (add l) (ld (mem dx) a) (ld a (mem (+ dx 1))) (adc h) (ld (mem (+ dx 1)) a)
  straight
  (ld a (mem dx)) (ld l a) (ld a (mem (+ dx 1))) (ld h a) (ld a (mem x)) (add l) (ld l a) (ld a (mem (+ x 1))) (adc h)
  (ld h a) (add 144) (cp 32) (jr c too-far) ; 112 to 143, beyond the edge of the picture
  (ld a l) (ld (mem x) a) (ld a h) (ld (mem (+ x 1)) a)
  too-far
  (ld a (mem (+ x 1))) (ld h (hi row-x)) (ld l b) (ld (hl) a)
  ;; the slope
  (ld h (hi slope-at)) (ld l e) (ld a (hl)) (or a) (jr z level)
  (ld c a) (and 15) (ld l b) (srl a) (jr nc even2) (set 7 l) even2 (add (hi bends)) (ld h a) (ld l (hl))
  (srl l) (ld h 0)                              ; half as much as sideways
  (bit 7 c) (jr z up)
  (xor a) (sub l) (ld l a) (sbc a) (ld h a)
  up (ld a (mem dy)) (add l) (ld (mem dy) a) (ld a (mem (+ dy 1))) (adc h) (ld (mem (+ dy 1)) a)
  level
  (ld a (mem dy)) (ld l a) (ld a (mem (+ dy 1))) (ld h a) (or l) (jr z flat)
  (ld a (mem y)) (add l) (ld (mem y) a) (ld a (mem (+ y 1))) (adc h) (ld (mem (+ y 1)) a)
  flat (ld a (mem (+ y 1)))
  ;; the line on the screen
  (ld c a) (ld a b) (add 43) (sub c) (ld c a)
  (ld a (mem line)) (cp c) (jr z hidden) (jr c hidden)
  (ld a c) (cp 10) (jr c hidden)
  (ld h (hi row-x)) (ld l b) (set 7 l) (ld (hl) c)
  ;; what to push: 48 - X + SIDE
  (push bc)
  (ld a (mem (+ side 1))) (add 48) (ld h (hi row-x)) (res 7 l) (sub (hl)) (ld e a)
  (ld a b) (cp 7) (jr c first) (bit 7 d) (jr z first) (add 88) first (add 71) (ld d a) ; the row of the map
  (ld a (mem back)) (ld h a) (ld a (mem line)) (ld l a) (sub c) (ld b a)
  ;; from the line above the last one up to this one: L is the line, and its place in the list one less
  fill (dec l) (dec l) (ld (hl) e) (inc h) (ld a d) (sub l) (dec a) (ld (hl) a) (dec h) (inc l) (dec b) (jr nz fill)
  (ld a c) (ld (mem line) a)
  (pop bc) (jr next)
  hidden (ld h (hi row-x)) (ld l b) (set 7 l) (ld (hl) 255)
  next
  (ld a (mem shear)) (ld l a) (ld a (mem side)) (sub l) (ld (mem side) a) (ld a (mem (+ shear 1))) (ld l a) (ld a (mem (+ side 1))) (sbc l) (ld (mem (+ side 1)) a)
  (dec b) (jp nz row)
  ;; the horizon stands on the last line of the road
  (ld a (mem line)) (ld c a) (ld a 72) (sub c) (ld d a) (ld a (mem sky)) (ld e a)
  (ld a (mem back)) (ld h a) (ld l c) (dec l)
  air (dec l) (ld (hl) e) (inc h) (ld (hl) d) (dec h) (ld a l) (or a) (jr nz air)
  (ld l 200) (ld (hl) e) (inc h) (ld (hl) d)    ; for the first line of all
  (ret))

(defcode across ((far i16) (row u8))
  ;; FAR times ROW / 64: how many pixels something is from the middle, in that row.  For distances of up to 190.
  (:returns i16)
  (ld a (mem (+ far 1))) (ld b a) (ld a (mem far)) (bit 7 b) (jr z plus) (cpl) (inc a)
  plus (ld e a) (ld d 0) (ld hl 0) (ld a (mem row))
  next (srl a) (jr nc skip) (add hl de) skip (sla e) (rl d) (or a) (jr nz next)
  (add hl hl) (add hl hl) (ld l h) (ld h 0)
  (bit 7 b) (ret z)
  (xor a) (sub l) (ld l a) (sbc a) (ld h a) (ret))

;;; ---- sprites of 8 by 16 --------------------------------------------------------------------------------------------------------------------------------------

(defcode stand ((left i16) (top u8) (tile u8) (flags u8) (columns u8) (rows u8))
  ;; COLUMNS by ROWS of them; LEFT and TOP are as the hardware counts them, 8 and 16 more than on the screen.
  (ld a (mem sprite-page)) (ld h a) (ld a (mem sprite-end)) (ld l a)
  row
  (ld a (mem left)) (ld e a) (ld a (mem (+ left 1))) (ld d a) (ld a (mem columns)) (ld b a) (ld a (mem tile)) (ld c a)
  (ld a (mem flags)) (bit 5 a) (jr z column)
  (ld a b) (dec a) (add a) (add c) (ld c a)     ; the other way round
  column
  (ld a d) (or a) (jr nz skip) (ld a e) (dec a) (cp 167) (jr nc skip)
  (ld a l) (cp 160) (jr nc full)
  (ld a (mem top)) (ld (hl+) a) (ld a e) (ld (hl+) a) (ld a c) (ld (hl+) a) (ld a (mem flags)) (ld (hl+) a)
  skip
  (ld a e) (add 8) (ld e a) (jr nc near) (inc d) near
  (inc c) (inc c) (ld a (mem flags)) (bit 5 a) (jr z on) (dec c) (dec c) (dec c) (dec c) on
  (dec b) (jr nz column)
  (ld a (mem columns)) (add a) (ld c a) (ld a (mem tile)) (add c) (ld (mem tile) a) (ld a (mem top)) (add 16) (ld (mem top) a)
  (ld a (mem rows)) (dec a) (ld (mem rows) a) (jr nz row)
  full (ld a l) (ld (mem sprite-end) a) (ret))
(defcode no-more-sprites ()
  (ld a (mem sprite-page)) (ld h a) (ld a (mem sprite-end)) (ld l a)
  next (ld a l) (cp 160) (ret nc) (ld (hl) 0) (add 4) (ld l a) (jr next))

(defgbmacro page-of (name) `(hi (:%address ,name)))
(defroutine begin-picture ()
  (setf back (if (= front (page-of lines-a)) (page-of lines-b) (page-of lines-a)) sprite-page (if (= sprite-page (page-of oam)) (page-of sprites-b) (page-of oam)) sprite-end 0))
(defroutine show-road ((at u16) (camera i16) (sky u8))
  "CAMERA is how far we are from the middle."
  (road-rows at (* camera 4) (* camera 336) sky 0 0 0 0 128))
(defroutine finish-picture ()
  "Show it when the last one has been there for two frames, which makes 30 pictures a second, and wait until then."
  (no-more-sprites)
  (while (= ticks-shown 0) (asm (halt) (nop)))
  (asm (di)) (poke #xFF81 sprite-page) (setf turned t) (asm (ei)) ; the copying routine of the Tool Kit is in memory at FF80, and takes the page from there
  (while turned (asm (halt) (nop))))
(defroutine flat-picture ()
  "Back to a background that stays where it is."
  (setf rstat 0 scroll-x 0 scroll-y 0 turned nil)
  (poke #xFF81 (page-of oam)) (setf sprite-page (page-of oam)))
