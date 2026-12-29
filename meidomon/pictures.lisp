;;;; pictures.lisp -- the title, the map, which is made from the world itself, and what flies in a battle.

(in-package :gb-user)

(defparameter *letters*
  '((#\D "#####." "##..##" "##..##" "##..##" "##..##" "##..##" "##..##" "#####.") (#\O ".####." "##..##" "##..##" "##..##" "##..##" "##..##" "##..##" ".####.") (#\E "#####" "##..." "##..." "####." "##..." "##..." "##..." "#####")
    (#\M "##...##" "###.###" "#######" "##.#.##" "##...##" "##...##" "##...##" "##...##") (#\I "##" "##" "##" "##" "##" "##" "##" "##")
    (#\N "##..##" "###.##" "###.##" "######" "##.###" "##.###" "##..##" "##..##")))
(defun big-word (text x y k top low)
  (dolist (pass '(0 1))
    (let ((px x))
      (loop for ch across text
            do (let ((rows (cdr (assoc ch *letters*))))
                 (loop for row in rows for j from 0
                       do (loop for c across row for i from 0
                                do (when (char= c #\#) (if (= pass 0) (box *ink* (+ px (* k i) -1) (+ y (* 3 j) -1) (+ k 3) 6) (box (if (< j 4) top low) (+ px (* k i)) (+ y (* 3 j)) k 3)))))
                 (incf px (* k (1+ (length (car rows))))))))))

(defun paste-maid (name x y)
  (let ((canvas *canvas*) (w *wide*) (h *high*) (maid (apply #'draw-maid nil (cdr (assoc name *looks* :test #'same)))))
    (setq *canvas* canvas *wide* w *high* h)
    (dotimes (j 56) (dotimes (i 56) (let ((c (aref maid (+ i (* 56 j))))) (unless (= c *paper*) (ink-dot (+ x i) (+ y j) c)))))))
(progn
  (new-canvas 160 144 #xF8D8E0)
  (loop for x from 0 below 160 by 16 do (box #xF8C0D0 x 0 8 112))
  (box #xF8F4E8 0 112 160 32) (box #xC04078 0 112 160 2)
  (big-word "MEIDOMON" 2 14 3 #xF8F8F8 #xF078A8)
  (loop for x from 4 below 160 by 8 do (oval #xF8F8F8 x 46 4 3)) (box #xF8F8F8 0 42 160 4)
  (paste-maid 'cinderell 2 56) (paste-maid 'sudsette 52 56) (paste-maid 'trellisse 102 56)
  (asset 'title (make-picture 'title 160 144 7)))

(defparameter *map-colors*                      ; on the map a cell is 2 by 2 pixels
  '((#x68B850 grass flowers path fence sign ledge) (#x307848 tree pine bush) (#x48A050 tall) (#xF0DCA8 path bridge) (#x58A8E8 water shore) (#xE8E0D8 paved lamp bench fount-1 fount-2 fount-3 fount-4)
    (#x787088 rampart) (#xF8F8F8 snow) (#xB8D0F0 drift snowpine) (#xD8C0A0 scree boulder) (#xA08070 brush cliff) (#x282038 cave gate door) (#x8898D8 night nightflower nightlamp) (#x283068 hedge rosehedge)
    (#xE86050 red-l red-m red-r wall-l wall-m wall-r win-l win-m win-r sign-tea sign-shop sign-lab sign-crest) (#x6090D8 blue-l blue-m blue-r) (#xB070C0 plum-l plum-m plum-r) (#x787088 spire slate manor)))
(progn
  (use-area 'world)
  (new-canvas 160 144 #xF8F4E8)
  (dotimes (y 64) (dotimes (x 80)
    (let ((name (car (nth (cell-at x y) *cells*))))
      (box (or (car (find-if (lambda (e) (member name (cdr e) :test #'same)) *map-colors*)) (error "What color is ~S?" name)) (* 2 x) (* 2 y) 2 2))))
  (asset 'map (make-picture 'map 160 144 7)))

(defparameter *flying*                          ; for each kind, 8 by 16
  '(("...##..." "..#--#.." ".#----#." "#------#" ".#----#." "..#--#.." "...##...")                                ; a puff of dust
    ("...#...." "..#+#..." ".#++#.#." "#++-+#+#" "#+---++#" "#+---++#" ".#+-++#." "..####..")
    ("..####.." ".#+++-#." "#+++---#" "#++++--#" "#++++++#" "#++++++#" ".#++++#." "..####..")
    ("....###." "..##++#." ".#+-++#." "#+-+++#." "#-++++#." "#++++#.." ".####..." "#.......")
    ("...###.." "..#+#..." ".#++###." "#++++++#" ".###++#." "...#+#.." "..#+#..." "..##....")
    ("...#...." ".#.#.#.." "..#+#..." "##+-+##." "..#+#..." ".#.#.#.." "...#....")
    ("..###..." ".#++#..." "#++#...." "#++#...." "#+++#..#" ".#+++##." "..####..")
    ("...#...." "..#-#..." "..#-#..." "##---##." "#-----#." "##---##." "..#-#..." "...#....")
    (".##.##.." "#++#++#." "#+-+++#." "#+++++#." ".#+++#.." "..#+#..." "...#....")))
(defparameter *flying-bytes*
  (loop for rows in *flying*
        append (loop for j below 16
                     append (let ((row (or (nth j rows) "........")) (low 0) (high 0))
                              (dotimes (i 8) (let ((n (if (< i (length row)) (position (char row i) ".-+#") 0))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1)))))
                              (list low high)))))
(asset 'flying *flying-bytes*)
