;;;; engine.lisp -- what is saved, copying, words, pictures, lists to choose from, and the hand.

(in-package :gb-user)

(let ((packed (pack-vaults)))
  (loop for bytes in (first packed) for i from 0 do (gb::%define-data (intern (format nil "VAULT-~D" i) :keyword) :u8 bytes))
  (defparameter *asset-places* (second packed)))
(defdata asset-vault u8 (mapcar #'first *asset-places*))
(defdata asset-offset u16 (mapcar #'second *asset-places*))

(defun as-lisp (form)
  "FORM with the symbols of this package, whatever package the game is compiled from."
  (cond ((consp form) (cons (as-lisp (car form)) (as-lisp (cdr form)))) ((and form (symbolp form)) (intern (symbol-name form) :gb-user)) (t form)))
(defgbmacro known-as (form) "A number that Lisp works out while the game is built." (eval (as-lisp form)))
(defgbmacro the-scene (name) (scene-number (as-lisp name)))

;;; ---- what is saved ------------------------------------------------------------------------------------------------------------------------------

(defsave flags (array u8 100)) (defsave visited (array u8 16))
(defsave place u8) (defsave minutes u8) (defsave begun u8)
(defsave album (array u8 14))                   ; endings that have been seen; a new game leaves them
(defgbmacro flag-p (n) `(/= (aref flags ,n) 0))

;;; ---- tables --------------------------------------------------------------------------------------------------------------------------------------

(defdata script-bytes u8 (reverse *script*))
(defdata thing-data u8 *thing-bytes*)
(defdata thing-names (array u8 #.(length *all-things*) 19) (loop for (name) in *all-things* append (padded name 19)))
(defdata answer-names (array u8 #.(length *answers*) 18) (loop for a in *answers* append (padded a 18)))
(defdata place-titles (array u8 #.(length *places*) 14) (loop for p in *places* append (padded (second p) 14)))
(defdata place-song u8 (loop for p in *places* collect (song (third p))))
(defdata place-first u8 (running (mapcar #'fifth *places*)))
(defdata place-count u8 (mapcar (lambda (p) (length (fifth p))) *places*))
(defdata place-scene u8 (mapcar (lambda (p) (scene-number (first p))) *places*))
(defdata place-flags (array u8 #.(length *places*) 3)
  (loop for p in *places* append (let ((fs (second (find (first p) *scenes* :key #'car :test #'same)))) (append (mapcar #'flag fs) (loop repeat (- 3 (length fs)) collect 255)))))
(defdata place-intro (array u8 #.(length *places*) 3) *place-intros*)
(defdata default-words (array u8 33 3) *default-bytes*)
(defdata hint-data (array u8 #.(length *hints*) 4) *hint-bytes*)
(defdata ending-names (array u8 #.(length *endings*) 19) (loop for e in *endings* append (padded (second e) 19)))
(defdata ending-half u8 (loop for e in *endings* collect (if (find (named 'c (first e)) *scenes* :key #'car :test #'same) (scene-number (named 'c (first e))) 255)))
(defdata ending-scene u8 (loop for e in *endings* collect (scene-number (named 'e (first e)))))
(defdata ending-words (array u8 #.(length *endings*) 4 3) *ending-texts*)
(defun three-lines (text) (let ((lines (wrapped text 19))) (when (> (length lines) 3) (error "~S needs ~D lines" text (length lines))) (loop for i below 3 append (padded (or (nth i lines) "") 19))))
(defdata carry-names (array u8 #.(+ (length *items*) (length *spells*)) 14) (loop for (nil n) in (append *items* *spells*) append (padded n 14)))
(defdata carry-words u8 (loop for (nil nil w) in (append *items* *spells*) append (three-lines w)))
(defconst +items+ #.(length *items*))
(defconst +endings+ #.(length *endings*))

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; The picture has the second bank of video memory to itself: cell number N of the picture shows tile N.  The first bank has the letters, twice,
;;; since the background looks for them in another place than the sprites do, and these.

(defpalette default "#201838" "#6048A0" "#F0B048" "#F8F0D8")
(defpalette glove (:only sprites) "#000000" "#181028" "#F8D0A8" "#F8F8F8")
(defpalette spark (:only sprites) "#000000" "#F8F8F8" "#F8D860" "#F080C0")
(deftiles pointer "........" ".+......" ".+++...." ".+++++.." ".+++...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule-tile "........" "........" "........" "--------" "........" "........" "........" "........")
(deftiles star-tile "...+...." "...+...." "..+#+..." "++###++." "..+#+..." "...+...." "...+...." "........")
(deftiles hand (:palette glove)                 ; the finger tip is at 2, 1
  ".---............" "-###-..........." "-+##-..........." ".-+##-.........." "..-+##---......." "...-+##+#--....." "...-+##+##+-...." "..--+####+##-..."
  ".-##+#######-..." ".-+#########-..." "..-+########-..." "...-+#######-..." "....-++####-...." ".....------....." "................" "................")
(deftiles spark-tile (:palette spark) "...-...." "...-...." "..-+-..." "--+#+--." "..-+-..." "...-...." "...-...." "........"
                                      "........" "...#...." "..#+#..." ".#+-+#.." "..#+#..." "...#...." "........" "........")

;;; ---- copying -------------------------------------------------------------------------------------------------------------------------------------

(defgbmacro copy-from (table offset to n)
  "Copy N bytes of a table, wherever it is, from OFFSET on."
  (if (gb::%far-p (gb::%need-object table))
      (list :%far-copy (list :%bank-of table) (list :+ (list :%address table) offset) to n)
      (list :%near-copy (list :+ (list :%address table) offset) to n)))
(defparameter *vaults* (1+ (reduce #'max (mapcar #'first *asset-places*))))
(defgbmacro from-vault ()
  `(case (aref asset-vault a)
     ,@(loop for i below *vaults* collect `(,(if (= i (1- *vaults*)) t i) (copy-from ,(intern (format nil "VAULT-~D" i) :keyword) from to n)))))
(defroutine fetch ((a u8) (offset u16) (to u16) (n u16))
  "N bytes of the asset A."
  (let ((from (+ (aref asset-offset a) offset))) (from-vault)))

(defram space (array u8 1040)) (defram buffer u16) ; 1024 bytes from a multiple of 16 on
(defroutine next-frame () (setf %new-frame 0) (wait-frame))
(defroutine frames ((n u8)) (dotimes (i n) (next-frame)))
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 149)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine fade-out () (when (/= %brightness 0) (dotimes (i 4) (set-brightness (- 3 i)) (frames 2))))
(defroutine fade-in () (when (/= %brightness 4) (dotimes (i 4) (set-brightness (+ i 1)) (frames 2))))
(defroutine white-out () (dotimes (i 4) (set-brightness (+ i 5)) (frames 2)))
(defroutine white-in () (dotimes (i 4) (set-brightness (- 7 i)) (frames 3)))

(defram shown u8)                               ; the asset of the picture on the screen
(defroutine show-scene ((a u8) (colors bool))
  "Without COLORS only the cells, for another version of the same picture."
  (setf shown a)
  (when colors (fetch a 0 (+ (:%address palette-data) 8) 56) (show-palettes))
  (dotimes (i 4)
    (fetch a (+ 296 (* (u16 i) 1024)) buffer (if (= i 3) 768 1024))
    (send buffer (case i (0 #x9000) (1 #x9400) (2 #x8800) (t #x8C00)) (if (= i 3) 48 64) 1))
  (dotimes (y 12) (fetch a (+ 56 (* (u16 y) 20)) (+ buffer (* (u16 y) 32)) 20))
  (send buffer #x9800 24 1))
(defroutine number-cells ()
  (dotimes (y 12) (dotimes (x 20) (poke (+ buffer (* (u16 y) 32) x) (+ (* y 20) x))))
  (send buffer #x9800 24 0))

;;; ---- the window: words in the lower six rows, or a whole page -------------------------------------------------------------------------------------

(defroutine window-to ((y u8)) (next-frame) (setf rwx 7 rwy y))
(defram pen-at u16)                             ; where in video memory the next letter goes
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:%set-cell pen-at c 0) (incf pen-at))
(defroutine put-blank ((n u8)) (dotimes (i n) (put 32)))
(defroutine blank-rows ((from u8) (to u8)) (while (< from to) (at-window 0 from) (put-blank 20) (incf from)))
(defroutine put-name ((from u16) (bank u8) (n u8))
  "Letters up to a zero, at most N."
  (dotimes (i n) (let ((c (:%far-peek bank from))) (when (= c 0) (return)) (put c)) (incf from)))
(defgbmacro put-row (table i n)
  "Row I of a table of letters."
  (let ((from `(+ (:%address ,table) (* (u16 ,i) ,n)))) `(put-name ,from ,(if (gb::%far-p (gb::%need-object table)) `(:%bank-of ,table) 1) ,n)))
(defroutine put-two ((n u8)) (put (+ 48 (truncate n 10))) (put (+ 48 (rem n 10))))
(defroutine rule ((y u8)) (at-window 0 y) (dotimes (i 20) (put rule-tile)))

;; Words of the game itself, in one table: (message NAME)
(defparameter *messages*
  '((continue "CONTINUE") (new "NEW GAME") (endings "ENDINGS") (m-hint "ASK THE CAT") (m-bag "BAG") (m-endings "ENDINGS") (m-title "TITLE") (m-back "GO ON")
    (v-look "LOOK") (v-take "TAKE") (v-open "OPEN") (v-use "USE") (v-talk "TALK") (v-hit "HIT") (v-cast "CAST") (v-go "GO")
    (d-look "LOOK AT") (d-take "TAKE") (d-open "OPEN") (d-use "USE") (d-talk "TALK TO") (d-hit "HIT") (d-cast "CAST") (d-go "GO TO")
    (on "ON") (nothing "nothing") (use-what "USE WHAT?") (cast-what "CAST WHAT?") (in-bag "IN YOUR BAG") (again "TRY AGAIN") (title "TITLE") (found "ENDINGS SEEN") (of "OF") (unseen "?????") (menu "A MOMENT'S PEACE") (saved "Every room is saved") (saved-2 "as you walk in.") (b-back "B: BACK") (press "PRESS A")))
