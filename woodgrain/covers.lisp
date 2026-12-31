;;;; covers.lisp -- the title, the ten labels that the friends drew for the cartridges, and the party at the end.

(in-package :gb-user)

(defun ko (c cx cy rx &optional (ry rx)) (oval *ink* cx cy rx ry) (oval c cx cy (- rx 1) (- ry 1)))
(defparameter *wood* '(#x281810 #xA85828 #xF89830 #xF8F0D8))
(defun grain (x y w h &optional (light #xA85828) (dark #x804020))
  "A board."
  (box light x y w h)
  (loop for j from 0 below h for wave = (* 7 (sin (* j 0.9))) do (when (member (mod (* j 7) 5) '(0 3)) (loop for i below w do (when (< (mod (+ i (* 13 j) (floor (* wave (sin (/ i 19.0))))) 47) 33) (ink-dot (+ x i) (+ y j) dark))))))
(defun shelf-wood () (box #x281810 0 96 160 48) (box #xF89830 0 96 160 1) (box #xA85828 0 97 160 2))

;;; ---- the title -------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144 #x281810)
(box #x203050 0 0 160 84) (loop for y from 0 below 84 by 12 do (loop for x from (if (= (mod y 24) 0) 0 12) below 160 by 24 do (oval #x2A4068 (+ x 6) (+ y 6) 3 3)))
;; the machine
(poly *ink* 12 76 26 50 134 50 148 76 148 104 12 104) (poly #x383038 14 76 27 52 133 52 146 76) (loop for y in '(56 60 64 68) do (box #x504850 (+ 24 (floor (- 68 y) 3)) y (- 112 (* 2 (floor (- 68 y) 3))) 1))
(box *ink* 42 56 76 8) (box #xF89830 46 42 68 18) (rim *ink* 45 41 70 20) (box *cream* 48 45 64 9)
(loop for x in '(26 35 119 128) do (box *ink* x 64 6 9) (box #xD0D0D8 (1+ x) 65 4 4) (box #x909098 (1+ x) 69 4 2))
(grain 14 78 132 24) (box *ink* 12 77 136 1) (box #xF89830 14 78 132 1)
(put-face-at 'kana 'glad 0 64) (put-face-at 'tamsin 'glad 120 64)
(box #x281810 0 104 160 40) (box #xF89830 0 104 160 1)
(rimmed-word #xF89830 *ink* "WOOD" 9 8 4 5) (rimmed-word *cream* *ink* "GRAIN" 73 8 4 5)
(middle-word *ink* "TEN SMALL GAMES" 80 47)
(middle-word #xF89830 "KANA, TAMSIN AND FRIENDS" 80 112)
(make-scene 'title (copy-seq *canvas*) nil)

;;; ---- the labels ------------------------------------------------------------------------------------------------------------------------------------------------
(defun put-face-turned (name mood x y) (let ((c (drawn 40 40 (put-face-at name mood 0 0)))) (put-canvas c 40 40 x y t)))
(defun ready-p (name) (member name *game-files* :test (lambda (a b) (string-equal (string a) (string b)))))
(defmacro cover (name title band host mood &body body)
  "A picture of 160 by 96 for BODY; the title is on a band, and the host looks over it."
  `(let ((g (game-number ',name)))
     (new-canvas 160 144 #x000000)
     (when (ready-p ',name)
       ,@body
       (put-face-at ',host ',mood 118 56)
       (box *ink* 0 78 118 15) (box ,band 0 79 118 13) (rimmed-word *w* *ink* ,title 5 80 (if (> (length ,title) 11) 1 2) 2))
     (shelf-wood)
     (small-word #xA85828 (format nil "~D/10" (1+ g)) 134 102)
     (poly #xF89830 5 121 11 117 11 125) (poly #xF89830 154 121 148 117 148 125)
     (make-scene ',(intern (format nil "COVER-~A" name)) (copy-seq *canvas*) nil)))

(cover jungle "ZIPPER JUNGLE" #x30803C kana glad
  (cover-jungle))
(cover tanks "BISCUIT TANKS" #x3868B8 ren glad (cover-tanks))
(cover floors "FIVE FLOORS UP" #xC83840 natsuki glad (cover-floors))
(cover prix "LANTERN PRIX" #x682888 aya smug (cover-prix))
(cover ginger "GINGERBREAD WAR" #xA84828 tamsin stern (cover-ginger))
(cover snowed "SNOWED UNDER" #x385898 tim glad (cover-snowed))
(cover moths "MOTHS!" #x803058 mika laugh
  (blend 0 96 #x100C24 #x201838 #x382868)
  (loop for (k x y up) in '((0 8 10 t) (0 34 6 nil) (0 60 12 t) (0 88 7 nil) (0 114 11 t) (1 20 30 nil) (1 47 27 t) (1 74 32 nil) (1 102 28 t) (1 130 30 nil) (2 8 50 t) (2 33 48 nil) (2 88 50 t))
        do (let ((c (drawn 16 16 (setq *canvas* (moth k up))))) (dotimes (j 16) (dotimes (i 16) (let ((q (aref c (+ i (* 16 j))))) (unless (= q *moth-night*) (ink-dot (+ x i) (+ y j) q)))))))
  (put-figure 'moths-mika-up 58 46) (put-figure 'moths-ball 64 40) (put-figure 'moths-luna-0 130 4) (put-figure '(moths-jumper 0 1) 32 62) (put-figure '(moths-jumper 1 0) 86 62))
(cover joust "GULL JOUST" #x207088 kerensa glad (cover-joust))
(cover wool "WOOL RUSH" #x588028 fergus laugh (cover-wool))
(cover berserk "BUTTON BERSERK" #x902890 kenji shock (cover-berserk))

;;; ---- the party ------------------------------------------------------------------------------------------------------------------------------------------------------
(new-canvas 160 144) (blend 0 70 #x201848 #x583878 #xC05878) (box #x583040 0 70 160 74)
(setq *seed* 5) (stars *w* 30 44)
(loop for x from 6 below 160 by 22 for i from 0 do (line *ink* x 0 x 6) (ko (nth (mod i 3) (list *red* *gold* #xF08838)) (+ x 0) 12 6 7) (box *w* (- x 3) 9 1 3))
(rimmed-word *gold* *ink* "TEN CROWNS" 41 26 2 2)
(loop for (name) in *friends* for i from 0 do (put-canvas (drawn 16 16 (setq *canvas* (bobble name (evenp i)))) 16 16 (+ 2 (* 17 (mod i 9))) (if (< i 9) 52 78)))
(make-scene 'party (copy-seq *canvas*) nil)
