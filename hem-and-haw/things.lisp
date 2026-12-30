;;;; things.lisp -- what one can have, what the sisters can do together, what flies in a battle, and what stands behind it.

(in-package :gb-user)

;;; ---- things -----------------------------------------------------------------------------------------------------------------------------------------------
;;; To eat and to use: name, price, hearts, yarn, 1 for both of them or 2 for somebody who has fallen over or 4 against labels, words.
(defparameter *food*
  '((onigiri "ONIGIRI" 4 15 0 0 "15 hearts.") (melon "MELON BREAD" 9 35 0 0 "35 hearts.") (bento "BENTO" 18 70 0 0 "70 hearts.")
    (cake "WHOLE CAKE" 32 99 0 1 "99 for both.") (tea "BARLEY TEA" 6 0 10 0 "10 yarn.") (latte "BIG LATTE" 15 0 30 0 "30 yarn.")
    (bandage "BANDAGE" 12 30 0 2 "Gets you up.") (soap "SOAP" 5 5 0 4 "Peels labels.")))
;; To wear: name, price, power, guard, speed, flair, words
(defparameter *outfits*
  '((plain "EVERYDAY" 0 0 0 0 0 "It's fine.") (cardigan "CARDIGAN" 20 0 2 0 1 "Buttoned right.") (raincoat "RAINCOAT" 30 0 3 0 0 "Squeaks.") (gym-kit "GYM KIT" 45 2 1 3 0 "For running.")
    (apron "RIBBON APRON" 70 2 3 0 4 "Sparkle!") (sweater "ARGYLE SWEATER" 90 3 5 0 1 "Itchy but wise.") (yukata "YUKATA" 120 4 4 3 5 "Left over right.") (pajamas "CLOUD PAJAMAS" 150 3 8 0 2 "So soft.")
    (ballgown "BALLGOWN" 220 7 7 2 9 "It has POCKETS.") (big-coat "THE BIG COAT" 0 8 11 3 6 "Room to grow.")))
(defparameter *pins*
  '((no-pin "NO PIN" 0 0 0 0 0 "Just you.") (button-pin "BUTTON PIN" 35 3 0 0 0 "Hits harder.") (bell "CAT BELL" 40 0 0 5 0 "Quick feet.") (thimble "THIMBLE" 45 0 4 0 0 "Tough thumb.") (glasses "SPARE GLASSES" 80 1 0 0 0 "Easier timing.")
    (clover "CLOVER PIN" 60 0 0 0 8 "Lucky hits.") (heart-pin "HEART PIN" 90 0 1 0 0 "Heals each turn.") (purse-pin "PURSE PIN" 70 0 0 0 0 "Double buttons.") (safety-pin "SAFETY PIN" 85 0 0 0 0 "Duo costs less.")))
