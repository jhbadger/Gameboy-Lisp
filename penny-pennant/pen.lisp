;;;; pen.lisp -- the pen that draws every picture of the game while it is built, and what turns them into tiles and palettes.
;;;;
;;;; A drawing holds colors, numbers #xRRGGBB, or NIL where it is clear.  This is the pen of the other games in this repository;
;;;; most of it began in Bellwarden, one of the examples of the Game Boy Tool Kit in NeoGenera.  New here: large grounds, and figures cut into
;;;; sprites.
(in-package :gb-user)

(defparameter *canvas* nil) (defparameter *wide* 0) (defparameter *high* 0)
(defun new-canvas (wide high &optional color) (setq *wide* wide *high* high *canvas* (make-array (* wide high) :initial-element color)))

;;; ---- the pen -------------------------------------------------------------------------------------------------------------------------------

(defun ink-dot (x y c) (when (and (< -1 x *wide*) (< -1 y *high*)) (setf (aref *canvas* (+ x (* *wide* y))) c)))
(defun at (x y) (when (and (< -1 x *wide*) (< -1 y *high*)) (aref *canvas* (+ x (* *wide* y)))))
(defun box (c x y w h) (dotimes (j h) (dotimes (i w) (ink-dot (+ x i) (+ y j) c))))
(defun rim (c x y w h) (box c x y w 1) (box c x (+ y h -1) w 1) (box c x y 1 h) (box c (+ x w -1) y 1 h))
(defun oval (c cx cy rx &optional (ry rx))
  "An ellipse; its middle and radii can be fractions."
  (loop for y from (floor (- cy ry)) to (ceiling (+ cy ry))
        do (loop for x from (floor (- cx rx)) to (ceiling (+ cx rx))
                 do (when (<= (+ (expt (/ (- x cx) (float rx)) 2) (expt (/ (- y cy) (float ry)) 2)) 1.0) (ink-dot x y c)))))
