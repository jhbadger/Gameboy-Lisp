;;;; rules.lisp -- the numbers of the game: kinds, moves, what each meidomon is good at, who lives where, things to buy, and every trainer.

(in-package :gb-user)

;;; ---- the nine kinds ---------------------------------------------------------------------------------------------------------------------------

(defparameter *kinds*
  ;; name, colors of its moves, strong against, weak against
  '((tidy   "TIDY"   ("#F8F8F8" "#C8B8C8" "#483850") () (silver))
    (hearth "HEARTH" ("#F8E060" "#F08030" "#A02820") (garden frost silver) (hearth suds))
    (suds   "SUDS"   ("#F8F8F8" "#70C0F8" "#2858A8") (hearth sweet) (suds garden))
    (garden "GARDEN" ("#D8F080" "#60B848" "#286038") (suds static) (garden hearth))
    (static "STATIC" ("#F8F8C0" "#F8D830" "#907020") (suds silver) (static garden))
    (frost  "FROST"  ("#F8F8F8" "#A8E0F8" "#5078B8") (garden night) (frost hearth))
    (night  "NIGHT"  ("#E0B8F8" "#8858B0" "#301848") (tidy night) (silver))
    (silver "SILVER" ("#F8F8F8" "#B0B0C8" "#505068") (night frost) (silver hearth))
    (sweet  "SWEET"  ("#F8F8F8" "#F8A0C0" "#A83860") (static tidy) (suds sweet))))
