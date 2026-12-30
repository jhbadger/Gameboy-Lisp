;;;; pen.lisp -- the pen that draws every picture of the game while it is built, and what turns them into tiles and palettes.
;;;;
;;;; A drawing holds colors, numbers #xRRGGBB, or NIL where it is clear.  This is the pen of the other games in this repository;
;;;; most of it began in Bellwarden, one of the examples of the Game Boy Tool Kit in NeoGenera.  New here: outlined shapes, and scenes.
(in-package :gb-user)

(defparameter *canvas* nil) (defparameter *wide* 0) (defparameter *high* 0)
(defun new-canvas (wide high &optional color) (setq *wide* wide *high* high *canvas* (make-array (* wide high) :initial-element color)))

;;; ---- the pen -------------------------------------------------------------------------------------------------------------------------------

(defun ink-dot (x y c) (when (and (< -1 x *wide*) (< -1 y *high*)) (setf (aref *canvas* (+ x (* *wide* y))) c)))
(defun at (x y) (when (and (< -1 x *wide*) (< -1 y *high*)) (aref *canvas* (+ x (* *wide* y)))))
(defun box (c x y w h) (setq x (round x) y (round y) w (round w) h (round h)) (dotimes (j h) (dotimes (i w) (ink-dot (+ x i) (+ y j) c))))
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
  (let ((n (max 1 (ceiling (abs (- x1 x0))) (ceiling (abs (- y1 y0))))))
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

(defun best-four (heap)
  "Like BEST-COLORS with four, and then each color is tried again against all the others."
  (let* ((colors (mapcar #'car heap)) (palette (best-colors heap 4)) (least (loss heap palette)))
    (when (> (length colors) 4)
      (dotimes (i 4) (dolist (c colors) (unless (member c palette) (let ((p (copy-list palette))) (setf (nth i p) c) (let ((l (loss heap p))) (when (< l least) (setq palette p least l))))))))
    palette))
(defun some-palettes (heaps most)
  "MOST palettes of four colors for HEAPS, from light to dark.  Once they are found, every tile goes to the one that suits it best, and every
palette is made again for the tiles that it has got, as long as that helps."
  (let* ((palettes (find-palettes heaps most 4)) (best nil) (least nil))
    (dotimes (round 8)
      (let ((homes (make-array (length palettes) :initial-element nil)) (sum 0))
        (dolist (h heaps) (let ((n (best-palette h palettes))) (incf sum (loss h (nth n palettes))) (setf (aref homes n) (add-heaps (aref homes n) h))))
        (when (and least (>= sum least)) (return))
        (setq least sum best palettes palettes (loop for p in palettes for i from 0 collect (if (aref homes i) (best-four (aref homes i)) p)))))
    (setq best (mapcar #'full-palette best))
    (append best (loop repeat (- most (length best)) collect (car best)))))
(defun different-heaps (heaps)
  "HEAPS without those that are there already; one that is there more often weighs more, but not by as much."
  (let ((seen (make-hash-table :test #'equal)) (keys nil))
    (dolist (h heaps)
      (let ((key (sort (mapcar (lambda (e) (+ (* 256 (car e)) (cdr e))) h) #'<)))
        (if (gethash key seen) (incf (cdr (gethash key seen))) (progn (setf (gethash key seen) (cons h 1)) (push key keys)))))
    (loop for k in (reverse keys) for (h . n) = (gethash k seen) collect (mapcar (lambda (e) (cons (car e) (* (cdr e) (isqrt n)))) h))))

(defun padded (text n) "The letters of TEXT, and zeros up to N."
  (when (> (length text) n) (error "~S has more than ~D letters" text n))
  (append (map 'list #'char-code text) (loop repeat (- n (length text)) collect 0)))
(defun words-of (text) (loop with start = 0 for end = (position #\Space text :start start) collect (subseq text start end) while end do (setq start (1+ end))))
(defun same (a b) (string= (string a) (string b)))
(defun flat (lists) (loop for l in lists append l))
(defun running (lists) "Where each list begins when they are joined." (let ((n 0)) (loop for l in lists collect n do (incf n (length l)))))



(defun save-ppm (file &optional (back #xC0C0C0))
  "The canvas as a picture file, for a look at it."
  (with-open-file (s file :direction :output :if-exists :supersede)
    (format s "P3~%~D ~D~%255~%" *wide* *high*)
    (dotimes (i (* *wide* *high*)) (let ((c (or (aref *canvas* i) back))) (format s "~D ~D ~D~%" (ash c -16) (logand (ash c -8) 255) (logand c 255))))))

;;; ---- shapes with a line around them, and small letters -----------------------------------------------------------------------------------------

(defparameter *ink* #x181028)
(defparameter *w* #xF8F8F8)
(defun obox (c x y w h) (setq x (round x) y (round y) w (round w) h (round h)) (box *ink* x y w h) (box c (1+ x) (1+ y) (- w 2) (- h 2)))
(defun ooval (c x y rx &optional (ry rx)) (oval *ink* x y (1+ rx) (1+ ry)) (oval c x y rx ry))
(defun opoly (c &rest points)
  (apply #'poly c points)
  (loop for (x0 y0 x1 y1) on points by #'cddr do (line *ink* x0 y0 (or x1 (first points)) (or y1 (second points)))))
(defun oline (c x0 y0 x1 y1 w) (line *ink* (1- x0) (1- y0) (1- x1) (1- y1) (+ w 2)) (line c x0 y0 x1 y1 w))

(defparameter *small-letters*
  '((#\A "###" "#.#" "###" "#.#" "#.#") (#\B "##." "#.#" "##." "#.#" "##.") (#\C "###" "#.." "#.." "#.." "###") (#\D "##." "#.#" "#.#" "#.#" "##.") (#\E "###" "#.." "##." "#.." "###") (#\F "###" "#.." "##." "#.." "#..")
    (#\G "###" "#.." "#.#" "#.#" "###") (#\H "#.#" "#.#" "###" "#.#" "#.#") (#\I "#" "#" "#" "#" "#") (#\K "#.#" "#.#" "##." "#.#" "#.#") (#\L "#.." "#.." "#.." "#.." "###") (#\M "#...#" "##.##" "#.#.#" "#...#" "#...#")
    (#\N "#..#" "##.#" "#.##" "#..#" "#..#") (#\O "###" "#.#" "#.#" "#.#" "###") (#\P "###" "#.#" "###" "#.." "#..") (#\R "##." "#.#" "##." "#.#" "#.#") (#\S "###" "#.." "###" "..#" "###") (#\T "###" ".#." ".#." ".#." ".#.")
    (#\U "#.#" "#.#" "#.#" "#.#" "###") (#\V "#.#" "#.#" "#.#" "#.#" ".#.") (#\W "#...#" "#...#" "#.#.#" "##.##" "#...#") (#\Y "#.#" "#.#" ".#." ".#." ".#.") (#\' "#" "#" "." "." ".") (#\J "..#" "..#" "..#" "#.#" "###") (#\X "#.#" "#.#" ".#." "#.#" "#.#") (#\Z "###" "..#" ".#." "#.." "###")
    (#\0 "###" "#.#" "#.#" "#.#" "###") (#\1 "##" ".#" ".#" ".#" ".#") (#\2 "###" "..#" "###" "#.." "###") (#\3 "###" "..#" "###" "..#" "###") (#\4 "#.#" "#.#" "###" "..#" "..#") (#\6 "###" "#.." "###" "#.#" "###") (#\9 "###" "#.#" "###" "..#" "###") (#\! "#" "#" "#" "." "#") (#\Space ".." ".." ".." ".." "..")))
(defun small-width (text) (1- (loop for ch across text sum (1+ (length (cadr (assoc ch *small-letters*)))))))
(defun small-word (c text x y) (loop for ch across text for rows = (cdr (or (assoc ch *small-letters*) (error "No small ~S" ch))) do (apply #'stamp x y (list #\# c) rows) (incf x (1+ (length (car rows))))))
(defun notice (text middle y &optional (c *w*))
  "A label with TEXT on it."
  (let* ((w (small-width text)) (x (- middle (ceiling w 2)))) (obox c (- x 3) y (+ w 6) 11) (small-word *ink* text x (+ y 3))))

;;; ---- scenes: pictures of 160 by 96, each in several versions ----------------------------------------------------------------------------------------
;;; (DEFSCENE KITCHEN (LETTER) ...) draws the kitchen twice, once with the flag LETTER and once without; (SHOWING LETTER) asks.  All versions share their
;;; palettes, and every cell has a tile of its own, so that going from one to another only changes what is different.
;;; An asset has 56 bytes of colors, 240 attributes and 240 tiles.

(defparameter *scenes* nil)                     ; (name (flags) draw), the last one first
(defparameter *on* nil)
(defmacro showing (flag) `(and (member ',flag *on* :test #'same) t))
(defmacro defscene (name flags &body body)
  `(progn (setq *scenes* (remove ',name *scenes* :key #'car :test #'same))
          (push (list ',name ',flags (lambda () ,@body)) *scenes*)))
(defun scene-versions (flags) (loop for n below (expt 2 (length flags)) collect (loop for f in flags for i from 0 when (logtest n (ash 1 i)) collect f)))
(defun draw-scene (scene on) (setq *on* on *seed* 1) (new-canvas 160 96 *ink*) (funcall (third scene)) *canvas*)
(defun scene-assets (scene)
  (let* ((versions (mapcar (lambda (on) (draw-scene scene on)) (scene-versions (second scene))))
         (palettes (some-palettes (different-heaps (loop for v in versions append (progn (setq *canvas* v) (picture-heaps 160 96)))) 7)))
    (loop for v in versions for n from 0
          do (setq *canvas* v)
             (let ((attributes nil) (tiles nil))
               (loop for y below 96 by 8
                     do (loop for x below 160 by 8
                              do (let ((p (best-palette (tile-heap x y) palettes)))
                                   (push (+ 9 p) attributes) (push (tile-bytes x y (nth p palettes)) tiles))))
               (asset (list 'scene (symbol-name (first scene)) n) (append (palette-bytes palettes) (nreverse attributes) (flat (nreverse tiles))))))))

;;; ---- the vaults ---------------------------------------------------------------------------------------------------------------------------------
;;; Whatever is only copied goes into tables of nearly 16 KB, each of which the Tool Kit gives a bank of its own.  An asset is known by its
;;; number; FETCH in engine.lisp finds it.

(defparameter *assets* nil)                     ; (name . bytes), the last one first
(defun asset (name bytes) (push (cons name (coerce bytes 'vector)) *assets*) (1- (length *assets*)))
(defun asset-number (name) (let ((tail (member name *assets* :key #'car :test #'equal))) (if tail (1- (length tail)) (error "There is no asset ~S" name))))
(defparameter *vault-size* 16000)
(defparameter *most-vaults* 58)                 ; a cartridge of 1 MB has 64 banks, and the code wants a few of them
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
