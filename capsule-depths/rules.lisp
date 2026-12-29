;;;; rules.lisp -- every number of the game: what the twelve can do, their magic, the bosses, and what Mika sells.

(in-package :gb-user)

;;; ---- the twelve ---------------------------------------------------------------------------------------------------------------------------------
;;; name, hearts, speed in sixteenths of a pixel; what they throw, how strong it is, how fast (pixels a frame), how long it flies (frames), how
;;; many frames from one to the next, and what it does: 1 goes through monsters, 2 comes back, 4 three at once, 8 goes through walls.
(defparameter *heroes*
  '((tim     16 18 tennis-ball 3 3 22 26 2 "Tennis ball"   "It comes back.")
    (tamsin  20 17 rolling-pin 5 3 13 24 1 "Rolling pin"   "Short, but hard.")
    (kerensa 13 19 music-note  2 2 52 17 8 "Song"          "Through any wall.")
    (pell    12 15 index-card  1 4 36  8 0 "Index cards"   "Fast and tidy.")
    (sartori 14 17 heartbeat   3 2 46 24 1 "Heartbeat"     "Right through them.")
    (fergus  24 15 ginger      6 3 24 30 0 "Gingerbread"   "It didn't rise.")
    (kana    16 19 button      2 4 26 13 0 "Buttons"       "Quick and bright.")
    (kenji   15 16 pad-spark   2 3 40 16 0 "Game pad"      "Steady hands.")
    (yui     12 17 pen         4 4 44 25 0 "Pens"          "She has eleven.")
    (ren     17 17 dumpling    2 3 20 22 4 "Dumplings"     "Three at a time.")
    (natsuki 16 24 sneaker     2 4 18 17 2 "Running shoes" "Nobody is faster.")
    (aya     14 18 needle      2 4 28 15 1 "Needles"       "Through everything.")))
