;;;; walls.lisp -- a table in memory, and how it gets on the screen.
;;;;
;;;; Walls are polygons with corners in steps of 4 pixels.  They are filled a row of cells at a time: each edge turns over all pixels to its right in
;;;; the lines that it crosses, and what has been turned an odd number of times is inside.  Every cell with some wall in it becomes a tile, unless there
;;;; is one like it, and its pixels are also the mask that the ball bounces off.  A change only does this for the rows it touches, and tiles that are
;;;; no longer used wait until there is no room for new ones; then all of it is done again.

(in-package :gb-user)

;;; ---- a table: 424 bytes, all in a row, as they are saved ----------------------------------------------------------------------------------------------
(defconst +most-parts+ 40) (defconst +most-polys+ 16) (defconst +most-points+ 100)
(defram kit-name (array u8 12))
(defram world (array u8 4))                     ; gravity, speed, bounce, kick, 0 to 7
(defram looks (array u8 6))                     ; colors, floor, picture, music, host, balls
(defram wire-does (array u8 4))
(defram n-parts u8) (defram n-polys u8) (defram n-points u8) (defram kit-star u8) (defram kit-spare (array u8 2))
(defram part-type (array u8 +most-parts+)) (defram part-x (array u8 +most-parts+)) (defram part-y (array u8 +most-parts+)) (defram part-wire (array u8 +most-parts+)) ; in cells
(defram poly-count (array u8 +most-polys+)) (defram poly-paint (array u8 +most-polys+))
(defram point-x (array u8 +most-points+)) (defram point-y (array u8 +most-points+)) ; in steps of 4 pixels, 0 to 32 and 0 to 64
(defconst +kit+ 424)
(defram old-kit (array u8 +kit+))               ; for UNDO
(defgbmacro kit () '(:%address kit-name))
(defram state-of (array u8 +most-parts+))       ; which picture a part shows
(defram gates bool)                             ; are there any?

(defgbmacro cell-of (x y) `(+ (* (u16 ,y) 16) ,x))
(defgbmacro cell-mask (i) `(peek (+ (:%address cells) ,i))) (defgbmacro cell-owner (i) `(peek (+ (:%address owner) ,i)))

;;; ---- polygons, a row of cells at a time -----------------------------------------------------------------------------------------------------------------
;;; BAND has ten lines of 16 bytes: one more above and one below than the row has, for the outlines.  ONE is the same for a single polygon.

(defcode wipe ((at u16) (n u8)) (ld a (mem at)) (ld l a) (ld a (mem (+ at 1))) (ld h a) (ld a (mem n)) (ld b a) (xor a) next (ld (hl+) a) (dec b) (jr nz next) (ret))
(defcode cross ((x u16) (slope u16) (at u16) (n u8))
  ;; an edge crosses N lines, the first of them at X, in 256ths of a pixel
  row
  (ld a (mem x)) (add 128) (ld a (mem (+ x 1))) (adc 0) (bit 7 a) (jr nz none)
  (ld b a) (srl a) (srl a) (srl a) (ld c a) (ld a (mem at)) (add c) (ld l a) (ld a (mem (+ at 1))) (adc 0) (ld h a)
  (ld a b) (and 7) (ld b a) (ld a #xFF) (jr z first) shift (srl a) (dec b) (jr nz shift)
  first (xor (hl)) (ld (hl+) a) (ld a 15) (sub c) (jr z none) (ld b a) fill (ld a (hl)) (cpl) (ld (hl+) a) (dec b) (jr nz fill)
  none
  (ld a (mem x)) (ld l a) (ld a (mem (+ x 1))) (ld h a) (ld a (mem slope)) (ld e a) (ld a (mem (+ slope 1))) (ld d a) (add hl de) (ld a l) (ld (mem x) a) (ld a h) (ld (mem (+ x 1)) a)
  (ld a (mem at)) (add 16) (ld (mem at) a) (ld a (mem (+ at 1))) (adc 0) (ld (mem (+ at 1)) a)
  (ld a (mem n)) (dec a) (ld (mem n) a) (jr nz row) (ret))
(defcode merge ((paint u8))                     ; ONE is added to BAND, and is empty again; cells it is in get its paint
  (ld hl one) (ld de band) (ld b 160)
  next (ld a (hl)) (or a) (jr z skip)
  (ld c a) (ld a (de)) (or c) (ld (de) a) (xor a) (ld (hl) a)
  (ld a b) (cp 145) (jr nc skip) (cp 17) (jr c skip) ; not for the lines above and below
  (push hl) (ld a l) (sub (lo one)) (and 15) (ld hl paint-row) (add l) (ld l a) (ld a h) (adc 0) (ld h a) (ld a (mem paint)) (ld (hl) a) (pop hl)
  skip (inc hl) (inc de) (dec b) (jr nz next) (ret))
(defroutine edge ((x0 u8) (y0 u8) (x1 u8) (y1 u8) (top i16)) (:returns bool)
  "An edge in the band that begins with the line TOP."
  (when (> y0 y1) (let ((t1 x0) (t2 y0)) (setf x0 x1 y0 y1 x1 t1 y1 t2)))
  (let* ((ya (* (i16 y0) 4)) (yb (* (i16 y1) 4)) (first (max ya top)) (last (min (- yb 1) (+ top 9))))
    (if (and (/= y0 y1) (<= first last))
        (let ((slope (truncate (* (u16 (if (> x1 x0) (- x1 x0) (- x0 x1))) 1024) (u16 (- yb ya)))) (x (* (u16 x0) 1024)))
          (when (< x1 x0) (setf slope (- 0 slope)))
          (cross (+ x (* slope (u16 (- first ya))) (if (< x1 x0) (- 0 (ash (- 0 slope) -1)) (ash slope -1))) slope (+ (:%address one) (* (u16 (- first top)) 16)) (+ 1 (u8 (- last first))))
          t)
        nil)))
(defroutine fill-band ((row u8))
  "All polygons, as far as they are in a row of cells."
  (wipe (:%address band) 160) (wipe (:%address paint-row) 16)
  (let ((j u8 0) (top i16 (- (* (i16 row) 8) 1)))
    (dotimes (p n-polys)
      (let ((n (aref poly-count p)) (some nil))
        (dotimes (k n) (let ((i (+ j k)) (o (if (= (+ k 1) n) j (+ j k 1)))) (when (edge (aref point-x i) (aref point-y i) (aref point-x o) (aref point-y o) top) (setf some t))))
        (when some (merge (+ 1 (aref poly-paint p))))
        (incf j n))))
  (when (= row 0) (copy-bytes (+ (:%address band) 16) (:%address band) 16)) ; no outlines at the ends of the table
  (when (= row 31) (copy-bytes (+ (:%address band) 128) (+ (:%address band) 144) 16)))

;;; ---- cells and their tiles ---------------------------------------------------------------------------------------------------------------------------------
(defram new-mask (array u8 8)) (defram new-edge (array u8 8)) (defram hash u8) (defram all-of u8) (defram any-of u8)
(defram edge-key (array u8 160)) (defram wall-count u8) ; walls have the numbers 1 to WALL-COUNT - 1; 1 is all wall
(defram staged u8) (defram stage-from u8)       ; tiles in SPACE that are not in video memory yet, and the number of the first
(defram too-many bool)
(defcode cut-cell ((col u8))
  ;; the eight bytes of a cell of the band, and those of them that are its outline
  (ld a (mem col)) (add 16) (ld l a) (ld h (hi band)) (ld de new-mask) (ld a 1) (ld (mem hash) a) (xor a) (ld (mem any-of) a) (dec a) (ld (mem all-of) a) (ld c 8)
  row (push bc)
  (ld a (hl)) (ld (de) a) (ld b a) (ld a (mem any-of)) (or b) (ld (mem any-of) a) (ld a (mem all-of)) (and b) (ld (mem all-of) a)
  (ld a (mem col)) (or a) (ld a #xFF) (jr z left) (dec l) (ld a (hl)) (inc l) left (rra) (ld a b) (rra) (and b) (ld c a)
  (ld a (mem col)) (cp 15) (ld a #xFF) (jr z right) (inc l) (ld a (hl)) (dec l) right (rla) (ld a b) (rla) (and c) (ld c a)
  (ld a l) (sub 16) (ld l a) (ld a (hl)) (and c) (ld c a) (ld a l) (add 32) (ld l a) (ld a (hl)) (and c)
  (cpl) (and b) (ld c a)
  (push hl) (ld hl 8) (add hl de) (ld (hl) a) (pop hl) (inc de)
  (ld a (mem hash)) (rlca) (rlca) (rlca) (add c) (xor 5) (ld (mem hash) a) ; no two of the straight outlines get the same number this way
  (pop bc) (dec c) (jr nz row) (ret))
(defcode find-wall () (:returns u8)             ; the number of a tile like the one just cut, or 0
  (ld a (mem wall-count)) (sub 1) (ld b a) (jr z none) (ld hl (+ edge-key 1)) (ld c 1)
  next (ld a (mem hash)) (cp (hl)) (jr z maybe) other (inc hl) (inc c) (dec b) (jr nz next)
  none (xor a) (ret)
  maybe (push hl) (push bc) (ld l c) (ld h 0) (add hl hl) (add hl hl) (add hl hl) (ld a h) (add (hi masks)) (ld h a) (ld de new-mask) (ld b 8)
  same (ld a (de)) (cp (hl)) (jr nz no) (inc de) (inc hl) (dec b) (jr nz same)
  (pop bc) (pop hl) (ld a c) (ret)
  no (pop bc) (pop hl) (jr other))
(defcode stage-tile ((to u16))                  ; outline in both halves, inside in the upper
  (ld a (mem to)) (ld e a) (ld a (mem (+ to 1))) (ld d a) (ld hl new-mask) (ld b 8)
  next (push hl) (ld a l) (add 8) (ld l a) (ld a h) (adc 0) (ld h a) (ld a (hl)) (ld (de) a) (inc de) (pop hl) (ld a (hl+)) (ld (de) a) (inc de) (dec b) (jr nz next) (ret))
(defroutine flush-walls ()
  (when (> staged 0)
    (send (:%address space) (+ (if (< stage-from 128) #x9000 #x8000) (* (u16 stage-from) 16)) staged 1)
    (setf staged 0)))
(defroutine wall-tile () (:returns u8)
  "The number of the tile for the cell just cut."
  (if (= any-of 0)
      0
      (let ((n (find-wall)))
        (when (= n 0)
          (if (>= wall-count 160)
              (setf too-many t n 1)
              (progn
                (setf n wall-count) (incf wall-count)
                (setf (aref edge-key n) hash)
                (copy-bytes (:%address new-mask) (+ (:%address masks) (* (u16 n) 8)) 8)
                (when (or (= staged 64) (= n 128)) (flush-walls))
                (when (= staged 0) (setf stage-from n))
                (stage-tile (+ (:%address space) (* (u16 staged) 16))) (incf staged))))
        n)))
(defroutine forget-walls ()
  (setf wall-count 1 staged 0 too-many nil))

;;; ---- what a cell shows ----------------------------------------------------------------------------------------------------------------------------------------
(defconst +emblem-x+ 4) (defconst +emblem-y+ 14)
(defroutine floor-tile ((x u8) (y u8)) (:returns u8)
  (if (and (/= (aref looks 2) 0) (< (u8 (- x +emblem-x+)) 6) (< (u8 (- y +emblem-y+)) 6))
      (+ 204 (* 6 (- y +emblem-y+)) (- x +emblem-x+))
      (+ 200 (* 2 (logand y 1)) (logand x 1))))
(defroutine lay-parts ((row u8) (k u8))
  "The parts in a row of cells, over the walls in the line K of VIEW."
  (dotimes (i n-parts)
    (let* ((type (aref part-type i)) (w (aref type-w type)) (dy (- row (aref part-y i))))
      (when (and (< dy (aref type-h type)) (aref type-drawn type))
        (let ((from (+ (aref type-art type) (* (+ (* (aref state-of i) (aref type-h type)) dy) w))) (at (cell-of (aref part-x i) row)) (to (+ (* (u16 k) 32) (aref part-x i))))
          (dotimes (c w)
            (setf (aref view to) (aref art-tile from) (aref view (+ to 16)) (aref art-attr from) (cell-mask at) (aref art-solid from) (cell-owner at) (+ i 1))
            (incf from) (incf at) (incf to)))))))
(defroutine show-view ((row u8) (n u8)) (:near)
  "Up to four rows, between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (let ((from (:%address view)) (to (+ #x9800 (* (u16 row) 32))))
    (dotimes (i n)
      (setf rvbk 0 rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 0) (incf from 16)
      (setf rvbk 1 rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 0 rvbk 0) (incf from 16)
      (incf to 32))))
(defroutine lay-row ((row u8) (k u8))
  (fill-band row)
  (let ((at (cell-of 0 row)) (to (* (u16 k) 32)))
    (dotimes (x 16)
      (cut-cell x)
      (let ((n (wall-tile)))
        (setf (cell-mask at) n (cell-owner at) 0)
        (if (= n 0) (setf (aref view to) (floor-tile x row) (aref view (+ to 16)) 1) (setf (aref view to) n (aref view (+ to 16)) (logior 8 (aref paint-row x)))))
      (incf at) (incf to)))
  (lay-parts row k))
(defroutine lay-rows ((from u8) (to u8)) (:returns bool)
  "The rows FROM to TO, that one too, of the table.  False if there are too many different cells."
  (let ((k u8 0) (first from))
    (while (<= from to)
      (lay-row from k) (incf k) (incf from)
      (when too-many (setf staged 0) (return-from lay-rows nil))
      (when (or (= k 4) (> from to)) (flush-walls) (show-view first k) (setf k 0 first from))))
  t)
(defroutine lay-table () (:returns bool) (forget-walls) (lay-rows 0 31))
(defroutine lay-again ((from u8) (to u8)) (:returns bool)
  "After a change."
  (if (lay-rows from (min to 31)) t (lay-table)))

(defroutine show-part ((i u8)) (:near)
  "A part with another picture, while the ball rolls."
  (let* ((type (aref part-type i)) (w (aref type-w type)) (h (aref type-h type)) (x (aref part-x i)) (y (aref part-y i)) (from (+ (aref type-art type) (* (* (aref state-of i) h) w))))
    (when (aref type-drawn type)
      (dotimes (r h)
        (let ((to (+ #x9800 (* (u16 (+ y r)) 32) x)))
          (dotimes (c w) (:%set-cell to (aref art-tile from) (aref art-attr from)) (incf from) (incf to)))))))
(defroutine solid-part ((i u8) (solid bool))
  "Drops are not there while they are down."
  (let* ((type (aref part-type i)) (w (aref type-w type)) (h (aref type-h type)) (x (aref part-x i)) (y (aref part-y i)) (from (aref type-art type)))
    (dotimes (r h) (let ((at (cell-of x (+ y r)))) (dotimes (c w) (setf (cell-mask at) (if solid (aref art-solid from) 0)) (incf at) (incf from))))))

;;; ---- pictures and colors for a table ------------------------------------------------------------------------------------------------------------------------------
(defroutine load-floor ()
  (send-asset (the-asset 'patterns) (* (u16 (aref looks 1)) 64) #x8C80 4 0)
  (send-asset (the-asset 'emblems) (* (u16 (aref looks 2)) 576) #x8CC0 36 0))
(defdata plain-colors u8 (append (palette-bytes '((#xF8F4E8 #xF0B848 #xC03050 #x181020))) (sprite-colors (list *ink* #xA8B0C8 #xF8F8F8)) (sprite-colors (list *ink* #xF8C830 #xF8F8F8))))
(defroutine load-colors ()
  (copy-from plain-colors 0 (:%address palette-data) 8) (copy-from plain-colors 8 (+ (:%address palette-data) 64) 16)
  (fetch (the-asset 'themes) (* (u16 (aref looks 0)) 40) (+ (:%address palette-data) 8) 40))
;; at most six different friends, whose heads are sprites
(defram head-friend (array u8 6)) (defram head-count u8)
(defroutine head-of ((type u8)) (:returns u8)
  "Which of the six heads a friend has, 255 if none."
  (let ((f (- type (+ +plain+ 1)))) (dotimes (i head-count) (when (= (aref head-friend i) f) (return-from head-of i))) 255))
(defroutine add-head ((type u8)) (:returns bool)
  (cond ((<= type +plain+) t) ((/= (head-of type) 255) t) ((= head-count 6) nil)
        (t (let ((f (- type (+ +plain+ 1))))
             (setf (aref head-friend head-count) f)
             (fetch (the-asset 'heads) (* (u16 f) 136) (buffer) 136) (send (buffer) (+ #x8000 (* (u16 head-count) 128)) 8 1)
             (copy-bytes (+ (buffer) 128) (+ (:%address palette-data) 80 (* head-count 8)) 8)
             (incf head-count) t))))
(defroutine all-heads () (setf head-count 0) (dotimes (i n-parts) (add-head (aref part-type i))))
(defroutine load-table ()
  "Everything a table needs on the screen, in the dark, except for its cells."
  (send-asset (the-asset 'sprites) 0 #x8000 +sprite-tiles+ 0)
  (send-asset (the-asset 'part-tiles) 0 #x8A00 +part-tiles+ 1)
  (fetch (the-asset 'part-masks) 0 (+ (:%address masks) 1280) (* +part-masks+ 8))
  (load-floor) (load-colors) (all-heads))