(defun kind (name) (or (position name *kinds* :key #'car :test #'same) (error "There is no kind ~S" name)))
(defdata kind-names (array u8 9 6) (loop for k in *kinds* append (padded (second k) 6)))
(defdata kind-colors (array u8 9 6) (loop for k in *kinds* append (apply #'color-bytes (third k))))
(defdata matchup (array u8 9 9) (loop for a in *kinds* append (loop for d in *kinds* collect (cond ((member (car d) (fourth a)) 4) ((member (car d) (fifth a)) 1) (t 2))))) ; in halves

;;; ---- moves ----------------------------------------------------------------------------------------------------------------------------------------
;;; Name of at most 10 letters, kind, power, how often it hits of 100, how often it can be used, and what else it does.

(defparameter *effects* '(none scorch drowse fluster brace guard dishearten expose mend drain quick recoil))
(defparameter *moves*
  '((nudge        tidy 40 100 35) (sweep-up "SWEEP UP" tidy 55 95 25) (quick-step "QUICK STEP" tidy 40 100 25 quick) (beat-rugs "BEAT RUGS" tidy 80 90 15) (spring-clean "BIG CLEAN" tidy 110 85 5 recoil)
    (tut-tut "TUT-TUT" tidy 0 100 25 dishearten) (roll-sleeves "SLEEVES UP" tidy 0 100 20 brace) (apron-up "APRON UP" tidy 0 100 20 guard) (tea-break "TEA BREAK" tidy 0 100 6 mend) (fluster tidy 0 85 15 fluster)
    (ember-pat "EMBER PAT" hearth 40 100 25) (hot-plate "HOT PLATE" hearth 60 95 20 scorch) (oven-blast "OVEN BLAST" hearth 85 90 12 scorch) (bonfire hearth 115 80 5)
    (splash suds 40 100 25) (scrub suds 60 100 20 expose) (rinse-cycle "RINSE OUT" suds 85 90 12) (great-wash "GREAT WASH" suds 115 80 5)
    (petal-toss "PETAL TOSS" garden 40 100 25) (prune garden 60 95 20) (root-tea "ROOT TEA" garden 55 100 12 drain) (thorn-waltz "ROSE WALTZ" garden 85 90 12) (full-bloom "FULL BLOOM" garden 115 80 5) (pollen garden 0 75 12 drowse)
    (static-zap "STATIC ZAP" static 40 100 25 fluster) (dust-spark "DUST SPARK" static 65 95 18 fluster) (thunder-mop "THUNDERMOP" static 95 85 8 fluster)
    (chill frost 40 100 25) (ice-tray "ICE TRAY" frost 65 95 18) (snow-globe "SNOW GLOBE" frost 95 85 8)
    (shush night 40 100 25 dishearten) (lights-out "LIGHTS OUT" night 65 95 18) (lullaby night 0 70 12 drowse) (midnight night 95 85 8) (borrow night 50 100 12 drain)
    (polish silver 0 100 20 guard) (spoon-tap "SPOON TAP" silver 45 100 25) (knife-work "KNIFE WORK" silver 70 95 15) (tick-tock "TICK TOCK" silver 60 100 15 quick) (grand-chime "BIG CHIME" silver 95 85 8)
    (sprinkles sweet 40 100 25) (sugar-rush "SUGAR RUSH" sweet 65 95 18) (cream-puff "CREAM PUFF" sweet 90 90 8) (sweet-nap "SWEET NAP" sweet 0 100 6 mend)
    (starlight sweet 100 95 8) (flail tidy 35 100 1 recoil)))
(defun move-number (name) (or (position name *moves* :key #'car :test #'same) (error "There is no move ~S" name)))
(defun move-parts (m) "Name, and the rest." (if (stringp (second m)) (cdr m) (cons (string-upcase (string (car m))) (cdr m))))
(defconst +moves+ (length *moves*))
(defconst +flail+ (move-number 'flail))
(defdata move-names (array u8 +moves+ 10) (loop for m in *moves* append (padded (car (move-parts m)) 10)))
(defdata move-data (array u8 +moves+ 5)         ; kind, power, hits, uses, effect
  (loop for m in *moves* append (destructuring-bind (name kind power hits uses &optional (effect 'none)) (move-parts m) (declare (ignore name)) (list (kind kind) power hits uses (position effect *effects*)))))

;;; ---- meidomon -------------------------------------------------------------------------------------------------------------------------------------
;;; Kind, heart, strength, guard, speed, how easily they answer a bell (255 at once), what they teach, and when they are promoted; the moves
;;; belong to the first of a line, and those after her learn the same ones.

(defparameter *species*
  '((cindling hearth 45 52 43 60 60 62 14) (cinderell hearth 60 66 58 78 45 142 28) (hearthelle hearth 78 90 76 100 30 210)
    (bubblet suds 48 48 60 44 60 62 14) (sudsette suds 62 64 78 58 45 142 28) (launderine suds 82 86 100 76 30 210)
    (sproutle garden 50 50 50 48 60 62 14) (trellisse garden 65 66 66 62 45 142 28) (rosalady garden 85 90 84 82 30 210)
    (dustbun tidy 40 42 38 52 255 50 15) (haretidy tidy 65 74 60 92 120 120)
    (chirpette tidy 38 45 36 58 255 50 16) (plumaid tidy 66 78 60 96 100 130)
    (kittea sweet 45 52 40 62 190 60 20) (purrlour sweet 68 82 62 98 90 140)
    (moppup suds 55 48 50 40 200 60 21) (mopdame suds 92 78 84 56 80 145)
    (truffette garden 48 52 55 30 200 58 20) (toadame garden 80 84 86 44 80 140)
    (honibuzz sweet 40 54 40 60 200 56 18) (regibee sweet 68 84 72 86 80 140)
    (fuzzap static 40 56 40 74 180 62 23) (staticia static 64 86 62 108 75 150)
    (puddina sweet 65 44 55 28 180 64 24) (parfaidy sweet 98 78 80 50 70 155)
    (flurrisse frost 50 56 50 56 170 66 27) (glaciella frost 76 90 80 80 60 165)
    (spoonette silver 45 58 66 36 170 64 26) (cutleria silver 66 96 98 62 60 160)
    (battine night 44 54 40 68 200 58 22) (nocturna night 70 88 64 102 70 150)
    (wispette night 42 62 44 66 150 66 30) (phantomaid night 68 96 70 92 50 168)
    (teakettie hearth 52 56 60 34 170 64 27) (samovara hearth 82 88 90 56 60 160)
    (tickette silver 44 60 56 58 160 66 28) (chronomaid silver 68 90 84 90 50 168)
    (chandeline hearth 70 88 72 74 75 150)
    (drakette hearth 88 100 84 92 30 200)
    (celestine sweet 105 105 100 105 12 230)))
(loop for s in *species* for l in *looks* do (unless (same (car s) (car l)) (error "~S and ~S should be the same" (car s) (car l))))
(defparameter *lessons*
  ;; the first of the line, and what is learned at which level
  '((cindling 1 nudge 6 ember-pat 9 tut-tut 12 quick-step 16 hot-plate 22 roll-sleeves 28 sweep-up 32 oven-blast 40 bonfire)
    (bubblet 1 nudge 6 splash 9 apron-up 11 sweep-up 16 scrub 22 tea-break 28 ice-tray 32 rinse-cycle 40 great-wash)
    (sproutle 1 nudge 6 petal-toss 9 pollen 11 root-tea 16 prune 22 roll-sleeves 28 beat-rugs 32 thorn-waltz 40 full-bloom)
    (dustbun 1 nudge 5 quick-step 9 tut-tut 13 sweep-up 19 roll-sleeves 25 beat-rugs 33 knife-work 40 spring-clean)
    (chirpette 1 nudge 4 tut-tut 8 quick-step 13 sweep-up 19 fluster 25 beat-rugs 32 roll-sleeves 38 spring-clean)
    (kittea 1 nudge 4 sprinkles 9 shush 14 quick-step 19 sugar-rush 25 borrow 31 roll-sleeves 37 cream-puff)
    (moppup 1 nudge 5 splash 10 apron-up 15 scrub 21 sweep-up 27 tea-break 33 rinse-cycle 41 great-wash)
    (truffette 1 nudge 4 petal-toss 8 pollen 13 root-tea 19 prune 26 lullaby 33 thorn-waltz 41 full-bloom)
    (honibuzz 1 nudge 4 sprinkles 9 fluster 14 petal-toss 18 sugar-rush 25 sweet-nap 31 prune 37 cream-puff)
    (fuzzap 1 quick-step 5 static-zap 10 tut-tut 15 sweep-up 20 dust-spark 27 roll-sleeves 35 thunder-mop)
    (puddina 1 nudge 5 sprinkles 11 apron-up 16 sugar-rush 22 sweet-nap 29 beat-rugs 36 cream-puff)
    (flurrisse 1 chill 8 tut-tut 14 quick-step 20 ice-tray 27 lullaby 34 snow-globe)
    (spoonette 1 spoon-tap 7 polish 14 sweep-up 20 knife-work 27 roll-sleeves 35 grand-chime)
    (battine 1 nudge 5 shush 10 quick-step 15 borrow 21 lights-out 28 fluster 35 midnight)
    (wispette 1 shush 8 fluster 15 borrow 21 lights-out 27 lullaby 34 midnight 40 snow-globe)
    (teakettie 1 nudge 5 ember-pat 11 apron-up 16 hot-plate 22 tea-break 28 scrub 34 oven-blast)
    (tickette 1 spoon-tap 8 tut-tut 14 tick-tock 21 polish 27 lullaby 34 grand-chime)
    (chandeline 1 ember-pat 10 shush 18 hot-plate 24 lights-out 32 oven-blast 40 midnight)
    (drakette 1 ember-pat 12 roll-sleeves 18 hot-plate 25 beat-rugs 33 oven-blast 41 bonfire)
    (celestine 1 sprinkles 20 sweet-nap 30 cream-puff 35 snow-globe 40 starlight)))
(defdata species-names (array u8 +species+ 10) (loop for l in *looks* append (padded (string-upcase (string (car l))) 10)))
(defparameter *line-of* (let ((line -1)) (loop for s in *species* do (when (assoc (car s) *lessons* :test #'same) (incf line)) collect line)))
(defdata species-data (array u8 +species+ 9)    ; kind, four sums, bell, lesson, level of promotion or 0, line
  (loop for (name kind hp a d s bell teaches up) in *species* for line in *line-of* append (list (kind kind) hp a d s bell teaches (or up 0) line)))
(defparameter *lesson-bytes* (loop for (nil . l) in *lessons* collect (append (loop for (level m) on l by #'cddr append (list level (move-number m))) (list 255))))
(defdata lessons u8 (flat *lesson-bytes*))
(defdata lesson-start u16 (running *lesson-bytes*))
(deftexts species-words
  "Warms cold hands for|a living." "She has never once|burned the toast." "Keeps the great fire|of an old house."
  "Blows bubbles when|she is nervous." "Folds sheets out of|river water." "Commands the tide,|and all the laundry."
  "Waters herself, then|the plants." "Her basket grows its|own handles." "Every rose in the|city bows to her."
  "Born under a bed.|Likes it there." "Sweeps so fast that|the dust applauds." "Wakes the house at|five. All of it." "Dusts the tops of|things nobody sees."
  "Will bring the tea.|May knock it over." "Pours without a drop|spilt. Purrs a bit." "Shakes herself dry|on the clean floor." "Her hair has cleaned|nine ballrooms."
  "Lives in the cellar.|Smells of rain." "Gives advice nobody|asked for." "Puts honey in all of|it. All of it." "Runs a kitchen of|four hundred." "Rubs her slippers on|carpets, on purpose."
  "Can light a house by|cross words alone." "Wobbles when she is|told a secret." "Seven layers, and a|cherry for courage." "Leaves a cold spot|and a folded napkin."
  "Keeps the ice house.|And her temper." "Counts the silver.|Counts it again." "One look, and the|table is laid." "Hangs up her apron|upside down."
  "Turns down the beds|of the whole night." "A house once had a|maid. It still does." "You hear the keys,|and nobody is there." "Whistles whenever|there is good news." "Serves forty cups|without a refill."
  "Is never late. Is|never early either." "Every clock in town|waits for her nod." "Reads aloud by her|own light." "Guards a hoard of|very clean spoons." "Came down one night|to see who sweeps.")

;;; ---- things -----------------------------------------------------------------------------------------------------------------------------------------

(defparameter *things*
  '((brass-bell 100) (silver-bell 300) (gold-bell 700) (scone 60) (cream-cake 200) (royal-tea 500) (mint-drop 80) (strong-coffee 400) (lavender 150) (taxi-ticket 100)))
(defconst +things+ (length *things*))
(defun thing (name) (or (position name *things* :key #'car :test #'same) (error "There is no ~S to buy" name)))
(defdata thing-names (array u8 +things+ 13) (loop for (n) in *things* append (padded (substitute #\Space #\- (string-upcase (string n))) 13)))
(defdata thing-price u16 (mapcar #'second *things*))
(deftexts thing-words "Ring it: a wild one|may come with you." "Rings clearer than|brass." "Few can resist it." "Gives back 30 heart." "Gives back 80 heart." "All heart, and cures|everything."
  "Cures scorch, sleep|and fluster." "Wakes the fainted,|with half her heart." "Wild ones keep away|for 100 steps." "Back to where you|last had a rest.")

;;; ---- who lives where --------------------------------------------------------------------------------------------------------------------------------
;;; Six who may come, each as often, and from which level to which.

(defparameter *zones*
  '((city    "TEACUP CITY"     1) (meadow  "DAISY MEADOW"  2 (2 5) dustbun dustbun chirpette chirpette kittea honibuzz)
    (wood    "WHISPER WOOD"    2 (5 9) truffette truffette teakettie battine honibuzz sproutle)
    (lake    "MIRROR LAKE"     2 (11 15) moppup moppup fuzzap puddina honibuzz bubblet)
    (scree   "RUSTY SCREE"     2 (15 19) spoonette teakettie teakettie tickette fuzzap cindling)
    (snow    "LINEN FIELDS"    2 (20 24) flurrisse flurrisse flurrisse tickette moppup drakette)
    (garden  "MOONLIT MAZE"    5 (24 29) wispette wispette nocturna toadame chandeline parfaidy)
    (cavern  "OLD CELLARS"     5 (17 21) battine battine spoonette tickette teakettie chandeline)
    (rooms   ""                1) (contest "" 1)))
(defun zone (name) (or (position name *zones* :key #'car :test #'same) (error "There is no zone ~S" name)))
(defdata zone-names (array u8 10 14) (loop for z in *zones* append (padded (second z) 14)))
(defdata zone-song u8 (mapcar #'third *zones*))
(defdata zone-wild (array u8 10 8) (loop for (nil nil nil levels . who) in *zones* append (if levels (append (list (first levels) (- (1+ (second levels)) (first levels))) (mapcar #'species who)) (loop repeat 8 collect 0))))

;;; ---- trainers -------------------------------------------------------------------------------------------------------------------------------------------
;;; Name of at most 18 letters, figure, coins for each level of the last, and the team.  RIVAL-0 to 2 are the forms of the one Basil chose.

(defparameter *trainers*
  '((basil-1  "BASIL"             basil    20 (rival-0 5))
    (daisy    "PICNICKER DAISY"   girl     12 (dustbun 4) (chirpette 4))
    (tom      "ERRAND BOY TOM"    boy      12 (kittea 5))
    (hugo     "ERRAND BOY HUGO"   boy      12 (chirpette 7) (dustbun 7))
    (ivy      "PICNICKER IVY"     girl     12 (truffette 8) (honibuzz 8))
    (otto     "RETIRED OTTO"      elder    16 (battine 9) (truffette 10))
    (nell     "GARDENER NELL"     girl     14 (truffette 9) (sproutle 10))
    (fern     "HEAD GARDENER FERN" fern    50 (truffette 9) (honibuzz 10) (trellisse 12))
    (basil-2  "BASIL"             basil    24 (chirpette 13) (kittea 13) (rival-1 15))
    (finn     "ANGLER FINN"       angler   16 (moppup 14) (moppup 14))
    (lucy     "LADY LUCY"         lady     30 (kittea 15) (puddina 15))
    (gil      "ANGLER GIL"        angler   16 (bubblet 14) (fuzzap 16))
    (rose     "PICNICKER ROSE"    girl     14 (haretidy 16) (honibuzz 15))
    (page     "BATHER PAGE"       skater   18 (moppup 16) (sudsette 16))
    (marina   "BATHMASTER MARINA" marina   50 (moppup 18) (sudsette 18) (mopdame 21))
    (rocco    "CLIMBER ROCCO"     climber  18 (spoonette 18) (teakettie 18))
    (grunt-1  "GRIME GRUNT"       grunt    18 (battine 19) (truffette 19))
    (grunt-2  "GRIME GRUNT"       grunt    18 (toadame 20) (battine 20))
    (grunt-3  "GRIME GRUNT"       grunt    18 (fuzzap 20) (spoonette 20) (battine 20))
    (baron-1  "BARON GRIME"       baron    50 (nocturna 23) (toadame 22) (samovara 24))
    (effie    "SKATER EFFIE"      skater   20 (flurrisse 23) (flurrisse 24))
    (bruno    "CLIMBER BRUNO"     climber  20 (tickette 24) (teakettie 24))
    (page-2   "SKATER JUNE"       skater   20 (staticia 25))
    (klaus    "ICE BUTLER KLAUS"  klaus    50 (flurrisse 26) (cutleria 27) (glaciella 29))
    (basil-3  "BASIL"             basil    28 (plumaid 27) (purrlour 27) (fuzzap 26) (rival-2 30))
    (dora     "LADY DORA"         lady     34 (parfaidy 28) (purrlour 28))
    (grunt-4  "GRIME GRUNT"       grunt    20 (nocturna 28) (toadame 28))
    (alfred   "GENTLEMAN ALFRED"  gent     34 (chandeline 29) (chronomaid 29))
    (mabel    "RETIRED MABEL"     lady     24 (wispette 28) (wispette 29) (toadame 29))
    (percy    "GENTLEMAN PERCY"   gent     34 (samovara 30) (staticia 30))
    (vesper   "MADAM VESPER"      vesper   50 (nocturna 31) (chandeline 32) (phantomaid 34))
    (baron-2  "BARON GRIME"       baron    50 (toadame 33) (nocturna 34) (mopdame 34) (samovara 35))
    (basil-4  "BASIL"             basil    40 (plumaid 35) (purrlour 35) (staticia 35) (rival-2 37))
    (rosalind "ROSALIND" rosalind 99 (regibee 37) (cutleria 38) (parfaidy 38) (chronomaid 39) (drakette 41))))
(defconst +trainers+ (length *trainers*))
(defun trainer (name) (or (position name *trainers* :key #'car :test #'same) (error "There is no trainer ~S" name)))
(defdata trainer-names (array u8 +trainers+ 20) (loop for t* in *trainers* append (padded (second t*) 20)))
(defdata trainer-data (array u8 +trainers+ 13)  ; portrait, coins, and up to five with their levels, 255 after the last
  (loop for (nil nil figure coins . team) in *trainers*
        append (let ((l (append (list (figure figure) coins)
                                (loop for (who level) in team append (list (case (position who '(rival-0 rival-1 rival-2) :test #'same) (0 250) (1 251) (2 252) (t (species who))) level)))))
                 (append l (loop repeat (- 13 (length l)) collect 255)))))