(defun poly (c &rest points)
  "A filled polygon: x and y of each corner."
  (let* ((corners (loop for (x y) on points by #'cddr collect (cons x y))) (ys (mapcar #'cdr corners)))
    (loop for y from (floor (reduce #'min ys)) to (ceiling (reduce #'max ys))
          do (let ((cuts nil) (middle (+ y 0.01)))
               (loop for (a . rest) on corners for b = (or (car rest) (car corners))
                     do (when (or (and (<= (cdr a) middle) (> (cdr b) middle)) (and (<= (cdr b) middle) (> (cdr a) middle)))
                          (push (+ (car a) (/ (* (- middle (cdr a)) (- (car b) (car a))) (float (- (cdr b) (cdr a))))) cuts)))
               (loop for (from to) on (sort cuts #'<) by #'cddr
                     do (when to (loop for x from (ceiling (- from 0.5)) to (floor (+ to 0.5)) do (ink-dot x y c))))))))
(defun line (c x0 y0 x1 y1 &optional (w 1))
  (let ((n (max 1 (abs (- x1 x0)) (abs (- y1 y0)))))
    (loop for i from 0 to n do (box c (round (+ x0 (/ (* i (- x1 x0)) n))) (round (+ y0 (/ (* i (- y1 y0)) n))) w w))))
(defun path (c w &rest points) (loop for (x0 y0 x1 y1) on points by #'cddr do (when y1 (line c x0 y0 x1 y1 w))))
(defun stamp (x y colors &rest rows)
  "Pixels as a picture; COLORS is a list of characters and colors, and other characters are left alone."
  (loop for row in rows for j from 0
        do (loop for ch across row for i from 0 do (let ((c (member ch colors))) (when c (ink-dot (+ x i) (+ y j) (cadr c)))))))

(defparameter *bayer* #(0 8 2 10 12 4 14 6 3 11 1 9 15 7 13 5))
(defun dithered-p (x y level) "LEVEL is 0 to 16." (< (aref *bayer* (+ (mod x 4) (* 4 (mod y 4)))) level))
(defun blend (y0 y1 &rest colors)
  "The whole width from row Y0 to Y1 in COLORS, each going over into the next."
  (let ((steps (1- (length colors))))
    (loop for y from y0 below y1
          do (multiple-value-bind (n part) (floor (/ (* steps (- y y0)) (- y1 y0)))
               (dotimes (x *wide*) (ink-dot x y (nth (if (dithered-p x y (* 16 part)) (1+ n) n) colors)))))))
(defun glow (c x y r &optional (most 12) only)
  "Light around a place, thinner towards the edge; if there is a list ONLY, just on those colors."
  (loop for j from (- r) to r
        do (loop for i from (- r) to r
                 do (let ((far (/ (sqrt (float (+ (* i i) (* j j)))) r)))
                      (when (and (< far 1) (dithered-p (+ x i) (+ y j) (* most (- 1 far))) (or (null only) (member (at (+ x i) (+ y j)) only))) (ink-dot (+ x i) (+ y j) c))))))

(defparameter *seed* 1)
(defun chance (n) "The same numbers in every build." (setq *seed* (mod (+ (* *seed* 1103) 12289) 65521)) (mod (floor *seed* 7) n))
(defun stars (c n y1 &optional (sky nil))
  (dotimes (i n) (let ((x (chance 160)) (y (chance y1))) (when (or (null sky) (member (at x y) sky)) (ink-dot x y c)))))

;;; ---- palettes for a picture -------------------------------------------------------------------------------------------------------------------
;;; A tile has four colors, and a picture seven palettes.  Each tile begins with a palette of its own, and then the two that lose least by
;;; it become one, again and again.  A HEAP is a list of (color . how many pixels).

(defun far-off (a b)
  "How different two colors look."
  (let ((r (- (ash a -16) (ash b -16))) (g (- (logand (ash a -8) 255) (logand (ash b -8) 255))) (b (- (logand a 255) (logand b 255))))
    (+ (* 3 r r) (* 5 g g) (* 2 b b))))
(defun closest (c palette) (let ((best (car palette))) (dolist (p (cdr palette) best) (when (< (far-off c p) (far-off c best)) (setq best p)))))
(defun loss (heap palette) (loop for (c . n) in heap sum (* n (far-off c (closest c palette)))))
(defun best-colors (heap most)
  "The MOST colors that serve HEAP best: leave out the one that is missed least until so many are left."
  (let ((palette (mapcar #'car heap)))
    (loop while (> (length palette) most)
          do (let ((missed (mapcar (lambda (c) (cons c 0)) palette)))
               ;; without its closest color a pixel gets the next one
               (loop for (c . n) in heap
                     do (let ((first nil) (d1 0) (d2 nil))
                          (dolist (p palette)
                            (let ((d (far-off c p)))
                              (cond ((or (null first) (< d d1)) (when first (setq d2 d1)) (setq first p d1 d))
                                    ((or (null d2) (< d d2)) (setq d2 d)))))
                          (incf (cdr (assoc first missed)) (* n (- d2 d1)))))
               (let ((least (car missed))) (dolist (m (cdr missed)) (when (< (cdr m) (cdr least)) (setq least m)))
                 (setq palette (remove (car least) palette)))))
    palette))
(defun add-heaps (a b)
  (let ((sum (mapcar (lambda (e) (cons (car e) (cdr e))) a)))
    (loop for (c . n) in b do (let ((e (assoc c sum))) (if e (incf (cdr e) n) (push (cons c n) sum))))
    sum))
(defun find-palettes (heaps most size)
  (let ((groups (mapcar (lambda (h) (let ((p (best-colors h size))) (list h p (loss h p)))) heaps)) (known (make-hash-table :test #'equal)))
    ;; those that need nothing new go together first, which leaves few
    (let ((few nil))
      (dolist (g (sort groups #'> :key (lambda (g) (length (first g)))))
        (let ((home (find-if (lambda (f) (null (set-difference (mapcar #'car (first g)) (second f)))) few)))
          (if home (setf (first home) (add-heaps (first home) (first g)) (third home) (loss (first home) (second home))) (push g few))))
      (setq groups (loop for g in few for i from 0 collect (append g (list i)))))
    (let ((next (length groups)))
      (loop while (> (length groups) most)
            do (let ((least nil) (pair nil) (new nil))
                 (loop for (a . rest) on groups
                       do (dolist (b rest)
                            (let* ((key (cons (fourth a) (fourth b)))
                                   (entry (or (gethash key known)
                                              (setf (gethash key known)
                                                    (let* ((h (add-heaps (first a) (first b))) (p (best-colors h size)) (l (loss h p))) (list (- l (third a) (third b)) h p l))))))
                              (when (or (null least) (< (first entry) least)) (setq least (first entry) pair (list a b) new (cdr entry))))))
                 (setq groups (cons (append new (list next)) (remove (first pair) (remove (second pair) groups))))
                 (incf next))))
    (mapcar #'second groups)))

(defun tile-heap (x y)
  (let ((heap nil)) (dotimes (j 8) (dotimes (i 8) (let ((c (at (+ x i) (+ y j)))) (when c (let ((e (assoc c heap))) (if e (incf (cdr e)) (push (cons c 1) heap))))))) heap))
(defun tile-bytes (x y palette)
  "The 16 bytes of the tile at X, Y; what is clear is color 0, so for sprites PALETTE begins with NIL."
  (loop for j below 8
        append (let ((low 0) (high 0))
                 (dotimes (i 8)
                   (let* ((c (at (+ x i) (+ y j))) (n (if c (position (closest c (remove nil palette)) palette) 0)))
                     (setq low (+ low low (logand n 1)) high (+ high high (ash n -1)))))
                 (list low high))))
(defun rgb-list (c) (list (ash c -16) (logand (ash c -8) 255) (logand c 255)))

;;; ---- tools from Bellwarden ------------------------------------------------------------------------------------------------------------------------

(defun brightness (c) (+ (* 3 (ash c -16)) (* 6 (logand (ash c -8) 255)) (logand c 255)))
(defun full-palette (p &optional (size 4))
  "P from light to dark, with exactly SIZE colors.  Every palette of the ground has this order, so that a cell can be shown in blues or reds."
  (let ((p (sort (copy-list p) #'> :key #'brightness))) (append p (loop repeat (- size (length p)) collect (car (last p))))))
(defun picture-heaps (wide high)
  (loop for y from 0 below high by 8 append (loop for x from 0 below wide by 8 collect (tile-heap x y))))
(defun best-palette (heap palettes)
  "The number of the palette that loses least."
  (let ((best 0) (least nil))
    (loop for p in palettes for n from 0 do (let ((l (loss heap p))) (when (or (null least) (< l least)) (setq best n least l))))
    best))
(defun palette-bytes (palettes) (loop for p in palettes append (apply #'color-bytes (mapcar #'rgb-list p))))

(defun inked (&optional (ink #x181020))
  "A line of INK around what has been drawn."
  (let ((found nil))
    (dotimes (y *high*)
      (dotimes (x *wide*)
        (when (and (null (at x y)) (or (at (1- x) y) (at (1+ x) y) (at x (1- y)) (at x (1+ y)))) (push (cons x y) found))))
    (dolist (p found) (ink-dot (car p) (cdr p) ink))))
(defun shifted (canvas dx dy)
  "A copy of CANVAS, of the present size, moved by DX and DY."
  (let ((new (make-array (* *wide* *high*) :initial-element nil)))
    (dotimes (y *high* new)
      (dotimes (x *wide*)
        (let ((c (aref canvas (+ x (* *wide* y)))) (i (+ x dx)) (j (+ y dy)))
          (when (and c (< -1 i *wide*) (< -1 j *high*)) (setf (aref new (+ i (* *wide* j))) c)))))))
(defun some-palettes (heaps most)
  "MOST palettes of four colors for HEAPS, from light to dark."
  (let ((palettes (mapcar #'full-palette (find-palettes heaps most 4)))) (append palettes (loop repeat (- most (length palettes)) collect (car palettes)))))
(defun different-heaps (heaps)
  "HEAPS without those that are there already."
  (let ((seen (make-hash-table :test #'equal)))
    (loop for h in heaps for key = (sort (mapcar (lambda (e) (+ (* 256 (car e)) (cdr e))) h) #'<) unless (gethash key seen) collect (progn (setf (gethash key seen) t) h))))

(defun padded (text n) "The letters of TEXT, and zeros up to N."
  (when (> (length text) n) (error "~S has more than ~D letters" text n))
  (append (map 'list #'char-code text) (loop repeat (- n (length text)) collect 0)))
(defun words-of (text) (loop with start = 0 for end = (position #\Space text :start start) collect (subseq text start end) while end do (setq start (1+ end))))
(defun same (a b) (string= (string a) (string b)))
(defun flat (lists) (loop for l in lists append l))
(defun running (lists) "Where each list begins when they are joined." (let ((n 0)) (loop for l in lists collect n do (incf n (length l)))))

;;; ---- whole pictures, with tiles that are used again, also turned round ---------------------------------------------------------------------------

(defun flipped-tile (bytes across down)
  "The 16 bytes of a tile turned round."
  (let ((rows (loop for (a b) on bytes by #'cddr collect (if across (list (mirrored a) (mirrored b)) (list a b)))))
    (flat (if down (reverse rows) rows))))
(defun mirrored (byte) (let ((r 0)) (dotimes (i 8 r) (when (logtest byte (ash 1 i)) (setq r (logior r (ash 128 (- i))))))))

;;; A GROUND is a picture for the background, up to 256 by 256 pixels.  Its asset has 64 bytes of colors, how many blocks of 16 tiles, the numbers
;;; of 32 by 32 tiles from 80 on, their attributes from 1104 on, and the tiles, at most 256, from 2128 on.  Palettes 0 and 1 are for words.

(defmacro drawn (wide high &body body) "A canvas of its own." `(let ((*canvas* nil) (*wide* 0) (*high* 0)) (new-canvas ,wide ,high) ,@body *canvas*))
(defparameter *words-colors* '(#x182048 #xF8D050 #xF07048 #xF8F8F0))
(defparameter *gold-words* '(#x182048 #xF8D050 #xF07048 #xF8D050))
(defparameter *most-palettes* 6)
(defun make-ground (name)
  "Of the canvas, which is 256 pixels wide."
  (let* ((palettes (some-palettes (different-heaps (picture-heaps *wide* *high*)) *most-palettes*)) (known (make-hash-table :test #'equal)) (tiles nil) (n 0) (cells nil) (attributes nil))
    (loop for y from 0 below *high* by 8
          do (loop for x from 0 below *wide* by 8
                   do (let* ((pal (best-palette (tile-heap x y) palettes)) (bytes (tile-bytes x y (nth pal palettes))) (found (gethash bytes known)))
                        (unless found
                          (setq found (cons n 0)) (push bytes tiles) (incf n)
                          (loop for (across down flags) in '((t t #x60) (t nil #x20) (nil t #x40))
                                do (let ((b (flipped-tile bytes across down))) (unless (gethash b known) (setf (gethash b known) (cons (car found) flags)))))
                          (setf (gethash bytes known) found))
                        (push (car found) cells) (push (logior 8 (+ pal 2) (cdr found)) attributes))))
    (format t "~&~S: ~D tiles~%" name n)
    (when (> n 256) (error "The ground ~S needs ~D tiles, and there is room for 256" name n))
    (flet ((filled (l) (append (reverse l) (loop repeat (- 1024 (length l)) collect 0))))
      (asset (list 'ground name)
             (append (palette-bytes (list* *words-colors* *gold-words* (append palettes (loop repeat (- 6 (length palettes)) collect *words-colors*)))) (list (ceiling n 16)) (loop repeat 15 collect 0)
                     (filled cells) (filled attributes) (flat (reverse tiles)) (loop repeat (* 16 (- (* 16 (ceiling n 16)) n)) collect 0))))))

;;; A CUT is a set of frames for sprites of 8 by 16 pixels in one palette, without what is empty and what is there already.  Its asset has for each
;;; frame, in 48 bytes, how many sprites it has and three bytes for each of them: x, y and the tile.  Then come the tiles.

(defun make-cut (name palette frames &key (most 64))
  "FRAMES are canvases of the size (WIDE HIGH canvas).  The answer is the number of tiles."
  (let ((known (make-hash-table :test #'equal)) (tiles nil) (n 0) (table nil) (palette (cons nil palette)))
    (dolist (f frames)
      (destructuring-bind (w h canvas) f
        (setq *canvas* canvas *wide* w *high* h)
        (let ((places nil))
          (loop for y from 0 below h by 16
                do (loop for x from 0 below w by 8
                         do (let ((bytes (append (tile-bytes x y palette) (tile-bytes x (+ y 8) palette))))
                              (unless (every #'zerop bytes)
                                (unless (gethash bytes known) (setf (gethash bytes known) n) (push bytes tiles) (incf n))
                                (push (list x y (* 2 (gethash bytes known))) places)))))
          (when (> (length places) 15) (error "A frame of ~S has ~D sprites" name (length places)))
          (push (append (list (length places)) (flat (reverse places)) (loop repeat (- 47 (* 3 (length places))) collect 0)) table))))
    (when (> n most) (error "~S has ~D sprites, and there is room for ~D" name n most))
    (asset name (append (flat (reverse table)) (flat (reverse tiles)) (loop repeat (* 32 (- most n)) collect 0)))
    (* 2 n)))

(defun save-ppm (file &optional (back #xC0C0C0))
  "The canvas as a picture file, for a look at it."
  (with-open-file (s file :direction :output :if-exists :supersede)
    (format s "P3~%~D ~D~%255~%" *wide* *high*)
    (dotimes (i (* *wide* *high*)) (let ((c (or (aref *canvas* i) back))) (format s "~D ~D ~D~%" (ash c -16) (logand (ash c -8) 255) (logand c 255))))))

;;; ---- the vaults ---------------------------------------------------------------------------------------------------------------------------------
;;; Whatever is only copied goes into tables of nearly 16 KB, each of which the Tool Kit gives a bank of its own.  An asset is known by its
;;; number; FETCH in engine.lisp finds it.

(defparameter *assets* nil)                     ; (name . bytes), the last one first
(defun asset (name bytes) (push (cons name (coerce bytes 'vector)) *assets*) (1- (length *assets*)))
(defun asset-number (name) (let ((tail (member name *assets* :key #'car :test #'equal))) (if tail (1- (length tail)) (error "There is no asset ~S" name))))
(defparameter *vault-size* 16000)
(defparameter *most-vaults* 100)                ; a cartridge of 2 MB has 128 banks, and the code wants a few of them
(defun pack-vaults ()
  "The bytes of each vault, and for each asset the vault it is in and where."
  (let* ((vaults (make-array *most-vaults* :initial-element nil)) (used (make-array *most-vaults* :initial-element 0)) (all (reverse *assets*)) (places (make-hash-table :test #'equal)))
    (dolist (a (sort (copy-list all) #'> :key (lambda (a) (length (cdr a)))))
      (let* ((n (length (cdr a))) (v (position-if (lambda (u) (<= (+ u n) *vault-size*)) used)))
        (unless v (error "The vaults are full: ~S with ~D bytes doesn't fit" (car a) n))
        (setf (gethash (car a) places) (list v (aref used v)))
        (push (cdr a) (aref vaults v)) (incf (aref used v) n)))
    (let ((n (or (position 0 used) *most-vaults*)))
      (format t "~&~D assets, ~D bytes in ~D vaults~%" (length all) (reduce #'+ used) n)
      (list (loop for v below n collect (loop for bytes in (reverse (aref vaults v)) append (coerce bytes 'list)))
            (mapcar (lambda (a) (gethash (car a) places)) all)))))
