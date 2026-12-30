;;;; things.lisp -- what one can grow, catch, bake and buy, with small pictures; what it costs; who likes it; and all other numbers of the game.
;;;;
;;;; The pictures have three colors of one of seven palettes: L light, M middle and K ink.

(in-package :gb-user)

(defparameter *layer-c* '(nil l m k))
(defun pic (&rest rows) (apply #'stamp 0 0 '(#\K k #\M m #\L l) rows))
(defun packet () (box 'l 2 1 12 14) (box 'm 2 1 12 3) (inked 'k) (box 'k 3 4 10 1))
(defun jar-of () (box 'm 3 4 10 10) (box 'l 4 1 8 3) (inked 'k) (box 'l 4 7 8 5))
(defun crab () (oval 'm 7.5 9 5.4 3.4) (path 'm 2 3 7 1 4 3 2) (path 'm 2 12 7 14 4 12 2) (path 'm 1 3 11 1 14) (path 'm 1 12 11 14 14) (path 'm 1 5 12 4 15) (path 'm 1 10 12 11 15) (inked 'k) (box 'k 5 7 1 2) (box 'k 10 7 1 2) (box 'l 6 10 4 1))
(defun fish (&optional (high 3.4) (long 5.6)) (oval 'm 6.6 8 long high) (poly 'm 11 8 15 4 15 12) (inked 'k) (box 'k 3 7 1 1) (box 'l 4 9 5 1))
(defun pie () (oval 'm 7.5 8 6.6 4.6) (oval 'l 7.5 7 5.4 3.2) (inked 'k))
(defun bowl () (oval 'm 7.5 8 6.6 5.6) (box nil 0 2 16 5) (oval 'l 7.5 7 6.4 2.2) (inked 'k) (path 'm 1 5 1 6 3) (path 'm 1 9 1 10 3))
(defun loaf () (oval 'm 7.5 7 6.4 4) (box 'm 2 7 12 5) (inked 'k) (box 'l 4 4 6 1))

;;; ---- everything there is ---------------------------------------------------------------------------------------------------------------------------------
;;; key, name (13 letters), palette (0 red, 1 gold, 2 blue, 3 green, 4 violet, 5 brown, 6 grey), what it sells for, what it costs, how much pep it gives,
;;; two lines of words (19 letters each), and the picture

(defparameter *items*
  (macrolet ((it (key name color sells costs pep a c &body body) `(list ',key ,name ,color ,sells ,costs ,pep ,a ,c (lambda () ,@body))))
    (list
     (it pea-seed "PEA SEED" 3 0 2 0 "Spring. Four days." "Keep them wet." (packet) (dolist (x '(5 8 11)) (box 'm x 8 2 2)))
     (it berry-seed "BERRY PLANT" 0 0 5 0 "Spring. Six days," "then every three." (packet) (poly 'm 5 7 11 7 8 12))
     (it potato-seed "SEED POTATO" 5 0 3 0 "Spring. Five days." "Eyes up." (packet) (oval 'm 8 9 3.4 2.4))
     (it tomato-seed "TOMATO SEED" 0 0 5 0 "Summer. Six days," "then every three." (packet) (oval 'm 8 9 2.6 2.6))
     (it corn-seed "CORN SEED" 1 0 4 0 "Summer. Eight days." "Well, knee high." (packet) (box 'm 7 6 3 7))
     (it melon-seed "MELON SEED" 3 0 8 0 "Summer. Nine days." "Worth it." (packet) (oval 'm 8 9 4 3))
     (it sweet-seed "SWEET SLIPS" 4 0 3 0 "Fall. Five days." "They like sand." (packet) (oval 'm 8 9 4 2))
     (it pumpkin-seed "PUMPKIN SEED" 1 0 8 0 "Fall. Nine days." "Give it room." (packet) (oval 'm 8 9 4 3) (box 'k 8 5 1 2))
     (it kale-seed "KALE SEED" 3 0 3 0 "Fall and winter." "Four days. Tough." (packet) (oval 'm 6 8 2 2) (oval 'm 10 8 2 2) (box 'm 8 9 1 4))
     (it pea "PEAS" 3 9 0 4 "Best raw, off the" "vine, in secret." (line 'm 2 11 12 4 4) (inked 'k) (box 'l 5 9 2 2) (box 'l 8 7 2 2) (box 'l 11 5 2 2))
     (it berry "STRAWBERRIES" 0 12 0 6 "Loveday's favorite." "Don't say I said." (poly 'm 2 4 13 4 8 14 7 14) (oval 'm 7.5 5 5.6 3) (inked 'k) (box 'l 5 6 1 1) (box 'l 9 6 1 1) (box 'l 7 9 1 1) (box 'k 4 2 8 1) (box 'k 7 0 1 2))
     (it potato "POTATOES" 5 14 0 4 "You can take the" "eyes out. Or not." (oval 'm 7.5 8 6.4 4.4) (inked 'k) (box 'k 5 7 1 1) (box 'k 9 9 1 1) (box 'l 5 5 4 1))
     (it tomato "TOMATOES" 0 11 0 6 "Warm from the sun," "with salt." (oval 'm 7.5 8.5 6 5.4) (inked 'k) (box 'k 5 3 6 1) (box 'k 7 1 1 3) (box 'l 4 6 2 2))
     (it corn "SWEET CORN" 1 22 0 8 "Two rows at a time," "like a typewriter." (oval 'm 7.5 6.5 3.4 6) (inked 'k) (dolist (y '(3 6 9)) (box 'l 6 y 1 1) (box 'l 9 y 1 1)) (path 'k 2 3 8 6 13 9 13 12 8))
     (it melon "MELON" 3 45 0 14 "Thump it. It should" "say hello." (oval 'm 7.5 8 6.8 5.4) (inked 'k) (line 'l 4 4 4 11) (line 'l 8 3 8 12) (line 'l 11 4 11 11))
     (it sweet "SWEET POTATOES" 4 15 0 5 "Elwood eats these" "like apples." (poly 'm 1 8 6 4 12 5 14 8 11 11 5 12) (inked 'k) (box 'l 5 6 4 1) (box 'k 10 8 2 1))
     (it pumpkin "PUMPKIN" 1 44 0 6 "$3 has plans" "for this." (oval 'm 7.5 9 6.8 4.8) (inked 'k) (line 'k 5 6 5 12) (line 'k 10 6 10 12) (box 'l 7 6 1 6) (box 'k 7 1 2 4))
     (it kale "KALE" 3 12 0 4 "Better after a" "frost. Like people." (oval 'm 5 5 3.6 3.6) (oval 'm 10 5 3.6 3.6) (oval 'm 7.5 8 4 3) (box 'm 7 8 2 7) (inked 'k) (box 'l 7 5 1 8))
     (it egg "EGGS" 5 5 0 5 "Still warm. $2" "found it." (oval 'l 7.5 8 4.6 5.8) (inked 'k) (box 'm 9 9 2 2))
     (it flour "FLOUR" 6 0 4 0 "It gets in your" "ears." (box 'l 3 3 10 12) (box 'm 3 3 10 2) (inked 'k) (box 'm 6 8 4 4))
     (it sugar "SUGAR" 2 0 4 0 "Not as much as you" "think." (box 'l 3 3 10 12) (box 'm 3 3 10 2) (inked 'k) (box 'm 5 8 2 2) (box 'm 8 10 2 2))
     (it butter "BUTTER" 1 0 5 0 "More than you" "think." (box 'm 1 6 13 7) (box 'l 1 5 13 3) (inked 'k) (line 'k 5 6 5 12))
     (it feed "HEN FEED" 1 0 2 0 "A scoop feeds" "them all." (box 'm 3 3 10 12) (inked 'k) (box 'l 5 7 6 5) (box 'k 7 9 2 1))
     (it bait "BAIT" 6 0 2 0 "You get used to it." "Tim hasn't." (box 'm 3 6 10 9) (oval 'l 7.5 6 5 2) (inked 'k) (box 'k 6 5 1 1) (box 'k 9 6 1 1))
     (it pot "CRAB POT" 6 0 30 0 "Goes in the water," "off a dock or bank." (box 'l 2 3 12 11) (inked 'k) (dolist (x '(5 8 11)) (box 'm x 3 1 11)) (dolist (y '(6 9 12)) (box 'm 2 y 12 1)) (box 'k 6 8 4 3))
     (it jimmy "JIMMY CRAB" 2 14 0 0 "A he. You can tell" "by the apron." (crab))
     (it sook "SOOK CRAB" 0 8 0 0 "A she. She's got her" "fingernails painted." (crab) (box 'l 3 2 1 2) (box 'l 12 2 1 2))
     (it peeler "PEELER" 3 10 0 0 "About to shed. Try" "the shedding float." (crab) (line 'k 4 9 11 9))
     (it softie "SOFT CRAB" 4 24 0 0 "Soft all over. Hold" "it like a secret." (crab) (box 'l 5 11 6 1))
     (it oyster "OYSTERS" 6 9 0 4 "Only in months with" "an R in them." (poly 'm 2 9 5 3 11 2 14 7 12 13 5 14) (inked 'k) (oval 'l 8 8 3.4 3) (box 'm 8 8 2 2))
     (it spot "SPOT" 1 5 0 3 "It has a spot. We" "don't overthink it." (fish 2.6 5) (box 'k 5 6 2 1))
     (it croaker "CROAKER" 5 7 0 3 "It croaks at you." "Say sorry." (fish))
     (it perch "WHITE PERCH" 6 10 0 4 "Small, and sweet" "in a pan." (fish 3.6 5) (box 'k 6 4 3 1))
     (it flounder "FLOUNDER" 5 14 0 5 "Both its eyes went" "to the same party." (oval 'm 7 8 6 5) (poly 'm 12 8 15 5 15 11) (inked 'k) (box 'k 3 6 1 1) (box 'k 5 5 1 1) (box 'l 6 9 1 1) (box 'l 9 7 1 1))
     (it bluefish "BLUEFISH" 2 16 0 5 "Mind your fingers." "It minds them, too." (fish 2.6 6) (path 'l 1 1 8 3 9))
     (it rockfish "ROCKFISH" 3 28 0 8 "Seven stripes. Tim" "counted. Twice." (fish 3.8 6) (box 'k 5 6 7 1) (box 'k 5 8 7 1))
     (it boot "OLD BOOT" 5 1 0 0 "Size eleven, left." "$3 wants it." (box 'm 4 2 5 9) (box 'm 4 9 10 5) (inked 'k) (box 'l 4 2 5 2) (box 'k 4 13 10 1))
     (it biscuits "BISCUITS" 1 15 0 12 "They let go of the" "pan by themselves." (oval 'm 5 10 4 3) (oval 'm 11 10 4 3) (oval 'm 8 5 4 3) (inked 'k) (box 'l 6 4 4 1) (box 'l 3 9 3 1) (box 'l 9 9 3 1))
     (it crabcakes "CRAB CAKES" 1 42 0 20 "All crab. A bit of" "egg, for manners." (oval 'm 5 8 4.6 4) (oval 'm 11 9 4.4 3.6) (inked 'k) (box 'l 3 6 3 1) (box 'l 9 7 3 1) (box 'k 5 9 1 1) (box 'k 11 10 1 1))
     (it peasoup "PEA SOUP" 3 30 0 16 "Put salt in it." "More than that." (bowl))
     (it berrypie "BERRY PIE" 0 40 0 18 "Miss Evans says you" "can't have any." (pie) (line 'm 4 5 11 9) (line 'm 4 9 11 5))
     (it chowder "CHOWDER" 2 60 0 26 "Rockfish and spuds." "The captain's own." (bowl) (box 'm 5 6 2 1) (box 'm 9 7 2 1))
     (it tomatopie "TOMATO PIE" 0 36 0 18 "Nell's grandmother's" "way. Nearly." (pie) (dolist (q '((5 6) (9 6) (7 8))) (oval 'm (car q) (cadr q) 1.4)))
     (it cornpudding "CORN PUDDING" 1 44 0 20 "The Reverend has" "preached about it." (pie) (dolist (q '((5 6) (9 6) (7 8) (11 7))) (box 'm (car q) (cadr q) 1 1)))
     (it sorbet "MELON ICE" 3 64 0 18 "Eat it on the dock," "before it goes." (oval 'm 7.5 5 5 4.4) (poly 'l 3 8 12 8 9 15 6 15) (inked 'k) (box 'l 5 3 2 1))
     (it sweetpie "SWEET POT. PIE" 1 38 0 18 "He'll say he don't" "want none." (pie) (box 'm 6 5 3 1) (box 'm 5 7 5 1))
     (it pumpkinbread "PUMPKIN BREAD" 1 66 0 20 "It makes the whole" "lane smell of fall." (loaf) (dolist (x '(5 8 11)) (box 'k x 6 1 4)))
     (it kalesoup "KALE AND BEANS" 3 32 0 22 "Dr. Sartori writes" "it on prescription." (bowl) (box 'm 4 6 3 1) (box 'k 9 7 1 1) (box 'k 7 6 1 1))
     (it softsandwich "SOFT CRAB ROLL" 4 50 0 22 "Legs and all. Close" "your eyes." (oval 'l 7.5 5 6 3.4) (box 'm 2 7 12 2) (box 'l 2 10 12 3) (inked 'k) (box 'm 0 8 2 1) (box 'm 14 8 2 1) (box 'm 1 10 1 2))
     (it fritters "OYSTER FRITTERS" 1 30 0 16 "Jesse can eat" "thirty. He has." (dolist (q '((4 11) (11 11) (7 5))) (oval 'm (car q) (cadr q) 3.6 2.8)) (inked 'k) (dolist (q '((3 10) (10 10) (6 4))) (box 'l (car q) (cadr q) 2 1)))
     (it cake "8-LAYER CAKE" 5 58 0 30 "Eight layers. She" "didn't have to learn." (box 'm 2 2 12 12) (inked 'k) (dolist (y '(4 6 8 10 12)) (box 'l 3 y 10 1)))
     (it cobbler "PEACH COBBLER" 1 90 0 40 "Off that tree." "Off OUR tree." (pie) (dolist (q '((5 6) (10 6) (7 8))) (box 'm (car q) (cadr q) 2 2))))))
(defun item (name) (or (position name *items* :key #'car :test #'same) (error "There is no item ~S" name)))
(defgbmacro item-is (name) (item name))
(defconst +items+ (length *items*))
(defconst +crops+ 9)
(defconst +first-crop+ (item 'pea))
(defconst +first-fish+ (item 'spot))
(defconst +first-dish+ (item 'biscuits))
(defun item-canvas (i) (new-canvas 16 16) (funcall (ninth i)) *canvas*)
;; 64 bytes for each picture
(asset 'item-pictures (loop for i in *items* append (progn (item-canvas i) (loop for (x y) in '((0 0) (8 0) (0 8) (8 8)) append (layer-bytes x y *layer-c*)))))
(defun with-names (text)
  "TEXT with the names of the triplets for $1, $2 and $3."
  (let ((out ""))
    (loop with i = 0 while (< i (length text))
          do (if (and (char= (char text i) #\$) (< (1+ i) (length text)) (find (char text (1+ i)) "123"))
                 (progn (setq out (concatenate 'string out (string-capitalize (triplet-name (1- (digit-char-p (char text (1+ i)))))))) (incf i 2))
                 (progn (setq out (concatenate 'string out (string (char text i)))) (incf i))))
    out))
(defdata item-color u8 (mapcar #'third *items*))
(defdata item-sells u8 (mapcar #'fourth *items*))
(defdata item-costs u8 (mapcar #'fifth *items*))
(defdata item-pep u8 (mapcar #'sixth *items*))
(defdata item-names (array u8 +items+ 16) (loop for i in *items* append (padded (second i) 16)))
(defdata item-words (array u8 +items+ 42) (loop for i in *items* append (append (padded (with-names (seventh i)) 21) (padded (with-names (eighth i)) 21))))
(defparameter *item-palettes*
  '((#xF8F4E8 #xF8D0D0 #xE04848 #x302040) (#xF8F4E8 #xF8E8A0 #xE89830 #x302040) (#xF8F4E8 #xC0E0F8 #x4888D0 #x302040) (#xF8F4E8 #xD0F0C0 #x48A058 #x302040)
    (#xF8F4E8 #xE8D0F0 #xA060B8 #x302040) (#xF8F4E8 #xE8D0B0 #x986040 #x302040) (#xF8F4E8 #xF0F0F0 #x9098A8 #x302040)))
(defdata item-colors (array u8 7 8) (palette-bytes *item-palettes*))

(defun item-sheet ()
  (let ((sheet (make-array (* 208 64) :initial-element #xF8F4E8)))
    (loop for i in *items* for n from 0
          do (let ((c (item-canvas i)) (p (nth (third i) *item-palettes*)))
               (dotimes (y 16) (dotimes (x 16) (let ((q (aref c (+ x (* 16 y))))) (when q (setf (aref sheet (+ (* 16 (mod n 13)) x (* 208 (+ y (* 16 (floor n 13)))))) (nth (position q *layer-c*) p))))))))
    (setq *canvas* sheet *wide* 208 *high* 64)))

;;; ---- what grows ----------------------------------------------------------------------------------------------------------------------------------------------
;;; for each crop: the seasons as bits (1 spring, 2 summer, 4 fall, 8 winter), days until it is ripe, and days until it is ripe again, or 0

(defdata crop-rules (array u8 9 3) '(1 4 0  1 6 3  1 5 0  2 6 3  2 8 0  2 9 0  4 5 0  4 9 0  12 4 0) :near t)

;;; ---- what bites and what crawls ----------------------------------------------------------------------------------------------------------------------------
;; sixteen chances for each season, the common ones first; on a falling tide one draws from the last twelve
(defparameter *bites*
  '((boot spot spot spot perch perch perch perch croaker croaker perch rockfish rockfish flounder rockfish rockfish)
    (boot spot spot spot spot croaker croaker croaker croaker flounder flounder flounder bluefish bluefish bluefish croaker)
    (boot spot spot spot perch spot croaker bluefish bluefish flounder flounder rockfish rockfish rockfish rockfish bluefish)
    (boot boot perch perch perch perch perch perch perch rockfish perch perch rockfish rockfish perch rockfish)))
(defdata bites (array u8 4 16) (loop for s in *bites* append (mapcar #'item s)))
;; how hard each fish pulls, 1 to 6, beginning with the spot; the boot is last
(defdata pull u8 '(1 2 2 3 4 5 1) :near t)

;;; ---- what one can bake ---------------------------------------------------------------------------------------------------------------------------------------
;;; the dish, what goes into it (one of each), and how many times one has to press at the right moment

(defparameter *recipes*
  '((biscuits 3 flour butter) (cake 8 flour sugar butter egg) (crabcakes 4 jimmy egg flour) (peasoup 3 pea butter) (berrypie 4 berry flour sugar) (chowder 4 rockfish potato butter)
    (tomatopie 4 tomato flour butter) (cornpudding 4 corn egg sugar) (sorbet 3 melon sugar) (sweetpie 4 sweet flour sugar) (pumpkinbread 5 pumpkin flour egg) (kalesoup 3 kale potato)
    (softsandwich 3 softie flour) (fritters 4 oyster flour egg) (cobbler 5 peach-is-ripe flour sugar butter)))
(defconst +recipes+ (length *recipes*))
(defdata recipe-data (array u8 +recipes+ 6)
  (loop for (dish steps . parts) in *recipes*
        append (let ((p (loop for x in parts unless (same x 'peach-is-ripe) collect (item x)))) (append (list (item dish) steps) p (loop repeat (- 4 (length p)) collect 255)))))

;;; ---- what is for sale ----------------------------------------------------------------------------------------------------------------------------------------
;;; Ordinary things, with the seasons as bits, and how many at a time.  Then things there is only one of: name, price, two lines of words.

(defparameter *stock*
  '((pea-seed 1 5) (berry-seed 1 5) (potato-seed 1 5) (tomato-seed 2 5) (corn-seed 2 5) (melon-seed 2 5) (sweet-seed 4 5) (pumpkin-seed 4 5) (kale-seed 12 5)
    (flour 15 1) (sugar 15 1) (butter 15 1) (bait 15 5) (feed 15 5) (pot 15 1)))
(defdata stock (array u8 15 3) (loop for (i s n) in *stock* append (list (item i) s n)))
(defparameter *upgrades*
  '((hen "A HEN" 60 "She'll want a scoop" "of feed every day.") (big-can "BIG CAN" 180 "Waters three in a" "row.") (big-hoe "WIDE HOE" 150 "Turns three in a" "row.")
    (cart "GOLF CART" 400 "The only traffic on" "the island is you.") (bulkhead "BULKHEAD" 350 "Keeps high water" "off the field.") (big-oven "SECOND OVEN" 500 "Everything you bake" "makes one more.")))
(defdata upgrade-names (array u8 6 16) (loop for u in *upgrades* append (padded (second u) 16)))
(defdata upgrade-price u16 (mapcar #'third *upgrades*))
(defdata upgrade-words (array u8 6 42) (loop for u in *upgrades* append (append (padded (fourth u) 21) (padded (fifth u) 21))))

;;; ---- those one can be friends with ---------------------------------------------------------------------------------------------------------------------------
;;; Number 0 is whichever of Tamsin and Tim one isn't.  Then: what they like best.

(defparameter *friends*
  '((partner cake) (kid-1 corn) (kid-2 egg) (kid-3 boot) (loveday berry) (elwood sweetpie) (evans berrypie) (tull cornpudding) (wick rockfish) (nell tomatopie) (jesse fritters) (marsh chowder)))
(defun friend (name) (or (position name *friends* :key #'car :test #'same) (error "~S is no friend" name)))
(defdata favorite u8 (mapcar (lambda (f) (item (second f))) *friends*))
(defconst +friends+ (length *friends*))

;;; ---- the eight layers -----------------------------------------------------------------------------------------------------------------------------------------
;;; Eight things that make a year; how much of each is enough.

(defparameter *layers* '(("GROW" 150) ("CRABS" 120) ("KINDS OF FISH" 6) ("KINDS BAKED" 10) ("$100 EARNED" 100) ("FRIENDS" 6) ("THE TRIPLETS" 3) ("A PEACH TREE" 10)))
(defdata layer-names (array u8 8 16) (loop for l in *layers* append (padded (first l) 16)))
(defdata layer-goal u8 (mapcar #'second *layers*) :near t)

;;; ---- the days --------------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *flag-names*
  ;; set and asked in story.lisp by name
  '(am-tamsin am-tim met-loveday met-elwood met-wick met-tull met-marsh met-evans met-nell met-jesse has-pots knows-tide knows-peach has-shoot planted
    school sunday quiet boat-in dry wet-day blessing birthday feast homecoming storm-day storm-warned snow-day fishes last-day after-year
    hen big-can big-hoe cart bulkhead big-oven told-help-1 told-help-2 told-help-3 told-boot saw-graves blooming talked-stay ate-pie visitors ending-seen woke-late cooked evening
    winter-now low-water))
(defun flag (name) (or (position name *flag-names* :test #'same) (error "There is no flag ~S" name)))
(defgbmacro flag-is (name) (flag name))
(defgbmacro flagged (name) `(/= (aref flags ,(flag name)) 0))
(defgbmacro set-flag (name value) `(setf (aref flags ,(flag name)) ,value))
(defconst +flags+ 64)
;; days of the year that have a name: season (0 to 3), day, flag
(defparameter *feasts* '((0 10 blessing) (1 4 birthday) (1 11 feast) (2 7 homecoming) (2 11 storm-warned) (2 12 storm-day) (3 1 snow-day) (3 10 fishes) (3 14 last-day)))
(defdata feast-data (array u8 9 2) (loop for (s d f) in *feasts* append (list (+ (* s 14) d -1) (flag f))) :near t)
(defdata feast-names (array u8 9 20)
  (flat (mapcar (lambda (w) (padded w 20)) '("BLESSING THE FLEET" "TAMSIN'S BIRTHDAY" "CRAB FEAST" "HOMECOMING" "THE TIDE IS WRONG" "NOR'EASTER" "FIRST SNOW" "SEVEN FISHES" "THE VOTE"))))

;; small things, 8 by 16 pixels each, in the colors of what the player wears: 1 top, 2 below, 3 white
(defparameter *shapes*
  '((rain "...3...." "...3...." "..3....." "..2....." "..2....." ".2......") (snow "........" "..3....." ".333...." "..3.....")
    (bobber "...3...." "...3...." "..111..." ".11111.." ".33333.." "..333...") (bang "..333..." "..333..." "..333..." "..333..." "...3...." "........" "...3...." "...3....")
    (heart "........" ".11.11.." "1111111." "1111111." ".11111.." "..111..." "...1....") (drops "...2...." "2..2..2." ".2...2.." "........" "..2.2..." "2.....2." "...2....")
    (hoe ".333333." "3....33." ".....33." "....22.." "....22.." "...22..." "...22..." "..22....") (puff "..333..." ".33333.." "33.33333" "3333333." ".33.33.." "..333...")
    (note "...3333." "...3..3." "...3..3." "...3..3." ".333.33." "3333.33." ".33....." "........") (dots "........" "........" "........" ".33.33.3")))
(asset 'shapes (loop for (nil . rows) in *shapes*
                     append (loop for y below 16 for row = (or (nth y rows) "........")
                                  append (let ((low 0) (high 0)) (loop for ch across row do (let ((n (or (digit-char-p ch) 0))) (setq low (+ low low (logand n 1)) high (+ high high (ash n -1))))) (list low high)))))
