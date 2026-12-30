;;;; rooms.lisp -- the sixteen places, 160 by 96 each, in all the versions that there can be.

(in-package :gb-user)

(defun night-sky (h &optional (y1 h)) (blend 0 h *night* *night* *night-2* *night-3*) (stars *cream* 22 (floor y1 1.5) (list *night* *night-2*)))
(defun far-tower (x y)
  "Crookspire Tower, small, with light in its windows; X, Y is the middle of its foot."
  (poly #x302848 (- x 6) y (- x 4) (- y 18) (- x 1) (- y 28) (+ x 5) (- y 28) (+ x 5) (- y 16) (+ x 6) y) (poly #x302848 (- x 4) (- y 27) (+ x 5) (- y 40) (+ x 8) (- y 27)) (box *gold* x (- y 24) 2 3) (box *gold* (- x 1) (- y 14) 2 3) (box *gold* (+ x 1) (- y 6) 2 3))

(defscene kitchen (letter brewed cat-awake)
  (stones *stone* *stone-2* *stone* 0 0 160 72) (boards *wood* *wood-2* 0 72 160 24)
  (obox *wood-2* 6 0 3 72) (obox *wood-2* 24 0 3 72) (loop for j from 6 below 70 by 9 do (obox *wood-3* 5 j 23 4)) ; the ladder
  (obox *gray-2* 34 22 48 54) (box *ink* 38 30 40 45) (obox *wood* 31 18 54 6) ; the hearth, and the shelf above it
  (loop for (x c) in `((36 ,*red*) (46 ,*green-3*) (56 ,*gold*) (66 ,*robe-2*)) do (obox c x 7 8 11) (box *cream* (+ x 2) 11 4 3)) (ooval *w* 79 13 4) (box *ink* 77 12 2 2) (box *ink* 80 12 2 2)
  (loop for (x h) in '((44 9) (50 13) (57 11) (63 14) (69 8)) do (poly *orange* (- x 4) 75 x (- 75 h) (+ x 4) 75) (poly *gold* (- x 2) 75 x (- 75 (floor h 2)) (+ x 2) 75))
  (box *ink* 57 30 2 12) (ooval *gray-2* 58 55 17 11) (ooval (if (showing brewed) *green-3* *robe-2*) 58 46 15 3) (oval *w* 52 46 2 1) (oval *w* 63 45 3 1) (oval *gray* 48 54 3 4)
  (obox *cream* 94 8 30 28) (box *stone-2* 96 10 26 24) (moon 111 18 6 *stone-2*) (box *wood-2* 108 9 2 26) (box *wood-2* 95 21 28 2)
  (box *ink* 88 56 4 28) (box *ink* 124 56 4 28) (box *wood-2* 89 57 2 26) (box *wood-2* 125 57 2 26) (obox *wood-3* 84 52 48 6)
  (teapot 99 52 *w* *red*)
  (unless (showing letter) (opoly *w* 113 47 126 47 129 53 115 53) (box *red* 120 49 3 3))
  (door *wood-2* 136 20 22 56) (box *ink* 140 46 3 1)
  (ooval *red* 21 89 19 5) (oval *pink* 21 87 16 3) (if (showing cat-awake) (cat 21 88 'awake) (cat 22 88)))

(defscene bedroom (book mended)
  (planks *robe-2* *robe* 0 0 160 74 12) (poly #x403060 0 0 40 0 0 40) (poly #x403060 160 0 120 0 160 40) (oline *wood-2* 40 0 -4 44 4) (oline *wood-2* 118 0 162 44 4)
  (boards *wood* *wood-2* 0 74 160 22)
  (ooval *wood-2* 66 22 12) (oval *night-2* 66 22 9) (moon 67 21 5 *night-2*) (box *wood-2* 65 12 2 20)
  (let ((d (if (showing book) 6 0)))
    (obox *wood-2* 4 36 7 50) (opoly *wood* 8 68 66 (+ 68 d) 66 (+ 75 d) 8 75) (opoly *w* 9 56 64 (+ 57 d) 66 (+ 69 d) 9 68) (opoly *green-3* 26 55 64 (+ 57 d) 66 (+ 71 d) 26 69)
    (loop for (x y c) in `((30 58 ,*red*) (40 63 ,*gold*) (50 59 ,*robe*) (57 65 ,*red*)) do (box c x (+ y (if (> x 45) d (floor d 2))) 5 5)) (ooval *w* 17 55 8 4) (obox *wood-2* 62 (+ 52 d) 6 (- 28 d))
    (unless (showing book) (obox *red* 57 80 17 5) (box *w* 59 82 14 1) (obox *robe* 58 84 15 5) (box *w* 60 86 12 1)))
  (obox *wood* 80 28 32 52) (box *ink* 95 30 2 48) (obox *wood-3* 83 32 11 42) (obox *wood-3* 98 32 11 42) (oval *gold* 93 54 1.5) (oval *gold* 99 54 1.5) (opoly *wood-2* 78 28 96 20 114 28)
  (ooval *wood-2* 131 48 11 20) (oval #xA8D8F0 131 48 8 17) (oval *w* 128 40 2 6) (unless (showing mended) (path *ink* 1 124 38 130 46 128 52 136 60)) (box *ink* 130 68 3 10) (obox *wood-2* 122 77 18 4)
  (obox #x302848 116 84 40 11) (oline *wood-3* 124 80 124 95 2) (oline *wood-3* 146 80 146 95 2) (box *wood-3* 125 88 22 2))

(defscene garden (pail pail-ok)
  (night-sky 60) (full-moon 112 14 9)
  (poly *night* 40 60 70 46 110 52 160 44 160 62 40 62) (box *green-2* 0 58 160 38) (dotimes (i 26) (let ((x (chance 158)) (y (+ 62 (chance 32)))) (box *green-3* x y 1 2) (box *green* (+ x 2) y 1 2)))
  (poly *wood-3* 14 70 30 70 60 84 160 74 160 86 60 95 20 84)
  (box *cream* 0 14 28 58) (box *ink* 28 14 1 58) (opoly *red* 0 16 0 -8 12 -8 36 16) (door *wood-2* 4 32 18 40) (obox *gold* 9 38 8 8) ; the cottage
  (obox *wood* 38 24 25 48) (planks *wood* *wood-2* 39 25 23 46 6) (opoly *wood-2* 34 24 38 16 66 20 66 25) (oval *gold* 50 33 4) (oval *wood* 52 32 3) (oval *ink* 59 50 1.4) (rim *ink* 38 24 25 48) ; the outhouse
  (obox *red* 74 36 34 30) (opoly *wood-2* 70 37 91 20 112 37) (obox #x302848 85 44 13 22) (box *wood* 72 66 4 6) (box *wood* 106 66 4 6) (oline *wood-3* 90 66 82 77 3) (notice "HENS" 91 28 *cream*)
  (loop for x from 114 below 160 by 8 do (unless (< 124 x 148) (obox *w* x 50 6 24))) (box *w* 114 56 12 3) (box *w* 148 56 12 3) ; the fence and its gate
  (obox *wood* 126 46 22 28) (line *ink* 128 71 145 48 2) (box *ink* 127 54 20 1) (oval *gold* 144 60 1.4)
  (ooval *red* 119 86 5 6) (ooval *skin* 119 76 4) (poly *w* 114 77 124 77 119 87) (opoly *orange* 114 74 119 60 124 74) (box *ink* 117 75 1 1) (box *ink* 121 75 1 1) (box *ink* 114 92 4 2) (box *ink* 120 92 4 2) ; the gnome
  (unless (showing pail) (opoly *gray* 64 78 80 78 77 92 67 92) (ooval *gray-2* 72 78 8 2) (unless (showing pail-ok) (box *ink* 70 85 4 4)) (path *ink* 1 64 78 68 71 76 71 80 78)))

(defscene outhouse (glowing bottle)
  (if (showing glowing)
      (progn
        (planks *wood* *wood-2* 0 0 160 74 13) (boards *wood-2* *ink* 0 78 160 18)
        (glow *wood-3* 80 24 60 9 (list *wood*)) (oval *gold* 80 14 7) (oval *w* 80 14 4) (loop for (x y) in '((80 2) (80 27) (67 14) (93 14) (71 5) (89 5) (71 23) (89 23)) do (box *gold* x y 2 2))
        (small-word *ink* "THE GARGOYLE" 10 14) (small-word *ink* "LETS NOBODY IN" 7 22) (small-word *ink* "SO BE NOBODY" 10 30) (small-word *ink* "BARNABY WAS HERE" 4 42)
        (obox *wood-2* 114 42 40 5) (unless (showing bottle) (obox *teal-2* 130 28 9 14) (obox *teal-2* 132 23 5 6) (box *w* 132 31 2 7)))
      (progn (planks #x282040 *ink* 0 0 160 74 13) (boards *ink* #x282040 0 78 160 18)
             (loop for (x y) in '((30 38) (124 30) (108 58)) do (oval *gold* x y 2.4) (oval *gold* (+ x 8) y 2.4) (box *ink* x (- y 1) 1 3) (box *ink* (+ x 8) (- y 1) 1 3))))
  (let ((c (if (showing glowing) *wood-3* #x403060)) (c2 (if (showing glowing) *wood* #x282040)))
    (obox c 48 58 64 7) (obox c2 50 64 60 20) (ooval c 80 59 15 4) (oval *ink* 80 59 11 2.4)
    (loop for i from 57 below 108 by 9 do (box *ink* i 66 1 17))
    (box *ink* 0 0 1 96)
    (if (showing glowing) (progn (opoly *w* 118 58 134 58 134 74 118 74) (box *gray* 121 62 10 1) (box *gray* 121 65 10 1) (box *gray* 121 68 7 1) (line *ink* 125 50 125 58))))
  (obox (if (showing glowing) *night-3* *night-2*) 144 52 16 44) (box *cream* 150 60 2 2) (box *cream* 155 70 1 1) (box *green* 145 84 14 11))

(defscene henhouse (fed egg feather)
  (planks *wood* *wood-2* 0 0 160 66 11) (box *wood-2* 0 0 160 8) (box *wood-3* 0 66 160 30) (dotimes (i 50) (let ((x (chance 156)) (y (+ 67 (chance 28)))) (line (if (evenp i) *gold* *wood*) x y (+ x 4) (+ y (- (chance 3) 1)))))
  (obox *night-2* 60 14 22 16) (box *cream* 64 18 1 1) (box *cream* 75 22 1 1) (box *wood-2* 70 14 2 16)
  (oline *wood-2* 4 42 90 42 3) (hen 22 42 *wood-3* 1) (hen 50 42 *w* -1) (hen 78 42 *orange* -1)
  (obox *wood* 98 50 44 22) (loop for i from 100 below 140 by 3 do (line *gold* i 50 (+ i (- (chance 7) 3)) 45)) ; the nest
  (notice "DUCHESS" 120 58 *cream*)
  (unless (showing egg) (when (showing fed) (ooval *cream* 119 44 5 6) (box *w* 117 40 2 3)))
  (if (showing fed) (progn (hen 62 86 *w* -1) (dotimes (i 9) (box *gold* (+ 30 (chance 16)) (+ 82 (chance 7)) 2 2)) (poly *gold* 51 62 51 57 54 60 57 57 57 62))
      (progn (hen 118 52 *w* -1) (oval *w* 118 46 10 7) (poly *gold* 107 27 107 22 110 25 113 22 113 27)))
  (unless (showing feather) (opoly *w* 14 88 24 80 30 79 26 85) (line *gray* 12 90 27 80))
  (obox *night-3* 146 40 14 56) (box *green* 147 78 13 17) (box *cream* 152 50 1 1))

(defscene lane ()
  (night-sky 50) (moon 24 14 10 *night*)
  (poly *night* 0 50 30 40 70 48 110 32 160 46 160 60 0 60) (far-tower 112 40)
  (box *green* 0 50 160 46) (poly *green-2* 0 58 60 52 160 60 160 96 0 96) (poly *wood-3* 64 96 72 66 0 74 0 66 76 58 84 48 92 48 90 58 160 62 160 72 94 68 104 96)
  (loop for (x y) in '((10 52) (24 50) (40 51)) do (tree x y 20 24)) (loop for (x y) in '((134 56) (150 58)) do (bare-tree x y 30 *night*))
  (loop for x from 0 below 52 by 8 do (obox *w* x 76 5 16)) (box *w* 0 81 52 2) ; the garden's fence
  (loop for (x h) in '((130 12) (142 16) (152 11)) do (obox *cream* x (- 62 h) 11 h) (opoly *red* (- x 2) (- 63 h) (+ x 5) (- 55 h) (+ x 12) (- 63 h)) (box *gold* (+ x 3) 56 4 5))
  (obox *wood* 78 20 6 56) (opoly *wood-3* 84 24 114 24 119 28 114 33 84 33) (small-word *ink* "VILLAGE" 85 26) (opoly *wood-3* 78 35 54 35 49 40 54 45 78 45) (small-word *ink* "HOME" 56 38) (opoly *wood-3* 84 46 104 46 109 51 104 56 84 56) (small-word *ink* "FARM" 88 49) (opoly *wood-3* 78 12 58 12 53 16 58 21 78 21) (small-word *ink* "WOOD" 57 14)
  (ooval *ink* 82 14 5 4) (ooval *ink* 86 9 3) (poly *gold* 89 8 94 10 89 11) (box *w* 86 8 1 1) (line *ink* 78 16 73 19 2))

(defscene village ()
  (night-sky 44) (full-moon 80 12 8)
  (stones *gray-2* #x404060 *gray* 0 64 160 32 14 6)
  (poly *night* 56 64 56 40 104 40 104 64) (loop for (x y) in '((60 46) (72 42) (84 47)) do (obox *stone* x y 13 24) (opoly *stone-2* (- x 2) y (+ x 6) (- y 8) (+ x 14) y) (box *gold* (+ x 4) (+ y 6) 4 4))
  (obox *cream* 0 26 56 46) (opoly *orange* -2 27 6 10 52 10 60 27) (obox *gold* 4 38 26 22) (box *wood-2* 16 38 2 22) (loop for x in '(7 20) do (ooval *wood* (+ x 3) 54 4 3)) (door *wood-2* 35 38 17 34) (notice "CRUMB'S BAKERY" 28 28 *w*)
  (obox *teal-2* 104 14 52 58) (opoly *teal* 100 15 130 -8 160 15) (loop for x in '(108 142) do (obox *gold* x 22 10 16) (box *ink* (+ x 4) 22 1 16)) (obox *w* 120 38 20 34) (door *teal* 122 40 16 32) (notice "VANE" 130 25 *w*) (loop for x in '(111 149) do (ooval *green* x 62 5 7) (obox *red* (- x 3) 68 7 6)) ; her hedges are cut
  (ooval *gray* 80 84 22 6) (oval *night-3* 80 82 18 4) (obox *gray-3* 77 62 6 20) (ooval *gray-3* 80 62 8 2.5) (line #xA8D8F0 80 52 74 60) (line #xA8D8F0 80 52 86 60) (ooval *gray-3* 80 52 3)
  (obox *wood* 58 60 3 24) (obox *wood-3* 46 56 20 16) (box *w* 49 59 6 7) (box *w* 57 60 6 9)) 

(defscene bakery (bun box)
  (box *cream* 0 0 160 66) (loop for y from 0 below 60 by 12 for k from 0 do (loop for x from (if (oddp k) 6 0) below 160 by 12 do (box *wood-3* x y 1 1))) (boards *wood* *wood-2* 0 66 160 30)
  (obox *red* 52 6 50 60) (stones *red* #x902838 *orange* 53 7 48 58 12 6) (ooval #x302848 77 40 17 14) (box #x302848 60 40 35 14) (poly *orange* 62 54 68 40 74 50 80 36 86 50 91 42 93 54) (poly *gold* 67 54 71 47 77 52 81 44 86 54) (box *ink* 59 54 37 2) ; the oven
  (obox *wood* 108 12 48 4) (obox *wood* 108 30 48 4) (loop for x in '(112 126 140) do (ooval *wood-3* (+ x 5) 9 6 3) (ooval *wood-2* (+ x 5) 27 5 3))
  (door *wood-2* 4 16 22 54) (obox *gold* 9 24 11 12)
  ;; Mrs. Crumb
  (ooval #x606088 112 34 10 9) (ooval #x606088 112 23 5) (ooval *skin* 112 38 9 9) (box *ink* 108 37 2 3) (box *ink* 115 37 2 3) (box *pink* 105 41 3 2) (box *pink* 117 41 3 2) (line *ink* 109 43 112 45) (line *ink* 112 45 115 43) (opoly *pink* 100 48 124 48 132 68 92 68) (poly *w* 104 50 120 50 122 68 102 68)
  (obox *wood-3* 34 66 122 6) (obox *wood* 36 71 118 25) (loop for x from 46 below 152 by 14 do (box *wood-2* x 73 1 22))
  (obox *w* 38 54 30 12) (box *pink* 39 55 28 4) (loop for x from 40 below 66 by 5 do (oval *pink* (+ x 1) 59 1.6 2)) (candle 52 54) (notice "ONE WISH" 55 75 *cream*) ; the wishing cake
  (unless (showing box) (obox *teal-2* 134 54 20 12) (box *red* 143 55 2 10) (oval *red* 141 53 2 1.4) (oval *red* 147 53 2 1.4))
  (obox *wood-2* 74 58 22 8) (loop for x in '(79 85 91) do (ooval *gray* x 57 4 3)) (unless (showing bun) (ooval *gray-3* 85 52 4 3)) (notice "OLD BUNS" 98 83 *cream*))

(defscene parlour (delivered)
  (planks *teal* #x106858 0 0 160 66 8) (box *teal-2* 0 44 160 2) (boards #x604060 #x402848 0 66 160 30)
  (obox *gold* 52 6 26 30) (box #x302848 54 8 22 26) (ooval *skin* 65 20 5 6) (poly #x101018 59 16 65 9 71 16) (box *teal* 58 28 14 6) (box *ink* 62 19 2 1) (box *ink* 67 19 2 1)
  (obox *w* 4 10 24 60) (door *teal-2* 6 12 20 56)
  (loop for i below 7 do (obox *wood-3* (+ 126 (* 5 i)) (- 66 (* 8 i)) 36 9)) (oline *w* 124 58 156 6 2) (loop for i below 6 do (box *w* (+ 126 (* 6 i)) (- 58 (* 9 i)) 1 12)) ; the stairs
  (ooval #x902850 74 86 48 8)
  (griselda 98 26)
  (obox *wood-2* 57 64 4 26) (ooval *w* 58 62 27 5) (box *gray-3* 34 63 50 2) (loop for x from 34 below 84 by 6 do (oval *w* (+ x 2) 67 2 2))
  (teapot 58 60 *teal-2* *gold*) (ooval *w* 40 58 4 3) (box *w* 36 55 9 3) (box *wood-2* 37 55 7 1)
  (when (showing delivered) (obox *w* 73 52 14 9) (box *pink* 74 53 12 3) (box *red* 79 50 2 2)))

(defscene dressing (mirror)
  (planks #xF0C0D8 *pink* 0 0 160 68 16) (loop for y from 8 below 60 by 16 do (loop for x from 8 below 160 by 16 do (box *w* x y 2 2))) (box #x902850 0 68 160 28) (box #xC85080 0 68 160 2)
  (obox *w* 8 30 46 48) (loop for y in '(33 48 63) do (obox *cream* 11 y 40 13) (oval *gold* 22 (+ y 6) 1.6) (oval *gold* 40 (+ y 6) 1.6)) (poly *w* 14 34 18 32 22 34 26 32 30 34 30 37 14 37) (notice "PRIVATE" 31 18 *w*) ; the chest of drawers
  (obox *w* 66 50 42 6) (obox *w* 68 55 5 24) (obox *w* 101 55 5 24) (ooval *gold* 87 28 17 20) (oval #xA8D8F0 87 28 14 17) (line *w* 80 28 90 14 2)
  (obox *teal-2* 70 43 6 7) (obox *red* 78 45 5 5)
  (unless (showing mirror) (oline *gold* 98 48 104 42 2) (ooval *gold* 94 44 6 5) (oval #xD0F0F8 94 44 4 3))
  (obox *teal* 120 14 34 62) (box *ink* 136 16 2 58) (box *teal-2* 124 20 8 48) (box *teal-2* 142 20 8 48) (oval *gold* 134 44 1.5) (oval *gold* 140 44 1.5)
  (obox #x302848 60 84 44 12) (box *wood-3* 64 86 36 2) (box *wood-3* 68 90 28 2))

(defscene meadow ()
  (night-sky 46) (moon 136 16 9 *night*) (poly *night* 0 46 50 36 100 44 160 34 160 52 0 52) (box *green-2* 0 48 160 48) (dotimes (i 34) (let ((x (chance 158)) (y (+ 52 (chance 42)))) (box *green-3* x y 1 2) (box *green* (+ x 2) y 1 2)))
  (loop for x from 0 below 160 by 20 do (obox *wood* x 42 4 16)) (box *wood* 0 45 160 2) (box *wood* 0 51 160 2)
  (ewe 34 62 0.7) (ewe 62 58 0.6)
  (cow 86 90)
  (oline *wood-2* 138 40 138 94 3) (oline *wood-2* 120 58 156 58 2) (opoly *red* 128 52 148 52 146 78 130 78) (loop for x in '(133 141) do (box *gold* x 53 2 24)) (box *red* 122 55 32 8) (box *gold* 118 56 5 6) (box *gold* 153 56 5 6) (ooval *cream* 138 42 8 8) (box *ink* 134 40 2 2) (box *ink* 141 40 2 2) (path *ink* 1 133 45 136 47 140 47 143 45) (box *wood-3* 127 33 23 3) (box *wood-3* 132 26 13 8) (box *ink* 132 31 13 2)
  (obox *cream* 132 64 12 10) (poly *gold* 133 65 135 62 138 64 141 62 143 65) ; its pocket
  (opoly *wood-3* 0 74 22 74 22 78 0 78) (obox *wood* 4 62 4 34) (obox *wood* 16 62 4 34) (obox *wood-3* 0 84 24 4))

(defscene wood (moths toadstool)
  (box #x182038 0 0 160 96) (blend 0 60 #x101828 #x182038 #x203848) (loop for (x h) in '((14 74) (40 60) (70 64) (128 62) (150 76)) do (bare-tree x 66 h #x101828))
  (box *green* 0 62 160 34) (poly *green-2* 0 70 160 66 160 96 0 96) (poly *wood* 0 78 160 72 160 84 0 90)
  (loop for (x w) in '((-2 24) (138 26)) do (obox *wood-2* x -2 w 78) (loop for i below 4 do (line *ink* (+ x 5 (* 5 i)) (+ 4 (* 6 i)) (+ x 5 (* 5 i)) (+ 30 (* 9 i))))) (ooval #x302848 10 42 6 8) (oval *gold* 8 41 1.6) (oval *gold* 13 41 1.6)
  (oval #x101828 0 -2 52 14) (oval #x101828 90 -6 50 14) (oval #x101828 160 -2 34 14)
  (unless (showing toadstool) (toadstool 82 78 2))
  (if (showing moths)
      (progn (toad 48 92) (loop for (x y) in '((30 60) (42 50) (56 58) (36 72)) do (box *cream* (- x 3) (- y 2) 3 3) (box *cream* (+ x 1) (- y 2) 3 3) (box *ink* x (- y 2) 1 4)))
      (toad 82 52 1))
  (loop for x in '(112 122 118) for y in '(92 90 95) do (toadstool x y 0.6))
  (obox *wood-3* 118 58 16 9) (opoly *wood-3* 134 56 140 62 134 68) (obox *wood* 123 66 4 14) (small-word *ink* "BRIDGE" 111 48) (box *cream* 110 46 25 9) (small-word *ink* "BRIDGE" 111 48))

(defscene bridge (fed-troll)
  (night-sky 44) (moon 20 14 8 *night*) (poly *night* 0 44 60 34 160 42 160 60 0 60) (far-tower 134 44)
  (box *green* 0 50 160 14) (box *night-2* 0 62 160 34) (loop for y from 68 below 96 by 6 for k from 0 do (loop for x from (if (oddp k) 4 14) below 160 by 24 do (box #x7888D0 x y 10 1)))
  (poly *green-2* 0 54 34 54 24 96 0 96) (poly *green-2* 160 52 128 52 140 96 160 96)
  (opoly *stone-3* 14 60 50 50 110 50 148 60 148 76 118 76 108 64 80 60 52 64 42 76 14 76) (loop for x from 22 below 146 by 13 do (box *stone* x (+ 54 (floor (abs (- x 80)) 12)) 1 7)) (oval *ink* 80 78 30 15) (box *night-2* 50 84 62 12) (box *ink* 50 79 62 6)
  (if (showing fed-troll)
      (progn (ooval *green-3* 80 80 12 10) (ooval *green-3* 67 78 4 3) (ooval *green-3* 93 78 4 3) (box *ink* 74 77 4 1) (box *ink* 82 77 4 1) (ooval *gray* 80 86 5 3) (ooval *pink* 80 81 3 2))
      (progn (opoly *green-3* 58 58 62 28 98 28 102 58) (oline *green-3* 60 32 48 50 7) (oline *green-3* 94 32 106 50 7) (opoly *wood* 62 46 98 46 102 59 58 59) (ooval *green-3* 80 20 16 13) (ooval *green-3* 63 18 4 4) (ooval *green-3* 97 18 4 4) (oval *w* 73 16 3) (oval *w* 87 16 3) (box *ink* 73 16 2 2) (box *ink* 87 16 2 2) (ooval *pink* 80 21 4 3) (box *ink* 70 27 21 2) (poly *w* 73 27 77 27 75 22) (poly *w* 84 27 88 27 86 22) (loop for x in '(74 79 84) do (line *green* x 8 (+ x 1) 3 2)) (notice "TOLL" 80 36 *cream*)))
  (obox *wood* 6 56 5 26) (obox *wood* 150 52 5 26))

(defscene gate (open)
  (stones *stone* *stone-2* *stone-3* 0 0 160 82) (stones *gray-2* #x404060 *gray* 0 82 160 14 20 7)
  (loop for x in '(10 134) do (obox *night* x 14 14 30) (box *cream* (+ x 5) 22 1 1) (box *cream* (+ x 9) 30 1 1) (box *ink* (+ x 6) 14 2 30))
  (ooval *gray-2* 80 48 42 44) (box *gray-2* 38 48 85 36) (box *ink* 37 48 1 36) (box *ink* 122 48 1 36)
  (if (showing open)
      (progn (ooval #x101828 80 48 35 38) (box #x101828 45 48 71 36) (poly #x302848 60 84 70 50 90 50 100 84) (box *gold* 74 44 12 6) (box *orange* 76 46 8 4) (loop for (x y) in '((58 40) (102 40)) do (candle x y)) (opoly *wood-2* 45 26 56 36 56 90 45 84) (opoly *wood-2* 116 26 105 36 105 90 116 84))
      (progn (ooval *wood* 80 48 35 38) (box *wood* 45 48 71 36) (box *ink* 44 48 1 36) (box *ink* 115 48 1 36) (loop for x from 52 to 110 by 9 do (box *wood-2* x (if (< 58 x 102) 14 24) 1 (if (< 58 x 102) 70 60))) (box *ink* 80 10 1 74) (loop for y in '(26 66) do (box #x302848 47 y 66 4) (loop for x from 50 below 114 by 8 do (box *gray* x (+ y 1) 2 2)))
             ;; the gargoyle
             (opoly *gray* 66 36 58 22 72 30) (opoly *gray* 94 36 102 22 88 30) (ooval *gray* 80 44 17 15) (box *gray-3* 70 34 20 2) (oval *gold* 73 41 4 3) (oval *gold* 87 41 4 3) (box *ink* 73 40 2 3) (box *ink* 87 40 2 3) (line *ink* 67 35 77 39 2) (line *ink* 83 39 92 35 2) (ooval *gray-2* 80 48 4 3) (box *ink* 70 53 21 2) (poly *w* 72 54 76 54 74 58) (poly *w* 84 54 88 54 86 58) (rim *gold* 72 55 17 14) (rim *gold* 73 56 15 12)))
  (loop for x in '(28 128) do (obox *wood-2* x 56 5 16) (poly *orange* (- x 2) 56 (+ x 2) 40 (+ x 6) 56) (poly *gold* x 56 (+ x 2) 47 (+ x 4) 56)))

(defscene hall (ticket served)
  (box *wood-3* 0 0 160 66) (loop for x from 0 below 160 by 16 do (box *cream* x 0 8 40)) (box *green* 0 40 160 26) (box *ink* 0 39 160 1) (loop for y from 66 below 96 by 10 for k from 0 do (loop for x below 160 by 10 for i from k do (box (if (evenp i) *gray-3* *gray*) x y 10 10)))
  (obox #x302848 62 4 54 15) (small-word *gold* "NOW SERVING" 68 9) (obox #x302848 116 4 14 15) (small-word *red* (if (showing served) "4" "3") 121 9)
  (obox *wood* 58 24 50 46) (box #x302848 61 27 44 24) (loop for x from 66 below 104 by 8 do (unless (< 74 x 90) (box *gold* x 27 1 24))) (obox *wood-3* 54 50 58 6) (notice "FORMS" 83 58 *cream*) ; the counter
  (ooval *gray-3* 83 38 7 8) (box *ink* 79 37 3 2) (box *ink* 85 37 3 2) (box *ink* 81 43 5 1) (opoly *green* 76 32 90 32 88 28 78 28) (box *robe* 74 46 19 4) ; Mr. Dribble
  (skeleton 14 82) (skeleton 38 82) (ooval *gray-3* 38 34 6 2) (box *gray-3* 37 33 3 2)
  (unless (showing ticket) (obox *w* 14 58 9 7) (small-word *red* "4" 17 59))
  (obox *red* 114 62 12 28) (notice "TICKETS" 120 52 *w*) (box *ink* 117 68 6 2) (box *w* 118 70 4 5) ; the machine
  (door (if (showing served) *green-2* *wood-2*) 134 22 22 62) (notice "EXAMS" 145 11 *w*))

(defscene exam (rival cosy)
  (stones *stone-2* #x302050 *stone* 0 0 160 62 20 10) (box #x302050 0 62 160 34) (loop for x from -40 below 200 by 24 do (line #x403060 80 62 x 96)) 
  (ooval *night-2* 80 20 21 17) (moon 82 18 11 *night-2*) (box *ink* 79 3 2 35) (box *ink* 60 19 42 2) (loop for x in '(24 128) do (box *red* x 0 14 46) (poly *red* x 46 (+ x 7) 54 (+ x 14) 46) (oval *gold* (+ x 7) 24 4))
  (oval *gold* 80 80 40 13) (oval #x302050 80 80 38 11) (path *gold* 1 80 69 104 89 42 76 118 76 56 89 80 69)
  ;; Dame Quillfeather, at a very high desk
  (ooval *w* 80 22 12 11) (ooval *skin* 80 26 8 9) (box *ink* 75 25 4 2) (box *ink* 82 25 4 2) (box *ink* 77 32 7 1) (hat 80 17 1) (opoly *red* 66 36 94 36 98 46 62 46) (poly *w* 77 36 84 36 80 43)
  (obox *wood* 50 44 60 24) (obox *wood-3* 46 41 68 5) (notice "EXAMINER" 80 52 *cream*) (obox *w* 54 36 10 6) (line *w* 104 41 109 28 2)
  (when (and (showing rival) (not (showing cosy))) (griselda 136 30 :mood 'angry :wand t))
  (when (showing cosy) (ooval *teal-2* 138 82 11 9) (box *ink* 126 87 25 1) (box *teal* 128 80 21 3) (box *gold* 129 85 19 1) (ooval *w* 138 71 3) (box *ink* 133 77 3 1) (box *ink* 141 77 3 1) (box *red* 137 84 3 1))
  (obox #x101828 0 56 10 40))
