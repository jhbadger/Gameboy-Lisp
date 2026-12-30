;;;; places.lisp -- the five rooms: the cells of 16 by 16 pixels they are made of, larger things made of several cells, and the maps as letters.
;;;; Somebody walks through all the rooms while the game is built, and must be able to get everywhere.

(in-package :gb-user)

;;; What a cell does: 0 one can walk, 1 one can't, 2 a door, 4 a counter to talk over, and from 10 on a game, in the order of *GAMES*.
(defparameter *games* '(blackjack roulette craps baccarat bigsix chohan pie tanuki bars salad capsules starfall jacks deuces))
(defun game (name) (or (position name *games* :test #'same) (error "There is no game ~S" name)))

(defparameter *cells* nil) (defparameter *blocks* nil)
(defparameter *cx* 0) (defparameter *set* nil)
(defun b (c x y w h) (box c (+ *cx* x) y w h))
(defun ov (c cx cy rx &optional (ry rx)) (oval c (+ *cx* cx) cy rx ry))
(defun ln (c x0 y0 x1 y1 &optional (w 1)) (line c (+ *cx* x0) y0 (+ *cx* x1) y1 w))
(defun pg (c &rest pts) (apply #'poly c (loop for (x y) on pts by #'cddr append (list (+ *cx* x) y))))
(defun wd (c text middle y &optional (k 1)) (middle-word c text (+ *cx* middle) y k))
(defmacro defcell (name does &body body) `(push (list ',name ,does (lambda () ,@body)) *cells*))
(defmacro defblock (name wide high does &body body)
  "Something larger, painted at once and cut into cells called (NAME x y)."
  `(progn (push (list ',name ,wide ,high) *blocks*)
          (dotimes (j ,high) (dotimes (i ,wide)
            (let ((i i) (j j))
              (push (list (list ',name i j) ,does
                          (lambda () (let ((it (drawn ,(* 16 wide) ,(* 16 high) (let ((*cx* 0)) ,@body)))) (ground) (dotimes (y 16) (dotimes (x 16) (let ((c (aref it (+ (* 16 i) x (* ,(* 16 wide) (+ (* 16 j) y)))))) (when c (ink-dot x y c)))))))) *cells*))))))

;;; ---- grounds and walls -----------------------------------------------------------------------------------------------------------------------------------
(defun carpet (c d e) (b c 0 0 16 16) (pg d 8 1 15 8 8 15 1 8) (pg c 8 3 13 8 8 13 3 8) (b e 7 7 2 2) (dolist (p '((0 0) (15 0) (0 15) (15 15))) (b e (car p) (cadr p) 1 1)))
(defun tatami () (b #xD0C888 0 0 16 16) (loop for y from 1 below 16 by 3 do (b #xB8B068 0 y 16 1)) (b #x506048 15 0 1 16))
(defun parquet () (b #xC88850 0 0 16 16) (b #xA86838 0 7 16 1) (b #xA86838 0 15 16 1) (b #xA86838 5 0 1 7) (b #xA86838 12 8 1 7))
(defparameter *grounds* '((lobby carpet #xA82848 #x901E3C #xF0B848) (hall carpet #x283878 #x203068 #xF0B848) (slots carpet #x502870 #x442060 #x50D8F0) (bar parquet) (back tatami)))
(defun ground () (apply (cadr (assoc *set* *grounds* :test #'same)) (cddr (assoc *set* *grounds* :test #'same))))
(defun wall () (let ((c (case (position *set* '(lobby hall slots bar back) :test #'same) (0 #xF0D8A8) (1 #x8898D0) (2 #x7848A0) (3 #xD8B088) (t #xE8E0C0))) (d (case (position *set* '(lobby hall slots bar back) :test #'same) (0 #xD0A870) (1 #x6070B0) (2 #x583080) (3 #xA86838) (t #x906848))))
                 (b c 0 0 16 16) (b d 0 11 16 5) (b *ink* 0 10 16 1) (b #xF0B848 0 0 16 2) (b *ink* 0 15 16 1)))
(defcell floor 0 (ground))
(defcell void 1 (b #x181020 0 0 16 16))
(defcell wall 1 (wall))
(defcell lamp 1 (wall) (ov #xF8F0A0 7.5 6 3.4) (b *ink* 5 7 6 2) (b #xF0B848 6 9 3 3))
(defcell painting 1 (wall) (b *ink* 1 3 14 8) (b #xF0B848 2 4 12 6) (b #x3878D8 3 5 10 4) (b #x48A848 3 8 10 1) (b *w* 9 5 2 2))
(defcell arch 2 (b *ink* 0 0 16 16) (b #xF0B848 0 0 16 2) (b #x181020 0 2 16 9) (pg #x805030 0 16 16 16 14 10 2 10))
(defcell curtain 2 (b #xA02038 0 0 16 16) (loop for x in '(2 6 10 14) do (b #x701028 x 0 1 16)) (b #xF0B848 0 0 16 2) (b *ink* 7 2 2 14))
(defcell way-left 2 (ground) (b *ink* 0 0 6 16) (b #xF0B848 6 0 1 16) (b *w* 9 7 5 2) (pg *w* 8 8 11 4 11 12))
(defcell way-right 2 (ground) (b *ink* 10 0 6 16) (b #xF0B848 9 0 1 16) (b *w* 2 7 5 2) (pg *w* 8 8 5 4 5 12))
(defcell mat 2 (ground) (b *ink* 0 2 16 14) (b #x48A848 0 3 16 12) (b *w* 2 6 12 1) (b *w* 2 11 12 1))
(defcell plant 1 (ground) (b *ink* 4 10 8 6) (b #xC87038 5 11 6 4) (ov *ink* 7.5 5.5 6.4 5.6) (ov #x287848 7.5 5.5 5.4 4.6) (ov #x48A848 6 4 2.8 2.4))
(defcell rope 1 (ground) (dolist (x '(0 13)) (b *ink* x 3 3 12) (b #xF0B848 x 2 3 2)) (path #xD83048 2 (+ *cx* 2) 6 (+ *cx* 7) 9 (+ *cx* 13) 6))
(defcell stool 0 (ground) (ov *ink* 7.5 8 5 4) (ov #xD83048 7.5 7.4 4 3) (b *ink* 6 12 3 3))
(defcell counter 4 (ground) (b *ink* 0 2 16 14) (b #xF8F0E0 0 3 16 5) (b #x985828 0 9 16 6) (b #x703818 0 12 16 1))
(defcell till 4 (ground) (b *ink* 0 2 16 14) (b #xF8F0E0 0 3 16 5) (b #x985828 0 9 16 6) (b *ink* 4 0 9 8) (b *gray* 5 1 7 2) (b *w* 5 4 7 3))
(defcell glasses 4 (ground) (b *ink* 0 2 16 14) (b #xF8F0E0 0 3 16 5) (b #x985828 0 9 16 6) (b #x703818 0 12 16 1) (dolist (x '(2 9)) (b *ink* x 0 5 6) (b #xF0B848 (+ x 1) 2 3 3) (b *w* (+ x 1) 0 3 2)))
(defcell bottles 1 (b *ink* 0 0 16 16) (b #x985828 1 0 14 15) (b *ink* 0 7 16 1) (loop for x in '(2 6 10) for c in '(#x48A848 #xD83048 #x3878D8) do (b c x 2 3 5) (b c (+ x 1) 0 1 2) (b (if (eql c #xD83048) #x48A848 #xD83048) (+ x 1) 10 3 5)))
(defcell coats 1 (wall) (b *ink* 0 2 16 1) (loop for x in '(1 6 11) for c in '(#xD83048 #x3878D8 #x48A848) do (b *ink* x 3 5 10) (b c (+ x 1) 4 3 8)))
(defcell table 1 (ground) (ov *ink* 7.5 7.5 8 6.4) (ov #xF8F0E0 7.5 6.6 7 5) (b *ink* 6 13 3 3) (b #xF0B848 6 4 3 4))
(defcell scroll 1 (wall) (b *ink* 4 1 8 12) (b *w* 5 2 6 10) (ln *ink* 6 4 9 4 1) (ln *ink* 8 4 6 9 1) (ln *ink* 6 7 9 10 1))
(defcell cushion 0 (ground) (b *ink* 2 3 12 10) (b #x902838 3 4 10 8) (b #xF0B848 7 7 2 2))
(defcell chair 1 (ground) (b *ink* 3 1 10 14) (b #xD83048 4 2 8 6) (b #x902838 4 9 8 3))

;;; ---- larger things ------------------------------------------------------------------------------------------------------------------------------------------
(defblock sign 6 1 1 (box *ink* 0 0 96 15) (box #x381028 1 1 94 13) (small-word #xF878A8 "KANA'S CASINO" 8 3 1 1) (middle-word *gold* "PLEASE LOSE NICELY" 48 9))
(defblock fund 2 1 5 (box *ink* 0 0 32 14) (box *w* 1 1 30 12) (middle-word *red* "TUITION" 16 2) (box *gray* 3 8 26 4) (box #x48A848 3 8 15 4))
(defblock desk 3 1 4 (box *ink* 0 1 48 15) (box #xF8F0E0 0 2 48 5) (box #x985828 0 8 48 7) (middle-word *gold* "INFO" 24 9) (box *w* 6 3 6 3) (box *ink* 36 0 5 5) (box #x48A848 37 1 3 3))
(defblock fountain 2 2 1 (oval *ink* 15.5 20 16 11) (oval *gray* 15.5 20 15 10) (oval #x3878D8 15.5 20 12 7) (box *ink* 12 4 8 16) (box *gray* 13 5 6 14) (oval *gold* 15.5 5 4) (box *ink* 14 4 1 2) (box *ink* 17 4 1 2) (line *w* 8 10 6 18 1) (line *w* 23 10 25 18 1))
(defun table-top (w felt) (box *ink* 1 2 (- w 2) 26) (oval *ink* 8 15 8 13) (oval *ink* (- w 9) 15 8 13) (box #x985828 2 3 (- w 4) 24) (box felt 4 5 (- w 8) 18) (box *ink* 2 27 (- w 4) 3) (box *ink* 6 28 4 4) (box *ink* (- w 10) 28 4 4))
(defun small-card (x y c) (box *ink* x y 6 8) (box *w* (1+ x) (1+ y) 4 6) (box c (+ x 2) (+ y 3) 2 2))
(defblock blackjack 4 2 (+ 10 (game 'blackjack)) (table-top 64 #x207848) (small-card 22 6 *red*) (small-card 30 6 *ink*) (dolist (x '(10 26 42)) (small-card x 14 *ink*) (small-card (+ x 5) 14 *red*)) (box *red* 46 7 3 3))
(defblock baccarat 4 2 (+ 10 (game 'baccarat)) (table-top 64 #x284890) (small-card 14 8 *red*) (small-card 21 8 *ink*) (small-card 36 8 *red*) (small-card 43 8 *red*) (middle-word *w* "P" 20 18) (middle-word *w* "B" 42 18))
(defblock roulette 5 2 (+ 10 (game 'roulette)) (table-top 80 #x207848) (oval *ink* 18 13 12 9) (oval *brown* 18 13 11 8) (oval *red* 18 13 8 6) (oval *ink* 18 13 5 3.4) (oval *gold* 18 13 2 2)
  (dotimes (i 9) (dotimes (j 3) (box (if (evenp (+ i j)) *red* *ink*) (+ 34 (* 4 i)) (+ 7 (* 5 j)) 3 4))))
(defblock craps 5 2 (+ 10 (game 'craps)) (table-top 80 #x207848) (rim *w* 7 7 66 14) (box *w* 7 13 40 1) (box *w* 47 7 1 14) (box *gold* 10 9 34 2) (box *red* 12 16 28 2) (dolist (p '((54 9) (62 14))) (box *ink* (car p) (cadr p) 7 7) (box *w* (1+ (car p)) (1+ (cadr p)) 5 5) (box *red* (+ 3 (car p)) (+ 3 (cadr p)) 1 1)))
(defblock bigsix 3 3 (+ 10 (game 'bigsix))
  (box *ink* 20 30 8 18) (box *brown* 22 30 4 17) (box *ink* 10 44 28 4)
  (dotimes (y 42) (dotimes (x 42) (let* ((dx (- x 20.5)) (dy (- y 20.5)) (r (sqrt (+ (* dx dx) (* dy dy))))) (when (< r 21) (ink-dot (+ 3 x) y (cond ((> r 19.6) *ink*) ((> r 17.6) *gold*) ((> r 6) (nth (mod (turn-of dx dy 18) 3) (list *red* *w* *gold*))) ((> r 5) *ink*) (t *gold*)))))))
  (poly *ink* 20 0 28 0 24 6))
(defblock chohan 2 1 (+ 10 (game 'chohan)) (box *ink* 0 1 32 15) (box #x902838 1 2 30 10) (box *brown* 1 13 30 2) (poly *ink* 11 1 21 1 24 11 8 11) (poly *brown* 12 2 20 2 22 10 10 10))
(defun bandit-cabinet (c seen) (box *ink* 1 4 14 28) (box c 2 5 12 26) (box *ink* 3 2 10 4) (box *gold* 4 3 8 2) (box *ink* 3 8 10 8) (loop for x in '(4 7 10) for s in seen do (box *w* x 9 2 6) (box s x 11 2 2)) (box *ink* 3 19 10 3) (box *gray* 4 20 8 1) (box *ink* 4 25 8 4) (box *gold* 6 26 3 2) (box *ink* 15 8 1 9) (box *red* 14 7 2 2))
(defblock pie 1 2 (+ 10 (game 'pie)) (bandit-cabinet #xB83048 (list *red* *gold* *red*)))
(defblock tanuki 1 2 (+ 10 (game 'tanuki)) (bandit-cabinet #x287858 (list *gold* *brown* *gold*)))
(defblock bars 1 2 (+ 10 (game 'bars)) (bandit-cabinet #x3858A0 (list *ink* *ink* *ink*)))
(defun screen-cabinet (c top seen) (box *ink* 0 0 16 32) (box c 1 1 14 30) (box top 2 1 12 4) (box *ink* 1 6 14 11) (box *w* 2 7 12 9) (loop for x in '(3 6 9 12) for s in seen do (box s x 8 2 2) (box (car (last seen)) x 11 2 2) (box (first seen) x 14 2 1)) (box *ink* 1 19 14 4) (box *red* 2 20 3 2) (box *gold* 7 20 3 2) (box *gold* 11 20 3 2) (box *ink* 5 26 6 3))
(defblock salad 1 2 (+ 10 (game 'salad)) (screen-cabinet #x3878D8 *gold* (list *red* *gold* #x48A848 #xF08030)))
(defblock capsules 1 2 (+ 10 (game 'capsules)) (screen-cabinet #xF08030 *w* (list #xF078A8 *gold* *red* *red*)))
(defblock starfall 1 2 (+ 10 (game 'starfall)) (screen-cabinet #x181848 #x50D8F0 (list *gold* #x3878D8 *gold* #x3878D8)))
(defun poker-cabinet (c) (box *ink* 0 0 16 32) (box c 1 1 14 30) (box *ink* 1 3 14 13) (box #x3878D8 2 4 12 11) (box *gold* 3 5 10 3) (loop for x in '(2 5 8 11) for r in '(t nil t nil) do (box *w* x 10 2 4) (box (if r *red* *ink*) x 11 1 1)) (box *ink* 1 18 14 4) (loop for x in '(2 5 8 11) do (box *gold* x 19 2 2)) (box *ink* 5 26 6 3))
(defblock jacks 1 2 (+ 10 (game 'jacks)) (poker-cabinet #xB83048))
(defblock deuces 1 2 (+ 10 (game 'deuces)) (poker-cabinet #x48A848))

;;; ---- the rooms ---------------------------------------------------------------------------------------------------------------------------------------------------
(defparameter *letters* '((#\. floor) (#\Space void) (#\W wall) (#\l lamp) (#\q painting) (#\p plant) (#\r rope) (#\s stool) (#\K counter) (#\T till) (#\g glasses) (#\b bottles) (#\C coats) (#\t table) (#\S scroll) (#\u cushion) (#\h chair) (#\_ floor)))
;; name, title, song, rows, larger things at X Y, doors: letter, cell, where to
(defparameter *rooms*
  '((lobby "THE LOBBY" lobby
     ("WlWqWWAAWWqWCCCW"
      "p..............p"
      "................"
      "...........KTK.."
      "................"
      "................"
      "L..............R"
      "................"
      "p..............p"
      ".....r....r....."
      ".....r....r....."
      "       MM       ")
     ((desk 2 3) (fund 4 0) (fountain 7 3))
     ((#\A arch (hall 9 13)) (#\L way-left (slots 16 6)) (#\R way-right (bar 1 5)) (#\M mat nil)))
    (hall "THE TABLES" tables
     ("WlqWWWWlWWWWlCWWWlWqlW"
      "p....................p"
      "......................"
      "......................"
      "......................"
      "......................"
      "...ss......ss...ss...."
      "p...................p."
      "......................"
      "......................"
      "......................"
      "..............r......."
      "...ss................."
      "p.....r........r.....p"
      "         AA           ")
     ((sign 4 0) (blackjack 2 3) (roulette 8 3) (craps 15 3) (baccarat 2 9) (bigsix 16 9))
     ((#\A mat (lobby 6 1)) (#\C curtain (back 4 6))))
    (slots "THE MACHINES" machines
     ("WlWWWWlWWWWWlWWWlW"
      ".................."
      ".................."
      ".................."
      ".................."
      ".................."
      ".................R"
      ".................."
      ".................."
      "p................p"
      ".................."
      "p................p")
     ((pie 2 1) (pie 3 1) (pie 4 1) (tanuki 7 1) (tanuki 8 1) (tanuki 9 1) (bars 12 1) (bars 13 1) (bars 14 1)
      (salad 2 6) (salad 3 6) (salad 4 6) (capsules 7 6) (capsules 8 6) (capsules 9 6) (starfall 12 6) (starfall 13 6) (starfall 14 6))
     ((#\R way-right (lobby 1 6))))
    (bar "THE CROQUETTE BAR" bar
     ("WbbbbbbWlWWWWlWW"
      "..............p."
      "................"
      "gKgKTKg........."
      "................"
      "L.s.s.s........."
      "................"
      ".ht....th..th..p"
      "................"
      "p..............p")
     ((jacks 10 0) (jacks 11 0) (deuces 13 0) (deuces 14 0))
     ((#\L way-left (lobby 14 6))))
    (back "THE BACK ROOM" back
     ("WSWlWSW"
      "p.....p"
      "......."
      "......."
      "..u.u.."
      "......."
      "p.....p"
      "   A   ")
     ((chohan 3 3)) ((#\A mat (hall 13 1))))))

(defstruct room name title song wide high cells doors)
(defun room-set (name) (or (position name *rooms* :key #'car :test #'same) (error "There is no room ~S" name)))
(defparameter *set-cells* nil)                  ; for each room the names of its cells
(defun cell-entry (name) (or (assoc name *cells* :test #'equal) (assoc name *cells* :test (lambda (a b) (and (symbolp a) (symbolp b) (same a b)))) (error "No cell ~S" name)))
(defparameter *maps*
  (loop for (name title song rows things doors) in *rooms*
        collect (let* ((wide (reduce #'max (mapcar #'length rows))) (high (length rows)) (names (list 'floor 'void)) (cells (make-array (* wide high) :initial-element 1)) (out nil))
                  (flet ((number-of (c) (or (position c names :test #'equal) (progn (setq names (append names (list c))) (1- (length names))))))
                    (loop for row in rows for y from 0
                          do (loop for ch across row for x from 0
                                   do (let ((door (assoc ch doors)))
                                        (setf (aref cells (+ x (* y wide))) (number-of (if door (second door) (second (or (assoc ch *letters*) (error "What is ~S in ~S?" ch name))))))
                                        (when door (push (list x y (third door)) out)))))
                    (loop for (what x y) in things
                          do (destructuring-bind (w h) (cdr (assoc what *blocks* :test #'same)) (dotimes (j h) (dotimes (i w) (setf (aref cells (+ x i (* wide (+ y j)))) (number-of (list (first (assoc what *blocks* :test #'same)) i j))))))))
                  (setq *set-cells* (append *set-cells* (list names)))
                  (make-room :name name :title title :song song :wide wide :high high :cells cells :doors out))))
(defun room-map (name) (nth (room-set name) *maps*))
(defun does-in (r x y) (if (and (< -1 x (room-wide r)) (< -1 y (room-high r))) (second (cell-entry (nth (aref (room-cells r) (+ x (* y (room-wide r)))) (nth (room-set (room-name r)) *set-cells*)))) 1))

;; an asset for each: 56 bytes of colors, 64 cells of 4 tiles and 4 attributes, what 64 cells do, and the tiles from 640 on
(loop for (set) in *rooms* for names in *set-cells*
      do (let* ((*set* set) (wide (* 16 (length names))) (heaps nil) (known (make-hash-table :test #'equal)) (tiles nil) (n 0) (table nil))
           (when (> (length names) 64) (error "~S has ~D cells" set (length names)))
           (new-canvas wide 16)
           (loop for name in names for k from 0
                 do (let ((small (drawn 16 16 (let ((*cx* 0)) (funcall (third (cell-entry name))))))) (dotimes (y 16) (dotimes (x 16) (ink-dot (+ x (* 16 k)) y (aref small (+ x (* 16 y))))))))
           (setq heaps (some-palettes (different-heaps (picture-heaps wide 16)) 7))
           (loop for name in names for k from 0
                 do (push (loop for (x y) in '((0 0) (8 0) (0 8) (8 8))
                                collect (let* ((px (+ x (* 16 k))) (p (best-palette (tile-heap px y) heaps)) (bytes (tile-bytes px y (nth p heaps))) (found (gethash bytes known)))
                                          (unless found
                                            (push bytes tiles) (setq found (cons n 0)) (incf n)
                                            (loop for (across down flags) in '((t t #x60) (t nil #x20) (nil t #x40))
                                                  do (let ((f (flipped-tile bytes across down))) (unless (gethash f known) (setf (gethash f known) (cons (car found) flags)))))
                                            (setf (gethash bytes known) found))
                                          (list (car found) (logior 8 (+ p 1) (cdr found)))))
                          table))
           (format t "~&~A: ~D cells, ~D tiles~%" set (length names) n)
           (when (> n 216) (error "~S has ~D tiles" set n))
           (let ((cells (append (flat (mapcar (lambda (c) (append (mapcar #'first c) (mapcar #'second c))) (reverse table))) (loop repeat (* 8 (- 64 (length names))) collect 0))))
             (asset (list 'set set) (append (palette-bytes heaps) (loop repeat 8 collect 0) cells (loop for i below 64 collect (if (< i (length names)) (second (cell-entry (nth i names))) 1)) (flat (nreverse tiles)) (loop repeat (* 16 (- 216 n)) collect 0))))))
(loop for r in *maps* do (asset (list 'map (room-name r)) (coerce (room-cells r) 'list)))

(defun walk-room (r people)
  "From each door to every game, door and person of the room, which must all be in reach."
  (loop for (name nil nil nil nil doors) in *rooms*
        do (loop for (nil nil to) in doors
                 do (when (and to (same (first to) (room-name r)))
                      (let ((seen (make-hash-table :test #'equal)) (stack (list (cdr to))))
                        (unless (= 0 (does-in r (second to) (third to))) (error "One can't stand at ~S" to))
                        (loop while stack
                              do (destructuring-bind (x y) (pop stack)
                                   (unless (or (gethash (list x y) seen) (/= 0 (does-in r x y)) (find (list x y) people :test #'equal))
                                     (setf (gethash (list x y) seen) t)
                                     (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1)) do (push (list (+ x dx) (+ y dy)) stack)))))
                        (flet ((near (x y) (loop for (dx dy) in '((0 1) (0 -1) (1 0) (-1 0)) thereis (or (gethash (list (+ x dx) (+ y dy)) seen) (and (member (does-in r (+ x dx) (+ y dy)) '(4 15)) (gethash (list (+ x (* 2 dx)) (+ y (* 2 dy))) seen))))))
                          (loop for (x y) in (append people (mapcar (lambda (d) (subseq d 0 2)) (room-doors r))) do (unless (near x y) (error "In ~S one can't get to ~D ~D from ~S" (room-name r) x y name)))
                          (loop for g in *games* for k from 10
                                do (let ((all nil)) (dotimes (y (room-high r)) (dotimes (x (room-wide r)) (when (= (does-in r x y) k) (push (gethash (list x (1+ y)) seen) all)))) (when (and all (notany #'identity all)) (error "In ~S one can't play ~S" (room-name r) g))))))))))
(defun render-room (name) "What it looks like, for a look."
  (let* ((r (room-map name)) (*set* name) (w (* 16 (room-wide r))) (h (* 16 (room-high r))) (big (make-array (* w h) :initial-element 0)))
    (dotimes (y (room-high r)) (dotimes (x (room-wide r)) (let ((s (drawn 16 16 (let ((*cx* 0)) (funcall (third (cell-entry (nth (aref (room-cells r) (+ x (* y (room-wide r)))) (nth (room-set name) *set-cells*))))))))) (dotimes (j 16) (dotimes (i 16) (setf (aref big (+ (* 16 x) i (* w (+ (* 16 y) j)))) (aref s (+ i (* 16 j)))))))))
    (setq *canvas* big *wide* w *high* h)))
