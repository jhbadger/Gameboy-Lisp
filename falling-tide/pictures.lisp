;;;; pictures.lisp -- the title, and all five of them on the dock.

(in-package :gb-user)

(defparameter *big-letters*
  '((#\F "######" "##...." "##...." "#####." "##...." "##...." "##...." "##....") (#\A ".####." "##..##" "##..##" "######" "##..##" "##..##" "##..##" "##..##")
    (#\L "##..." "##..." "##..." "##..." "##..." "##..." "##..." "#####") (#\I "##" "##" "##" "##" "##" "##" "##" "##")
    (#\N "##..##" "###.##" "######" "######" "##.###" "##..##" "##..##" "##..##") (#\G ".####." "##..##" "##...." "##.###" "##..##" "##..##" "##..##" ".####.")
    (#\T "######" "..##.." "..##.." "..##.." "..##.." "..##.." "..##.." "..##..") (#\D "#####." "##..##" "##..##" "##..##" "##..##" "##..##" "##..##" "#####.")
    (#\E "#####" "##..." "##..." "####." "##..." "##..." "##..." "#####")))
(defun big-word (text x y k top low)
  (dolist (pass '(0 1))
    (let ((px x))
      (loop for ch across text
            do (let ((rows (cdr (assoc ch *big-letters*))))
                 (loop for row in rows for j from 0
                       do (loop for c across row for i from 0
                                do (when (char= c #\#) (if (= pass 0) (box *ink* (+ px (* k i) -1) (+ y (* 3 j) -1) (+ k 3) 6) (box (if (< j 4) top low) (+ px (* k i)) (+ y (* 3 j)) k 3)))))
                 (incf px (* k (1+ (length (car rows))))))))))
(defun paste-made (wide high x y make colors)
  "What MAKE draws, with letters for colors replaced."
  (let* ((canvas *canvas*) (w *wide*) (h *high*) (made (copy-seq (funcall make))))
    (setq *canvas* canvas *wide* w *high* h)
    (dotimes (j high) (dotimes (i wide) (let ((q (aref made (+ i (* wide j))))) (when q (ink-dot (+ x i) (+ y j) (if (symbolp q) (getf colors q) q))))))))
(defun paste-person (name x y &optional (side 0) (step 0))
  (let ((p (nth (figure name) *people*)))
    (paste-made 16 16 x y (lambda () (town-canvas p (eighth p) side step)) (list 'k *ink* 'h (color-of (third p)) 's (color-of (fourth p)) 't* (color-of (fifth p)) 'b (color-of (sixth p)) 'w (color-of (seventh p))))))
(defun paste-item (name x y) (let* ((i (item name)) (p (nth (third (nth i *items*)) *item-palettes*))) (paste-made 16 16 x y (lambda () (item-canvas (nth i *items*))) (list 'l (second p) 'm (third p) 'k *ink*))))
(defun evening-water (y0 y1 c shine x)
  "The Bay, with the light coming across it at X."
  (box c 0 y0 160 (- y1 y0))
  (loop for y from (1+ y0) below y1 by 3 for i from 0
        do (loop for q from (- (* 11 (mod i 3)) 4) below 160 by 34 do (box #x486898 q y 11 1))
           (let ((w (+ 7 (* 2 (mod (* i 5) 7))))) (box shine (- x (floor w 2)) y w 1))))
(defun crab-house (x y)
  "One on posts, black against the sky."
  (box *ink* x y 26 13) (poly *ink* (- x 2) (+ y 1) (+ x 5) (- y 7) (+ x 21) (- y 7) (+ x 28) (+ y 1)) (box #xF8D870 (+ x 5) (+ y 4) 4 4) (box #xF8D870 (+ x 16) (+ y 4) 4 4)
  (dolist (q '(1 9 17 24)) (box *ink* (+ x q) (+ y 13) 2 9)) (box *ink* (- x 6) (+ y 13) 38 2))
(progn
  (new-canvas 160 144 #xF8F4E8)
  (blend 0 74 #x503878 #xC05880 #xF8A060 #xF8D880)
  (oval #xF8F0B0 112 70 13)
  (evening-water 74 112 #x305080 #xF8D880 112)
  (box *ink* 0 73 56 2) (oval *ink* 14 75 26 4) (box *ink* 12 58 3 15) (poly *ink* 5 66 5 58 13 50 22 58 22 73 5 73) (box #xF8D870 11 62 4 5) (poly *ink* 34 73 34 62 38 52 42 62 42 73) (box *ink* 40 65 14 9)
  (crab-house 126 62)
  ;; a heron, on its own post
  (box *ink* 68 92 3 20) (path *ink* 1 69 92 69 84) (path *ink* 1 71 92 71 84) (oval *ink* 70 81 4 3) (path *ink* 2 72 79 74 73 72 70) (box *ink* 72 69 4 2) (box *ink* 76 70 5 1) (poly *ink* 67 80 62 86 69 83)
  ;; the dock in front
  (box *ink* 0 96 58 2) (box #x986040 0 98 58 3) (box *ink* 0 101 58 2) (box #x604030 6 103 5 9) (box #x604030 48 103 5 9)
  (paste-person 'elwood 34 82 1) (paste-person 'loveday 16 82 1)
  (big-word "FALLING" 14 6 3 #xF8F8F0 #xF8D880) (big-word "TIDE" 48 34 3 #xF8F8F0 #xF8D880)
  (box #xF8F4E8 0 112 160 32) (box #x305080 0 111 160 2)
  (asset 'title (make-picture 'title 160 144 7)))
(progn                                          ; all five, from behind, on the edge of the dock, with their feet over it, and a cake
  (new-canvas 160 144 #xF8F4E8)
  (blend 0 66 #x3868A8 #x90A8D0 #xF8C0A0 #xF8E0A0)
  (oval #xF8F0B0 80 64 12)
  (evening-water 66 92 #x305080 #xF8E0A0 80)
  (box *ink* 0 65 30 2) (poly *ink* 6 66 6 54 10 43 14 54 14 66) (box *ink* 12 57 14 9) (oval *ink* 24 64 14 3)
  (path #xF8F8F0 1 112 24 116 21 120 24 124 21 128 24) (path #xF8F8F0 1 130 34 133 32 136 34 139 32 142 34)
  (box *ink* 0 91 160 1) (loop for y from 92 below 144 by 9 for i from 0 do (box (if (evenp i) #x986040 #x885038) 0 y 160 8) (box *ink* 0 (+ y 8) 160 1))
  (loop for (x y) in '((12 92) (100 101) (58 110) (140 110)) do (box *ink* x y 1 8))
  (dolist (x '(18 138)) (box *ink* x 78 6 18) (box #x986040 (+ x 1) 79 4 16) (box #xF8F8F0 (+ x 1) 78 4 2))
  (paste-person 'tamsin 42 78 1) (paste-person 'kid-1 58 78 1) (paste-person 'kid-2 72 78 1) (paste-person 'kid-3 86 78 1) (paste-person 'tim 102 78 1)
  (paste-person 'hen 122 84 1) (paste-person 'ginger 24 86 1)
  (paste-item 'cake 72 98)
  (asset 'ending (make-picture 'ending 160 144 7)))
