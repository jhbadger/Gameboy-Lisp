;;;; state.lisp -- what is saved: your club, the season, and the game that is being played; and who is who in it.

(in-package :gb-user)

;;; ---- your club ------------------------------------------------------------------------------------------------------------------------------------------------------
;;; Eleven batters, 0 to 10, and four pitchers, 11 to 14.

(defconst +mine+ 15) (defconst +my-batters+ 11)
(defsave club-name (array u8 12)) (defsave club-short (array u8 4)) (defsave club-color u8)
(defsave my-who (array u8 16))                  ; which person
(defsave my-place (array u8 16))                ; the position
(defsave my-numbers (array u8 16 8))            ; six numbers
(defsave order (array u8 11))                   ; the batting order, and then the bench
(defsave tired (array u8 4))                    ; how tired the pitchers are, 0 to 100
(defsave s-a (array u16 16)) (defsave s-b (array u16 16)) (defsave s-c (array u16 16)) (defsave s-d (array u16 16)) ; at bats, hits, home runs, runs batted in; or outs, earned runs, strikeouts, wins
(defsave s-e (array u16 16))                    ; stolen bases; or losses
(defsave money u16) (defsave earned u16)
(defsave market (array u8 6))                   ; who is looking for a club

;;; ---- the season -----------------------------------------------------------------------------------------------------------------------------------------------------------

(defsave season u8) (defsave day u8) (defsave days u8) ; from 1 on; games played; and how many there are
(defsave won (array u8 8)) (defsave lost (array u8 8))
(defsave stage u8)                              ; 0 the season, 1 the final, 2 it's over
(defsave final-foe u8) (defsave final-won u8) (defsave final-lost u8)
(defsave pennants u8) (defsave innings u8) (defsave helped bool t) (defsave has-club bool)

;;; ---- a game ----------------------------------------------------------------------------------------------------------------------------------------------------------------
;;; Side 0 are the visitors, who bat first.  Everybody in it has a number, 16 times the side and 0 to 8 for the batters in their order, 12 to 15 for
;;; the pitchers.

(defsave game-on u8)                            ; 0 no, 1 an exhibition, 2 for the league
(defsave club-of (array u8 2)) (defsave human (array bool 2))
(defsave ps (array u8 32 16))                   ; as in PERSONS
(defsave mine-is (array u8 32))                 ; the number in your club, or 255
(defsave at-place (array u8 32))                ; who of a side plays a position: 16 times the side and 0 to 8
(defsave up-next (array u8 2)) (defsave on-mound (array u8 2)) (defsave pitched (array u8 32))
(defsave score (array u8 2)) (defsave hits (array u8 2)) (defsave errors (array u8 2)) (defsave line-score (array u8 32))
(defsave inning u8) (defsave half u8)
(defsave g-ab (array u8 32)) (defsave g-h (array u8 32)) (defsave g-hr (array u8 32)) (defsave g-rbi (array u8 32)) (defsave g-sb (array u8 32)) ; for pitchers outs, hits, strikeouts, earned runs
(defsave winner-p u8) (defsave loser-p u8)      ; the pitchers when the lead last changed

