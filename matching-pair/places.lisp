;;;; places.lisp -- the town and its rooms, painted from letters, the courts, and the large pictures.

(in-package :gb-user)

;;; ---- colors of the town -------------------------------------------------------------------------------------------------------------------------

(defparameter *hues*
  '(ink #x282038 grass #x98D870 leaf #x58A850 deep #x307848 blossom #xF8C0D8 rose #xF078A8 path #xF8E0B0 dust #xD8A870 wood #x986040
    wall #xF8F0E0 shade #xC8B8C0 roof #xD85848 slate #x5078C0 glass #x90D0F8 water #x58A8E8 foam #xB8E0F8 gold #xF8C838 white #xF8F8F8
    floor #xE8C088 plank #xD0A068 night #x384078 plum #x805088 mint #x80D0B0 steel #x8890A8 clay #xD07848))
(defun hue (name) (if (integerp name) name (or (loop for (k v) on *hues* by #'cddr when (same k name) return v) (error "No hue ~S" name))))
(defmacro hues-box (c &rest r) `(box (hue ,c) ,@r))

;;; ---- cells of 16 by 16 --------------------------------------------------------------------------------------------------------------------------

(defun paint-cell (letter x y)
  "What a letter of a map looks like, with its top left corner at X, Y."
  (flet ((b (c dx dy w h) (box (hue c) (+ x dx) (+ y dy) w h))
         (s (c &rest rows) (apply #'stamp (+ x (car rows)) (+ y (cadr rows)) (list #\# (hue c)) (cddr rows))))
    (flet ((grass () (b 'grass 0 0 16 16) (s 'leaf 2 4 "#.#" ".#.") (s 'leaf 10 11 "#.#" ".#."))
           (street () (b 'path 0 0 16 16) (s 'dust 3 3 "##") (s 'dust 11 10 "##"))
           (boards () (b 'floor 0 0 16 16) (b 'plank 0 7 16 1) (b 'plank 0 15 16 1) (b 'plank 5 0 1 7) (b 'plank 13 8 1 7)))
      (case letter
        (#\. (grass))
        (#\, (grass) (s 'white 4 9 ".#." "###" ".#.") (s 'rose 5 10 "#") (s 'white 11 3 ".#." "###" ".#.") (s 'rose 12 4 "#"))
        ((#\: #\> #\< #\^ #\v) (street))
        (#\; (street) (s 'blossom 3 8 "##" "##") (s 'blossom 11 2 "##" ".#") (s 'rose 8 12 "#"))
        (#\T (grass) (oval (hue 'ink) (+ x 7.5) (+ y 6.5) 8 7) (oval (hue 'rose) (+ x 7.5) (+ y 6.5) 7 6) (oval (hue 'blossom) (+ x 6) (+ y 4.5) 4.5 3.5) (b 'ink 5 13 6 3) (b 'wood 6 13 4 3))
        (#\B (grass) (oval (hue 'ink) (+ x 7.5) (+ y 8.5) 7.9 7.2) (oval (hue 'leaf) (+ x 7.5) (+ y 8.5) 6.9 6.2) (oval (hue 'grass) (+ x 5.5) (+ y 6) 3 2))
        (#\~ (b 'water 0 0 16 16) (b 'foam 2 4 5 1) (b 'foam 10 11 5 1))
        (#\= (b 'roof 0 0 16 16) (b 'ink 0 0 16 1) (b 'ink 0 15 16 1) (b 'clay 0 5 16 1) (b 'clay 0 10 16 1))
        (#\| (b 'roof 0 0 16 16) (b 'ink 0 0 1 16) (b 'ink 15 0 1 16) (b 'clay 5 0 1 16) (b 'clay 10 0 1 16))
        (#\F (street) (b 'steel 0 2 16 1) (loop for i below 16 by 4 do (line (hue 'steel) (+ x i) (+ y 3) (+ x i 3) (+ y 14)) (line (hue 'steel) (+ x i 3) (+ y 3) (+ x i) (+ y 14))) (b 'ink 7 1 2 15))
        (#\C (b 'leaf 0 0 16 16))
        (#\L (b 'leaf 0 0 16 16) (b 'white 7 0 2 16))
        (#\_ (b 'leaf 0 0 16 16) (b 'white 0 7 16 2))
        (#\N (b 'leaf 0 0 16 16) (b 'white 0 4 16 2) (loop for i below 16 by 2 do (b 'ink i 6 1 7)) (b 'ink 0 9 16 1))
        (#\R (b 'clay 0 0 16 16) (b 'white 0 0 16 1))
        (#\S (street) (b 'ink 2 1 12 11) (b 'wood 3 2 10 9) (b 'wall 4 3 8 5) (b 'ink 5 4 6 1) (b 'ink 5 6 4 1) (b 'ink 4 12 2 4) (b 'ink 10 12 2 4))
        (#\l (street) (b 'ink 6 0 4 16) (b 'gold 5 1 6 5) (b 'ink 5 0 6 1) (b 'ink 5 6 6 1) (b 'steel 7 7 2 9))
        (#\h (street) (b 'ink 1 5 14 8) (b 'wood 2 6 12 3) (b 'clay 2 9 12 2) (b 'ink 3 13 2 3) (b 'ink 11 13 2 3))
        ;; indoors
        (#\  (b 'ink 0 0 16 16))
        (#\o (boards))
        (#\W (b 'wall 0 0 16 16) (b 'shade 0 13 16 1) (b 'wood 0 14 16 2))
        (#\w (b 'wall 0 0 16 16) (b 'shade 0 13 16 1) (b 'wood 0 14 16 2) (b 'ink 2 1 12 10) (b 'glass 3 2 10 8) (b 'white 4 3 2 3) (b 'ink 7 2 1 8))
        (#\d (boards) (b 'roof 1 8 14 8) (b 'gold 2 9 12 6) (b 'roof 4 11 8 2))
        (#\t (boards) (b 'ink 0 2 16 13) (b 'clay 0 3 16 8) (b 'wood 0 11 16 3))
        (#\k (b 'ink 0 0 16 16) (b 'wood 1 1 14 14) (b 'ink 1 7 14 1) (loop for i from 2 to 12 by 3 for c in '(roof slate gold leaf rose) do (b c i 2 2 5) (b c (- 14 i) 9 2 5)))
        (#\r (b 'wall 0 0 16 16) (b 'ink 0 1 16 1) (loop for i from 1 to 13 by 4 for c in '(rose slate gold mint) do (b 'ink i 2 3 10) (b c i 3 3 8)) (b 'wood 0 14 16 2))
        (#\R (boards))
        (#\m (b 'wall 0 0 16 16) (b 'wood 0 14 16 2) (b 'ink 3 0 10 15) (b 'gold 4 1 8 13) (b 'glass 5 2 6 11) (line (hue 'white) (+ x 6) (+ y 8) (+ x 9) (+ y 4)))
        (#\b (boards) (b 'ink 1 0 14 16) (b 'white 2 1 12 5) (b 'blossom 2 6 12 9) (b 'rose 2 8 12 1))
        (#\n (boards) (b 'ink 1 0 14 14) (b 'blossom 2 0 12 13) (b 'rose 2 5 12 1) (b 'wood 2 12 12 2))
        (#\c (boards) (b 'ink 3 3 10 11) (b 'roof 4 4 8 6) (b 'wood 4 10 8 3))
        (#\p (boards) (b 'ink 4 9 8 7) (b 'clay 5 10 6 5) (oval (hue 'ink) (+ x 7.5) (+ y 5) 6 5.4) (oval (hue 'leaf) (+ x 7.5) (+ y 5) 5 4.4) (oval (hue 'grass) (+ x 6) (+ y 3) 2 1.5))
        (#\a (boards) (b 'ink 1 0 14 16) (b 'slate 2 1 12 14) (b 'ink 3 2 10 7) (b 'mint 4 3 8 5) (b 'gold 6 5 2 2) (b 'roof 4 11 2 2) (b 'gold 9 11 2 2))
        (#\e (b 'ink 0 0 16 16) (b 'white 1 1 14 14) (b 'glass 2 2 12 5) (b 'glass 2 9 12 5) (loop for i from 3 to 11 by 4 do (b 'roof i 3 2 4) (b 'leaf i 10 2 4)))
        (#\s (boards) (b 'ink 1 2 14 12) (b 'steel 2 3 12 7) (oval (hue 'ink) (+ x 5) (+ y 6) 2 2) (oval (hue 'ink) (+ x 11) (+ y 6) 2 2) (b 'shade 2 10 12 3))
        (#\g (b 'ink 0 0 16 16) (b 'rose 1 1 14 14) (b 'glass 3 2 10 7) (loop for (i j c) in '((4 5 gold) (7 6 roof) (10 5 mint) (6 3 white) (9 3 slate)) do (b c i j 2 2)) (b 'white 3 11 4 2) (b 'ink 10 10 3 4))
        (#\* (b 'night 0 0 16 16))
        (t (error "What is ~S in a map?" letter))))))
(defparameter *solid* "TB~FNSlh WwtkrmncpaesgR" "Letters nobody can walk through.")
(defun letter-ok (c) (find c ".,:;><^vC_L=|oRdb"))

(defparameter *tiny* ; 3 by 5 letters for signs
  '((#\A "###" "#.#" "###" "#.#" "#.#") (#\B "##." "#.#" "##." "#.#" "##.") (#\C "###" "#.." "#.." "#.." "###") (#\D "##." "#.#" "#.#" "#.#" "##.") (#\E "###" "#.." "##." "#.." "###")
    (#\F "###" "#.." "##." "#.." "#..") (#\G "###" "#.." "#.#" "#.#" "###") (#\H "#.#" "#.#" "###" "#.#" "#.#") (#\I "#" "#" "#" "#" "#") (#\K "#.#" "#.#" "##." "#.#" "#.#") (#\L "#.." "#.." "#.." "#.." "###")
    (#\M "#...#" "##.##" "#.#.#" "#...#" "#...#") (#\N "#..#" "##.#" "#.##" "#..#" "#..#") (#\O "###" "#.#" "#.#" "#.#" "###") (#\P "###" "#.#" "###" "#.." "#..") (#\R "###" "#.#" "##." "#.#" "#.#")
    (#\S "###" "#.." "###" "..#" "###") (#\T "###" ".#." ".#." ".#." ".#.") (#\U "#.#" "#.#" "#.#" "#.#" "###") (#\W "#...#" "#...#" "#.#.#" "##.##" "#...#") (#\Y "#.#" "#.#" ".#." ".#." ".#.") (#\2 "##." "..#" ".#." "#.." "###") (#\  "." "." "." "." ".")))
(defun tiny-width (text) (1- (loop for ch across text sum (1+ (length (cadr (assoc ch *tiny*)))))))
(defun tiny-word (c text x y)
  (loop for ch across text do (let ((rows (cdr (assoc ch *tiny*)))) (apply #'stamp x y (list #\# (hue c)) rows) (incf x (1+ (length (car rows)))))))

(defun house (x y w roof sign &key (awning 'white) (wall 'wall) (window 'glass))
  "A shop front, W cells wide and three high; X and Y in cells.  Its door is in the middle, below."
  (let* ((px (* 16 x)) (py (* 16 y)) (wide (* 16 w)) (door (+ px (* 16 (floor w 2)))))
    (box (hue 'ink) px (+ py 3) wide 45) (box (hue wall) (+ px 1) (+ py 20) (- wide 2) 27)
    (box (hue roof) (+ px 1) (+ py 4) (- wide 2) 15) (box (hue 'ink) (+ px 1) (+ py 19) (- wide 2) 1)
    (let ((tw (tiny-width sign))) (box (hue 'white) (+ px (floor (- wide tw 6) 2)) (+ py 7) (+ tw 6) 9) (tiny-word 'ink sign (+ px (floor (- wide tw) 2)) (+ py 9)))
    (loop for i from 1 below (- wide 1) for on = (evenp (floor (- i 1) 4)) do (box (hue (if on roof awning)) (+ px i) (+ py 20) 1 5)) (box (hue 'ink) (+ px 1) (+ py 25) (- wide 2) 1)
    (loop for i below w for wx = (+ px (* 16 i)) unless (= wx door) do (box (hue 'ink) (+ wx 2) (+ py 29) 12 12) (box (hue window) (+ wx 3) (+ py 30) 10 10) (box (hue 'white) (+ wx 4) (+ py 31) 2 4))
    (box (hue 'ink) (+ door 1) (+ py 28) 14 20) (box (hue 'wood) (+ door 2) (+ py 29) 12 19) (box (hue 'glass) (+ door 4) (+ py 31) 8 7) (box (hue 'gold) (+ door 11) (+ py 41) 2 2)))

;;; ---- the maps -------------------------------------------------------------------------------------------------------------------------------------
;;; Name, houses, rows, and doors: (x y) or a letter, where it goes, x y there, and which way one faces: 0 down, 1 up, 2 left, 3 right.

(defparameter *areas*
  '((flat nil
     ("WwWWmWWkkW"
      "bobooooook"
      "nonoooooop"
      "oooooooooo"
      "oootcooooo"
      "oooooooooo"
      "pooooooooo"
      "ooooodoooo"
      "          ")
     ((5 7) avenue 2 3 0))
    (avenue ((0 0 4 roof "HOME") (5 0 3 leaf "MART") (8 0 3 night "GAME") (11 0 4 rose "CAFE")
             (0 6 3 mint "2ND") (3 6 3 gold "GEMS") (7 6 3 plum "PETAL") (11 6 4 slate "HINODE"))
     (":::::::::::::::;"
      ":::::::::::::::T"
      "::::g::::::::::T"
      ";:::::;::::;:::>"
      "l:::T:::::l::::>"
      "::;:::::T::::;::"
      "::::::;::::::::T"
      "::::::::::l::::B"
      "::::::::::::::;T"
      ";::::;:::::;::::"
      "::;:::::::::::h:"
      "TT.,:T.::.T,::.T"
      "T,..B..::..B.,TT"
      "~~~~~~~||~~~~~~~"
      "~~~~~~~||~~~~~~~"
      "T.,.T..vv..,.T.T")
     ((2 2) flat 5 6 1) ((6 2) mart 4 7 1) ((9 2) arcade 4 7 1) ((13 2) cafe 4 7 1)
     ((1 8) second 4 7 1) ((4 8) twinkle 4 7 1) ((8 8) petal 4 7 1) ((13 8) diner 4 7 1)
     ((15 3) campus 0 7 3) ((15 4) campus 0 8 3) ((7 15) river 7 0 0) ((8 15) river 8 0 0))
    (campus ((1 0 5 slate "LIBRARY") (8 0 5 rose "LAB"))
     ("T......::......T"
      "T......::......T"
      "T......::......T"
      "T::::::::::::::T"
      "T:;.,::::::.,.:T"
      "T:.T.::..B:.T.:T"
      ":::::::::::::::T"
      "<::;:::;:::::::T"
      "<::::::::::;:::T"
      "TT::FFFFFFFF::hT"
      "T,::FCCCCCCF:::T"
      "T.:;FC____CF;::T"
      "TB:::NNNNNN:::BT"
      "T.::FC____CF::,T"
      "T.::FCCCCCCF:::T"
      "TTTTTTTTTTTTTTTT")
     ((3 2) library 4 7 1) ((10 2) lab 4 7 1) ((0 7) avenue 14 3 2) ((0 8) avenue 14 4 2))
    (river nil
     ("T.,.T.B^^B.T.,.T"
      "T......::......T"
      "T.,.RRRRRRRR.,.T"
      "T..RRRRRRRRRR..T"
      "T.RRR......RRR.T"
      "T.RRR.,..,.RRR.T"
      "T.RRR......RRR.T"
      "T..RRRRRRRRRR..T"
      "T.,.RRRRRRRR.,.T"
      "T..B...::...B..T"
      "T.:::::::::::h.T"
      "T.:;:::::;:::l.T"
      ".,...B.::.B...,."
      "~~~~~~~||~~~~~~~"
      "~~~~~~~||~~~~~~~"
      "T,.T.,.::.,.T.,T")
     ((7 0) avenue 7 14 1) ((8 0) avenue 8 14 1))
    (second nil
     ("WrrrWWrrrW" "ooooooooom" "tttttooooo" "oooooooooo" "krokoookro" "oooooooooo" "pooooooooc" "oooooooooo" "    d     ") ((4 8) avenue 1 9 0))
    (twinkle nil
     ("  WeWWeW  " "  oooooo  " "  tttooo  " "  oooooo  " "  eoooop  " "  eooooo  " "  oooooo  " "  oooooo  " "    d     ") ((4 8) avenue 4 9 0))
    (petal nil
     ("WrrWmmWrrW" "oooooooooo" "ootttttooo" "oooooooooo" "poRRRRRRop" "oooooooooo" "poRRRRRRop" "oooooooooo" "    d     ") ((4 8) avenue 8 9 0))
    (mart nil
     ("WeeeeeeeeW" "oooooooooo" "ooooottttt" "oooooooooo" "keekokeeko" "oooooooooo" "keekokeeko" "oooooooooo" "    d     ") ((4 8) avenue 6 3 0))
    (diner nil
     ("WwWkssskWW" "oooooooooo" "tttttttttt" "ococococoo" "oooooooooo" "ctcooooctc" "oooooooooo" "oooooooooo" "    d     ") ((4 8) avenue 13 9 0))
    (cafe nil
     ("WwWWkkWWwW" "oooooooooo" "oottttoooo" "oooooooooo" "ctcoooocto" "oooooooooo" "ctcoooocto" "oooooooooo" "    d     ") ((4 8) avenue 13 3 0))
    (arcade nil
     ("WaaaWWaaaW" "oooooooooo" "oooooooooo" "aoagooagaa" "oooooooooo" "oooooooooo" "aoaoooaoaa" "oooooooooo" "    d     ") ((4 8) avenue 9 3 0))
    (library nil
     ("kkkkwwkkkk" "oooooooooo" "kkkooookkk" "oooooooooo" "octcoooctc" "oooooooooo" "octcoookkk" "oooooooooo" "    d     ") ((4 8) campus 3 3 0))
    (lab nil
     ("WkkWwwWkkW" "oooooooooo" "oottttttoo" "oooooooooo" "ttottotttt" "oooooooooo" "ttottotttt" "oooooooooo" "    d     ") ((4 8) campus 10 3 0))))
(defconst +areas+ (length *areas*))
(defun area-number (name) (or (position name *areas* :key #'car :test #'same) (error "There is no place called ~S" name)))

(defparameter *doors* nil)                      ; (from x y to x y way)
(defun indoors-p (area) (= (length (first (third area))) 10))
(defun petal-carpet (x y) (box (hue 'white) (* 16 x) (* 16 y) 16 16) (box (hue 'blossom) (* 16 x) (+ 2 (* 16 y)) 16 12))
(defun paint-area (area)
  (destructuring-bind (name houses rows &rest doors) area
    (let* ((in (indoors-p area)) (w (if in 10 16)) (h (if in 9 16)) (solid (make-array 256 :initial-element 1)))
      (unless (and (= (length rows) h) (every (lambda (r) (= (length r) w)) rows)) (error "The map of ~S is not ~D by ~D: ~S" name w h (find-if (lambda (r) (/= (length r) w)) rows)))
      (new-canvas (* 16 w) (* 16 h) (hue 'ink))
      (loop for row in rows for y from 0
            do (loop for c across row for x from 0
                     do (setf (aref solid (+ x (* 16 y))) (if (letter-ok c) 0 1))
                        (if (and in (char= c #\R)) (petal-carpet x y) (paint-cell c (* 16 x) (* 16 y)))
                        (when (and (same name 'river) (char= c #\R)) (setf (aref solid (+ x (* 16 y))) 0))
                        (when (and (same name 'flat) (find c "bn")) (setf (aref solid (+ x (* 16 y))) 1))))
      (loop for (x y ww roof sign) in houses
            do (house x y ww roof sign)
               (dotimes (j 3) (dotimes (i ww) (setf (aref solid (+ x i (* 16 (+ y j)))) 1))))
      (loop for ((x y) to tx ty way) in doors
            do (setf (aref solid (+ x (* 16 y))) 2)
               (push (list (area-number name) x y (area-number to) tx ty way) *doors*))
      (coerce solid 'list))))
(dolist (area *areas*) (let ((solid (paint-area area))) (asset (list 'area (first area)) (make-picture (first area) *wide* *high* 4 :solid solid))))
(setq *doors* (reverse *doors*))
(defdata area-asset u8 (mapcar (lambda (a) (asset-number (list 'area (first a)))) *areas*))
(defdata area-indoors u8 (mapcar (lambda (a) (if (indoors-p a) 1 0)) *areas*))
(defconst +doors+ (length *doors*))
(defdata doors (array u8 +doors+ 7) (flat *doors*))

;;; ---- the court ------------------------------------------------------------------------------------------------------------------------------------
;;; On the court X goes from -56 to 56 between the side lines, and Y from -88, the other base line, over the net at 0 to 88.  One over the
;;; distance is linear on the screen, and from it come the row and how large things are.

(defun court-scale (y) (/ 1.0 (- 1.3333 (* (+ y 88) (/ 0.5 176)))))
(defun court-row (y) (+ -106.7 (* 195.6 (court-scale y))))
(defun court-x (x y) (+ 80 (* x (court-scale y))))
(defdata row-of-y u8 (loop for i below 256 collect (min 175 (max 0 (round (court-row (- i 128)))))) :near t)
(defdata scale-of-y u8 (loop for i below 256 collect (min 255 (round (* 128 (court-scale (- i 128)))))) :near t)

(defun court-line (c x0 y0 x1 y1 &optional (w 1)) (line c (round (court-x x0 y0)) (round (court-row y0)) (round (court-x x1 y1)) (round (court-row y1)) w))
(defun paint-court (outside inside line net &optional (top 26))
  "Over a painted backdrop, from row TOP on."
  (box outside 0 top 160 (- 144 top))
  (poly inside (court-x -56 -88) (court-row -88) (court-x 56 -88) (court-row -88) (court-x 56 88) (court-row 88) (court-x -56 88) (court-row 88))
  (dolist (y '(-88 -44 44 88)) (court-line line -56 y 56 y))
  (dolist (x '(-56 56)) (court-line line x -88 x 88 (if (< x 0) 1 1)))
  (court-line line 0 -44 0 44)
  (let* ((y (round (court-row 0))) (x0 (round (court-x -64 0))) (x1 (round (court-x 64 0))))
    (loop for x from x0 to x1 do (loop for j from (- y 8) below y do (when (evenp (+ x j)) (ink-dot x j net))))
    (box #xF8F8F8 x0 (- y 9) (- x1 x0) 2) (box *ink* (- x0 1) (- y 10) 2 12) (box *ink* x1 (- y 10) 2 12)))
(defun crowd (y colors)
  (loop for x from 2 below 160 by 8 for i from 0
        do (let ((c (nth (mod (* i 3) (length colors)) colors))) (oval #xF0C098 (+ x 2) (+ y 2) 2 2) (box #x302838 x y 5 1) (box c (- x 1) (+ y 5) 7 4))))
(defparameter *courts* nil)
(defmacro defcourt (name &rest body) `(progn (new-canvas 160 144 #x90D0F8) (setq *seed* 1) ,@body (setq *courts* (append *courts* (list (cons ',name *canvas*))))))
(defun fence (c y0 y1) (loop for y from y0 below y1 do (loop for x from 0 below 160 do (when (or (= (mod (+ x y) 8) 0) (= (mod (- x y) 8) 0)) (ink-dot x y c)))) (box c 0 y0 160 1))
(defcourt campus
  (loop for x from 0 to 160 by 32 do (oval #xF078A8 x 14 13 9) (oval #xF8C0D8 (- x 3) 12 8 5))
  (fence #x506888 13 26) (paint-court #x409060 #x4878C8 #xF8F8F8 #x203050))
(defcourt rooftop
  (blend 0 26 #x403878 #xC06890 #xF8B078) (loop for (x h) in '((0 10) (16 15) (32 7) (56 13) (72 9) (96 16) (112 8) (136 12) (152 15)) do (box #x282850 x (- 26 h) 14 h) (loop for j from (- 28 h) below 25 by 4 do (box #xF8E060 (+ x 3) j 2 1) (box #xF8E060 (+ x 8) j 2 1)))
  (paint-court #x484870 #x7858A8 #xF8E8A8 #x181828))
(defcourt garden
  (box #x986048 0 0 160 26) (loop for y from 1 below 26 by 5 for o in '(0 5 0 5 0) do (box #x683838 0 y 160 1) (loop for x from o below 160 by 10 do (box #x683838 x y 1 5)))
  (loop for x from 12 below 160 by 32 do (box *ink* x 8 12 14) (box #xF8E8A8 (+ x 1) 9 10 12) (box *ink* (+ x 5) 9 1 12)) (loop for x from 4 to 160 by 32 do (oval #x307848 x 25 8 6))
  (paint-court #x60A858 #x88C870 #xF8F8F8 #x284830))
(defcourt riverside
  (box #x58A8E8 0 12 160 14) (loop for x from 0 below 160 by 16 do (box #xB8E0F8 x 16 6 1) (box #xB8E0F8 (+ x 8) 21 6 1))
  (poly #xD85848 44 20 52 12 108 12 116 20 116 23 108 16 52 16 44 23) (loop for x from 52 to 108 by 8 do (box #xD85848 x 8 2 8)) (box #xD85848 50 7 60 2)
  (loop for x in '(8 152) do (oval #xF078A8 x 12 16 11) (oval #xF8C0D8 x 9 11 6))
  (paint-court #xD89868 #xC86840 #xF8F0E0 #x583030))
(defcourt trackside
  (box #xF8F0E0 0 18 160 3) (box #x98D870 0 21 160 5) (oval #x58A850 30 24 44 12) (oval #x58A850 124 24 50 14) (box #xC86848 0 20 160 6) (box #xF8F8F8 0 22 160 1)
  (paint-court #x58A850 #x80C860 #xF8F8F8 #x284830))
(defcourt runway
  (box #x302840 0 0 160 26) (loop for x from 8 below 160 by 24 do (poly #x584878 x 0 (+ x 6) 0 (+ x 14) 26 (- x 8) 26) (box #xF8F0C0 x 8 6 3)) (crowd 17 '(#xC82848 #xF8F8F8 #x8068A8))
  (paint-court #x483858 #xC04868 #xF8E8E8 #x282038))
(defcourt sunset
  (blend 0 26 #x8060A8 #xF08888 #xF8C878) (oval #xF8F0C0 80 22 9) (loop for x from 0 to 160 by 32 do (oval #x583860 x 24 14 9)) (fence #x302840 14 26)
  (paint-court #x387060 #x3860A8 #xF8E8C8 #x182038))
(defcourt festival
  (box #x182050 0 0 160 26) (loop for x from 0 to 160 by 16 do (line #x585080 x 9 (+ x 8) 11) (line #x585080 (+ x 8) 11 (+ x 16) 9) (oval #xF85840 (+ x 8) 13 3.4 3) (box #xF8D860 (+ x 6) 12 5 2))
  (crowd 17 '(#xF078A8 #x58A8E8 #xF8C838 #x80D0B0))
  (paint-court #x203868 #x3870B0 #xF8F0C0 #x101830))
(defcourt alley
  (box #x484058 0 0 160 26) (loop for y from 1 below 26 by 5 for o in '(0 5 0 5 0) do (box #x302840 0 y 160 1) (loop for x from o below 160 by 10 do (box #x302840 x y 1 5)))
  (box *ink* 70 6 20 20) (box #xF078A8 71 7 18 19) (box #xB8E0F8 73 9 14 8) (loop for (x y c) in '((74 12 #xF8C838) (78 14 #xD85848) (82 12 #x58A850) (76 10 #xF8F8F8)) do (box c x y 3 3)) (box #xF8F8F8 74 20 6 3) (box *ink* 82 20 4 5)
  (paint-court #x383850 #x505878 #xB8C8E8 #x181828))
(dolist (c *courts*)
  (setq *canvas* (cdr c) *wide* 160 *high* 144)
  (asset (list 'court (car c)) (make-picture (car c) 160 144 (if (eq (car c) 'title) 7 4)))) ; people talk over the others, and their faces need the other three palettes
(defun court-number (name) (or (position name *courts* :key #'car :test #'same) (error "There is no court ~S" name)))
(defdata court-asset u8 (mapcar (lambda (c) (asset-number (list 'court (car c)))) *courts*))

;;; ---- large pictures ---------------------------------------------------------------------------------------------------------------------------------

(defparameter *letters*
  '((#\M "##...##" "###.###" "#######" "##.#.##" "##...##" "##...##" "##...##" "##...##") (#\A ".####." "##..##" "##..##" "##..##" "######" "##..##" "##..##" "##..##") (#\T "######" "..##.." "..##.." "..##.." "..##.." "..##.." "..##.." "..##..")
    (#\C ".####." "##..##" "##...." "##...." "##...." "##...." "##..##" ".####.") (#\H "##..##" "##..##" "##..##" "######" "##..##" "##..##" "##..##" "##..##") (#\I "##" "##" "##" "##" "##" "##" "##" "##")
    (#\N "##..##" "###.##" "###.##" "######" "##.###" "##.###" "##..##" "##..##") (#\G ".####." "##..##" "##...." "##.###" "##..##" "##..##" "##..##" ".####.") (#\P "#####." "##..##" "##..##" "#####." "##...." "##...." "##...." "##....") (#\R "#####." "##..##" "##..##" "#####." "####.." "##.##." "##..##" "##..##")))
(defun big-word (text x y k top low)
  (dolist (pass '(0 1))
    (let ((px x))
      (loop for ch across text
            do (let ((rows (cdr (assoc ch *letters*))))
                 (loop for row in rows for j from 0
                       do (loop for c across row for i from 0
                                do (when (char= c #\#) (if (= pass 0) (box *ink* (+ px (* k i) -1) (+ y (* 3 j) -1) (+ k 3) 6) (box (if (< j 4) top low) (+ px (* k i)) (+ y (* 3 j)) k 3)))))
                 (incf px (* k (1+ (length (car rows))))))))))
(defun petals (n y0 y1 c) (dotimes (i n) (let ((x (* 8 (chance 20))) (y (+ y0 (* 8 (chance (floor (- y1 y0) 8)))))) (box c (+ x 2) (+ y 3) 3 2) (box c (+ x 3) (+ y 2) 1 4))))
(defun paste-figure (name pose near x y k)
  "Somebody from the court, K times as large."
  (let ((p (person name)) (canvas *canvas*) (w *wide*) (h *high*))
    (let ((figure (court-figure p pose near)))
      (setq *canvas* canvas *wide* w *high* h)
      (dotimes (j 32) (dotimes (i 24)
        (let ((c (aref figure (+ i (* 24 j)))))
          (when c (box (case (position c *parts*) (0 *ink*) (1 (color-of (fourth p))) (2 (color-of (third p))) (3 (color-of (fifth p))) (4 (color-of (sixth p))) (t (color-of (seventh p)))) (+ x (* k i)) (+ y (* k j)) k k))))))))
(defun paste-face (name mood x y k)
  (let ((face (cdr (assoc-if (lambda (key) (and (same (first key) name) (same (second key) mood))) *faces*))) (back nil))
    (setq back (aref face 0))
    (dotimes (j 40) (dotimes (i 40) (let ((c (aref face (+ i (* 40 j))))) (unless (= c back) (box c (+ x (* k i)) (+ y (* k j)) k k)))))))
(defparameter *pictures* nil)
(defmacro defpicture (name &rest body) `(progn (new-canvas 160 144 0) (setq *seed* 5) ,@body (setq *pictures* (append *pictures* (list (cons ',name *canvas*))))))
(defpicture title
  (box #x90D0F8 0 0 160 144) (box #xB8E0F8 0 64 160 32)
  (loop for (x y r) in '((4 4 22) (30 0 16) (150 6 24) (124 0 14)) do (oval #xF078A8 x y r (* r 0.6)) (oval #xF8C0D8 (- x 3) (- y 3) (* r 0.7) (* r 0.4)))
  (petals 14 24 90 #xF8C0D8)
  (big-word "MATCHING" 2 24 3 #xF8F8F8 #xF8B0C8) (big-word "PAIR" 82 51 3 #xF8F8F8 #xF8B0C8)
  (box #x409060 0 112 160 32) (box #xF8F8F8 0 112 160 1)
  (loop for x from 0 below 160 do (loop for y from 98 below 112 do (when (or (= (mod (+ x y) 8) 0) (= (mod (- x y) 8) 0)) (ink-dot x y #x506888)))) (box #xF8F8F8 0 96 160 2)
  (paste-face 'kana 'glad 0 64 2)
  (oval *ink* 118 100 17 20) (oval #xF05878 118 100 15 18) (oval #xB8E0F8 118 100 11 14)
  (loop for y from 86 to 114 do (loop for x from 107 to 129 do (when (and (or (= (mod x 4) 2) (= (mod y 4) 0)) (<= (+ (expt (/ (- x 118) 11.0) 2) (expt (/ (- y 100) 14.0) 2)) 1)) (ink-dot x y #xF8F8F8))))
  (line *ink* 116 118 108 142 5) (line #xF05878 117 118 109 142 3)
  (oval *ink* 146 88 7) (oval #xD8F050 146 88 6) (path #xF8F8F8 1 142 84 145 88 142 92))
(defpicture river
  (blend 0 64 #x101840 #x283070 #x584890) (stars #xF8F0C0 40 56) (oval #xF8F0C0 116 26 13)
  (poly #x182048 0 64 20 48 52 60 84 46 120 60 160 50 160 72 0 72) (box #x203068 0 70 160 74)
  (loop for y from 74 below 104 by 4 do (box #xF8F0C0 (- 116 (chance 12)) y (+ 8 (chance 12)) 1))
  (dotimes (i 22) (let ((x (* 8 (chance 20))) (y (+ 72 (* 8 (chance 5))))) (box #xF8A040 (+ x 2) y 5 5) (box #xF8F0C0 (+ x 3) (+ y 1) 3 3) (box #x885058 (+ x 2) (+ y 6) 5 1)))
  (poly #x101830 0 144 0 122 60 114 110 116 160 124 160 144)
  (paste-figure 'kana 'ready t 48 72 2) (paste-figure 'ren 'ready t 80 70 2))
(defpicture cup
  (box #x203868 0 0 160 144) (loop for i below 8 do (poly #x3860A0 80 60 (+ (* i 40) -80) 0 (+ (* i 40) -62) 0))
  (loop for i below 60 do (box (nth (chance 2) '(#xF8C838 #xF8F0C0)) (* 4 (chance 40)) (* 4 (chance 13)) 2 2))
  (box #x101830 0 124 160 20)
  (poly *ink* 56 14 104 14 98 44 86 54 86 64 98 72 62 72 74 64 74 54 62 44) (poly #xF8C838 59 17 101 17 95 42 83 52 83 66 94 70 66 70 77 66 77 52 65 42) (poly #xF8F0C0 63 20 69 20 71 40 67 38)
  (path *ink* 4 58 20 48 24 52 38 64 42) (path *ink* 4 100 20 110 24 106 38 94 42) (path #xF8C838 2 59 21 49 25 53 38 64 42) (path #xF8C838 2 101 21 111 25 107 38 95 42)
  (paste-figure 'kana 'win nil 0 32 2) (paste-figure 'ren 'win nil 112 32 2))
(dolist (c *pictures*)
  (setq *canvas* (cdr c) *wide* 160 *high* 144)
  (asset (list 'court (car c)) (make-picture (car c) 160 144 (if (eq (car c) 'title) 7 4)))) ; people talk over the others, and their faces need the other three palettes