(loop for (nil text) in *messages* do (when (> (length text) 20) (error "~S is too long" text)))
(defdata message-words (array u8 #.(length *messages*) 20) (loop for (nil text) in *messages* append (padded text 20)))
(defgbmacro message (name) (or (position name *messages* :key #'car :test #'same) (error "There is no message ~S" name)))
(defroutine say ((n u8)) (put-row message-words n 20))

(defram text-buffer (array u8 500))
(defroutine wait-a ()
  "With a sign that there is more."
  (let ((n u8 0)) (loop (next-frame) (when (= (logand n 31) 0) (at-window 19 5) (put (if (logtest n 32) 32 more-tile))) (incf n) (when (pressed a b) (return))))
  (at-window 19 5) (put 32) (beep-move))
(defroutine write-words ((part u8) (offset u16) (stay bool))
  "Letter by letter, page by page.  A or B hurries.  With STAY, there is one page and nobody has to press anything."
  (fetch (+ (known-as *first-words*) part) offset (:%address text-buffer) 500)
  (let ((i u16 0) (x u8 0) (y u8 0) (quick stay))
    (blank-rows 0 6) (at-window 0 0)
    (loop
      (let ((c (aref text-buffer i)))
        (incf i)
        (case c
          (0 (return))
          (10 (incf y) (at-window x y))
          (12 (wait-a) (setf y 0 quick nil) (blank-rows 0 6) (at-window x 0))
          (t (put c) (when (and (not quick) (logtest i 1)) (next-frame) (when (pressed a b) (setf quick t))))))))
  (unless stay (wait-a)))
(defgbmacro tell-row (table i) `(write-words (aref ,table ,i 0) (+ (aref ,table ,i 1) (ash (u16 (aref ,table ,i 2)) 8)) nil))
(defgbmacro tell-place (form) (let ((p (eval (as-lisp form)))) `(write-words ,(first p) ,(+ (second p) (* 256 (third p))) nil)))

;;; ---- lists -------------------------------------------------------------------------------------------------------------------------------------------

(defram shelf (array u8 20)) (defram on-shelf u8) (defram line-at u8) (defram top-line u8)
(defram list-of u8)                             ; what the list is of: 0 things carried or spells, 1 endings, 2 messages, 3 answers
(defroutine list-line ((i u8))
  (let ((n (aref shelf i)))
    (case list-of
      (0 (put-row carry-names n 14))
      (1 (if (/= (aref album n) 0) (put-row ending-names n 19) (say (message unseen))))
      (2 (say n))
      (t (put-row answer-names n 18)))))
(defroutine describe ()
  (when (= list-of 0)
    (dotimes (k 3) (at-window 0 (+ k 14)) (put-blank 20) (at-window 0 (+ k 14)) (put-name (+ (:%address carry-words) (* (u16 (aref shelf line-at)) 57) (* k 19)) (:%bank-of carry-words) 19))))
(defroutine choose ((rows u8) (y u8)) (:returns u8)
  "One of the lines of the shelf, ROWS of which are shown from row Y on; 255 for none.  It begins at LINE-AT."
  (let ((new t) (all t) (answer u8 255) (n on-shelf))
    (setf top-line 0)
    (when (>= line-at n) (setf line-at 0))
    (loop
      (when new
        (let ((old top-line))
          (when (< line-at top-line) (setf top-line line-at))
          (when (>= line-at (+ top-line rows)) (setf top-line (+ (- line-at rows) 1)))
          (when (or all (/= old top-line))
            (dotimes (r rows) (at-window 0 (+ y r)) (put-blank 20) (when (< (+ top-line r) n) (at-window 1 (+ y r)) (list-line (+ top-line r)))))
          (setf all nil)
          (dotimes (r rows) (at-window 0 (+ y r)) (put (if (= r (- line-at top-line)) pointer 32)))
          (describe))
        (setf new nil))
      (next-frame) (random-byte)
      (when (pressed up) (setf line-at (- (if (= line-at 0) n line-at) 1) new t))
      (when (pressed down) (incf line-at) (when (= line-at n) (setf line-at 0)) (setf new t))
      (when new (beep-move))
      (when (pressed a) (setf answer line-at) (return))
      (when (pressed b start) (return)))
    (if (= answer 255) (beep-off) (beep-on))
    answer))
(defroutine open-page ((headline u8)) (hide-sprites) (blank-rows 0 18) (at-window 1 0) (say headline) (rule 1) (window-to 0))
(defroutine shelf-messages ((from u8) (n u8)) (setf list-of 2 on-shelf n line-at 0) (dotimes (i n) (setf (aref shelf i) (+ from i))))

;;; ---- sparks ------------------------------------------------------------------------------------------------------------------------------------------

(defram hand-x u8) (defram hand-y u8)
(defdata ring-x i8 (loop for i below 64 collect (round (* 30 (cos (* i (/ 6.2832 64)))))) :near t)
(defdata ring-y i8 (loop for i below 64 collect (round (* 30 (sin (* i (/ 6.2832 64)))))) :near t)
(defroutine sparks-at ((x u8) (y u8) (turn u8) (size u8))
  "Twelve of them in a ring; SIZE is 0 to 3, for a quarter of 30 to all of it."
  (dotimes (i 12)
    (let* ((k (logand (+ turn (* i 5)) 63)) (dx (i16 (aref ring-x k))) (dy (i16 (aref ring-y k))) (sx (i16 (u16 x))) (sy (i16 (u16 y))))
      (when (< size 2) (setf dx (ash dx -1) dy (ash dy -1))) (when (= size 0) (setf dx (ash dx -1) dy (ash dy -1)))
      (when (and (= size 3) (logtest i 1)) (incf dx (ash dx -1)) (incf dy (ash dy -1)))
      (incf sx dx) (incf sy dy)
      (if (and (> sx 0) (< sx 152) (> sy 0) (< sy 88)) (put-sprite (+ i 8) (u8 sx) (u8 sy) (+ spark-tile (logand (+ i (ash turn -2)) 1)) 0) (hide-sprite (+ i 8))))))
(defroutine sparkle ()
  (dotimes (i 48)
    (when (= (logand i 7) 0) (tone (+ 20 (ash i -2)) 2))
    (sparks-at (max 4 (min 150 hand-x)) (max 4 hand-y) (* i 2) (ash i -4)) (next-frame))
  (hide-sprites))
(defroutine flash () (noise #x57 5) (white-out) (white-in))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 7)))
