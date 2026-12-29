;;;; story.lisp -- everything that is said, and who stands where.
;;;;
;;;; A script is a list of steps:
;;;;   (say "NAME" "words")            a speech; long ones become several pages
;;;;   (ask "NAME" "words" yes [no])   the same, with YES and NO after it; YES and NO are lists of steps
;;;;   (when flag steps [steps])       by whether something has happened
;;;;   (set flag) (give thing n) (coins n) (battle trainer) (friendly trainer) (heal) (shop) (trunk) (choose) (meid species level) (wild species level) (finale)

(in-package :gb-user)

;;; What has happened: first who has been beaten, then these.
(defparameter *flags* '(chosen crest-1 crest-2 crest-3 crest-4 champion gift-tickets gift-bells gift-pudding celestine-met mum-gift))
(defun flag (name)
  (or (position name *trainers* :key #'car :test #'same)
      (let ((n (position name *flags* :test #'same))) (and n (+ 40 n)))
      (error "There is no flag ~S" name)))
(defconst +chosen+ (flag 'chosen)) (defconst +crest-1+ (flag 'crest-1)) (defconst +champion+ (flag 'champion))

(defun wrap (text wide lines)
  "TEXT as pages of LINES lines, with line feeds between lines and form feeds between pages."
  (let ((rows nil) (row ""))
    (dolist (w (words-of text))
      (when (> (length w) wide) (error "~S is too long for a line" w))
      (if (and (plusp (length row)) (> (+ (length row) 1 (length w)) wide))
          (progn (push row rows) (setq row w))
          (setq row (if (zerop (length row)) w (concatenate 'string row " " w)))))
    (push row rows)
    (loop for r in (reverse rows) for i from 0
          append (append (when (> i 0) (list (if (= (mod i lines) 0) 12 10))) (map 'list #'char-code r)))))
(defun speech (name text) (append (map 'list #'char-code name) (list 0) (wrap text 18 4) (list 0)))
(defun two (n) (list (logand n 255) (ash n -8)))
(defun assemble (steps) (loop for s in steps append (assemble-step s)))
(defun branch (head yes no)
  "HEAD, how far to go if not, YES, and NO."
  (let* ((n (assemble no)) (y (append (assemble yes) (when n (cons 12 (two (length n))))))) (append head (two (length y)) y n)))
(defun assemble-step (s)
  (destructuring-bind (what &rest r) s
    (ecase (position what '(end say ask set when give battle heal shop meid choose trunk jump coins finale wild friendly) :test #'same)
      (1 (cons 1 (speech (first r) (second r))))
      (2 (branch (cons 2 (speech (first r) (second r))) (third r) (fourth r)))
      (3 (list 3 (flag (first r))))
      (4 (branch (list 4 (flag (first r))) (second r) (third r)))
      (5 (list 5 (thing (first r)) (second r)))
      (6 (list 6 (trainer (first r)))) (16 (list 16 (trainer (first r))))
      (7 (list 7)) (8 (list 8)) (10 (list 10)) (11 (list 11)) (14 (list 14))
      (9 (list 9 (species (first r)) (second r))) (15 (list 15 (species (first r)) (second r)))
      (13 (cons 13 (two (first r)))))))

(defun duel (trainer name before won after &rest more)
  "Somebody who wants a battle, once."
  `((when ,trainer ((say ,name ,after)) ((say ,name ,before) (battle ,trainer) (say ,name ,won) ,@more))))
(defun rest-stop (words) `((ask "HOSTESS" ,words ((heal) (say "HOSTESS" "There. Pressed, brushed and full of cake. Off you go!")) ((say "HOSTESS" "The kettle is always on.")))))

;;; Place, x, y, way (0 down, 1 up, 2 left, 3 right), figure or NIL for a thing to look at, script, and :IF or :UNLESS a flag, :SEES how far a
;;; trainer sees.
(defparameter *actors*
  `(;; ---- home
    (home 5 3 0 mum
     ((when champion ((say "MUM" "My own child, champion of the Manor! And you still don't make your bed."))
        ((when chosen
           ((when mum-gift ((say "MUM" "Rest whenever you like, dear.") (heal))
              ((say "MUM" "So you two have found each other! She looks hungry. Take these scones. They work on you as well.") (give scone 3) (set mum-gift))))
           ((say "MUM" "Good morning! Professor Earlgrey has asked for you. The laboratory is the long blue roof, just south of here.")))))))
    (home 0 1 1 nil ((ask "" "Your own bed. Lie down a while?" ((heal)) ())))
    (home 7 3 3 nil ((trunk)))
    ;; ---- the laboratory
    (lab 5 2 0 professor
     ((when champion ((say "PROFESSOR" "Champion! They say a star comes down at night, up in the Linen Fields. I am too old for snow. Would you look?"))
        ((when chosen ((say "PROFESSOR" "Weaken a wild one, then ring a bell. She'll come if she likes the sound of it. Four crests open the Manor. Bon voyage!"))
           ((say "PROFESSOR" "Ah, there you are! Welcome. I am Professor Earlgrey, and I study MEIDOMON.")
            (say "PROFESSOR" "Little spirits of the household! They light our fires and dust our stairs, and nothing makes them prouder than a good battle.")
            (say "PROFESSOR" "Three young ones are looking for a trainer today. Choose the one you like. She'll have to like you too, but they usually do.")
            (choose) (set chosen)
            (say "PROFESSOR" "Splendid! Here are five brass bells. Ring one, and a wild meidomon may come along with you.") (give brass-bell 5)
            (say "BASIL" "Hey! Then I'll have the one that beats yours. No hard feelings! Let's try them out!")
            (friendly basil-1)
            (say "BASIL" "Ha! We'll see who gets into the Manor first. Smell you later! ...No, that came out wrong.")
            (say "PROFESSOR" "The meadow is out by the west gate. Four masters hold the four crests. Bring them all, and the Grand Manor will open its doors.")))))))
    (lab 7 5 2 basil ((say "BASIL" "The Professor's been polishing those three bells all morning. Hurry UP!")) :unless chosen)
    (lab 1 7 1 nil ((say "" "A statue of the first meidomon. Somebody dusts it every day. Nobody has seen who.")))
    ;; ---- the tea room
    (tearoom 3 1 0 hostess ((ask "HOSTESS" "Welcome to the Tea Room! Shall we look after your meidomon?" ((heal) (say "HOSTESS" "All fresh again! Come back soon.")) ((say "HOSTESS" "Then do try the lemon cake.")))))
    (tearoom 7 2 0 nil ((trunk)))
    (tearoom 5 4 2 gent ((say "GENTLEMAN" "That trunk in the corner is magic. Put a meidomon in here, take her out at home. I don't ask how. One mustn't.")))
    ;; ---- the shop
    (shop 1 1 0 clerk ((say "CLERK" "Bells, cakes, coffee! What can I get you?") (shop)))
    (shop 6 3 2 lady ((say "LADY" "Silver bells sing sweeter than brass. And always ring for a TIRED one. It's only manners.")))
    ;; ---- houses
    (house-a 2 3 0 elder
     ((when gift-tickets ((say "OLD MAN" "Use a ticket, and you're back in the tea room with your shoes on."))
        ((say "OLD MAN" "I drove the city's only taxi for fifty years. Never once found the meadow. Here, have my last tickets.") (give taxi-ticket 3) (set gift-tickets)))))
    (house-b 4 3 0 lady
     ((when gift-bells ((say "LADY" "Do they ring nicely?"))
        ((when crest-1 ((say "LADY" "A crest already? My! These were my wedding bells. They ought to ring for somebody.") (give silver-bell 3) (set gift-bells))
           ((say "LADY" "Come back when you have your first crest. I like a trainer with prospects.")))))))
    (house-c 4 2 0 mum
     ((when gift-pudding ((say "BAKER" "Is she eating well? She IS eating well. I can see that."))
        ((say "BAKER" "This little one wobbled out of my oven. A pudding with opinions! She wants to see the world.")
         (ask "BAKER" "Will you take her with you?" ((meid puddina 10) (set gift-pudding)) ((say "BAKER" "She'll wait. She's setting.")))))))
    ;; ---- the city
    (world 27 31 3 guard ((say "GUARD" "Out there without a meidomon? Not on my shift. See the Professor first: the long blue roof in the south-west.")) :unless chosen)
    (world 40 44 1 guard ((say "GUARD" "The lake road is slippery. I may only let you by with the LEAF CREST, from the Whisper Wood in the north-west.")) :unless crest-1)
    (world 49 22 0 guard ((say "GUARD" "Falling rocks! Nobody goes up without the WAVE CREST, from the pavilion on the lake.")) :unless crest-2)
    (world 54 31 2 guard ((say "GUARD" "It's always midnight behind this gate. I'd need to see the ICE CREST, from high up in the Linen Fields.")) :unless crest-3)
    (world 40 28 0 guard ((say "GUARD" "The Grand Manor opens for those with all four crests.")) :unless crest-4)
    (world 41 28 0 guard ((say "GUARD" "I once got in without a crest. I was delivering a piano.")) :unless crest-4)
    (world 33 33 0 boy ((say "BOY" "Hearth beats garden, garden beats suds, suds beat hearth! And EVERYTHING beats doing homework.")))
    (world 47 33 2 lady ((say "LADY" "Meidomon who grow up get a promotion. You can tell by the headdress.")))
    (world 36 41 3 girl ((say "GIRL" "Hold B to run! Mum says it's rude, but it's FAST.")))
    (world 50 42 2 gent ((say "GENTLEMAN" "Night fears silver, silver fears the hearth, and I fear my wife. A complete education.")))
    (world 28 30 0 nil ((say "" "WEST GATE. Daisy Meadow, and the Whisper Wood beyond.")))
    (world 42 42 0 nil ((say "" "SOUTH GATE. Mirror Lake.")))
    (world 48 30 0 nil ((say "" "NORTH GATE: the mountain. EAST GATE: the Moonlit Maze.")))
    (world 40 34 1 nil ((say "" "The fountain of Teacup City. The coins at the bottom have been polished.")))
    (world 41 34 1 nil ((say "" "The fountain of Teacup City. The coins at the bottom have been polished.")))
    ;; ---- the meadow
    (world 24 30 0 nil ((say "" "DAISY MEADOW. In tall grass, wild meidomon may jump out. Please say hello.")))
    (world 9 28 0 nil ((say "" "North: WHISPER WOOD. The lodge of Fern, Head Gardener.")))
    (world 16 30 0 girl ,(duel 'daisy "DAISY" "Oh, a trainer! I've brought sandwiches, and I've brought TROUBLE!" "There goes my picnic." "Wild ones are easiest to catch when they're tired.") :sees 3)
    (world 12 28 2 boy ,(duel 'tom "TOM" "I was sent out for milk. That was on Tuesday. Battle?" "I should probably get that milk." "The milk can wait.") :sees 3)
    ;; ---- the wood
    (world 13 21 2 boy ,(duel 'hugo "HUGO" "Shh! They're asleep. ...Oh well, now they're not!" "Shhh. Sore loser asleep." "It's a maze in here. I live here now, I think.") :sees 3)
    (world 7 17 0 girl ,(duel 'ivy "IVY" "I only picnic where it's spooky!" "Now THAT was spooky." "Static beats suds. Rub your feet on a carpet and find out.") :sees 3)
    (world 8 12 3 elder ,(duel 'otto "OTTO" "In my day we swept this wood. By hand! Every leaf!" "Good. Good! Now get off my leaves." "Fern's lodge is up ahead. Bring something warm.") :sees 2)
    (world 15 8 0 hostess ,(rest-stop "A picnic in the wood! Will you all have a rest?"))
    (lodge 3 8 2 girl ,(duel 'nell "NELL" "Mind the roses! And mind ME!" "Go on, then. She's by the window." "Frost and hearth. That's what roses are afraid of.") :sees 2)
    (lodge 4 1 0 fern
     ,(duel 'fern "FERN" "Hello, love. I'm Fern. I talk to plants. Mostly they say: more water. Let's see what you'd grow into!"
            "Oh, you're coming up beautifully! Here is the LEAF CREST. Wear it on the left." "The guard at the south gate will let you by now. Do water yourself."
            '(set crest-1) '(coins 500) '(give silver-bell 2)))
    ;; ---- the lake
    (world 38 46 3 basil ,(duel 'basil-2 "BASIL" "There you are! I've got a crest too. Mine's shinier. Look out!" "I wasn't ready! I was ready. Fine." "I'm going to be first in the Manor. Second at the latest.") :sees 3 :unless crest-2)
    (world 41 45 0 nil ((say "" "MIRROR LAKE. The bridge to the pavilion is on the far shore.")))
    (world 24 55 3 angler ,(duel 'finn "FINN" "Caught nothing all day but towels." "And now I've caught it from you." "They wash up folded. The towels.") :sees 3)
    (world 56 55 2 lady ,(duel 'lucy "LUCY" "Do be careful, this dress is dry clean only!" "Well! At least I'm still dry." "I only came for the reflection.") :sees 4)
    (world 34 61 1 angler ,(duel 'gil "GIL" "You're scaring the fish. So I'll scare YOU." "I'm not scary, am I." "Marina's pavilion is over the bridge. Garden and static, that's what she minds.") :sees 3)
    (world 43 59 2 girl ,(duel 'rose "ROSE" "Nobody crosses my bridge without a battle! It isn't really my bridge." "Cross away!" "One day I'll have a bridge.") :sees 3)
    (world 38 61 0 hostess ,(rest-stop "Lakeside tea! Biscuits for everybody?"))
    (pavilion 5 10 2 skater ,(duel 'page "PAGE" "No running by the pool!" "No crying by the pool either. Sniff." "Follow the tiles. The rest is wet.") :sees 2)
    (pavilion 4 1 0 marina
     ,(duel 'marina "MARINA" "I am Marina. Everything comes out in the wash: stains, secrets, and what a trainer is made of."
            "Spotless. The WAVE CREST is yours. And I never say spotless." "The mountain next? Take warm socks. North gate."
            '(set crest-2) '(coins 900) '(give silver-bell 2)))
    ;; ---- the mountain, the cellars and the snow
    (world 44 15 3 climber ,(duel 'rocco "ROCCO" "You can't go over, so you must go under! But first, through ME!" "And through me you went." "The Old Cellars come out on top. There's something grimy in there lately.") :sees 3)
    (cavern 20 17 2 grunt ,(duel 'grunt-1 "GRUNT" "Halt! TEAM GRIME is at work here! Well, not at WORK. We don't believe in it." "I'll have to wash now." "The Baron is going to stop all the cleaning. All of it!") :sees 3 :unless crest-3)
    (cavern 8 17 1 grunt ,(duel 'grunt-2 "GRUNT" "Those are muddy boots you've got. Welcome! No, wait. ATTACK!" "My mud. My lovely mud." "I miss clean sheets. Don't tell him.") :sees 2 :unless crest-3)
    (cavern 3 7 3 grunt ,(duel 'grunt-3 "GRUNT" "The Baron is just up there, and he's in a FILTHY mood." "Go on up. He can be filthy at you." "I only joined for the hat.") :sees 3 :unless crest-3)
    (cavern 5 2 0 baron
     ((say "BARON GRIME" "So! A trainer. I am BARON GRIME. When I was small, I was made to tidy my room. TWICE.")
      (say "BARON GRIME" "I'll take the clapper from the Manor's Great Bell. No bell, no morning. No morning, no CHORES!")
      (battle baron-1) (say "BARON GRIME" "Bested! By somebody with clean fingernails! This isn't over. It is only... SMUDGED.")) :sees 4 :unless baron-1)
    (world 31 6 3 hostess ,(rest-stop "Hot chocolate! You look frozen. Sit down, all of you?"))
    (world 40 6 1 skater ,(duel 'effie "EFFIE" "Whee! I can't stop! Can you stop? Let's STOP!" "I've stopped." "The snow here smells of soap.") :sees 3)
    (world 45 7 1 climber ,(duel 'bruno "BRUNO" "I climbed all the way up for the view. It's you. The view is you." "What a view." "The butler's ice house is just there. He's cold, but fair.") :sees 3)
    (icehouse 0 8 3 skater ,(duel 'page-2 "JUNE" "Everybody here moves gracefully. Except on corners." "Bump." "Klaus counts the ice cubes. Every one.") :sees 3)
    (icehouse 4 1 0 klaus
     ,(duel 'klaus "KLAUS" "Good evening. You are four minutes late. I am Klaus. I shall now beat you, politely."
            "Hm. I dropped a fork. I have not dropped a fork since the war. The ICE CREST, if you please." "The east gate, for the Moonlit Maze. Wipe your feet on the way out."
            '(set crest-3) '(coins 1400) '(give gold-bell 1)))
    (world 52 9 0 nil ((say "" "The snow is stamped flat here, as if somebody had danced.")) :unless champion)
    (world 53 8 0 girl
     ((say "" "A small light stands in the snow. She curtsies to you.") (wild celestine 40) (set celestine-met) (say "" "The light is gone. The snow is swept.")) :if champion :unless celestine-met)
    ;; ---- the garden of the night
    (world 56 30 0 basil ,(duel 'basil-3 "BASIL" "Three crests each! It's dark, I'm not scared, let's battle very loudly!" "It's fine. I'm fine. Was that an owl?" "You go first. I'll, er, guard the gate.") :sees 2 :unless crest-4)
    (world 61 26 0 lady ,(duel 'dora "DORA" "I came out for one walk, in 1987." "How refreshing." "The house with the purple roof. North, then up the long lane.") :sees 2)
    (world 68 30 1 grunt ,(duel 'grunt-4 "GRUNT" "It's always night here. Nobody can see the dirt. It's PARADISE." "Turn the light off when you go." "The Baron's gone to the Manor. He said something about a bell.") :sees 2)
    (world 71 31 3 hostess ,(rest-stop "Midnight tea. It's the best kind. Will you rest a little?"))
    (world 75 24 2 gent ,(duel 'alfred "ALFRED" "I dropped my watch. It's no use, it always says midnight." "Time well spent." "Silver, my friend. Silver is the thing against the dark.") :sees 3)
    (world 75 17 2 lady ,(duel 'mabel "MABEL" "These are my late husband's ghosts. They never lift a finger." "They like you." "Boo. Sorry. Habit.") :sees 3)
    (conserve 3 7 3 gent ,(duel 'percy "PERCY" "Madam sees nobody before midnight. Luckily..." "She'll see you now." "It's one minute past. It always is.") :sees 3)
    (conserve 4 1 0 vesper
     ,(duel 'vesper "VESPER" "Come closer. The candles won't bite. I am Vesper, and I put the whole world to bed. You look tired, child."
            "Wide awake. How marvellous. The MOON CREST. Now you have all four." "The Manor's doors are open for you. Hurry. Somebody is touching the Great Bell."
            '(set crest-4) '(coins 2000) '(give gold-bell 2)))
    ;; ---- the Manor
    (hall 2 16 3 hostess ,(rest-stop "Welcome to the Grand Manor. Refreshments, before you go up?"))
    (hall 7 15 2 baron
     ,(duel 'baron-2 "BARON GRIME" "YOU! I nearly had the bell! One good tug, and the world could have slept in FOREVER!"
            "Clean. I feel... clean. Is this what it's like? It's rather nice." "I've asked for a mop. Don't look at me.") :sees 3)
    (hall 7 11 2 basil
     ,(duel 'basil-4 "BASIL" "I got here first! I've been standing here an HOUR. I wanted to wait for you. Best battle ever, yes?"
            "Best battle ever. Yes. Go on. Win it for both of us." "Go ON! I'm your biggest fan. Don't tell anybody.") :sees 3)
    (hall 5 2 0 rosalind
     ((when champion
        ((ask "ROSALIND" "Champion. The bell rings because you came. Would you care for a rematch?" ((battle rosalind) (say "ROSALIND" "Impeccable. Again.")) ((say "ROSALIND" "Then tea."))))
        ((say "ROSALIND" "You wiped your feet. I noticed. I am Rosalind, Housekeeper of the Grand Manor. No trainer has beaten me in eleven years.")
         (say "ROSALIND" "A house is not walls. It's who gets up first and lights the fire. Show me who gets up for YOU.")
         (battle rosalind)
         (say "ROSALIND" "...So that is what it feels like. Straighten your collar. The city will want to look at you.")
         (say "ROSALIND" "Ring the Great Bell, champion. It's morning.")
         (set champion) (coins 5000) (finale)))) :sees 4 :once champion)
    ;; ---- things lying about
    ,@(loop for (area x y thing n) in '((world 4 35 brass-bell 3) (world 24 36 scone 2) (world 3 23 mint-drop 2) (world 23 9 brass-bell 3) (world 23 17 lavender 2) (world 10 5 scone 3)
                                        (world 22 61 cream-cake 1) (world 57 61 silver-bell 2) (world 54 47 strong-coffee 1) (world 30 20 mint-drop 3) (world 53 20 cream-cake 2)
                                        (cavern 21 20 silver-bell 2) (cavern 25 9 cream-cake 2) (cavern 25 3 strong-coffee 1) (cavern 9 12 lavender 2) (world 30 11 cream-cake 2)
                                        (world 57 15 gold-bell 1) (world 66 18 royal-tea 1) (world 58 47 strong-coffee 2) (world 75 42 gold-bell 2) (world 62 45 cream-cake 3))
            for i from 0 for flag = (intern (format nil "PARCEL-~D" i) :gb-user)
            collect (progn (setq *flags* (append *flags* (list flag))) (list area x y 0 'parcel `((set ,flag) (give ,thing ,n)) :unless flag)))))

(defparameter *cast*                            ; in the order of the places, as records
  (let ((records nil) (scripts nil))
    (dolist (a (sort (copy-list *actors*) #'< :key (lambda (a) (area (first a)))))
      (destructuring-bind (area x y way figure script &key if unless sees once) a
        (let* ((bytes (append (assemble script) (list 0))) (n (length scripts)) (duel (and sees (or (find-if (lambda (s) (same (car s) 'battle)) script) (caar (last script))))))
          (when (> (length bytes) 1500) (error "The script of ~S at ~D ~D has ~D bytes" area x y (length bytes)))
          (setq scripts (append scripts (list bytes)))
          (push (list (area area) x y way (cond ((null figure) 255) ((same figure 'parcel) 23) (t (figure figure))) n (if if (flag if) 255) (if unless (flag unless) 255) (or sees 0)
                      (cond ((not duel) 255) (once (flag once)) ((same (car (first script)) 'when) (flag (second (first script)))) (t 255)))
                records))))
    (loop for s in scripts for n from 0 do (asset (list 'script n) s))
    (nreverse records)))
(defconst +cast+ (length *cast*))
(defdata cast (array u8 +cast+ 10) (flat *cast*)) ; area x y way figure script if unless sees, and the flag after which a trainer no longer looks out
(defdata cast-from u8 (loop for i to (length *areas*) collect (count-if (lambda (r) (< (first r) i)) *cast*)))
(defconst +first-script+ (asset-number '(script 0)))

;;; ---- is all of it possible? ----------------------------------------------------------------------------------------------------------------------------

(let ((worst 0))
  (dolist (a *areas*)
    (use-area (car a))
    (let ((here (remove-if-not (lambda (r) (= (first r) (area (car a)))) *cast*)))
      (dolist (r here)
        (let ((c (cell-at (second r) (third r)))) (when (and (/= (fifth r) 255) (not (member (does c) '(0 3)))) (error "In ~S somebody stands in a wall: ~S" (car a) r)))
        (when (find-if (lambda (o) (and (not (eq o r)) (= (second o) (second r)) (= (third o) (third r)))) here) (error "In ~S two are at the same place: ~S" (car a) r)))
      (dotimes (y *map-high*) (dotimes (x *map-wide*)
        (when (member (does (cell-at x y)) '(0 2 3))
          (let ((n (count-if (lambda (r) (and (/= (fifth r) 255) (<= (abs (- (second r) x)) 6) (<= (abs (- (third r) y)) 5))) here)))
            (when (> n 3) (format t "~&~D are near ~S ~D ~D~%" n (car a) x y))
            (setq worst (max worst n))))))))
  (when (> worst 3) (error "The console can show only three at a time"))
  (format t "~&At most ~D near one another; ~D scripts, ~D flags~%" worst (length *cast*) (+ 40 (length *flags*))))

;; Nobody who stays for good may stand in the only way to somewhere.
(dolist (a *areas*)
  (let* ((n (area (car a))) (starts (append (if (= n 0) '((31 29)) nil) (loop for d in *doors* when (= (fourth d) n) collect (list (fifth d) (sixth d)))))
         (still (loop for r in *cast* when (and (= (first r) n) (/= (fifth r) 255) (/= (fifth r) 23) (= (seventh r) 255) (= (eighth r) 255)) collect (list (second r) (third r)))))
    (when starts
      (let ((now (loop for (x y) in starts collect (reachable (car a) x y still)))) ; from the city, and from every door
        (flet ((near (x y) (find-if (lambda (seen) (gethash (+ x (* *map-wide* y)) seen)) now)))
          (dolist (r *cast*)
            (when (= (first r) n)
              (let ((x (second r)) (y (third r)))
                (unless (or (near (1- x) y) (near (1+ x) y) (near x (1- y)) (near x (1+ y)) (near x (+ y 2))) ; two away: across a counter
                  (error "In ~S somebody stands in the way to ~D ~D" (car a) x y))))))))))
