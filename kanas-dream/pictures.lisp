;;;; pictures.lisp -- the title, the sleeper, and the morning.

(in-package :gb-user)

(defparameter *big-letters*
  '((#\K "##..##" "##.##." "####.." "###..." "###..." "####.." "##.##." "##..##") (#\A ".####." "##..##" "##..##" "######" "##..##" "##..##" "##..##" "##..##")
    (#\N "##..##" "###.##" "######" "######" "##.###" "##..##" "##..##" "##..##") (#\' "##" "##" ".#" "#." ".." ".." ".." "..") (#\S ".####." "##..##" "##...." ".####." "....##" "....##" "##..##" ".####.")
    (#\D "#####." "##..##" "##..##" "##..##" "##..##" "##..##" "##..##" "#####.") (#\R "#####." "##..##" "##..##" "#####." "####.." "##.##." "##..##" "##..##")
    (#\E "#####" "##..." "##..." "####." "##..." "##..." "##..." "#####") (#\M "##...##" "###.###" "#######" "#######" "##.#.##" "##...##" "##...##" "##...##")))
(defun big-word (text x y k top low)
  (dolist (pass '(0 1))
    (let ((px x))
      (loop for ch across text
            do (let ((rows (cdr (assoc ch *big-letters*))))
                 (loop for row in rows for j from 0
                       do (loop for c across row for i from 0
                                do (when (char= c #\#) (if (= pass 0) (box *ink* (+ px (* k i) -1) (+ y (* 3 j) -1) (+ k 3) 6) (box (if (< j 4) top low) (+ px (* k i)) (+ y (* 3 j)) k 3)))))
                 (incf px (* k (1+ (length (car rows))))))))))
(defun paste (wide high canvas x y)
  (dotimes (j high) (dotimes (i wide) (let ((c (aref canvas (+ i (* wide j))))) (when c (ink-dot (+ x i) (+ y j) c))))))
(defun paste-made (wide high x y make colors)
  "What MAKE draws, with letters for colors replaced."
  (let* ((canvas *canvas*) (w *wide*) (h *high*) (made (copy-seq (funcall make))))
    (setq *canvas* canvas *wide* w *high* h)
    (paste wide high (map 'vector (lambda (q) (if (and q (symbolp q)) (getf colors q) q)) made) x y)))
(defun paste-person (name x y)
  (let ((p (nth (figure name) *people*)))
    (paste-made 16 16 x y (lambda () (town-canvas p (eighth p) 0 0)) (list 'k *ink* 'h (color-of (third p)) 's (color-of (fourth p)) 't* (color-of (fifth p)) 'b (color-of (sixth p)) 'w (color-of (seventh p))))))
(defun paste-item (name x y) (let* ((i (item name)) (p (nth (second (nth i *items*)) *item-palettes*))) (paste-made 16 16 x y (lambda () (item-canvas (nth i *items*))) (list 'l (second p) 'm (third p) 'k *ink*))))
(defun patchwork (x0 y0 x1 colors edge)
  "A quilt of squares of 16 from X0, Y0 to X1, below the line EDGE, which is a function."
  (loop for y from y0 below 144
        do (loop for x from x0 below x1
                 do (when (>= y (funcall edge x))
                      (let* ((cx (floor x 16)) (cy (floor y 16)) (i (mod x 16)) (j (mod y 16)) (n (mod (+ (* 3 cx) (* 5 cy) (* cx cy)) (length colors))))
                        (ink-dot x y (cond ((< y (+ 1 (funcall edge x))) *ink*) ((and (or (= i 1) (= j 1)) (= (mod (+ i j) 4) 1)) #xF8F8F0) (t (nth n colors)))))))))
(defun night (y1) (blend 0 y1 #x201850 #x483888 #x7858A0) (setq *seed* 11) (dotimes (i 40) (ink-dot (chance 160) (chance (floor y1 2)) #xF8F8F0)) (oval #xF8F0B0 134 18 10) (oval #x201850 129 15 9))
(progn
  (new-canvas 160 144 #xF8F4E8)
  (night 80)
  (box #x4888D0 0 78 160 34) (loop for y from 80 below 110 by 5 for i from 0 do (loop for x from (* 7 (mod i 3)) below 160 by 24 do (box #xC8E8F8 x y 7 1)))
  (patchwork 0 40 160 '(#x68B048 #xF08098 #xF8E8B0 #xF08098 #x68B048) (lambda (x) (round (- 100 (max (* 50 (exp (- (expt (/ (- x 84) 25.0) 2)))) (* 24 (exp (- (expt (/ (- x 34) 30.0) 2)))) (* 20 (exp (- (expt (/ (- x 128) 26.0) 2)))))))))
  (big-word "KANA'S" 10 5 3 #xF8F8F0 #xF8A8C8) (big-word "DREAM" 22 33 3 #xF8F0B0 #xF8A8C8)
  (box #xF8F4E8 0 112 160 32) (box #xC04078 0 111 160 2)
  (asset 'title (make-picture 'title 160 144 7)))
(progn                                          ; the sleeper, who is as large as the island
  (new-canvas 160 144 #x201850)
  (night 96)
  (box #xF8F8F0 0 64 60 40) (oval #xF8F8F0 28 70 30 12) (box #xC8D0F0 0 86 60 12)
  (oval *ink* 32 62 23 21) (oval #x604048 32 62 22 20) (oval #xF8D0A8 38 67 14 13) (poly #x604048 18 50 34 44 54 54 50 60 38 55 26 66) (path *ink* 1 31 68 34 70 37 68) (path *ink* 1 43 68 46 70 49 68) (oval #xF0A0A0 33 74 3 1.4) (oval #xF0A0A0 48 74 2.4 1.4) (path *ink* 1 39 76 41 77 43 76)
  (poly #xF05878 14 44 24 50 13 56) (poly #xF05878 34 44 24 50 35 55) (box #xF8F8F0 22 48 4 4)
  (patchwork 0 40 160 '(#x68B048 #xF08098 #xF8E8B0 #x4888D0) (lambda (x) (round (- 100 (max (if (< x 60) 14 0) (* 46 (exp (- (expt (/ (- x 104) 22.0) 2)))) (* 14 (exp (- (expt (/ (- x 146) 20.0) 2)))))))))
  (loop for (x y) in '((62 40) (72 28) (84 14)) for w in '(5 7 9) do (box #xF8F8F0 x y w 2) (line #xF8F8F0 (+ x w -2) y x (+ y w) 2) (box #xF8F8F0 x (+ y w) w 2))
  (asset 'ending (make-picture 'ending 160 144 7)))
(progn                                          ; the sewing table, in the morning
  (new-canvas 160 144 #xF8F0D8)
  (blend 0 70 #xF8E8B0 #xF8F0D8)
  (box *s3* 40 8 80 50) (box #xA8D8F8 43 11 74 44) (oval #xF8F8F0 98 25 9) (box *s3* 78 8 3 50) (box *s3* 40 32 80 2) (poly #xF0A0B8 34 4 52 4 44 60 34 62) (poly #xF0A0B8 126 4 108 4 116 60 126 62)
  (box *ink* 0 83 160 1) (box *s2* 0 84 160 10) (box *s3* 0 94 160 50)
  (paste-item 'golden 118 68) (paste-item 'spool 100 68) (paste-item 'bow 20 70)
  (paste-person 'kana 64 68)
  (oval *ink* 40 118 20 9) (oval #xF8F8F0 40 117 19 8) (oval *s2* 40 116 12 5) (box *s3* 32 108 18 9) (box #xF8E8B0 34 109 14 6) ; toast
  (box #xF8F8F0 78 104 34 24) (rim *ink* 78 104 34 24) (loop for y from 109 below 124 by 4 do (box *s2* 82 y (- 26 (mod (* y 5) 11)) 1)) ; the note
  (oval *ink* 137 119 15 10) (oval #xF05878 137 118 14 9) (oval #xF8F8F0 137 113 13 5) (oval *s2* 137 113 10 3) ; soup
  (asset 'awake (make-picture 'awake 160 144 7)))