(defparameter *things* (append *food* *outfits* *pins*))
(defun thing (name) (or (position name *things* :key #'car :test #'same) (error "There is no thing ~S" name)))
(defparameter *first-outfit* (length *food*)) (defparameter *first-pin* (+ *first-outfit* (length *outfits*)))
(defdata thing-names (array u8 27 15) (loop for th in *things* append (padded (second th) 15)))
(defdata thing-words (array u8 27 17) (loop for th in *things* append (padded (car (last th)) 17)))
(defdata thing-price u8 (mapcar #'third *things*))
(defdata food-data (array u8 8 3) (loop for f in *food* append (subseq f 3 6)))
(defdata wear-data (array u8 19 4) (loop for f in (append *outfits* *pins*) append (subseq f 3 7)))
(unless (= (length *things*) 27) (error "~D things" (length *things*)))

(defparameter *shops*
  '((thrift cardigan raincoat gym-kit sweater button-pin) (mart onigiri melon tea bandage soap) (diner onigiri bento latte) (cafe apron cake latte purse-pin)
    (pharmacy tea bandage soap thimble safety-pin) (socks melon bento latte bandage pajamas heart-pin) (kanzaki yukata ballgown bell clover glasses)))
(defun shop (name) (or (position name *shops* :key #'car :test #'same) (error "There is no shop ~S" name)))
(defdata shop-goods (array u8 7 8) (loop for s in *shops* append (let ((g (mapcar #'thing (cdr s)))) (append g (loop repeat (- 8 (length g)) collect 255)))))

;;; ---- together ----------------------------------------------------------------------------------------------------------------------------------------------------
;;; Name, yarn, the notes (whose button, and how many frames after the one before), power of each note in eighths, at whom: 0 one, 1 all, 2 themselves.
(defparameter *acts*
  '((leg-up "LEG-UP" 3 ((b 40) (a 26)) 8 0 "Up you go!") (tacking "TACKING STITCH" 4 ((a 40) (a 16) (a 16) (a 16)) 6 0 "Tack, tack, tack.")
    (spin "SPIN CYCLE" 6 ((a 40) (b 18) (a 18) (b 18) (a 12) (b 12)) 4 1 "Hits them all.") (speech "MIKA'S SPEECH" 5 ((b 40) (b 30) (b 30)) 2 1 "They nod off.")
    (plane "PAPER PLANE" 8 ((b 40) (b 14) (a 30) (a 20)) 6 1 "Kana, folded.") (coat "BIG COAT" 7 ((a 40) (b 24) (a 16) (b 16)) 9 2 "Room for two.")
    (relabel "RELABEL" 9 ((a 40) (b 14) (a 14) (b 14) (a 10) (b 10)) 7 0 "You are a SNACK.")))
(defun act (name) (or (position name *acts* :key #'car :test #'same) (error "There is no act ~S" name)))
(defdata act-names (array u8 7 15) (loop for a in *acts* append (padded (second a) 15)))
(defdata act-words (array u8 7 18) (loop for a in *acts* append (padded (seventh a) 18)))
(defdata act-data (array u8 7 4) (loop for a in *acts* append (list (third a) (length (fourth a)) (fifth a) (sixth a))))
(defdata act-notes (array u8 7 6 2) (loop for a in *acts* append (let ((n (loop for (b g) in (fourth a) append (list (if (same b 'a) 0 1) g)))) (append n (loop repeat (- 12 (length n)) collect 0)))))

;;; ---- small pictures for sprites: 8 or 16 wide and 16 high --------------------------------------------------------------------------------------------------------
;;; W white, Y yellow, R red, K ink; one with red in it is in the second palette.

(defparameter *bits* nil)                       ; (name columns . rows)
(defmacro defbit (name &rest rows) `(push (list ',name ,(floor (length (first rows)) 8) ,@rows) *bits*))
(defparameter *digits* '("####" "#..#" "#..#" "#..#" "#..#" "#..#" "####"   ".##." "..#." "..#." "..#." "..#." "..#." ".###"   "####" "...#" "...#" "####" "#..." "#..." "####"   "####" "...#" "...#" ".###" "...#" "...#" "####"
    "#..#" "#..#" "#..#" "####" "...#" "...#" "...#"   "####" "#..." "#..." "####" "...#" "...#" "####"   "####" "#..." "#..." "####" "#..#" "#..#" "####"   "####" "...#" "...#" "..#." "..#." ".#.." ".#.."
    "####" "#..#" "#..#" "####" "#..#" "#..#" "####"   "####" "#..#" "#..#" "####" "...#" "...#" "####"))
(dotimes (n 10)
  (new-canvas 8 16) (apply #'stamp 2 3 (list #\# *w*) (subseq *digits* (* 7 n) (* 7 (1+ n)))) (inked)
  (push (cons 'digit (cons 1 (loop for y below 16 collect (map 'string (lambda (c) (cond ((null c) #\.) ((= c *w*) #\W) (t #\K))) (loop for x below 8 collect (at x y)))))) *bits*))
(defbit note-a "....KKKKKKKK...." "..KKYYYYYYYYKK.." ".KYYYYYYYYYYYYK." ".KYYYYYKKYYYYYK." "KYYYYYKKKKYYYYYK" "KYYYYKKYYKKYYYYK" "KYYYYKKYYKKYYYYK" "KYYYYKKKKKKYYYYK" "KYYYYKKKKKKYYYYK" "KYYYYKKYYKKYYYYK" "KYYYYKKYYKKYYYYK" "KYYYYYYYYYYYYYYK" ".KYYYYYYYYYYYYK." ".KYYYYYYYYYYYYK." "..KKYYYYYYYYKK.." "....KKKKKKKK....")
(defbit note-b "....KKKKKKKK...." "..KKRRRRRRRRKK.." ".KRRRRRRRRRRRRK." ".KRRRWWWWWRRRRK." "KRRRRWWRRWWRRRRK" "KRRRRWWRRWWRRRRK" "KRRRRWWWWWRRRRRK" "KRRRRWWWWWWRRRRK" "KRRRRWWRRWWRRRRK" "KRRRRWWRRWWRRRRK" "KRRRRWWWWWRRRRRK" "KRRRRRRRRRRRRRRK" ".KRRRRRRRRRRRRK." ".KRRRRRRRRRRRRK." "..KKRRRRRRRRKK.." "....KKKKKKKK....")
(defbit ring "WWWWK......KWWWW" "WKKKK......KKKKW" "WK............KW" "WK............KW" "KK............KK" "................" "................" "................" "................" "................" "................" "KK............KK" "WK............KW" "WK............KW" "WKKKK......KKKKW" "WWWWK......KWWWW")
(defbit heart "........" "........" ".KK.KK.." "KRRKRRK." "KRWRRRK." "KRRRRRK." ".KRRRK.." "..KRK..." "...K...." "........" "........" "........" "........" "........" "........" "........")
(defbit alert "..KKKK.." "..KYYK.." "..KYYK.." "..KYYK.." "..KYYK.." "..KKKK.." "..KYYK.." "..KKKK.." "........" "........" "........" "........" "........" "........" "........" "........")
(defbit point "........" "........" "KKKKKKK." "KYYYYYK." ".KYYYK.." "..KYK..." "...K...." "........" "........" "........" "........" "........" "........" "........" "........" "........")
(defbit poof "..K......K......" ".KWK....KWK..K.." "..KWK..KWK..KWK." "...KWKKWWKKKWK.." "....KWWWWWWWK..." "KKKKWWWWWWWWKK.." "KWWWWWWWWWWWWWK." ".KKKWWWWWWWWKKK." "...KWWWWWWWWK..." "..KWWKWWKWWWWK.." ".KWKK.KWK.KKWK.." "KWK...KWK...KWK." ".K.....K.....K.." "................" "................" "................")
(defbit glint "........" "...W...." "...W...." "..WYW..." "WWYYYWW." "..WYW..." "...W...." "...W...." "........" "........" "........" "........" "........" "........" "........" "........")
(defbit shirt "................" "................" "................" "................" "................" "................" "...KKKKKKKKKK..." "..KWWWKKKKWWWK.." "..KWWWWWWWWWWK.." "..KWWWWWWWWWWK.." "..KKKKKKKKKKKK.." "..KWWWWWWWWWWK.." "..KWWWWWWWWWWK.." "..KKKKKKKKKKKK.." "................" "................")
(defbit strip "........" "........" "........" "........" "........" "........" "KKKKKKKK" "YYYYYYYY" "KYYYKYYY" "KKKKKKKK" "........" "........" "........" "........" "........" "........")
(defbit needle "................" "................" "............KKK." "...........KWWWK" "..........KWWKWK" ".........KWWWWK." "........KWWWKK.." ".......KWWWK...." "......KWWWK....." ".....KWWWK......" "....KWWWK......." "...KWWK........." "..KWWK.........." ".KWKK..........." ".KK............." "................")
(defbit z "........" ".KKKKKK." ".KWWWWK." ".KKKWWK." "..KWWK.." ".KWWKKK." ".KWWWWK." ".KKKKKK." "........" "........" "........" "........" "........" "........" "........" "........")
;; what is thrown; the names are those of foes.lisp
(defbit paper "................" "................" "................" "..KKKKKKKKK....." "..KWWWWWWWKK...." "..KWKKKKWWKWK..." "..KWWWWWWWWWK..." "..KWKKKKKKKWK..." "..KWWWWWWWWWK..." "..KWKKKKKWWWK..." "..KWWWWWWWWWK..." "..KKKKKKKKKKK..." "................" "................" "................" "................")
(defbit star "................" ".......K........" "......KYK......." "......KYK......." ".....KYYYK......" "KKKKKKYYYKKKKKK." ".KYYYYYYYYYYYK.." "..KKYYYYYYYKK..." "....KYYYYYK....." "....KYYYYYK....." "...KYYYKYYYK...." "...KYKK.KKYK...." "...KK.....KK...." "................" "................" "................")
(defbit drop "................" ".......K........" "......KWK......." "......KWK......." ".....KWWWK......" "....KWWWWWK....." "....KWWWWWK....." "...KWWWWWWWK...." "...KWKWWWWWK...." "...KWKWWWWWK...." "...KWWKWWWWK...." "....KWWWWWK....." ".....KKKKK......" "................" "................" "................")
(defbit bubble "................" ".....KKKKK......" "...KK.....KK...." "..K..WW.....K..." "..K.W.......K..." ".K..W........K.." ".K...........K.." ".K...........K.." ".K...........K.." "..K.......W.K..." "..K......WW.K..." "...KK.....KK...." ".....KKKKK......" "................" "................" "................")
(defbit staple "................" "................" "................" "..KKKKKKKKKK...." "..KWWWWWWWWK...." "..KWKKKKKKWK...." "..KWK....KWK...." "..KWK....KWK...." "..KWK....KWK...." "..KKK....KKK...." "................" "................" "................" "................" "................" "................")
(defbit fish "................" "................" "................" "................" ".....KKKKK..KK.." "...KKYYYYYKKYK.." "..KYKYYYYYYYYK.." ".KYYYYYYYYYYYK.." "..KYYYYYYYYYYK.." "...KKYYYYYKKYK.." ".....KKKKK..KK.." "................" "................" "................" "................" "................")
(defbit lint "................" "................" "...KK..KK......." "..KWWKKWWKK....." "..KWWWWWWWWK...." ".KWWWWWWWWWWK..." ".KWWWKWWKWWWK..." "..KWWWWWWWWK...." ".KWWWWWWWWWWK..." ".KWWKWWWKWWK...." "..KK.KKK.KK....." "................" "................" "................" "................" "................")
(defbit hook "................" "......KKKK......" ".....KWWWWK....." ".....KWKKWK....." "......K.KWK....." ".......KWK......" ".......KWK......" ".....KKWWWKK...." "...KKWWKKKWWKK.." ".KKWWKK...KKWWK." "KWWWWWWWWWWWWWWK" ".KKKKKKKKKKKKKK." "................" "................" "................" "................")
(defbit pin "................" "................" "................" "................" "................" "...........KK..." "KKKKKKKKKKKRRK.." "KWWWWWWWWWKRRRK." "KKKKKKKKKKKRRK.." "...........KK..." "................" "................" "................" "................" "................" "................")
(defbit coin "................" "................" "....KKKKKK......" "...KYYYYYYK....." "..KYYWWWYYYK...." "..KYYYKKYYYK...." "..KYYYKKYYYK...." "..KYYYKKYYYK...." "..KYYYYYYYYK...." "...KYYYYYYK....." "....KKKKKK......" "................" "................" "................" "................" "................")
(defbit steam "................" "....KKK..KK....." "...KWWWKKWWK...." "..KWWWWWWWWWK..." ".KWWWWWWWWWWWK.." ".KWWKKWWWKKWWK.." "..KK.KWWWK.KK..." "....KWWWWWK....." "...KWWWWWWWK...." "...KWWKKKWWK...." "....KK...KK....." "................" "................" "................" "................" "................")
(defbit can "................" "....KKKKKK......" "...KWWWWWWK....." "...KKKKKKKK....." "...KRRRRRRK....." "...KRWWWWRK....." "...KRWRRWRK....." "...KRWWWWRK....." "...KRRRRRRK....." "...KKKKKKKK....." "...KWWWWWWK....." "....KKKKKK......" "................" "................" "................" "................")
(defbit fire ".......K........" "......KRK...K..." "..K..KRRK..KRK.." ".KRK.KRRRKKRRK.." ".KRRKRRRRRRRRK.." ".KRRRRRWWRRRRRK." "KRRRRRWWWWRRRRK." "KRRRRWWWWWWRRRK." "KRRRWWWWWWWRRRK." ".KRRWWWWWWWRRK.." "..KRRWWWWWRRK..." "...KKKRRRRKK...." "......KKKK......" "................" "................" "................")
(defbit label "................" "................" "................" "KKKKKKKKKKKKKKK." "KWWWWWWWWWWWWWK." "KWKKWKWKKWKWKWK." "KWKWWKWKWWKWKWK." "KWWWWWWWWWWWWWK." "KWRRRRRRRRRRRWK." "KWWWWWWWWWWWWWK." "KKKKKKKKKKKKKKK." "................" "................" "................" "................" "................")
(setq *bits* (reverse *bits*))
;; The first 48 pairs of tiles are in the first bank from 32 on, the others in the second from 48 on.
(defparameter *bit-places* (let ((n 0)) (loop for (name columns . rows) in *bits* collect (progn (unless (= (length rows) 16) (error "~S has ~D rows" name (length rows))) (prog1 (list name n columns (if (find #\R (apply #'concatenate 'string rows)) 7 3)) (incf n (* 2 columns)))))))
(defun bit-first (name) (second (or (assoc name *bit-places* :test #'same) (error "There is no bit ~S" name))))
(defun bit-tile (name) (let ((n (bit-first name))) (if (< n 96) (+ 32 n) (+ 48 (- n 96)))))
(defun bit-flags (name) (+ (fourth (assoc name *bit-places* :test #'same)) (if (< (bit-first name) 96) 0 8)))
(let ((bytes (loop for (nil columns . rows) in *bits*
                   append (progn (new-canvas (* 8 columns) 16) (apply #'stamp 0 0 (list #\W 1 #\Y 2 #\R 2 #\K 3) rows)
                                 (loop for x from 0 below (* 8 columns) by 8 append (append (tile-bytes x 0 '(nil 1 2 3)) (tile-bytes x 8 '(nil 1 2 3))))))))
  (format t "~&~D tiles of bits~%" (floor (length bytes) 16))
  (when (> (length bytes) (* 176 16)) (error "Too many bits"))
  (asset 'bits (append bytes (loop repeat (- (* 176 16) (length bytes)) collect 0))))
(defparameter *shots* '(paper star drop bubble staple fish lint hook pin coin steam can fire label))
(defdata shot-tile u8 (mapcar #'bit-tile *shots*)) (defdata shot-flags u8 (mapcar #'bit-flags *shots*))
(defgbmacro bit (name) (bit-tile name)) (defgbmacro bit-look (name) (bit-flags name))
(defparameter *bit-colors* (sprite-colors (list (list *w* #xF8D050 *ink*) (list *w* #xE84868 *ink*))))

(defun two-bytes (n) (list (logand n 255) (ash n -8)))
;; the foes in numbers: hearts (2), power, guard, speed, experience (2), buttons (2), 1 flies 2 prickly 4 large, what it leaves, and four attacks of (what, speed, shot, how many)
(defun attack-bytes (a)
  (destructuring-bind (what &optional (speed 1) shot (n 1)) a
    (list (1+ (position what '(charge throw high both feint label nap) :test #'same)) speed (if shot (or (position shot *shots* :test #'same) (error "~S isn't thrown" shot)) (if (same what 'label) (position 'label *shots*) (position 'hook *shots*))) n)))
(defparameter *foe-data*
  (loop for (nil nil color numbers kind attacks drop) in *everyone*
        append (destructuring-bind (hp pow def spd xp buttons) numbers
                 (append (two-bytes hp) (list pow def spd) (two-bytes xp) (two-bytes buttons) (list (+ (case (position kind '(flying spiky) :test #'same) (0 1) (1 2) (t 0)) (if color 0 4)) (thing drop))
                         (let ((bytes (flat (mapcar #'attack-bytes attacks)))) (append (list (length attacks)) bytes (loop repeat (- 16 (length bytes)) collect 0)))))))
(defdata foe-data (array u8 31 28) *foe-data*)
(defdata foe-names (array u8 31 16) (loop for f in *everyone* append (padded (second f) 16)))
(unless (= (length *everyone*) 31) (error "~D foes" (length *everyone*)))

;;; ---- what stands behind a battle: 160 by 104 -----------------------------------------------------------------------------------------------------------------------------
;;; From row 32 on the right side is all one color, that of the ground, for that is also what is clear in a foe.

(defparameter *scenes* nil)                     ; (name ground painter)
(defmacro defscene (name ground &body body) `(push (list ',name ,ground (lambda (g) (declare (ignorable g)) ,@body)) *scenes*))
(defun specks (c n) (box (at 80 100) 0 32 160 72) (dotimes (i n) (let ((x (chance 76)) (y (+ 66 (chance 36)))) (box c x y 3 1))) (dotimes (i 12) (box c (chance 156) (+ 98 (chance 5)) 3 1)))
(defscene town #xE8E0D8 (box #x58A8E8 0 0 160 20) (loop for x from -8 below 160 by 40 for c in '(#xE86050 #xA060C0 #x58A8E8 #xE86050 #xA060C0) do (box c x 4 36 8) (box *ink* x 12 36 1) (box *w* x 13 36 19) (loop for i in '(4 24) do (box #x6888B8 (+ x i) 17 7 8)) (box #x906050 (+ x 14) 17 7 15)) (box *ink* 0 31 160 1) (specks #xB8B0B8 26))
(defscene store #xB08868 (box #x604030 0 0 160 32) (loop for x from 0 below 160 by 32 do (box #x886048 (+ x 2) 3 28 12) (box #x886048 (+ x 2) 18 28 11) (loop for i in '(4 11 18 24) for c in '(#xB04050 #xF8D850 #x4868A8 #xB04050) do (box c (+ x i) 6 5 9) (box c (+ x (- 28 i)) 21 4 8))) (box *ink* 0 30 160 2) (specks #x886048 30))
(defscene campus #xA0E078 (box #x90D0F8 0 0 160 24) (box #xE8D0B0 24 4 112 22) (box #x606888 20 0 120 5) (loop for x from 30 below 130 by 16 do (box #x4878A8 x 9 7 11)) (loop for x from 4 below 160 by 24 do (oval #xF078A8 x 20 9 7) (oval #xF8B8D0 (- x 2) 17 6 4)) (box #x68B850 0 26 160 6) (specks #x68B850 34))
(defscene lab #xD8E8E8 (box #x90B0B8 0 0 160 32) (box *ink* 30 2 100 24) (box #x205848 32 4 96 20) (loop for (x y w) in '((38 8 20) (64 8 9) (38 14 34) (84 8 30) (88 14 12) (104 14 18)) do (box *w* x y w 1) (box *w* x (+ y 2) (floor w 2) 1)) (box #x587888 0 28 160 4) (specks #x90B0B8 24))
(defscene river #xE8B870 (box #x90D0F8 0 0 160 14) (loop for x from 0 below 160 by 20 do (oval #x68B850 (+ x 10) 13 13 6)) (box #x58A8E8 0 15 160 17) (loop for y in '(18 23 28) for o in '(0 9 4) do (loop for x from o below 160 by 24 do (box #xB8E0F8 x y 9 1))) (loop for y from 40 below 104 by 8 do (box #xC89048 0 y 80 1)) (box *ink* 0 31 160 1))
(defscene socks #xE8E0F8 (box #x8878C8 0 0 160 32) (loop for x from 0 below 160 by 16 do (oval #xC8B8E0 (+ x 8) 28 11 9) (oval #xE8E0F8 (+ x 6) 26 6 4)) (line *ink* 0 5 80 9) (line *ink* 80 9 160 5) (loop for x from 8 below 150 by 18 for c in (list #xE05070 #x4878D0 #xE05070 #x4878D0 #xE05070 #x4878D0 #xE05070 #x4878D0) do (box c x 8 6 9) (box c x 15 9 3)) (specks #xC8B8E0 30))
(defscene crater #xF0A060 (box #x502030 0 0 160 32) (loop for x from 0 below 160 by 20 for h in '(12 6 14 9 5 13 8 11) do (poly #x803838 x 32 (+ x 10) h (+ x 20) 32) (poly #xE85030 (+ x 6) (+ h 7) (+ x 10) h (+ x 14) (+ h 7))) (specks #xE85030 26))
(defscene palace #xF8F0F0 (box #xA02870 0 0 160 28) (loop for x from 6 below 160 by 16 do (box #xC85090 x 0 4 27)) (loop for x in '(20 68 116) do (box #xF8D850 x 2 24 22) (box #x283060 (+ x 2) 4 20 18) (oval #xF8F0C0 (+ x 14) 10 3)) (box #xF8D850 0 27 160 2) (box *ink* 0 29 160 1) (specks #xD8C0D8 26))
(defscene throne #xD84858 (box #x301830 0 0 160 32) (loop for x from 0 below 160 by 20 do (poly #xF8F0C0 (+ x 8) 0 (+ x 12) 0 (+ x 20) 26 x 26)) (loop for x from 4 below 160 by 10 do (oval #x181020 x 30 4 5)) (specks #xA82848 26))
(setq *scenes* (reverse *scenes*))
(defun scene (name) (or (position name *scenes* :key #'car :test #'same) (error "There is no scene ~S" name)))
;; an asset: 32 bytes of colors, the attribute of the ground, how many KB, 14 more, 260 tiles, 260 attributes, and from 576 on the tiles
(dolist (s *scenes*)
  (setq *seed* 5) (new-canvas 160 104 (second s)) (funcall (third s) (second s))
  (loop for y from 32 below 96 do (loop for x from 80 below 160 do (unless (= (at x y) (second s)) (error "The ground of ~S isn't clear at ~D ~D" (car s) x y))))
  (let* ((palettes (some-palettes (different-heaps (picture-heaps 160 104)) 4)) (known (make-hash-table :test #'equal)) (tiles nil) (n 0) (cells nil) (attributes nil))
    (loop for y from 0 below 104 by 8
          do (loop for x from 0 below 160 by 8
                   do (let* ((p (best-palette (tile-heap x y) palettes)) (bytes (tile-bytes x y (nth p palettes))) (found (gethash bytes known)))
                        (unless found (setq found n) (push bytes tiles) (incf n) (setf (gethash bytes known) found))
                        (push found cells) (push (+ 9 p) attributes))))
    (setq cells (reverse cells) attributes (reverse attributes))
    (when (> n 128) (error "The scene ~S has ~D tiles" (car s) n))
    (format t "~&scene ~A: ~D tiles~%" (car s) n)
    (asset (list 'scene (car s)) (append (palette-bytes palettes) (apply #'color-bytes (list (rgb-list (closest (second s) (reduce #'append palettes))))) (list n) (loop repeat 13 collect 0) cells attributes (loop repeat 8 collect 0) (flat (reverse tiles)) (loop repeat (* 16 (- 128 n)) collect 0)))))
(defparameter *scene-of-set* '((rooms . town) (town . town) (campus . campus) (store . store) (lab . lab) (river . river) (socks . socks) (palace . palace)))
