;;;; pictures.lisp -- the fridge at night, the fridge at last, and the title.

(in-package :gb-user)

(defparameter *big-letters*
  '((#\H "##..##" "##..##" "##..##" "######" "######" "##..##" "##..##" "##..##") (#\E "#####" "##..." "##..." "####." "####." "##..." "##..." "#####") (#\M "##...##" "###.###" "#######" "#######" "##.#.##" "##...##" "##...##" "##...##")
    (#\A ".####." "##..##" "##..##" "######" "######" "##..##" "##..##" "##..##") (#\W "##...##" "##...##" "##...##" "##.#.##" "#######" "#######" "###.###" "##...##") (#\& ".###..." "##.##.." "##.##.." ".###..." "####.##" "##.###." "##..##." ".###.##")))
(defun big-word (text x y k j top low)
  "Letters whose pixels are K wide and J high."
  (dolist (pass '(0 1))
    (let ((px x))
      (loop for ch across text
            do (let ((rows (cdr (assoc ch *big-letters*))))
                 (loop for row in rows for r from 0
                       do (loop for c across row for i from 0
                                do (when (char= c #\#) (if (= pass 0) (box *ink* (+ px (* k i) -2) (+ y (* j r) -2) (+ k 4) (+ j 5)) (box (if (< r 4) top low) (+ px (* k i)) (+ y (* j r)) k j)))))
                 (incf px (* k (1+ (length (car rows))))))))))
(defun paste (wide high made x y &optional (size 1))
  "What the function MADE draws, SIZE times as large."
  (let* ((canvas *canvas*) (w *wide*) (h *high*) (it (copy-seq (funcall made))))
    (setq *canvas* canvas *wide* w *high* h)
    (dotimes (j (* size high)) (dotimes (i (* size wide)) (let ((c (aref it (+ (floor i size) (* wide (floor j size)))))) (when c (ink-dot (+ x i) (+ y j) c)))))))
(defun face-onto (name mood x y)
  "A face without what is behind it."
  (let* ((it (cdr (assoc (list name mood) *faces* :test #'equal))) (back (aref it 0)) (seen (make-hash-table)) (stack nil))
    (dotimes (i 40) (dolist (p (list i (* 40 i) (+ 39 (* 40 i)))) (push p stack)))
    (loop while stack do (let ((p (pop stack))) (when (and (<= 0 p) (< p 1600) (not (gethash p seen)) (eql (aref it p) back)) (setf (gethash p seen) t) (unless (= (mod p 40) 0) (push (1- p) stack)) (unless (= (mod p 40) 39) (push (1+ p) stack)) (push (- p 40) stack) (push (+ p 40) stack))))
    (dotimes (p 1600) (unless (gethash p seen) (ink-dot (+ x (mod p 40)) (+ y (floor p 40)) (aref it p))))))
(defun pudding (x y)
  (oval *ink* (+ x 10) (+ y 14) 13 4) (oval #xF8F8F8 (+ x 10) (+ y 13) 12 3)
  (poly *ink* (+ x 3) (- y 1) (+ x 17) (- y 1) (+ x 21) (+ y 14) (- x 1) (+ y 14)) (poly #xF8D860 (+ x 4) y (+ x 16) y (+ x 20) (+ y 13) x (+ y 13)) (poly #x904820 (+ x 4) y (+ x 16) y (+ x 18) (+ y 4) (+ x 13) (+ y 3) (+ x 10) (+ y 6) (+ x 6) (+ y 3) (+ x 2) (+ y 4)))
(defun label-onto (text x y)
  (let ((w (+ 6 (small-width text)))) (box *ink* x y w 11) (box #xF8F8F8 (1+ x) (1+ y) (- w 2) 9) (small-word *ink* text (+ x 3) (+ y 3))))

(progn                                          ; two in the morning
  (new-canvas 160 144 #x181838)
  (box #x282858 0 0 160 74) (box #x181838 0 74 160 70) (loop for y from 80 below 144 by 10 do (box #x282858 0 y 160 1))
  (box *ink* 6 6 42 34) (box #x4858A0 8 8 38 30) (oval #xF8F0C0 34 17 6) (oval #x4858A0 31 15 5) (box *ink* 26 8 2 30) (box *ink* 8 22 38 2) ; the window
  (poly #x606898 70 78 122 78 146 96 52 96)     ; the light on the floor
  (box *ink* 68 2 58 80) (box #x9098B8 70 4 54 76) (box #xF8F0C0 73 7 48 70) (box *ink* 124 2 32 80) (box #x9098B8 126 4 28 76) ; the fridge and its door
  (loop for y in '(28 50) do (box #x9098B8 73 y 48 2))
  (box #xF8F8F8 76 12 10 16) (box #x4858A0 76 16 10 5) (loop for x in '(92 100 108) do (oval #xF8F8F8 (+ x 3) 24 3.6 4)) (label-onto "MINE NOW" 78 53) (box #xE05070 77 66 14 11) (box #xF8F8F8 79 69 10 4) (box #x68A858 100 68 16 9)
  (box #xE05070 130 14 9 9) (box #xF8F0C0 142 20 8 10) (box #x68A858 132 34 12 8)
  (paste 16 32 (lambda () (map-figure 'kana 1 0)) 42 29 2)
  (asset '(picture night) (make-picture 'night 160 144 7)))
(progn                                          ; the shelf, at last
  (new-canvas 160 144 #xF8F0C0)
  (box #x9098B8 0 0 160 5) (box *ink* 0 5 160 1) (box *ink* 0 60 160 1) (box #x9098B8 0 61 160 5) (box *ink* 0 66 160 1) (box #x4858A0 0 67 160 77)
  (pudding 44 43) (pudding 94 43) (dolist (x '(74 124)) (line *ink* x 57 (+ x 14) 43 4) (line #xF8F8F8 (+ x 1) 56 (+ x 13) 44 2) (oval *ink* (+ x 15) 41 4 5) (oval #xF8F8F8 (+ x 15) 41 3 4))
  (poly *ink* 52 13 106 11 107 32 53 34) (poly #xF8F8F8 53 14 105 12 106 31 54 33)
  (loop for (x . rows) in '((60 "###" "#.#" "#.#" "#.#" "###") (71 "#.#" "#.#" "#.#" "#.#" "###") (82 "###" "#.#" "##." "#.#" "#.#") (93 "###" "#.." "###" "..#" "###")) do (loop for row in rows for j from 0 do (loop for c across row for i from 0 do (when (char= c #\#) (box #xC02050 (+ x (* 3 i)) (+ 16 (* 3 j)) 3 3)))))
  (face-onto 'kana 'glad 34 67) (face-onto 'mika 'laugh 86 67)
  (box #x4858A0 0 107 160 37)
  (asset '(picture ending) (make-picture 'ending 160 144 7)))
(progn                                          ; the title
  (new-canvas 160 144 #xF8F4E8)
  (box #xF890B0 0 0 160 112) (loop for i from -8 to 10 do (poly #xF8B8C8 (* 20 i) 112 (+ 10 (* 20 i)) 112 (+ 66 (* 20 i)) 0 (+ 56 (* 20 i)) 0))
  (poly *ink* 0 93 160 87 160 112 0 112) (poly #xF8F4E8 0 95 160 89 160 112 0 112)
  (big-word "HEM" 12 8 4 4 #xF8F8F8 #xF8D860) (big-word "&" 100 14 3 3 #xC02050 #xC02050) (big-word "HAW" 52 44 4 4 #xF8F8F8 #xF8D860)
  (paste 24 32 (lambda () (fighter 'kana 'cheer)) 2 42 2)
  (face-onto 'mika 'laugh 122 68) (box #xF8F4E8 118 106 42 6)
  (label-onto "TWO SISTERS ONE LABEL MAKER" 14 99)
  (box *ink* 0 111 160 1) (box #xF8F4E8 0 112 160 32)
  (asset '(picture title) (make-picture 'title 160 144 7)))
