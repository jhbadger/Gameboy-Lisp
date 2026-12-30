;;;; engine.lisp -- what is saved, chance, money, copying, words, faces, the pictures of tables, and lists to choose from.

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
(defgbmacro the-asset (name) (asset-number (eval (as-lisp name))))
(defgbmacro talk (name) (talk-number (eval (as-lisp name))))
(defgbmacro bit-of (name) (bit-tile (eval (as-lisp name))))

;;; ---- what is saved ------------------------------------------------------------------------------------------------------------------------------
;;; Sums of money can be larger than 65,535, so each is in two parts: how many times 10,000 yen, and the rest.

(defconst +money+ 0) (defconst +win+ 1)         ; what the guest has; what the present game pays
(defconst +spent+ 2) (defconst +won+ 3)         ; everything that has ever been bet, and won
(defconst +best+ 4) (defconst +came-with+ 5) (defconst +scratch+ 6)
(defsave sum-hi (array u16 9)) (defsave sum-lo (array u16 9)) ; 7 is for anything, 8 what free games have brought
(defsave greeting u8)
(defsave look (array u8 6))                     ; body, skin, cut, hair, outfit, color of it
(defsave area u8) (defsave px u8) (defsave py u8) (defsave way u8)
(defsave evenings u16) (defsave paydays u16) (defsave rounds u16) ; and how often something has been played
(defsave step-of-bet u8) (defsave coins u8) (defsave lines-of-bet u8) (defsave coin-step u8)

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; The background takes its tiles 0 to 127 from the third part of video memory and the sprites from the first, so each has 128 of its own; 128 to
;;; 255 are for both.
;;; Walking.  Bank 0: sprites 0 to 71 the guest; letters 32 to 126; 128 on what is below.  Bank 1: sprites 0 to 111 seven others; the cells of the
;;; room from 0 on, a face 216 to 240.  Palettes of sprites: 0 and 1 the guest, 2 to 7 the others.
;;; At a table.  Bank 1: sprites 0 to 127 the hand, dice and chips; the picture and its parts from 0 on.