(defconst +look+ 8) (defconst +place+ 9) (defconst +con+ 10) (defconst +pow+ 11) (defconst +run+ 12) (defconst +def+ 13) (defconst +luk+ 14) (defconst +pre+ 15)
(defconst +spd+ 10) (defconst +crv+ 11) (defconst +ctl+ 12) (defconst +sta+ 13)
(defgbmacro number-of (who k) `(aref ps ,who ,k))

(defdata club-names (array u8 8 12) (loop for c in *clubs* append (padded (second c) 12)))
(defdata club-shorts (array u8 8 4) (loop for c in *clubs* append (padded (first c) 4)))
(defdata club-words (array u8 16 20) (loop for c in *clubs* append (padded (ninth c) 20) append (padded (tenth c) 20)))
(defdata first-person u8 (cons 0 (loop for i below 7 collect (* 12 i))))
(defparameter *shirts* '(("ORANGE" #xF07048 #x402038) ("RED" #xE04050 #x401828) ("GOLD" #xF0C040 #x483018) ("GREEN" #x58B858 #x183828) ("TEAL" #x48C0B8 #x103840) ("BLUE" #x5890E8 #x182858) ("PURPLE" #xA070D8 #x301850) ("BLACK" #x707088 #x181020)))
(defdata shirt-colors u8 (loop for (nil c) in *shirts* append (color-bytes (rgb-list c))))
(defdata kits (array u8 16 48)                  ; for each club the palettes at home and away, for three skins; 8 on are yours in another color
  (flet ((kit (color dark skins) (append (loop for s in skins append (color-bytes '(255 255 255) (rgb-list s) '(248 248 248) (rgb-list dark))) (loop for s in skins append (color-bytes '(255 255 255) (rgb-list s) (rgb-list color) (rgb-list dark))))))
    (append (loop for c in *clubs* append (kit (fourth c) (fifth c) (sixth c))) (loop for (nil c d) in *shirts* append (kit c d (sixth (first *clubs*)))))))
(defdata club-styles (array u8 8 2) (loop for c in *clubs* append (mapcar #'style (third c))))

(defroutine put-club ((c u8)) (:returns u8)
  "The name of a club; how long it is."
  (if (= c 0) (put-name (:%address club-name) 1 11) (put-row club-names c 12)))
(defroutine put-short ((c u8)) (if (= c 0) (put-name (:%address club-short) 1 3) (put-row club-shorts c 4)))
(defroutine put-person ((n u8)) (:returns u8) (put-row persons n 16))
(defroutine put-player ((who u8)) (:returns u8) (put-name (+ (:%address ps) (* (u16 who) 16)) 1 8))
(defdata place-names (array u8 10 2) (loop for p in *positions* append (padded p 2)))
(defroutine put-place ((n u8)) (when (= (put-row place-names n 2) 1) (put 32)))

(defroutine harder () (:returns i16) "The other clubs go easy on a new one, and learn a little each season." (min 4 (- (i16 (max season 1)) 3)))
(defroutine load-side ((side u8) (club u8) (starter u8))
  "Puts everybody of a club in place.  STARTER is 0 to 3, or 0 to 2."
  (let ((base (* side 16)))
    (setf (aref club-of side) club (aref up-next side) 0 (aref on-mound side) (+ base 12) (aref score side) 0 (aref hits side) 0 (aref errors side) 0)
    (dotimes (i 16)
      (let ((who (+ base i)))
        (setf (aref mine-is who) 255 (aref pitched who) 0 (aref g-ab who) 0 (aref g-h who) 0 (aref g-hr who) 0 (aref g-rbi who) 0 (aref g-sb who) 0 (aref line-score who) 0 (aref ps who 0) 0)))
    (dotimes (i 13)
      (when (/= i 9)
        (let ((slot (if (< i 9) i (+ i 2))) (who u8 0) (m u8 0))
          (setf who (+ base slot))
          (if (= club 0)
              (progn
                (setf m (if (< i 9) (aref order i) (+ 11 (logand (+ starter (- i 10)) 3))))
                (setf (aref mine-is who) m)
                (dotimes (k 9) (setf (aref ps who k) (aref persons (aref my-who m) k)))
                (setf (aref ps who +place+) (aref my-place m))
                (dotimes (k 6) (setf (aref ps who (+ k 10)) (aref my-numbers m k)))
                (when (>= i 10) (setf (aref pitched who) (aref tired (- m 11)))))
              (progn
                (setf m (+ (aref first-person club) (if (< i 9) i (+ 9 (u8 (rem (+ starter (- i 10)) 3))))))
                (dotimes (k 16) (setf (aref ps who k) (aref persons m k)))
                (when (= game-on 2) (dotimes (k 6) (setf (aref ps who (+ k 10)) (u8 (max 1 (min 15 (+ (i16 (aref ps who (+ k 10))) (harder))))))))))
          (when (< i 9) (setf (aref at-place (+ base (- (aref ps who +place+) 1))) who)))))
    (when (= club 0) (load-fourth base starter))))
(defroutine load-fourth ((base u8) (starter u8))
  "Your club has four pitchers."
  (let ((who (+ base 15)) (m (+ 11 (logand (+ starter 3) 3))))
    (setf (aref mine-is who) m (aref pitched who) (aref tired (- m 11)) (aref ps who +place+) 0)
    (dotimes (k 9) (setf (aref ps who k) (aref persons (aref my-who m) k)))
    (dotimes (k 6) (setf (aref ps who (+ k 10)) (aref my-numbers m k)))))
(defroutine place-everybody ((side u8))
  "After a change: who plays where."
  (let ((base (* side 16))) (dotimes (i 9) (setf (aref at-place (+ base (- (aref ps (+ base i) +place+) 1))) (+ base i)))))
