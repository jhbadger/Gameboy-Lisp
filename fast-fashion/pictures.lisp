;;;; pictures.lisp -- the title, a prize, and the end.

(in-package :gb-user)

(defparameter *big-letters*
  '((#\F "######" "##...." "##...." "#####." "##...." "##...." "##...." "##....") (#\A ".####." "##..##" "##..##" "######" "##..##" "##..##" "##..##" "##..##")
    (#\S ".#####" "##...." "##...." ".####." "....##" "....##" "....##" "#####.") (#\T "######" "..##.." "..##.." "..##.." "..##.." "..##.." "..##.." "..##..")
    (#\H "##..##" "##..##" "##..##" "######" "##..##" "##..##" "##..##" "##..##") (#\I "##" "##" "##" "##" "##" "##" "##" "##")
    (#\O ".####." "##..##" "##..##" "##..##" "##..##" "##..##" "##..##" ".####.") (#\N "##..##" "###.##" "######" "######" "##.###" "##..##" "##..##" "##..##")))
(defun big-word (text x y k top low &optional (lean 0))
  "Letters whose pixels are K wide and 3 high; LEAN pushes the top to the right."
  (dolist (pass '(0 1))
    (let ((px x))
      (loop for ch across text
            do (let ((rows (cdr (assoc ch *big-letters*))))
                 (loop for row in rows for j from 0
                       do (loop for c across row for i from 0
                                do (when (char= c #\#)
                                     (let ((at (+ px (* k i) (floor (* lean (- 7 j)) 7))))
                                       (if (= pass 0) (box *ink* (- at 1) (+ y (* 3 j) -1) (+ k 3) 6) (box (if (< j 4) top low) at (+ y (* 3 j)) k 3))))))
                 (incf px (* k (1+ (length (car rows))))))))))
(defun paste-kart (name x y size draw)
  "One of the pictures of karts.lisp, SIZE pixels wide."
  (let* ((d (nth (driver name) *drivers*)) (canvas *canvas*) (w *wide*) (h *high*) (kart (copy-seq (funcall draw (second d)))) (colors (list 'k *ink* 'c (color-of (third d)) 'h (color-of (fourth d)))))
    (setq *canvas* canvas *wide* w *high* h)
    (dotimes (j size) (dotimes (i size) (let ((c (aref kart (+ (floor (* i 32) size) (* 32 (floor (* j 32) size)))))) (when c (ink-dot (+ x i) (+ y j) (getf colors c))))))))
(defun horizon-onto (name y &optional (from 0))
  (let ((h (nth (place name) *horizons*))) (dotimes (j 72) (dotimes (i 160) (ink-dot i (+ y j) (aref h (+ (mod (+ i from) 256) (* 256 j))))))))
(defun road-onto (top middle)
  "The road from row TOP down, with its middle where the function MIDDLE says."
  (loop for y from top below 144 for d from 1
        do (let ((dark (oddp (floor 220 (+ d 2)))) (m (funcall middle d)))
             (dotimes (i 160) (let ((x (abs (- i m)))) (ink-dot i y (cond ((< x (/ d 34.0)) (if dark #x9898A0 #xF8F8F8)) ((< x d) #x9898A0) ((< x (+ 1 (* d 1.15))) (if dark #xF06890 #xF8F8F8)) (t (if dark #x80C850 #x90D860)))))))))

(progn
  (new-canvas 160 144 #x70B8F8)
  (horizon-onto 'avenue 0 40)
  (road-onto 72 (lambda (d) (+ 84 (* 26 (exp (- (/ d 12.0)))))))
  (paste-kart 'ren 16 84 24 #'kart-leaning) (paste-kart 'natsuki 116 80 24 #'kart-behind) (paste-kart 'aya 92 70 16 #'kart-behind)
  (paste-kart 'kana 42 74 64 #'kart-leaning)
  (big-word "FAST" 40 4 3 #xF8F8F8 #xF8A8C8 6) (big-word "FASHION" 10 33 3 #xF8F0B0 #xF06890 6)
  (asset 'title (make-picture 'title 160 144 7)))
(progn                                          ; the cup
  (new-canvas 160 144 #x101038)
  (horizon-onto 'lanterns 24 0) (box #x101038 0 0 160 24) (box #x203828 0 96 160 48)
  (poly *ink* 46 22 114 22 104 66 86 76 74 76 56 66) (poly #xF8C840 48 24 112 24 102 65 86 74 74 74 58 65) (poly #xF8F0A0 54 28 62 28 66 62 62 60)
  (loop for x in '(40 120) do (oval *ink* x 38 13 14) (oval #xF8C840 x 38 11 12) (oval #x282860 x 38 7 8)) (poly #xF8C840 48 24 112 24 102 65 86 74 74 74 58 65) (poly #xF8F0A0 54 28 62 28 66 62 62 60) (box *ink* 46 21 68 3)
  (box *ink* 74 74 12 14) (box #xF8C840 76 74 8 14) (box *ink* 58 86 44 10) (box #xA06838 60 88 40 6)
  (oval *ink* 80 46 12) (oval #xF06890 80 46 11) (oval #xF8F8F8 80 46 8) (oval #xF06890 80 46 7) (loop for (x y) in '((77 43) (83 43) (77 49) (83 49)) do (oval *ink* x y 1.6))
  (asset 'prize (make-picture 'prize 160 144 5 :talked-over t)))
(progn                                          ; everybody, by the river
  (new-canvas 160 144 #x90D860)
  (horizon-onto 'shops 0 0)
  (box #xC89878 0 72 160 72) (loop for y from 100 below 144 by 9 for d from 0 by 7 do (box #xB88868 0 y 160 1) (loop for x from (mod d 14) below 160 by 14 do (box #xB88868 x y 1 9)))
  (loop for name in '(yui kenji ren natsuki aya) for x from 4 by 31 do (paste-kart name x 62 28 #'kart-behind))
  (loop for name in '(mika kana pon) for x in '(16 64 112) do (paste-kart name x 66 32 #'kart-aside))
  (asset 'evening (make-picture 'evening 160 144 5 :talked-over t)))