(defpalette default "#F8F4E8" "#F0B848" "#C03050" "#201830")
(deftiles yen-tile "........" "##..##.." "##..##.." ".####..." "######.." "..##...." "######.." "..##....") ; must be 128
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule-tile "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles tick-tile "........" "......##" ".....##." "#...##.." "##.##..." ".###...." "..#....." "........")
(unless (= 128 (game-constant 'yen-tile)) (error "The yen sign has another number"))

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

;;; ---- chance --------------------------------------------------------------------------------------------------------------------------------------------
;;; The Tool Kit's RANDOM-BELOW is good enough for monsters, but not for a roulette wheel: 37 doesn't go into 256.  This generator has 32 bits, the
;;; moment at which buttons are pressed is stirred in, and ROLL throws away the bytes that would favor some numbers.

(defram chance-x u8) (defram chance-a u8) (defram chance-b u8) (defram chance-c u8)
(defroutine chance-byte () (:returns u8) (:near)
  (incf chance-x)
  (setf chance-a (logxor (logxor chance-a chance-c) chance-x))
  (incf chance-b chance-a)
  (setf chance-c (logxor (+ chance-c (ash chance-b -1)) chance-a))
  chance-c)
(defroutine stir () (:near) (setf chance-a (logxor chance-a rdiv)) (chance-byte))
(defroutine roll ((n u8)) (:returns u8) (:near)
  "0 to N - 1, all equally likely."
  (let ((mask u8 1) (r u8 0))
    (while (< mask (- n 1)) (setf mask (+ mask mask 1)))
    (loop (setf r (logand (chance-byte) mask)) (when (< r n) (return)))
    r))

;;; ---- money ------------------------------------------------------------------------------------------------------------------------------------------------

(defroutine add-to ((k u8) (n u16)) (:near)
  "N yen, at most 50,000, to the sum K."
  (let ((lo (aref sum-lo k)) (hi (aref sum-hi k)))
    (while (>= n 10000) (decf n 10000) (incf hi))
    (incf lo n) (when (>= lo 10000) (decf lo 10000) (incf hi))
    (setf (aref sum-lo k) lo (aref sum-hi k) (min hi 9999))))
(defroutine take-from ((k u8) (n u16))
  "It must be there."
  (while (>= n 10000) (decf n 10000) (decf (aref sum-hi k)))
  (when (< (aref sum-lo k) n) (incf (aref sum-lo k) 10000) (decf (aref sum-hi k)))
  (decf (aref sum-lo k) n))
(defroutine set-sum ((k u8) (n u16)) (setf (aref sum-hi k) 0 (aref sum-lo k) 0) (add-to k n))
(defroutine add-sum ((k u8) (from u8)) (incf (aref sum-hi k) (aref sum-hi from)) (add-to k (aref sum-lo from)))
(defroutine copy-sum ((k u8) (from u8)) (setf (aref sum-hi k) (aref sum-hi from) (aref sum-lo k) (aref sum-lo from)))
(defroutine at-least ((k u8) (j u8)) (:returns bool)
  "Is the sum K as large as J?"
  (or (> (aref sum-hi k) (aref sum-hi j)) (and (= (aref sum-hi k) (aref sum-hi j)) (>= (aref sum-lo k) (aref sum-lo j)))))
(defroutine subtract-sum ((k u8) (from u8))
  "K must be the larger."
  (decf (aref sum-hi k) (aref sum-hi from)) (when (< (aref sum-lo k) (aref sum-lo from)) (incf (aref sum-lo k) 10000) (decf (aref sum-hi k))) (decf (aref sum-lo k) (aref sum-lo from)))
(defroutine can-pay ((n u16)) (:returns bool) (or (> (aref sum-hi +money+) (truncate n 10000)) (and (= (aref sum-hi +money+) (truncate n 10000)) (>= (aref sum-lo +money+) (rem n 10000)))))
(defroutine bet-money ((n u16)) (take-from +money+ n) (add-to +spent+ n))
(defroutine unbet-money ((n u16)) (add-to +money+ n) (take-from +spent+ n))
(defroutine no-win () (setf (aref sum-hi +win+) 0 (aref sum-lo +win+) 0))
(defroutine win-times ((n u16) (times u16)) (while (> times 0) (add-to +win+ n) (decf times)))
(defroutine settle ()
  "What has been won goes to the guest, and everything is saved, before anybody sees it."
  (incf rounds) (add-sum +money+ +win+) (add-sum +won+ +win+) (when (at-least +win+ +best+) (copy-sum +best+ +win+))
  (save-game))
(defroutine win-p () (:returns bool) (or (/= (aref sum-hi +win+) 0) (/= (aref sum-lo +win+) 0)))

;;; ---- frames ------------------------------------------------------------------------------------------------------------------------------------------------

(defram space (array u8 1040)) (defram buffer u16) ; 1024 bytes from a multiple of 16 on
(defroutine next-frame () (:near)
  "WAIT-FRAME, but always from the start of a frame: the interrupt of the window wakes WAIT-FRAME too, and then sprites would be drawn while they are copied."
  (setf %new-frame 0) (wait-frame) (when (/= pad-pressed 0) (stir))
  (setf caught (logior caught pad-pressed)))
(defram caught u8)                              ; buttons since the last TICK, which may take more than one frame
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 149)) (return)))
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine send-asset ((a u8) (offset u16) (to u16) (blocks u8) (bank u8))
  "The same from an asset."
  (while (> blocks 0)
    (let ((n (min blocks 64)))
      (fetch a offset buffer (* (u16 n) 16)) (send buffer to n bank)
      (incf offset 1024) (incf to 1024) (decf blocks n))))
(defroutine frames ((n u8)) (dotimes (i n) (next-frame)))
(defroutine fade-out () (when (/= %brightness 0) (dotimes (i 4) (set-brightness (- 3 i)) (frames 2))))
(defroutine fade-in () (when (/= %brightness 4) (dotimes (i 4) (set-brightness (+ i 1)) (frames 2))))
(defroutine put-color ((palette u8) (i u8) (low u8) (high u8))
  "Color I of a palette; those of sprites are numbered from 8."
  (let ((at (+ (* palette 8) (* i 2)))) (setf (aref palette-data at) low (aref palette-data (+ at 1)) high)))

;;; ---- the window: words in the lower rows, or a page; no sprites show from its first line on -----------------------------------------------------------

