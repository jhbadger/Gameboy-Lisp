;;;; odds.lisp -- what everything pays, and what it pays back in the long run.  All of it is worked out exactly, as fractions, while the game is
;;;; built, and the build stops if anything in the casino gives the guests an advantage, or takes more from them than it says in *PROMISES*.

(in-package :gb-user)

(defun choose-of (n k) (let ((r 1)) (dotimes (i k r) (setq r (/ (* r (- n i)) (1+ i))))))

;;; ---- the one-armed bandits ------------------------------------------------------------------------------------------------------------------------
;;; Three reels, one line.  For each symbol: how often it is on each reel, and what three of them pay for each coin.  The first symbol is the
;;; cherry, which also pays when there are one or two.  BARS pay for any mixture of them.  The reels are what they look like: no stop is likelier
;;; than another.

(defparameter *bandits*
  '((pie "CHERRY PIE" ((cherry (3 2 2) 10) (lemon (5 5 6) 5) (plum (4 6 4) 10) (bell (4 3 4) 18) (seven (2 3 3) 40) (star (1 2 2) 100) (pie (1 1 1) 1000)) :one 1 :two 4)
    (tanuki "LUCKY TANUKI" ((cherry (2 3 2) 10) (orange (5 5 5) 5) (leaf (5 4 5) 10) (coin (4 4 4) 18) (horseshoe (3 3 3) 30) (seven (2 2 2) 80) (tanuki (1 1 1) 800)) :one 1 :two 4)
    (bars "TRIPLE BAR" ((cherry (1 1 1) 20) (bar-1 (4 4 5) 5) (bar-2 (4 4 4) 10) (bar-3 (3 3 3) 25) (lemon (5 5 4) 5) (seven (2 2 2) 70) (button (1 1 1) 500)) :one 1 :two 5 :any 2 :bars (1 2 3))))
(defun bandit-pays (b x y z)
  "What symbols X, Y and Z pay for each coin."
  (destructuring-bind (symbols &key one two (any 0) bars) (cddr b)
    (cond ((and (= x y) (= y z)) (third (nth x symbols)))
          ((and (member x bars) (member y bars) (member z bars)) any)
          (t (nth (count 0 (list x y z)) (list 0 one two))))))