(defun hero (name) (or (position name *heroes* :key #'car :test #'same) (error "~S isn't a hero" name)))
(unless (equal (mapcar (lambda (h) (string (car h))) *heroes*) (mapcar (lambda (p) (string (car p))) (subseq *people* 0 12))) (error "The heroes are not in the order of *PEOPLE*"))
(defdata hero-data (array u8 12 8) (loop for (nil hp speed shape might fast far often flags) in *heroes* append (list hp speed (shape-number shape) might fast far often flags)))
(defdata weapon-names (array u8 12 14) (loop for h in *heroes* append (padded (nth 9 h) 14)))
(defdata weapon-words (array u8 12 21) (loop for h in *heroes* append (progn (when (> (length (nth 10 h)) 19) (error "Too long: ~S" h)) (padded (nth 10 h) 21))))

;;; ---- magic ----------------------------------------------------------------------------------------------------------------------------------------
;;; Everybody has a gentle spell, which takes a cup of tea, and a bold one, which takes a coffee.  Kana has three of each, one after another,
;;; because she changes her clothes.  What a spell does is a list of these, with how much; times are in quarters of a second:
;;;   heal hearts, guard nothing hurts, haste faster, power stronger, hush monsters stand still, flee they run away, hurt all of them lose
;;;   hearts, ring eight things fly out, buns the small ones turn into something to eat, pick the strongest one loses hearts, regen hearts come
;;;   back slowly, ram whoever is touched gets hurt, dress a color to wear
(defparameter *effects* '(heal guard haste power hush flee hurt ring buns pick regen ram dress))
(defparameter *dresses* '("#F8D820" "#282030" "#A8D0F8" "#F0C8A0" "#F8F8F8" "#D83040"))
(defparameter *spells*
  '((tim      gentle "Null result"    flake      "Nothing happens." "To you, that is."          (guard 20))
    (tim      bold   "Snow day"       flake      "Everything stops" "for the weather."          (hush 14 hurt 4))
    (tamsin   gentle "Hot biscuits"   bun        "Small monsters turn" "into breakfast."        (buns 1 heal 4))
    (tamsin   bold   "Eight layers"   cake-layer "Smith Island cake," "in all directions."    (ring 9 power 10))
    (kerensa  gentle "Falling tide"   music-note "Washes them away" "and does you good."        (flee 12 heal 9))
    (kerensa  bold   "High note"      music-note "Hold on to" "your glasses."                   (hurt 10))
    (pell     gentle "Shhh!"          index-card "She was a librarian" "for forty years."       (hush 28))
    (pell     bold   "Withdrawn"      index-card "Takes out the one" "that is misfiled."     (pick 34))
    (sartori  gentle "Steady rhythm"  big-heart  "Hearts come back," "beat by beat."            (regen 50))
    (sartori  bold   "Clear!"         bolt       "Everybody stand" "back. Zap!"                 (hurt 6 hush 6 pick 10))
    (fergus   gentle "Bagpipes"       music-note "They run. You feel" "ten feet tall."          (flee 20 power 20))
    (fergus   bold   "Collapse"       ginger     "His gingerbread" "house comes down."          (ring 7 hurt 5))
    (kenji    gentle "Healer main"    big-heart  "He's got you." "He always has."               (heal 26))
    (kenji    bold   "Burnt soup"     smoke      "The smoke alarm" "is the timer."              (hurt 6 flee 9))
    (yui      gentle "Haiku"          pen        "Five, seven, five." "They all sit down." (hush 16 regen 14))
    (yui      bold   "Last line"      pen        "It goes straight to" "the biggest heart."     (pick 26 hurt 3))
    (ren      gentle "Hot soup"       big-heart  "For whoever came in" "out of the rain."       (heal 14 power 18))
    (ren      bold   "Flambe"         flame      "Stand back from" "the stove."                 (ring 8 hurt 3))
    (natsuki  gentle "Second wind"    star       "Just when it seemed" "to be over."         (haste 36 heal 7))
    (natsuki  bold   "Hill sprints"   star       "Through them." "Not round them."              (ram 16 haste 16 guard 16))
    (aya      gentle "The big coat"   scissors   "Six buttons, and" "room to grow."             (guard 14 heal 8 dress 2))
    (aya      bold   "On the bias"    scissors   "Sharp, and" "beautifully cut."                (ring 8 power 16))
    (kana     gentle "Raincoat"       button     "Yellow. Nothing" "gets through."              (guard 24 dress 1))
    (kana     bold   "Ribbon Maid"    big-heart  "Moe moe kyun!" "Works on monsters."        (hurt 9 heal 3 dress 2))
    (kana     gentle "Cloud pajamas"  big-heart  "So soft that" "everyone nods off."            (hush 20 regen 20 dress 3))
    (kana     bold   "Party dress"    star       "It twirls. Get out" "of the way."             (ring 9 dress 6))
    (kana     gentle "Gym kit"        star       "Mika's old one." "It's lucky."                (haste 30 heal 9 dress 5))
    (kana     bold   "Oak armor"      star       "Eight feet tall," "in her heart."             (ram 18 guard 18 power 18 dress 4))))
(defconst +spells+ (length *spells*))
;; The two spells of hero H are at SPELL-OF; the wardrobe of Kana goes on from there.
(defdata spell-of u8 (loop for h in *heroes* append (list (position-if (lambda (s) (and (same (first s) (car h)) (same (second s) 'gentle))) *spells*) (position-if (lambda (s) (and (same (first s) (car h)) (same (second s) 'bold))) *spells*))))
(defdata spell-names (array u8 +spells+ 14) (loop for s in *spells* append (padded (third s) 14)))
(defdata spell-words (array u8 +spells+ 44) (loop for s in *spells* append (progn (when (> (max (length (fifth s)) (length (sixth s))) 19) (error "Too long: ~S" s)) (append (padded (fifth s) 22) (padded (sixth s) 22)))))
(defdata spell-data (array u8 +spells+ 14)
  (loop for s in *spells*
        append (progn (loop for e in (seventh s) by #'cddr do (unless (member e *effects* :test #'same) (error "No spell does ~S" e)))
                      (cons (shape-number (fourth s)) (loop for e in *effects* collect (or (getf (seventh s) e) 0))))))
(defdata dress-colors (array u8 6 2) (flat (mapcar #'color-bytes *dresses*)))
(defgbmacro effect (name) (1+ (position name *effects* :test #'same)))

;;; ---- the bosses -----------------------------------------------------------------------------------------------------------------------------------
;;; hearts, how they move (0 hop after the hero, 1 from side to side, 2 appear somewhere else, 3 charge, 4 walk slowly, 5 stay), how much they
;;; hurt, what they throw, how often, and how: 1 at the hero, 2 all round, 4 three at once, 8 a small monster now and then.
(defparameter *boss-rules*
  '((umbrella "THE GREAT UMBRELLA" 90 0 2 drop 70 2) (raccoon "THE BORROWED TEETH" 130 3 3 ring 60 4) (mannequin-queen "THE WINDOW QUEEN" 170 1 3 pin 46 5)
    (blank "THE BLANK" 190 2 4 bit 54 3) (ironbark "IRONBARK" 220 3 4 ice 56 6) (machine "THE MACHINE" 250 5 5 orb 40 15)))
(unless (every #'same (mapcar #'car *bosses*) (mapcar #'car *boss-rules*)) (error "The bosses are in another order"))
(defdata boss-data (array u8 +bosses+ 6) (loop for (nil nil hp move hurt shot often how) in *boss-rules* append (list hp move hurt (shape-number shot) often how)))
(defdata boss-names (array u8 +bosses+ 20) (loop for (nil name) in *boss-rules* append (padded name 20)))

;;; ---- the shop -------------------------------------------------------------------------------------------------------------------------------------
(defparameter *wares*                           ; name, price, the most one can have
  '(("Cup of tea" 12 9) ("Strong coffee" 15 9) ("Packed lunch" 40 3) ("Warm lining" 90 3) ("Sharper edge" 120 3) ("Let-down hem" 100 3)))
(defdata ware-names (array u8 6 14) (loop for w in *wares* append (padded (first w) 14)))
(defdata ware-data (array u8 6 2) (loop for w in *wares* append (cdr w)))
(defparameter *ware-words* '("For gentle magic." "For bold magic." "Gets you up again." "Monsters hurt less." "You hurt them more." "Four more hearts."))
(defdata ware-words (array u8 6 20) (loop for w in *ware-words* append (padded w 20)))

(defdata place-names (array u8 7 18) (loop for n in '("TANUKI ALLEY" "STORM DRAINS" "PETAL BY NIGHT" "HALCYON SERVER" "MOONVEIL KEEP" "THE MACHINE" "LANTERN ROW") append (padded n 18)))
(defdata place-needs u8 '(0 0 2 2 4 5) :near t)