(defram face-on u8) (defram face-colors (array u8 16)) ; the palettes 6 and 7 below the line
(defcode below-the-line ()
  (ld a (mem rlcdc)) (and #xFD) (ld (mem rlcdc) a)
  (ld a (mem face-on)) (or a) (ret z)
  (ld a #xB0) (ld (mem rbcps) a) (ld hl face-colors) (ld b 16)
  next (ld a (mem rstat)) (and 2) (jr nz next) (ld a (hl+)) (ld (mem rbcpd) a) (dec b) (jr nz next)
  (ret))
(defcode above-the-line ()                      ; and those of the place again, between two frames
  (ld a (mem face-on)) (or a) (ret z) (ld a (mem %brightness)) (cp 4) (ret nz)
  (ld a #xB0) (ld (mem rbcps) a) (ld hl (+ palette-data 48)) (ld b 16)
  next (ld a (hl+)) (ld (mem rbcpd) a) (dec b) (jr nz next)
  (ret))
(defroutine at-the-line () (:interrupt stat) (below-the-line))
(defroutine window-to ((y u8)) (when (= y 144) (setf face-on 0)) (next-frame) (setf rwx 7 rwy y rlyc (if (= y 96) 94 200)))


(defram pen-at u16)                             ; where the next letter goes: in video memory, or in the picture of a table, which is in the ordinary one
(defram map-at u16) (defram drawing (array u8 1168)) ; the numbers and the attributes of 18 rows of 32 tiles, from a multiple of 16 on
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine at-table ((x u8) (y u8)) (setf pen-at (+ map-at (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:near) (if (>= pen-at #xC000) (progn (poke pen-at c) (poke (+ pen-at 576) 0)) (:%set-cell pen-at c 0)) (incf pen-at))
(defroutine put-blank ((n u8)) (dotimes (i n) (put 32)))
(defroutine blank-rows ((from u8) (to u8)) (while (< from to) (at-window 0 from) (put-blank 20) (incf from)))
(defroutine put-name ((from u16) (bank u8) (n u8))
  "Letters up to a zero, at most N."
  (dotimes (i n) (let ((c (:%far-peek bank from))) (when (= c 0) (return)) (put c)) (incf from)))
(defgbmacro put-row (table i n)
  "Row I of a table of letters."
  (let ((from `(+ (:%address ,table) (* (u16 ,i) ,n)))) `(put-name ,from ,(if (gb::%far-p (gb::%need-object table)) `(:%bank-of ,table) 1) ,n)))
(defroutine put-number ((n u16) (wide u8))
  "N at the right of WIDE letters."
  (let ((power u16 1) (first t))
    (dotimes (i (- wide 1)) (setf power (* power 10)))
    (dotimes (i wide)
      (let ((d (u8 (truncate n power)))) (setf n (rem n power))
        (when (or (/= d 0) (= i (- wide 1))) (setf first nil))
        (put (if first 32 (+ d 48))))
      (setf power (truncate power 10)))))
(defram figures (array u8 12))
(defroutine put-sum ((k u8) (wide u8))
  "A sum of money with commas and a yen sign, at the right of WIDE letters, at most 12."
  (let ((lo (aref sum-lo k)) (hi (aref sum-hi k)) (at u8 11) (n u8 0))
    (dotimes (i 12) (setf (aref figures i) 32))
    (loop
      (when (or (= n 3) (= n 6)) (setf (aref figures at) 44) (decf at))
      (if (< n 4)
          (progn (setf (aref figures at) (+ 48 (u8 (rem lo 10))) lo (truncate lo 10)) (when (and (= lo 0) (= hi 0)) (return)))
          (progn (setf (aref figures at) (+ 48 (u8 (rem hi 10))) hi (truncate hi 10)) (when (= hi 0) (return))))
      (decf at) (incf n)
      (when (and (= n 4) (= hi 0)) (incf at) (return)))
    (setf (aref figures (- at 1)) yen-tile)
    (dotimes (i wide) (put (aref figures (+ (- 12 wide) i))))))
(defroutine put-yen ((n u16) (wide u8)) (set-sum +scratch+ n) (put-sum +scratch+ wide))

;; Words of the game itself, in one table: (message NAME)
(defparameter *messages*
  '((new "NEW GUEST") (continue "CONTINUE")
    (l-body "BODY") (l-skin "SKIN") (l-cut "HAIRCUT") (l-hair "HAIR") (l-outfit "OUTFIT") (l-cloth "COLOR") (l-done "THAT'S ME!") (man "MAN") (woman "WOMAN") (who "WHO ARE YOU?")
    (play "PLAY") (how "HOW IT WORKS") (no "NOT NOW") (yes-2 "YES") (no-2 "NO")
    (hit "HIT") (stand "STAND") (double "DOUBLE") (split "SPLIT")
    (bet "BET") (deal "A DEAL   B LEAVE") (bust "TOO MANY!") (you-have "YOU HAVE") (bj "BLACKJACK!") (chip "CHIP") (poor "NOT ENOUGH MONEY") (limit "THAT'S THE LIMIT") (not-now "NOT JUST NOW")
    (go "START") (same-again "START: SAME AGAIN") (b-leave "B LEAVE") (start-go "START") (rows "LINES") (each "EACH") (win "WIN") (pays "WHAT IT PAYS") (press-a "PRESS A") (total "IN ALL") (games-more "FREE GAMES FOR 3") (prize-for "A PRIZE FOR 3") (last-ones "LAST")
    (come-out "COME-OUT ROLL") (the-point "THE POINT IS") (natural "A WINNER!") (craps "CRAPS!") (seven-out "SEVEN OUT!") (made-it "POINT MADE!") (rolled "ROLLED") (hard "THE HARD WAY!") (locked "FINISH THE POINT")
    (player "PLAYER WINS") (banker "BANKER WINS") (tie "A TIE") (cho "CHO: EVEN") (han "HAN: ODD") (wheel-black "BLACK") (wheel-red "RED") (wheel-zero "ZERO")
    (coin "COINS") (a-pull "A PULL  START PAYS") (a-spin "A SPIN  START PAYS") (free "FREE GAMES") (line "LINE") (scatters "SCATTERS") (more-games "MORE FREE GAMES!") (open-one "OPEN A CAPSULE!") (times "TIMES YOUR BET") (jackpot "JACKPOT!") (nothing "NOTHING")
    (a-deal "A DEAL  UP/DOWN BET") (a-hold "A HOLD  START DRAW") (one-cherry "ONE CHERRY") (two-cherries "TWO CHERRIES") (any-bars "ANY BARS") (for-each "FOR EACH COIN") (wild-line "FOR ALL BUT") (stands-in "WILD: STANDS") (times-short "TIMES") (the-bet "THE BET") (pays-x "THEN ALL PAYS") (prize-times "TIMES THE BET") (three-up "3 OR MORE, ANYWHERE")
    (your-evening "YOUR EVENING") (you-came "CAME WITH") (you-leave "HAVE NOW") (you-bet "EVER BET") (you-won "EVER WON") (best "BEST WIN") (evenings "EVENINGS") (games-played "GAMES") (up "UP") (down "DOWN") (b-back "B BACK") (saved "ALWAYS SAVED")
    (fund "TUITION FUND") (from-you "FROM YOU SO FAR") (go-home "GO HOME?") (thanks "THANK YOU FOR") (thanks-2 "SUPPORTING STUDENTS") (ask-me "ASK ME ABOUT...") (buy "CROQUETTE: $300?") (no-fund "WE OWE YOU MONEY.") (no-fund-2 "MIKA IS LOOKING") (no-fund-3 "AT YOU.") (paid-for "YOU HAVE PAID FOR") (the-end "GOOD NIGHT!")))
(loop for (nil text) in *messages* do (when (> (length text) 20) (error "~S is too long" text)))
(defun padded-yen (text n) (mapcar (lambda (c) (if (= c 36) 128 c)) (padded text n)))
(defdata message-words (array u8 #.(length *messages*) 20) (loop for (nil text) in *messages* append (padded-yen text 20)))
(defgbmacro message (name) (or (position name *messages* :key #'car :test #'same) (error "There is no message ~S" name)))
(defroutine say ((n u8)) (put-row message-words n 20))

(defroutine wait-a () (loop (next-frame) (when (pressed a b start) (return))) (beep-move))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 7)))
(defroutine fanfare () (dotimes (k 3) (dotimes (i 4) (tone (+ (case i (0 20) (1 24) (2 27) (t 32)) (* k 2)) 2) (frames 5))) (tone 37 7))

;;; ---- faces in the window ------------------------------------------------------------------------------------------------------------------------------------

(defconst +first-face+ #.(asset-number (cons 'face (car (first *faces*)))))
(defdata speaker-names (array u8 #.(length *speakers*) 14) (loop for s in *speakers* append (padded (second s) 14)))
(defdata face-speaker u8 (loop for ((name nil)) in *faces* collect (position name *speakers* :key #'car :test #'same)))
(defram shown-face u8)
(defram face-part (array u8 25))
(defroutine put-face ((n u8) (x u8) (y u8))
  "A face in the window, its corner at X, Y.  Its colors show below the line of the window, or on a page after PAGE-COLORS."
  (let ((a (+ +first-face+ n)))
    (fetch a 0 buffer 400)
    (fetch a 400 (:%address face-part) 25)
    (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (put 32)))
    (send buffer #x8D80 25 1)
    (fetch a 425 (:%address face-colors) 16))
  (setf face-on 1)
  (let ((i u8 0)) (dotimes (r 5) (at-window x (+ y r)) (dotimes (c 5) (:%set-cell pen-at (+ 216 i) (logior 8 (aref face-part i))) (incf pen-at) (incf i)))))

(defram letters (array u8 1000)) (defram letter-at u16)
(defconst +first-talk+ #.*first-talk*)
(defroutine open-talk () (when (/= rwy 96) (blank-rows 0 6) (frames 2) (setf shown-face 252) (window-to 96)))
(defroutine close-talk () (when (= rwy 96) (blank-rows 0 6) (window-to 144)) (setf shown-face 252))
(defroutine clear-words () (dotimes (i 5) (at-window 6 (+ i 1)) (put-blank 14)))
(defroutine wait-more () (at-window 19 5) (put more-tile) (wait-a))
(defroutine say-talk ((n u8))
  "A talk, page by page; the window stays."
  (fetch (+ +first-talk+ n) 0 (:%address letters) 1000) (setf letter-at 0)
  (open-talk)
  (loop
    (when (= (aref letters letter-at) 0) (return))
    (incf letter-at)
    (let ((face (aref letters letter-at)) (y u8 1))
      (incf letter-at)
      (when (/= face shown-face) (dotimes (i 5) (at-window 0 (+ i 1)) (put-blank 20)) (rule 0) (put-face face 0 1) (setf shown-face face)
        (at-window 6 0) (put 32) (put-row speaker-names (aref face-speaker face) 14) (put 32))
      (clear-words) (at-window 6 1)
      (loop
        (let ((c (aref letters letter-at)))
          (incf letter-at)
          (cond ((= c 0) (return))
                ((= c 10) (incf y) (at-window 6 y))
                ((= c 12) (wait-more) (clear-words) (setf y 1) (at-window 6 1))
                (t (put c) (when (/= c 32) (unless (held b) (when (logtest frame-count 2) (tone (+ 14 (logand (aref face-speaker face) 15)) 1)) (next-frame))))))))
    (wait-more)))
(defroutine tell ((n u8)) (say-talk n) (close-talk))

;;; ---- pages and lists -------------------------------------------------------------------------------------------------------------------------------------

(defroutine open-page () (hide-sprites) (blank-rows 0 18) (window-to 0) (setf shown-face 252))
(defroutine close-page () (window-to 144) (blank-rows 0 18))
(defroutine rule ((y u8)) (at-window 0 y) (dotimes (i 20) (put rule-tile)))
(defroutine headline ((n u8)) (at-window 1 0) (say n) (rule 1))
(defram line-at u8) (defram top-line u8)
(defram list-of u8) (defram list-from u8)       ; 0 messages from LIST-FROM on, 1 names of games
(defdata game-titles (array u8 14 16) (loop for g in *game-titles* append (padded g 16)))
(defroutine choose ((n u8) (rows u8) (x u8) (y u8) (wide u8)) (:returns u8)
  "One of N lines, ROWS of which are shown in the window from X, Y on; 255 for none.  It begins at LINE-AT."
  (let ((new t) (all t) (answer u8 255))
    (setf top-line 0)
    (loop
      (when new
        (let ((old top-line))
          (when (< line-at top-line) (setf top-line line-at))
          (when (>= line-at (+ top-line rows)) (setf top-line (+ (- line-at rows) 1)))
          (when (or all (/= old top-line))
            (dotimes (r rows) (at-window x (+ y r)) (put-blank wide) (when (< (+ top-line r) n) (at-window (+ x 1) (+ y r)) (if (= list-of 0) (say (+ list-from top-line r)) (put-row game-titles (+ top-line r) 16)))))
          (setf all nil)
          (dotimes (r rows) (at-window x (+ y r)) (put (if (= r (- line-at top-line)) pointer 32))))
        (setf new nil))
      (next-frame)
      (when (pressed up) (setf line-at (- (if (= line-at 0) n line-at) 1) new t))
      (when (pressed down) (incf line-at) (when (= line-at n) (setf line-at 0)) (setf new t))
      (when new (beep-move))
      (when (pressed a) (setf answer line-at) (return))
      (when (pressed b start select) (return)))
    (if (= answer 255) (beep-off) (beep-on))
    answer))
(defroutine yes-p ((x u8) (y u8)) (:returns bool)
  (let ((answer nil))
    (loop
      (at-window x y) (put (if answer pointer 32)) (say (message yes-2)) (put 32) (put (if answer 32 pointer)) (say (message no-2))
      (next-frame)
      (when (pressed left right) (setf answer (not answer)) (beep-move))
      (when (pressed b) (setf answer nil) (return))
      (when (pressed a) (return)))
    (beep-on)
    answer))

;;; ---- the picture of a table -------------------------------------------------------------------------------------------------------------------------------------

(defconst +scenes+ #.(length *scene-parts*))
(defparameter *scene-list* (reverse (mapcar #'car *scene-parts*)))
(defdata scene-assets u8 (loop for s in *scene-list* collect (asset-number (list 'scene s))))
(defgbmacro scene (name) (or (position name *scene-list* :test #'same) (error "There is no scene ~S" name)))
(defgbmacro part (scene name) (let ((s (or (find scene *scene-list* :test #'same) (error "No scene ~S" scene)))) (part-number s (let ((n (eval (as-lisp name)))) (or (find n (cdr (assoc s *scene-parts*)) :test #'equal) n)))))
(defram scene-asset u8) (defram parts-asset u8)
(defram part-bytes (array u8 64))
(defroutine draw-part ((n u8) (x u8) (y u8))
  "A part of the scene, with its corner at X, Y, in tiles."
  (fetch parts-asset (* (u16 n) 4) (:%address part-bytes) 4)
  (let* ((w (aref part-bytes 0)) (h (aref part-bytes 1)) (size (* w h)) (to (+ map-at (* (u16 y) 32) x)) (i u8 0))
    (fetch parts-asset (+ (u16 (aref part-bytes 2)) (ash (u16 (aref part-bytes 3)) 8)) (:%address part-bytes) (+ size size))
    (dotimes (r h)
      (dotimes (c w) (when (< (+ x c) 20) (poke (+ to c) (aref part-bytes i)) (poke (+ to c 576) (aref part-bytes (+ i size)))) (incf i))
      (incf to 32))))
(defroutine restore ((x u8) (y u8) (w u8) (h u8))
  "The empty table again."
  (dotimes (r h)
    (let ((from (+ (* (u16 (+ y r)) 20) x)) (to (+ map-at (* (u16 (+ y r)) 32) x)))
      (fetch scene-asset (+ 72 from) to w) (fetch scene-asset (+ 432 from) (+ to 576) w))))
(defroutine show () (:near)
  "The drawing appears, all at once, between two frames."
  (loop (next-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (setf rvbk 0 rhdma1 (hi map-at) rhdma2 (lo map-at) rhdma3 #x18 rhdma4 0 rhdma5 35)
  (setf rvbk 1 rhdma1 (hi (+ map-at 576)) rhdma2 (lo (+ map-at 576)) rhdma3 #x18 rhdma4 0 rhdma5 35 rvbk 0))
(defroutine open-scene ((s u8))
  "In the dark; what is on the table comes after."
  (fade-out) (hide-sprites) (close-talk) (when (/= rwy 144) (window-to 144)) (setf scroll-x 0 scroll-y 0 scene-asset (aref scene-assets s) parts-asset (+ scene-asset 1))
  (fetch scene-asset 0 (:%address palette-data) 64)
  (fetch (the-asset 'bits) 0 (+ (:%address palette-data) 64) 64)
  (fetch scene-asset 64 (:%address part-bytes) 1)
  (send-asset scene-asset 800 #x9000 128 1)
  (when (> (aref part-bytes 0) 2) (send-asset scene-asset 2848 #x8800 128 1))
  (send-asset (the-asset 'bits) 64 #x8000 (known-as *bit-count*) 1)
  (restore 0 0 20 18) (show-palettes))
(defroutine blank-table ((x u8) (y u8) (n u8)) (at-table x y) (put-blank n) (at-table x y))
