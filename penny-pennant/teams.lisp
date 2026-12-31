;;;; teams.lisp -- the eight clubs, everybody who plays for them, and everybody who might.
;;;;
;;;; A person has 16 bytes: a name of 8 letters; how they look (1 which of the two figures of the club, 2 and 4 the skin, 8 left-handed); the
;;;; position; and six numbers from 1 to 15.  For batters these are contact, power, running, defense, luck and prestige, and for pitchers speed, curve,
;;;; control, stamina, luck and prestige.

(in-package :gb-user)

(defparameter *positions* '("P" "C" "1B" "2B" "3B" "SS" "LF" "CF" "RF" "DH"))
(defun place-of (name) (position (string name) *positions* :test #'string=))

;;; short, full name, the two figures, color of the shirt, dark color, three skins, what the club is good at (six for batters, six for pitchers), and
;;; two lines about it
(defparameter *clubs*
  '(("PEN" "PENNIES"     (cap pony)      #xF07048 #x402038 (#xF8D0A8 #xD89860 #x985830) (4 4 4 4 4 3) (4 4 4 5 4 3) "THIS IS YOUR CLUB." "IT ISN'T MUCH YET.")
    ("HEM" "HEMLINERS"   (cap pony)      #xF890B8 #x602850 (#xF8D0A8 #xE8B088 #xC08050) (8 6 8 7 8 9) (6 9 8 7 8 9) "KANA'S FRIENDS, WITH" "THE BEST UNIFORMS.")
    ("TWI" "TIDES"       (cap cat)       #x60B8E0 #x183860 (#xF8D0A8 #xF0C098 #xA06840) (7 7 7 8 7 7) (7 7 8 9 7 7) "TWINBROOK'S OWN. IN" "BY THE LAST FERRY.")
    ("CAT" "NINE LIVES"  (cat cat)       #xF0A840 #x482818 (#xF8D8A8 #xC0C0C8 #xE09048) (7 5 13 10 12 8) (8 9 6 5 12 8) "QUICK, LUCKY, AND" "ASLEEP BY THE 7TH.")
    ("GRA" "THE GRANS"   (bun bun)       #xB888D8 #x382858 (#xF8D8C0 #xD8A070 #x905838) (13 6 2 8 11 8) (3 12 13 10 11 8) "THEY HAVE SEEN EVERY" "PITCH THERE IS.")
    ("BOT" "TIN CANS"    (robot robot)   #x90B8B0 #x203838 (#xF05838 #x58E8E0 #xF8E050) (9 11 6 11 2 8) (12 4 12 14 2 8) "NO LUCK AT ALL, BUT" "THE ARM NEVER TIRES.")
    ("NIT" "NIGHT SHIFT" (monster ghost) #x88C050 #x282040 (#xA8D870 #x98C8D8 #xD0A0D8) (7 14 6 7 9 10) (11 12 5 10 9 10) "THEY ONLY PLAY AT" "NIGHT. GUESS WHY.")
    ("OLD" "OLD GLORIES" (cap cap)       #xE05048 #x202848 (#xF8D0A8 #xD09060 #x804828) (12 12 9 12 9 13) (12 12 11 12 9 13) "CHAMPIONS SINCE" "ANYONE REMEMBERS.")))
(defconst +clubs+ 8)

;;; ---- those who are under contract --------------------------------------------------------------------------------------------------------------------------------------------------
;;; For each club nine batters in batting order, and three pitchers: name, figure, skin, hand, position, and what they are better or worse at than
;;; the club.

(defparameter *contracts*
  '((hem (kana 1 0 r 2b (3 0 3 1 1 2)) (yui 1 0 l ss (2 -2 0 3 0 0)) (ren 0 1 r cf (2 3 1 1 0 2)) (goro 0 1 r 1b (0 6 -4 -1 0 0)) (aya 1 0 l rf (1 2 0 -1 1 4)) (kenji 0 0 r 3b (0 1 -1 1 -2 -1)) (natsuki 1 1 r lf (0 1 4 1 0 0)) (kiki 1 0 l dh (0 1 0 -3 3 0)) (mika 1 0 r c (-1 0 -2 2 2 1))
     (kanzaki 1 0 r p (1 2 3 -1 -1 2)) (kuroda 0 0 r p (0 0 0 1 0 -2)) (hino 1 0 l p (-3 3 2 -1 2 -1)))
    (twi (tamsin 1 0 r cf (2 1 4 2 2 2)) (nell 0 0 l 2b (1 -1 2 1 0 0)) (wick 0 1 r 1b (0 5 -2 0 0 0)) (elwood 0 2 r lf (1 3 -2 -1 1 1)) (tim 0 0 r ss (2 1 1 2 1 2)) (jesse 0 1 l rf (0 1 2 0 0 0)) (tull 0 2 r 3b (0 2 0 1 -1 0)) (loveday 1 1 l dh (3 0 -4 -2 2 0)) (evans 0 0 r c (0 -1 -3 2 1 0))
     (marsh 0 2 r p (3 0 1 2 0 1)) (sartori 0 0 l p (-1 3 1 -1 0 0)) (fergus 0 1 r p (2 -2 -1 2 1 -1)))
    (cat (mittens 0 0 r 2b (2 -2 1 1 0 1)) (biscuit 0 2 l cf (2 0 2 2 0 0)) (tiger 0 2 r lf (1 6 0 0 0 3)) (smokey 0 1 r 1b (0 4 -2 0 0 0)) (socks 0 1 l ss (1 0 1 3 0 0)) (pepper 0 1 r rf (0 1 1 0 1 0)) (ginger 0 2 r 3b (0 1 0 0 0 0)) (chairman 0 0 l dh (-1 5 -8 -5 3 4)) (pudding 0 0 r c (-1 2 -6 1 1 0))
     (whiskers 0 0 r p (1 2 1 1 0 2)) (shadow 0 1 l p (3 0 -1 0 0 0)) (noodle 0 2 r p (-2 3 0 -1 1 0)))
    (gra (ethel 0 0 r 2b (2 -1 1 1 0 1)) (mabel 0 0 l cf (1 -1 2 1 0 0)) (dot 0 2 r 3b (1 3 0 1 0 1)) (big-bess 0 1 r 1b (0 8 -1 0 0 3)) (agnes 0 0 r lf (0 2 0 0 0 0)) (pearl 0 2 l ss (1 -2 2 3 1 1)) (winnie 0 1 r rf (0 0 0 0 1 0)) (hattie 0 0 l dh (0 3 -1 -4 0 0)) (olive 0 1 r c (-1 0 -1 3 0 0))
     (gertrude 0 0 r p (2 1 1 2 0 2)) (rosie 0 2 l p (0 2 0 0 1 0)) (nana-jo 0 1 r p (0 0 1 2 2 0)))
    (bot (sprocket 0 0 r ss (1 -2 4 1 0 0)) (bolt 0 1 l cf (1 -1 6 0 0 1)) (piston 0 2 r 1b (0 4 -2 0 0 1)) (diesel 0 0 r lf (-1 4 -2 -1 0 2)) (gizmo 0 1 r 2b (1 0 0 1 3 0)) (rivet 0 2 l 3b (0 1 0 1 0 0)) (toaster 0 1 r dh (-2 4 -4 -5 4 2)) (modem 0 0 l rf (0 0 1 0 0 0)) (crankey 0 1 r c (-1 0 -3 2 0 0))
     (cannon 0 0 r p (3 0 0 0 0 2)) (servo 0 1 l p (0 3 1 0 0 0)) (tick-tok 0 2 r p (-3 4 2 1 1 0)))
    (nit (igor 0 0 r 2b (2 -5 1 2 0 0)) (boo 1 1 l cf (2 -5 6 3 0 1)) (vlad 1 2 r ss (3 0 4 2 1 3)) (frank 0 0 r 1b (-1 1 -4 -1 0 3)) (wolfgang 0 2 r lf (0 0 3 0 0 1)) (morticia 1 2 l rf (1 -2 0 1 2 1)) (mummy 0 1 r 3b (-1 -1 -3 0 0 0)) (blob 0 0 l dh (0 0 -5 -6 1 0)) (casper 1 1 r c (0 -4 0 3 0 0))
     (count-k 1 2 l p (1 1 2 0 1 3)) (cyclops 0 1 r p (4 -4 -2 2 0 1)) (wraith 1 1 r p (-2 3 1 -1 0 0)))
    (old (ace 0 0 l 2b (1 -3 3 1 0 0)) (duke 0 1 r ss (2 -1 2 2 0 0)) (babe 0 0 l rf (2 3 -3 -1 2 2)) (hammer 0 2 r lf (1 3 0 0 0 2)) (joltin 0 0 r cf (2 1 3 2 0 1)) (moose 0 1 l 1b (0 2 -4 0 0 0)) (pops 0 2 r 3b (0 0 -1 2 1 0)) (lefty 0 1 l dh (0 1 -2 -4 0 0)) (yogi 0 0 r c (0 -1 -3 2 3 0))
     (cy 0 0 r p (2 1 2 3 0 2)) (satchel 0 2 r p (3 3 1 2 2 2)) (whitey 0 1 l p (-1 3 3 0 0 0)))))

(defun person-bytes (name figure skin hand place numbers)
  (append (padded (substitute #\Space #\- (string name)) 8) (list (+ figure (* 2 skin) (if (same hand 'l) 8 0)) (place-of place)) (mapcar (lambda (n) (max 1 (min 15 n))) numbers)))
(defparameter *persons*
  (loop for (nil . people) in *contracts* for club in (cdr *clubs*)
        append (loop for (name figure skin hand place more) in people
                     collect (person-bytes name figure skin hand place (mapcar #'+ (if (same place 'p) (eighth club) (seventh club)) more)))))
(unless (= (length *persons*) 84) (error "There are ~D people under contract" (length *persons*)))

;;; ---- free agents, eleven batters and four pitchers of whom start with your club ---------------------------------------------------------------------------------------------------------------
;;; name, figure, skin, hair in front and behind, its color, beard or glasses, and for the first of them where they play

(defconst +free-batters+ 32) (defconst +free-pitchers+ 16) (defconst +first-free+ 84)
(defparameter *hair-colors* '((black #x302838 #x606080) (brown #x704830 #xA87858) (red #xC04828 #xF08858) (blond #xF0C050 #xF8F0B0) (gray #xB0A8B0 #xF0E8F0) (pink #xE870A8 #xF8C0D8)))
(defparameter *free*
  '((penny 1 0 long tail red nil 2b) (hank 0 0 short nil brown nil cf) (rosa 1 1 part wavy black nil ss) (otto 0 0 bald nil gray beard 1b) (dee 1 2 bob bob black nil lf) (milo 0 1 spiky nil black specs rf) (june 1 0 bob bob blond nil 3b) (walt 0 0 neat nil gray specs c) (tasha 1 2 tail tail black nil dh) (gus 0 1 short nil brown beard c) (pip 0 0 spiky nil red nil rf)
    (lola 1 1 long long brown nil) (rex 0 2 short nil black nil) (ivy 1 0 part bun black specs) (bruno 0 1 neat nil black beard) (coral 1 0 long big pink nil) (dash 0 2 short nil black nil) (nora 1 0 tail tail brown nil) (tank 0 0 bald nil brown beard) (sky 1 1 bob bob blond nil) (felix 0 0 short nil blond specs) (maya 1 2 part wavy black nil)
    (jojo 0 1 spiky nil red nil) (greta 1 0 long bun blond nil) (samson 0 2 long nil black beard) (zoe 1 1 bob bob red specs) (earl 0 0 neat nil gray nil) (kit 0 2 spiky nil brown nil) (vera 1 0 part bun gray nil) (buck 0 1 short nil brown nil) (lark 1 2 long long black nil) (titan 0 0 short nil blond beard)
    (lou 0 0 short nil brown nil) (mabs 1 1 tail tail brown nil) (skip 0 2 neat nil black nil) (wren 1 0 bob bob red nil)
    (clint 0 0 neat nil gray beard) (yuna 1 1 long long black nil) (rocco 0 1 short nil black nil) (faye 1 0 part wavy blond nil) (ozzie 0 2 spiky nil black specs) (hazel 1 0 long bun brown specs) (stretch 0 0 short nil red nil) (indigo 1 2 bob bob pink nil) (knuckles 0 1 bald nil black beard) (aurora 1 0 long big pink nil) (bishop 0 2 neat nil gray nil) (comet 1 1 tail tail red nil)))
(unless (= (length *free*) 48) (error "There are ~D free agents" (length *free*)))
(setq *seed* 77)
(loop for (name figure skin nil nil nil nil place) in *free* for i from 0
      do (let* ((pitcher (>= i 32)) (n (if pitcher (- i 32) i)) (first (if pitcher 4 11)) (most (if pitcher 12 21))
                (level (if (< n first) 5 (+ 5 (/ (* 5 (- n first)) most)))) ; the later ones are better, and dearer
                (numbers (loop repeat 6 collect (+ (floor level) (- (chance (if (< n first) 4 7)) (if (< n first) 2 3))))))
           (when (= i 0) (setq numbers '(7 5 7 6 8 5)))  ; Penny owns the place
           (setq *persons* (append *persons* (list (person-bytes name figure skin (if (= (chance 3) 0) 'l 'r) (or place (if pitcher 'p 'dh)) numbers))))))
(defconst +persons+ (length *persons*))
(defdata persons (array u8 #.(length *persons*) 16) (flat *persons*))

;;; ---- faces ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

(defun face-asset (name)
  "400 bytes of tiles, 25 palettes, 6 or 7, and the 16 bytes of colors."
  (let* ((palettes (some-palettes (picture-heaps 40 40) 2)) (which nil)
         (tiles (loop for y from 0 below 40 by 8 append (loop for x from 0 below 40 by 8 append (let ((p (best-palette (tile-heap x y) palettes))) (push (+ p 6) which) (tile-bytes x y (nth p palettes)))))))
    (asset (list 'face name) (append tiles (nreverse which) (palette-bytes palettes)))))
(defparameter *skins* '((#xF8D0A8 #xD89878) (#xD89860 #xA86838) (#x985830 #x683818)))
(defun cap-on (color dark letter)
  "A baseball cap, drawn over the hair."
  (poly *ink* 7 14 8 6 13 1 27 1 32 6 33 14) (poly color 8 13 9 6 14 2 26 2 31 6 32 13) (poly *ink* 6 16 8 12 32 12 34 16) (poly dark 7 15 9 13 31 13 33 15)
  (when letter (small-letter #xF8F8F0 letter 17 4)))
(defun small-letter (c letter x y)
  (let ((rows (cdr (assoc letter '((#\H "1..1" "1..1" "1111" "1..1" "1..1") (#\T "1111" ".11." ".11." ".11." ".11.") (#\C ".111" "1..." "1..." "1..." ".111") (#\G ".111" "1..." "1.11" "1..1" ".11.") (#\B "111." "1..1" "111." "1..1" "111.") (#\N "1..1" "11.1" "1.11" "1..1" "1..1") (#\O ".11." "1..1" "1..1" "1..1" ".11.") (#\P "111." "1..1" "111." "1..." "1..."))))))
    (loop for r in rows for j from 0 do (loop for ch across r for i from 0 do (when (char= ch #\1) (box c (+ x i) (+ y j) 1 1))))))
(defun cat-ears (inner outer)
  (poly *ink* 6 14 7 0 17 6) (poly outer 8 12 8 3 15 7) (poly inner 9 10 9 5 13 7) (poly *ink* 34 14 33 0 23 6) (poly outer 32 12 32 3 25 7) (poly inner 31 10 31 5 27 7))

(loop for (name nil skin front behind hair more) in *free* for i from 0
      do (destructuring-bind (color gleam) (cdr (assoc hair *hair-colors*))
           (face :back (nth (mod (* i 5) 7) '(#xC8E0F8 #xF8E8C0 #xD8F0D0 #xF8D8E0 #xE0D8F8 #xC8F0F0 #xF8D8B8)) :skin (first (nth skin *skins*)) :shadow (second (nth skin *skins*))
                 :hair color :gleam gleam :front front :behind behind :cloth #xF07048 :trim #xF8F8F8 :mood (if (= (mod i 3) 0) 'glad 'calm) :eyes (nth (mod i 4) '(#x704838 #x4870A0 #x503828 #x408050))
                 :beard (and (eq more 'beard) color) :specs (and (eq more 'specs) (if (= (mod i 2) 0) 'round 'square)) :round (= (mod i 5) 3) :shoulders (if (member name '(tank titan bruno samson)) 3 0)))
         (face-asset i))
;; one face for each club, in the order of *CLUBS*
(face :back #xF8E8C0 :hair #xC04828 :gleam #xF08858 :front 'long :behind 'tail :cloth #xF07048 :mood 'glad :eyes #x408050 :extra (lambda () (cap-on #xF07048 #x402038 #\P))) (face-asset 'pen)
(face :back #xF8D8E0 :hair #x704830 :gleam #xA87858 :front 'long :behind 'long :cloth #xF890B8 :mood 'glad :eyes #x805030 :extra (lambda () (cap-on #xF890B8 #x602850 #\H))) (face-asset 'hem)
(face :back #xF8E0C0 :hair #x383040 :gleam #x685870 :front 'long :behind 'long :cloth #x60B8E0 :mood 'glad :eyes #x309060 :extra (lambda () (cap-on #x60B8E0 #x183860 #\T) (cat-ears #xD87030 #x383040))) (face-asset 'twi)
(face :back #xF8F0C8 :skin #xF8D8A8 :shadow #xC08850 :hair #xE09048 :gleam #xF8C080 :front 'none :cloth #xF0A840 :mood 'smug :round t :eyes #x60A040
      :extra (lambda () (cap-on #xF0A840 #x482818 #\C) (cat-ears #xF8B0A0 #xE09048) (poly *ink* 18 22 22 22 20 25) (loop for (x0 y0 x1 y1) in '((4 22 12 24) (4 28 12 26) (36 22 28 24) (36 28 28 26)) do (line *ink* x0 y0 x1 y1)))) (face-asset 'cat)
(face :back #xE8D8F8 :skin #xF8D8C0 :hair #xD8D0D8 :gleam #xF8F8F8 :front 'part :behind 'bun :cloth #xB888D8 :mood 'glad :old t :specs 'round :round t) (face-asset 'gra)
(new-canvas 40 40 #xD0F0E8)
(box *ink* 19 1 2 6) (oval #xF05838 19.5 2 2) (box *ink* 7 6 26 24) (box #xB8D0D0 8 7 24 22) (box #xF8F8F8 9 8 22 2) (box *ink* 10 12 20 7) (box #x58E8E0 12 13 5 5) (box #x58E8E0 23 13 5 5) (box *ink* 12 22 16 5) (loop for x from 13 below 28 by 4 do (box #xB8D0D0 x 23 2 3))
(box *ink* 4 13 3 8) (box *ink* 33 13 3 8) (box *ink* 15 30 10 3) (poly *ink* 3 40 6 33 34 33 37 40) (poly #x90B8B0 5 40 8 34 32 34 35 40) (small-letter *ink* #\B 18 35) (face-asset 'bot)
(face :back #x484070 :skin #xC8D0E8 :shadow #x8890B8 :hair #x282038 :gleam #x605880 :front 'neat :cloth #x88C050 :trim #x282040 :mood 'smug :eyes #xD02040
      :extra (lambda () (poly *ink* 20 6 25 8 20 15 15 8) (box #xF8F8F8 17 27 2 3) (box #xF8F8F8 23 27 2 3))) (face-asset 'nit)
(face :back #xF8E0B0 :skin #xE8B888 :shadow #xB87850 :hair #x504040 :gleam #x807070 :front 'short :cloth #xE05048 :mood 'stern :round t :shoulders 3
      :extra (lambda () (cap-on #xE05048 #x202848 #\O) (poly *ink* 12 25 20 23 28 25 30 28 20 26 10 28))) (face-asset 'old)
