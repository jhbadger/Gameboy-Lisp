;;;; engine.lisp -- what is saved, copying, pictures, words at the bottom of the screen, and what clothes do.

(in-package :gb-user)

(let ((packed (pack-vaults)))
  (loop for bytes in (first packed) for i from 0 do (gb::%define-data (intern (format nil "VAULT-~D" i) :keyword) :u8 bytes))
  (defparameter *asset-places* (second packed)))
(defdata asset-vault u8 (mapcar #'first *asset-places*) :near t)
(defdata asset-offset u16 (mapcar #'second *asset-places*) :near t)

;;; ---- what is saved -------------------------------------------------------------------------------------------------------------------------------

(defsave chapter u8) (defsave yen u16) (defsave area u8) (defsave px u8) (defsave py u8) (defsave way u8)
(defsave owned (array u8 64)) (defsave worn (array u8 +slots+))
(defsave trained (array u8 5)) (defsave level u8) (defsave experience u16) (defsave snack u8) ; what practice has made of her

;;; ---- tiles ---------------------------------------------------------------------------------------------------------------------------------------
;;; Bank 0 of video memory: 0 to 19 a player, 32 to 126 letters, 128 to 143 what is below, 144 to 203 three players or people in town, 204 to
;;; 228 a face.  Bank 1: a picture.

(defpalette default "#F8F4E8" "#F0A0B8" "#C04078" "#302040")
;; For sprites, which are 8 by 16.  Of the ball: 1 ink, 2 its own yellow, 3 white.
(deftiles ball-tile "..----.." ".-+##+-." "-+###++-" "-+##+++-" "-++++++-" ".-++++-." "..----.." "........" "........" "........" "........" "........" "........" "........" "........" "........")
(deftiles shadow-tile "........" "........" "........" "........" "........" "..----.." ".------." "..----.." "........" "........" "........" "........" "........" "........" "........" "........")
(deftiles mark-tile "##....##" "#......#" "........" "...++..." "...++..." "........" "#......#" "##....##" "........" "........" "........" "........" "........" "........" "........" "........")
(deftiles spark-tile "...#...." "...#...." ".#.+.#.." "..+++..." "##+#+##." "..+++..." ".#.+.#.." "...#...." "...#...." "........" "........" "........" "........" "........" "........" "........")
(deftiles pointer "........" ".+......" ".++#...." ".++++#.." ".++#...." ".+......" "........" "........")
(deftiles more-tile "........" "........" "+++++++." ".+++++.." "..+++..." "...+...." "........" "........")
(deftiles rule "........" "........" "--------" "++++++++" "--------" "........" "........" "........")
(deftiles meter-tile "########" "#......." "#......." "#......." "#......." "#......." "########" "........"
                     "########" "#+++#..." "#+++#..." "#+++#..." "#+++#..." "#+++#..." "########" "........"
                     "########" "#+++++++" "#+++++++" "#+++++++" "#+++++++" "#+++++++" "########" "........")
(deftiles worn-tile "........" ".++.++.." "+++++++." "+++++++." ".+++++.." "..+++..." "...+...." "........")
(deftiles own-tile "........" "........" "..--...." ".----..." ".----..." "..--...." "........" "........")

;;; ---- copying -------------------------------------------------------------------------------------------------------------------------------------

(defgbmacro copy-from (table offset to n)
  "Copy N bytes of a table, wherever it is, from OFFSET on."
  (if (gb::%far-p (gb::%need-object table))
      (list :%far-copy (list :%bank-of table) (list :+ (list :%address table) offset) to n)
      (list :%near-copy (list :+ (list :%address table) offset) to n)))
(defgbmacro from-vault ()
  `(case (aref asset-vault a)
     ,@(loop for i below 11 collect `(,i (copy-from ,(intern (format nil "VAULT-~D" i) :keyword) from to n)))
     (t (copy-from vault-11 from to n))))
(defroutine fetch ((a u8) (offset u16) (to u16) (n u16))
  "N bytes of the asset A."
  (let ((from (+ (aref asset-offset a) offset))) (from-vault)))

(defram space (array u8 1296)) (defram buffer u16) ; 1280 bytes from a multiple of 16 on
(defram scratch (array u8 256))
(defroutine transfer ((from u16) (to u16) (blocks u8) (bank u8))
  "Blocks of 16 bytes to video memory, by the hardware, which must happen between two frames."
  (setf rvbk bank rhdma1 (hi from) rhdma2 (lo from) rhdma3 (hi to) rhdma4 (lo to) rhdma5 (- blocks 1) rvbk 0))
(defroutine send ((from u16) (to u16) (blocks u8) (bank u8))
  (loop (wait-frame) (when (and (>= rly 144) (<= rly 148)) (return)))
  (transfer from to blocks bank))
(defroutine send-asset ((a u8) (offset u16) (to u16) (kilobytes u8) (bank u8))
  (dotimes (i kilobytes)
    (fetch a offset buffer 1024)
    (send buffer to 64 bank)
    (incf offset 1024) (incf to 1024)))

(defroutine frames ((n u8)) (dotimes (i n) (wait-frame)))
(defroutine fade-out () (dotimes (i 4) (set-brightness (- 3 i)) (frames 2)))
(defroutine fade-in () (dotimes (i 4) (set-brightness (+ i 1)) (frames 2)))
(defroutine show-picture ((a u8))
  "In the dark."
  (hide-sprites) (setf rwy 144 scroll-x 0 scroll-y 0)
  (fetch a 0 (+ (address-of palette-data) 8) 56)
  (fetch a 56 (address-of scratch) 1)
  (let ((kilobytes (aref scratch 0)))
    (send-asset a 2368 #x8000 kilobytes 1))
  (send-asset a 64 #x9800 1 0)
  (send-asset a 1088 #x9800 1 1)
  (fetch a 2112 (address-of solid) 256))
(defram solid (array u8 256))                   ; of the place she is in: 1 what is in the way, 2 a door
(defroutine blank-page ()
  "An empty page, in the dark."
  (hide-sprites) (setf rwy 144 scroll-x 0 scroll-y 0)
  (dotimes (y 18) (blank-row y)))
(defroutine blank-row ((y u8)) (dotimes (x 20) (letter-at x y 32)))
(defroutine letter-at ((x u8) (y u8) (tile u8)) (set-colored-tile x y tile 0))

;;; ---- words ---------------------------------------------------------------------------------------------------------------------------------------

(defram pen-at u16)                             ; where in video memory the next letter goes
(defroutine at-screen ((x u8) (y u8)) (setf pen-at (+ #x9800 (* (u16 y) 32) x)))
(defroutine at-window ((x u8) (y u8)) (setf pen-at (+ #x9C00 (* (u16 y) 32) x)))
(defroutine put ((c u8)) (:%set-cell pen-at c 0) (incf pen-at))
(defroutine put-blank ((n u8)) (dotimes (i n) (put 32)))
(defroutine put-letters ((from u16) (n u8)) (dotimes (i n) (put (peek (+ from i)))))
(defroutine put-far ((bank u8) (from u16)) (let ((c (:%far-peek bank from))) (while (/= c 0) (put c) (incf from) (setf c (:%far-peek bank from)))))
(defroutine put-near ((from u16)) (let ((c (peek from))) (while (/= c 0) (put c) (incf from) (setf c (peek from)))))
(defgbmacro put-text (texts i)
  (let ((from (list :+ (list :%address texts) (list :aref (gb::%text-starts texts) i))))
    (if (gb::%far-p (gb::%need-object texts)) (list 'put-far (list :%bank-of texts) from) (list 'put-near from))))
(defroutine put-number ((n u16) (wide u8))
  "N at the right of WIDE letters."
  (incf pen-at wide)
  (let ((first t) (at (- pen-at 1)))
    (dotimes (i wide)
      (:%set-cell at (if (or first (/= n 0)) (+ 48 (u8 (rem n 10))) 32) 0)
      (setf n (truncate n 10) first nil)
      (decf at))))

(deftexts messages
  "OUT!" "NET!" "FAULT" "DOUBLE FAULT" "MINE!" "GAME" "YOU MATCH. YOU KNOW" "STAR SHOT!" "YOU WIN!" "YOU LOSE" "GOT IT" "ACE!"
  "DEUCE" "SERVE: A, THEN A" "PRIZE" "EXPERIENCE" "LEVEL UP! CHOOSE:" "SCORE" "THREE MISSES" "NOT ENOUGH YEN" "SAVED." "A SWEET. DELICIOUS." "PLAY ON" "NEW GAME"
  "CONTINUE" "GOING WELL TOGETHER" "MATCHING PAIR" "NEEDS A GAME BOY" "COLOR." "THE END" "TO BE CONTINUED?" "THIS IS HERS ALREADY")
(defparameter *message-names* '(out net fault double mine game match star win lose got ace deuce serve prize exp level score misses poor saved sweet on new continue together title needs color end more hers))
(defgbmacro message (name) (or (position name *message-names* :test #'same) (error "There is no message ~S" name)))
(defroutine say ((n u8)) (put-text messages n))

(defroutine bar ((n u8))
  "A message in two rows at the bottom; those below 100 are messages, and 255 takes it away."
  (if (= n 255)
      (setf rwy 144)
      (progn (at-window 0 0) (dotimes (i 20) (put rule)) (at-window 0 1) (put-blank 20)
             (at-window 1 1) (say n) (setf rwy 128))))

;;; ---- what clothes do ------------------------------------------------------------------------------------------------------------------------------

(defram total (array u8 5))                     ; power, speed, control, spin, heart: from 0 to 15
(defram star-kind u8) (defram calm bool)        ; her star shot; does what is beneath match?
(defram together u8)                            ; the set she wears, or the last one of them, plus 1; those beneath only if there is no other
(defram trying (array u8 +slots+))              ; what is reckoned with: what she wears, or might
(defroutine try-worn () (dotimes (i +slots+) (setf (aref trying i) (aref worn i))))
(defram sum (array i8 5))
(defroutine set-worn-p ((s u8)) (:returns bool)
  (let ((n u8 0))
    (dotimes (i +slots+) (when (= (aref item-set (aref trying i)) (+ s 1)) (incf n)))
    (= n (aref set-size s))))
(defroutine tally ()
  "Reckon TOTAL from TRYING."
  (dotimes (k 5)
    (setf (aref sum k) (i8 (aref trained k)))
    (dotimes (i +slots+) (incf (aref sum k) (aref item-stats (aref trying i) k))))
  (setf star-kind 0 calm nil together 0)
  (dotimes (s +sets+)
    (when (set-worn-p s)
      (setf together (+ s 1))
      (if (< s +beneath+) (setf calm t) (setf star-kind (aref set-star s)))
      (dotimes (k 5) (incf (aref sum k) (aref set-stats s k)))))
  (dotimes (k 5) (setf (aref total k) (if (< (aref sum k) 0) 0 (min 15 (u8 (aref sum k)))))))

(defroutine put-color ((palette u8) (i u8) (low u8) (high u8))
  "Colour I of a palette; those of sprites are numbered from 8."
  (let ((at (+ (* palette 8) (* i 2)))) (setf (aref palette-data at) low (aref palette-data (+ at 1)) high)))
(defroutine ink ((palette u8) (i u8)) (put-color palette i #x43 #x10))
(defroutine person-palettes ((who u8) (a u8) (b u8))
  "The colors of somebody in the two sprite palettes A and B: ink, skin, hair, and top, bottom, white."
  (setf a (+ a 8) b (+ b 8))
  (ink a 1)
  (put-color a 2 (aref people-colors who 0) (aref people-colors who 1)) (put-color a 3 (aref people-colors who 2) (aref people-colors who 3))
  (dotimes (i 3) (put-color b (+ i 1) (aref people-colors who (+ 4 (* i 2))) (aref people-colors who (+ 5 (* i 2))))))
(defroutine item-color ((palette u8) (i u8) (item u8)) (put-color palette i (aref item-colors item 0) (aref item-colors item 1)))
(defroutine kana-palettes ()
  "Kana, in what she wears."
  (person-palettes 0 0 1)
  (item-color 9 1 (aref worn 1)) (item-color 9 2 (aref worn 2)) (item-color 9 3 (aref worn 3)))
(defroutine kana-figure () (:returns u8)
  "0 in shorts, 1 in a skirt."
  (if (= (aref item-cut (aref worn 2)) 0) 0 1))

;;; ---- somebody speaks ---------------------------------------------------------------------------------------------------------------------------------

(defroutine show-face ((n u8))
  (fetch (+ +first-face+ n) 0 buffer 449)
  (let ((from (+ buffer 425)) (to (+ (address-of palette-data) 40))) (dotimes (i 24) (poke to (peek from)) (incf from) (incf to)))
  (fetch (+ +first-face+ n) 400 (address-of scratch) 25)
  (show-palettes)
  (send buffer #x8CC0 25 0)
  (let ((i u8 0)) (dotimes (y 5) (at-window 0 (+ y 1)) (dotimes (x 5) (:%set-cell pen-at (+ 204 i) (aref scratch i)) (incf pen-at) (incf i)))))
(defroutine open-talk ()
  (at-window 0 0) (dotimes (i 20) (put rule))
  (dotimes (y 5) (at-window 0 (+ y 1)) (put-blank 20))
  (frames 3)
  (setf rwy 96)
  (dotimes (i 40) (let ((at (* i 4))) (when (> (aref oam at) 96) (setf (aref oam at) 0)))))

(defram script-text (array u8 1200)) (defram script-at u16)
(defroutine next-byte () (:returns u8) (let ((b (aref script-text script-at))) (incf script-at) b))
(defroutine wait-a () (loop (wait-frame) (when (pressed a b) (return))) (beep-move))
(defroutine speech ((asking bool)) (:returns bool)
  "A page of somebody's words; true unless the answer is NO."
  (let ((face (next-byte)) (y u8 1) (left u8 6))
    (when (/= rwy 96) (open-talk) (setf shown-face 254))
    (at-window 0 0) (dotimes (i 20) (put rule))
    (if (= face 255)
        (progn (setf left 1) (dotimes (i 5) (at-window 0 (+ i 1)) (put-blank 20)))
        (progn (dotimes (i 5) (at-window 5 (+ i 1)) (put-blank 15))
               (when (/= face shown-face) (show-face face))
               (at-window 6 0) (put 32) (put-text speaker-names (aref face-speaker face)) (put 32)))
    (setf shown-face face)
    (at-window left y)
    (loop
      (let ((c (next-byte)))
        (cond ((= c 0) (return))
              ((= c 10) (incf y) (at-window left y))
              (t (put c) (when (/= c 32) (unless (held b) (when (logtest frame-count 2) (tone 20 1)) (wait-frame)))))))
    (if asking
        (let ((answer t))
          (loop
            (at-window 10 0) (put (if answer pointer 32)) (put 89) (put 69) (put 83) (put 32) (put (if answer 32 pointer)) (put 78) (put 79) (put 32)
            (wait-frame)
            (when (pressed left right) (setf answer (not answer)) (beep-move))
            (when (pressed b) (setf answer nil) (return))
            (when (pressed a) (return)))
          (beep-on)
          answer)
        (progn (at-window 19 5) (put more-tile) (wait-a) t))))
(defram shown-face u8)

(defram next-match u8) (defram next-drill u8) (defram finished bool) ; what follows a script: 255 nothing
(defroutine own ((item u8)) (setf (aref owned item) 1))
(defroutine got ((item u8))
  "She has something new."
  (own item)
  (when (/= rwy 96) (open-talk))
  (dotimes (i 5) (at-window 0 (+ i 1)) (put-blank 20))
  (at-window 1 1) (say (message got)) (put 58)
  (at-window 1 2) (dotimes (i 13) (put (aref item-names item i)))
  (dotimes (j 2) (at-window 0 (+ j 4)) (dotimes (i 20) (put (aref item-words item (+ i (* j 20))))))
  (setf shown-face 254)
  (jingle) (wait-a))
(defroutine jingle () (dotimes (i 4) (tone (case i (0 20) (1 25) (2 29) (t 32)) (if (= i 3) 5 2)) (frames 8)))
(defroutine note-line ((n u8))
  "A message where words are."
  (when (/= rwy 96) (open-talk))
  (dotimes (i 5) (at-window 0 (+ i 1)) (put-blank 20))
  (at-window 1 2) (say n) (setf shown-face 254) (wait-a))
(defroutine pay ((price u16)) (:returns bool)
  (if (< yen price) (progn (beep-off) nil) (progn (decf yen price) t)))
(defroutine earn ((n u16)) (incf yen n) (when (> yen 60000) (setf yen 60000)))

(defroutine spin-gacha ()
  "Something nobody sells, or, more often, a sweet."
  (if (pay 100)
      (let ((item (random-below +items+)))
        (dotimes (i 6) (tone (+ 13 (* i 3)) 2) (frames 6))
        (dotimes (i 12) (when (or (= (aref item-shop item) 4) (= (aref owned item) 0)) (return)) (setf item (random-below +items+)))
        ;; one in three; what Old Pon gives himself is not in the machine
        (if (and (= (aref item-shop item) 4) (= (aref owned item) 0) (< (aref item-slot item) 6)) (got item)
            (if (and (< (random-below 100) 16) (= (aref owned (item lucky-socks)) 0)) (got (item lucky-socks))
                (if (and (>= chapter 5) (< (random-below 100) 10) (= (aref owned (item tanuki-leaf)) 0)) (got (item tanuki-leaf)) (note-line (message sweet))))))
      (note-line (message poor))))
(defgbmacro item (name) (item-number (substitute #\Space #\- (string-capitalize (string name)))))

(defroutine run-script ((n u8))
  (fetch (+ +first-script+ n) 0 (address-of script-text) 1200)
  (setf script-at 0 next-match 255 next-drill 255 finished nil)
  (loop
    (case (next-byte)
      (0 (return))
      (1 (speech nil))
      (2 (unless (speech t) (return)))
      (3 (setf chapter (next-byte)))
      (4 (let ((low (next-byte))) (earn (+ (u16 low) (* (u16 (next-byte)) 256)))))
      (5 (got (next-byte)))
      (6 (let ((n (next-byte)))
           (if (pay (case n (1 150) (2 200) (t 300))) (progn (setf snack n) (jingle)) (note-line (message poor)))))
      (7 (setf next-match (next-byte)))
      (8 (setf next-drill (next-byte)))
      (9 (setf rwy 144) (browse (next-byte)))
      (10 (setf rwy 144) (browse 0))
      (11 (save-game) (jingle) (note-line (message saved)))
      (12 (spin-gacha))
      (13 (let ((a (next-byte))) (fade-out) (show-picture a) (start-song 6) (fade-in) (setf in-town nil) (frames 60)))
      (14 (setf finished t))
      (15 (let ((item (next-byte)) (other (next-byte)))
            (when (= (aref owned item) 1) (fetch (+ +first-script+ other) 0 (address-of script-text) 1200) (setf script-at 0))))))
  (setf rwy 144))
(defram in-town bool)                           ; is the town on the screen?