(defun bandit-return (b)
  (let ((symbols (third b)) (sum 0) (all 1))
    (dotimes (r 3) (setq all (* all (reduce #'+ (mapcar (lambda (s) (nth r (second s))) symbols)))))
    (dotimes (x (length symbols) (/ sum all))
      (dotimes (y (length symbols))
        (dotimes (z (length symbols))
          (incf sum (* (bandit-pays b x y z) (nth 0 (second (nth x symbols))) (nth 1 (second (nth y symbols))) (nth 2 (second (nth z symbols))))))))))

(defparameter *shuffle* 7)
(defun shuffled (n) (setq *shuffle* (mod (+ (* *shuffle* 1103) 12289) 65521)) (mod (floor *shuffle* 7) n))
(defun make-strip (counts apart)
  "A reel with symbol I on it (NTH I COUNTS) times; the same one is never twice in a row, and those of the list APART are at least three stops apart."
  (let ((all (loop for c in counts for i from 0 append (loop repeat c collect i))) (n (reduce #'+ counts)))
    (loop repeat 3000
          do (let ((rest (copy-list all)) (strip nil))
               (loop while rest do (let ((s (nth (shuffled (length rest)) rest))) (push s strip) (setq rest (remove s rest :count 1))))
               (let ((v (coerce strip 'vector)))
                 (when (dotimes (i n t)
                         (when (or (= (aref v i) (aref v (mod (1+ i) n)))
                                   (and (member (aref v i) apart) (or (member (aref v (mod (1+ i) n)) apart) (member (aref v (mod (+ 2 i) n)) apart))))
                           (return nil)))
                   (return-from make-strip strip))))
             finally (error "No strip for ~S" counts))))

;;; ---- the machines with many lines --------------------------------------------------------------------------------------------------------------------
;;; Five reels, of which three rows show.  Symbol 0 is wild and stands for all the ordinary ones; it is never on the first reel.  Symbol 1 is the
;;; scatter: three or more anywhere pay for the whole bet and bring free games, in which everything pays more.  Symbol 2 is the bonus, or nothing.
;;; The others pay for each coin on a line, from the left, by how many there are: 2, 3, 4, 5.

(defparameter *videos*
  '((salad "FRUIT SALAD" 9
     ((basket (0 1 1 1 1)) (bowl (1 1 1 1 1)) (nothing (0 0 0 0 0))
      (cherry (5 4 4 4 4) 3 10 30 100) (lemon (5 5 5 5 5) 0 10 25 80) (orange (5 4 5 5 4) 0 12 35 100) (plum (4 5 4 4 5) 0 15 40 150)
      (grapes (3 3 4 3 4) 0 20 60 200) (melon (3 3 2 3 2) 0 30 120 400) (bell (2 2 2 2 2) 0 60 250 1000) (seven (1 1 1 1 1) 0 200 1000 5000))
     :scatter (2 10 50) :games 8 :times 2)
    (capsules "OLD PON'S CAPSULES" 20
     ((leaf (0 1 1 1 1)) (hat (1 1 1 1 1)) (capsule (2 1 2 1 2))
      (button (5 5 5 5 5) 0 10 25 75) (thread (5 4 5 4 5) 0 12 30 100) (shoe (4 5 4 5 4) 0 15 40 120) (bow (3 3 3 3 3) 0 20 60 200)
      (mika (3 2 3 3 2) 0 30 100 300) (ren (2 3 2 2 3) 0 35 125 500) (aya (2 2 2 2 2) 0 50 200 750) (kana (2 1 1 1 1) 5 80 400 3000))
     :scatter (2 8 40) :games 7 :times 2 :prizes (1 2 2 3 3 4 5 12))
    (starfall "STARFALL ONLINE" 20
     ((star (0 1 1 1 1)) (comet (1 1 1 1 1)) (nothing (0 0 0 0 0))
      (potion (6 5 6 5 6) 0 5 15 50) (boot (5 6 5 6 5) 0 6 20 60) (shield (4 4 4 4 4) 0 10 30 120) (sword (4 3 4 3 4) 0 12 50 200)
      (ring (3 3 3 3 3) 0 20 75 300) (moon (2 2 2 2 2) 0 40 150 800) (crown (2 2 1 1 2) 4 50 300 1500) (dragon (1 1 1 1 1) 10 150 1000 5000))
     :scatter (3 15 100) :games 10 :times 3)))
(defparameter *lines*                           ; the row on each reel
  '((1 1 1 1 1) (0 0 0 0 0) (2 2 2 2 2) (0 1 2 1 0) (2 1 0 1 2) (0 0 1 2 2) (2 2 1 0 0) (1 0 0 0 1) (1 2 2 2 1)
    (1 0 1 2 1) (1 2 1 0 1) (0 1 1 1 0) (2 1 1 1 2) (0 1 0 1 0) (2 1 2 1 2) (1 1 0 1 1) (1 1 2 1 1) (0 0 2 0 0) (2 2 0 2 2) (0 2 2 2 0)))
(unless (= 20 (length (remove-duplicates *lines* :test #'equal))) (error "Two lines are the same"))
(defun reel-size (v r) (reduce #'+ (mapcar (lambda (s) (nth r (second s))) (fourth v))))
(defun anywhere (v symbol)
  "How likely 0 to 5 of SYMBOL are to be on view, if no reel can show two."
  (let ((d (list 1)))
    (dotimes (r 5 d)
      (let ((p (/ (* 3 (nth r (second (nth symbol (fourth v))))) (reel-size v r))))
        (setq d (loop for i from 0 to (length d) collect (+ (if (< i (length d)) (* (nth i d) (- 1 p)) 0) (if (> i 0) (* (nth (1- i) d) p) 0))))))))
(defun lines-return (v)
  (let ((symbols (fourth v)))
    (loop for (nil counts . pays) in (nthcdr 3 symbols)
          sum (loop for k from 2 to 5 for pay in pays
                    sum (* pay (let ((q 1))
                                 (dotimes (r 5 q)
                                   (let ((p (/ (+ (nth r counts) (nth r (second (first symbols)))) (reel-size v r)))) (cond ((< r k) (setq q (* q p))) ((= r k) (setq q (* q (- 1 p)))))))))))))
(defun video-return (v)
  "All of it: lines, scatters, prizes, and free games, which can bring more free games.  Second value: one spin in how many brings free games."
  (destructuring-bind (&key scatter games times prizes) (nthcdr 4 v)
    (let* ((d (anywhere v 1)) (again (+ (nth 3 d) (nth 4 d) (nth 5 d))) (usual (+ (lines-return v) (loop for p in scatter for k from 3 sum (* p (nth k d)))))
           (extra (if prizes (* (/ (reduce #'+ prizes) (length prizes)) (reduce #'+ (nthcdr 3 (anywhere v 2)))) 0)))
      (values (+ usual extra (* again games (/ (+ (* times usual) extra) (- 1 (* again games))))) (/ 1 again)))))

;;; ---- video poker ----------------------------------------------------------------------------------------------------------------------------------------
;;; For each hand its name and what it pays for one.  What comes back depends on what one holds; these are the figures for somebody who never makes
;;; a mistake, from trying all 2,598,960 hands with all 32 ways to hold them, which takes too long for every build.

(defparameter *pokers*
  '((jacks "JACKS OR BETTER" (("ROYAL FLUSH" 800) ("STRAIGHT FLUSH" 50) ("FOUR OF A KIND" 25) ("FULL HOUSE" 8) ("FLUSH" 5) ("STRAIGHT" 4) ("THREE OF A KIND" 3) ("TWO PAIR" 2) ("JACKS OR BETTER" 1)) 0.97298)
    (deuces "DEUCES WILD" (("NATURAL ROYAL" 800) ("FOUR DEUCES" 200) ("WILD ROYAL" 20) ("FIVE OF A KIND" 12) ("STRAIGHT FLUSH" 10) ("FOUR OF A KIND" 4) ("FULL HOUSE" 4) ("FLUSH" 3) ("STRAIGHT" 2) ("THREE OF A KIND" 1)) 0.97579)))

;;; ---- the tables ------------------------------------------------------------------------------------------------------------------------------------------

(defun two-dice (test) (let ((n 0)) (loop for a from 1 to 6 do (loop for b from 1 to 6 do (when (funcall test a b) (incf n)))) (/ n 36)))
(defun rolls (&rest sums) (two-dice (lambda (a b) (member (+ a b) sums))))
(defun edge (chance pays) "What the house keeps of a bet that wins with CHANCE and pays PAYS to one." (- 1 (* chance (1+ pays))))
(defun pass-chance () (+ (rolls 7 11) (loop for p in '(4 5 6 8 9 10) sum (* (rolls p) (/ (rolls p) (+ (rolls p) (rolls 7)))))))
(defun dont-return () "Don't pass: twelve is nobody's." (let* ((twelve (rolls 12)) (lose (pass-chance)) (win (- 1 lose twelve))) (- win lose)))
(defparameter *wheel-money*                     ; the money wheel: name, how many of the 54 places, pays, color
  '(("1 TO 1" 24 1 #xF0C840) ("2 TO 1" 15 2 #x50A8E8) ("5 TO 1" 7 5 #xD03048) ("10 TO 1" 4 10 #x58B060) ("20 TO 1" 2 20 #x9058C0) ("LUCKY CAT" 1 40 #xF8F8F8) ("BIG SUN" 1 40 #xF08030)))
(unless (= 54 (reduce #'+ (mapcar #'second *wheel-money*))) (error "The wheel has 54 places"))

(defparameter *promises*                        ; name, what the house keeps, and the least and most it may be
  (append
   (loop for b in *bandits* collect (list (second b) (- 1 (bandit-return b)) 0.08 0.15))
   (loop for v in *videos* collect (list (second v) (- 1 (video-return v)) 0.07 0.13))
   (loop for p in *pokers* collect (list (second p) (- 1 (fourth p)) 0.02 0.05))
   (list (list "ROULETTE, ANY BET" (edge (/ 1 37) 35) 0.027 0.0271)
         (list "CRAPS, PASS" (edge (pass-chance) 1) 0.014 0.0142)
         (list "CRAPS, DON'T PASS" (- (dont-return)) 0.0136 0.0137)
         (list "CRAPS, FIELD" (- 1 (+ (* 2 (rolls 3 4 9 10 11)) (* 3 (rolls 2)) (* 4 (rolls 12)))) 0.027 0.028)
         (list "CRAPS, PLACE 6 OR 8" (edge (/ (rolls 6) (+ (rolls 6) (rolls 7))) 7/6) 0.015 0.016)
         (list "CRAPS, PLACE 5 OR 9" (edge (/ (rolls 5) (+ (rolls 5) (rolls 7))) 7/5) 0.04 0.041)
         (list "CRAPS, PLACE 4 OR 10" (edge (/ (rolls 4) (+ (rolls 4) (rolls 7))) 9/5) 0.066 0.067)
         (list "CRAPS, ANY SEVEN" (edge (rolls 7) 4) 0.16 0.17)
         (list "CRAPS, ANY CRAPS" (edge (rolls 2 3 12) 7) 0.11 0.12)
         (list "CRAPS, HARD 4 OR 10" (edge (/ 1 (+ 3 6)) 7) 0.11 0.12)
         (list "CRAPS, HARD 6 OR 8" (edge (/ 1 (+ 5 6)) 9) 0.09 0.092)
         (list "CHO-HAN" (edge 1/2 95/100) 0.025 0.025))
   (loop for (name n pays) in *wheel-money* collect (list (concatenate 'string "WHEEL, " name) (edge (/ n 54) pays) 0.1 0.25))))
(format t "~&What the house keeps, in percent:~%")
(loop for (name keeps least most) in *promises*
      do (format t "  ~A ~,2F~%" name (* 100 (float keeps)))
         (unless (<= (- least 1/10000) keeps (+ most 1/10000)) (error "~A keeps ~,4F, and should keep ~A to ~A" name (float keeps) least most)))
