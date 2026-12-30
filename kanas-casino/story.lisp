;;;; story.lisp -- everything that is said: by the people in the rooms, by whoever runs a table, and by Kenji, who tells anybody who asks what the
;;;; house keeps.  Nobody listens to Kenji.

(in-package :gb-user)

(defparameter *speakers*
  '((kana "KANA") (mika "MIKA") (kenji "KENJI") (yui "YUI") (ren "REN") (natsuki "NATSUKI") (aya "AYA") (goro "GORO") (chouchou "CHOUCHOU") (kiki "KIKI") (hino "MRS. HINO") (sato "MRS. SATO") (kanzaki "MS. KANZAKI")
    (kuroda "PROF. KURODA") (student "STUDENT") (salary "OFFICE WORKER") (shopper "SHOPPER") (pon "OLD PON")))
(defun wrap (text wide lines)
  "TEXT as pages of LINES lines, with line feeds between lines and form feeds between pages."
  (let ((rows nil) (row ""))
    (dolist (w (words-of text))
      (when (> (length w) wide) (error "~S is too long for a line" w))
      (if (and (plusp (length row)) (> (+ (length row) 1 (length w)) wide)) (progn (push row rows) (setq row w)) (setq row (if (zerop (length row)) w (concatenate 'string row " " w)))))
    (push row rows)
    (loop for r in (reverse rows) for i from 0 append (append (when (> i 0) (list (if (= (mod i lines) 0) 12 10))) (map 'list #'yen-code r)))))
(defun yen-code (ch) (if (char= ch #\$) 128 (char-code ch))) ; $ is written for a yen sign, which engine.lisp makes tile 128
(defun percent (name) (format nil "~,1F%" (* 100 (float (second (or (assoc name *promises* :test #'equal) (error "Nobody promised ~S" name)))))))

;;; ---- the people in the rooms ---------------------------------------------------------------------------------------------------------------------------------
;;; room, x, y, way (0 down, 1 up, 2 left, 3 right), who, what else they do, and one script after another; the last leads to the first again.
;;; A line is (mood "words"), or (who mood "words").

(defparameter *cast*
  '((lobby 3 2 0 kenji advice
     ((calm "I'm Kenji. I do INFO. I can tell you what every game in here costs you.") (calm "It's all worked out. I did it twice. Nobody has ever asked."))
     ((sad "There's a crane game in the arcade that owes me eleven thousand yen. So I know how it feels.") (calm "Ask me before you bet. That's a healer's job.")))
    (lobby 12 2 0 kiki mirror
     ((laugh "Hiii! Cloakroom! You can be anybody in here!") (laugh "New hair? New jacket? It's all free! You can't lose at MY counter!"))
     ((laugh "You came back! Was it the shoes? It's never the shoes!")))
    (lobby 9 9 2 goro nil
     ((calm "Evening. The door's behind me. It opens from this side too. People forget that.") (calm "Go when you're ahead, if you ever are. I'll hold it for you."))
     ((calm "It's all above board. Real dice, real cards, straight wheel.") (glad "We don't need to cheat. We've got arithmetic."))
     ((calm "This was my storeroom. The carpet was in it already. I never asked what for.")))
    (lobby 4 8 3 kuroda nil
     ((calm "I came to look into the statistics. I have now looked into them for three hundred nights.") (shock "They are EXCELLENT statistics."))
     ((calm "In the long run, young person, the house wins.") (calm "In the short run I am down nine thousand yen.")))
    (lobby 12 8 0 shopper nil
     ((calm "It's for a good cause. I lost my grocery money, and Kana passed organic chemistry.") (shock "She sent me a CARD!")))
    ;; ---- the tables
    (hall 6 6 1 student nil
     ((calm "At blackjack you stand on seventeen. Everybody knows that.") (sad "I had sixteen. Nobody knows anything about sixteen."))
     ((calm "Double on eleven. Split eights. Never, ever split tens.") (sad "I split tens once. Kana just looked at me.")))
    (hall 13 6 1 salary nil
     ((sad "Red has come up six times. So it must be black.") (calm "The lady says the wheel doesn't know that. How can it NOT know?"))
     ((glad "I have a system! I double it whenever I lose!") (sad "I have half a system.")))
    (hall 8 11 2 kanzaki nil
     ((stern "Baccarat. One does nothing at all, in a very good jacket.") (smug "Bet on the banker. Never on the tie. This applies to clothes as well.")))
    (hall 3 2 0 kana nil ((calm "From the other side of the table, please.")))
    (hall 10 2 0 aya nil ((glad "Other side of the table, babe. This side's where the money goes.")))
    (hall 17 2 0 mika nil ((laugh "You're BEHIND the table! That's OUR side! You'll see how it WORKS!")))
    (hall 3 8 0 ren nil ((calm "Mind the pans. Sorry. Habit. Other side, please.")))
    (hall 15 11 0 natsuki nil
     ((glad "Come and stand in front of it! It's the only game here with a breeze!"))
     ((glad "I spin that thing four hundred times a night. My left arm's no good at all. My right arm's AMAZING.")))
    (hall 11 9 0 shopper nil ((calm "They all study in the daytime. That one's dealing roulette with a hem in her lap.")))
    ;; ---- the machines
    (slots 8 8 1 pon nil
     ((calm "I put in a coin and a capsule comes out. I've always been on the OTHER end of this.") (calm "It's no worse than it looks. That's all I ever say about anything."))
     ((calm "Each reel stops where it likes. It can't remember. I envy it.")))
    (slots 13 3 1 student nil
     ((sad "It's due. It has to be due. It ate my bus fare, my lunch, and my other bus fare.")))
    (slots 5 9 3 shopper nil
     ((calm "The old ones have one line. The new ones have twenty.") (calm "So I lose on eighteen of them at once, and it plays me a little tune about the other two.")))
    ;; ---- the bar
    (bar 4 2 0 hino croquette
     ((calm "Sit, sit. You're too thin to gamble."))
     ((calm "Ren makes them before his shift. They're the one safe bet in the building.")))
    (bar 9 8 0 chouchou nil
     ((glad "Four of a kind, darling! I wept! I kissed the MACHINE!") (shock "Then I kept playing."))
     ((glad "Hold a pair, sweetie, even a little one. And never keep a kicker. A kicker is baggage.")))
    (bar 14 2 1 salary nil
     ((calm "On this one the twos are anything you like. So a hand has to be better before it pays.") (sad "I've got a pair of kings. It's not interested.")))
    (bar 3 7 0 kanzaki nil
     ((glad "The dealers' waistcoats are Aya's. The buttonholes are done by hand.") (smug "I lost four thousand yen just looking at them.")))
    ;; ---- the back room
    (back 3 2 0 yui nil ((calm "The other side of the mat, please. It's about the space between.")))
    (back 2 4 1 sato nil
     ((calm "Cho is even and han is odd, dear. My grandmother lost a pharmacy at this, and won back a better one."))
     ((calm "Three hundred and twelve drawers I've got, and I couldn't tell you which has my good sense in it.")))))

(defparameter *other-talk*                      ; what is said at certain moments
  '((welcome (kana calm "Good evening. This is Kana's Casino. I'm Kana.")
             (kana calm "A university costs a good deal, and it turns out that a roulette wheel costs only once.")
             (mika laugh "We did it up ourselves! I did the LABELS!")
             (kana calm "You've got $10,000 and we'd like it, please. That's the honest version.")
             (kana glad "The tables are straight ahead, the machines are on the left, and the bar's on the right. Have fun. Stop when it isn't."))
    (again (goro calm "Good to see you. Everything's where you left it, except your money."))
    (payday (goro calm "Payday, was it? $10,000. In you go, then. Mind the step."))
    (broke (kana sad "That's the last of it, I'm afraid. I've been on both sides of that.") (kana calm "Goro will see you to the bus. The fare's on us. Thank you. Really."))
    (leave-up (goro glad "Walking out AHEAD? I'll have to fetch Kana. She likes to look at one now and then."))
    (leave-down (goro calm "Off home? Good. That's the best move anybody's made all night."))
    (no-croquette (hino shock "You can't pay for a croquette? Then you can't pay for what's over there, either. Go home!"))
    (croquette-1 (hino calm "There. Eat it while it's hot.") (ren calm "How is it? Be honest. I'd rather know."))
    (croquette-2 (hino calm "That's the most you'll get for $300 in this building."))
    (croquette-3 (hino calm "Another! Good. The house edge on a croquette is nothing at all. I've told Kana. She made a face."))
    (cho-hello (yui calm "Two dice. One cup. You say whether they're even or odd, and I lift it."))))

;;; ---- what Kenji knows ---------------------------------------------------------------------------------------------------------------------------------------------------
(defparameter *advice*
  `((blackjack "Get nearer to 21 than Kana, and not over it. Faces are ten, an ace is one or eleven." "A blackjack pays 3 to 2. You can double on two cards, and split a pair once. She draws to sixteen and stands on every seventeen." "If you play it by the book, she keeps about half a percent. It's the best game in the house. If you play by feeling, it's four times that.")
    (roulette "The ball lands on one of 37 numbers. A number pays 35 to 1, and red or black pays 1 to 1." "Put the hand between two numbers for both, or where four meet for all four. Zero is green, and it's how Aya buys her silk." ,(format nil "Every bet costs the same: she keeps ~A of it. There's no clever one." (percent "ROULETTE, ANY BET")))
    (craps "On the PASS LINE, 7 or 11 wins at once, and 2, 3 or 12 loses. Anything else is the point." "Then you want the point again before a 7. Once there's a point you can put ODDS behind your bet. They pay just what they should. It's the only bet here without an edge." ,(format nil "PASS costs ~A. The ones that Mika shouts about cost up to ~A. The loud ones always do." (percent "CRAPS, PASS") (percent "CRAPS, ANY SEVEN")))
    (baccarat "You bet on which hand gets nearer to nine: PLAYER, BANKER, or a TIE. Tens and faces count nothing. You don't decide anything else." "Ren draws the third card by the rules. They're long. He knows them." "BANKER costs 1.1%, though he keeps a twentieth of what you win. PLAYER costs 1.2%. TIE costs 14.4%. Don't bet on the tie.")
    (bigsix "The wheel has 54 places. You bet on what it stops at. The cat and the sun pay 40 to 1, and there's one of each." ,(format nil "It's the worst game in the room. It costs ~A to ~A. But Natsuki does spin it very well." (percent "WHEEL, 1 TO 1") (percent "WHEEL, LUCKY CAT")))
    (chohan "Two dice under a cup. CHO is even, HAN is odd. That's the entire game. It's four hundred years old." ,(format nil "It's exactly half and half. Yui keeps a twentieth of what you win, so it costs ~A." (percent "CHO-HAN")))
    (pie "One line, three reels. Three the same pay, and one cherry gives you your coin back. Three pies pay a thousand." ,(format nil "It keeps ~A. It's a slot machine. They all do that." (percent "CHERRY PIE")))
    (tanuki "One line, three reels, and Old Pon's face on it. Three of him pay eight hundred." ,(format nil "This one keeps ~A. It smiles at you while it does it." (percent "LUCKY TANUKI")))
    (bars "One line, three reels. Any three BARs pay two, and three buttons pay five hundred." ,(format nil "It keeps ~A, which is kind, for one of these." (percent "TRIPLE BAR")))
    (salad "Nine lines, from the left. The basket can be any fruit. Three bowls anywhere bring eight free games that pay double." ,(format nil "It keeps ~A. When you win less than you bet, it still plays the tune. Watch the money, not the tune." (percent "FRUIT SALAD")))
    (capsules "Twenty lines, with everybody on it. The leaf can be anyone, like a tanuki. Three hats bring free games, and three capsules let you open one." ,(format nil "It keeps ~A. Kana says that three thousand for her face is about right." (percent "OLD PON'S CAPSULES")))
    (starfall "Twenty lines. It's got the real music! Three comets bring TEN free games, and everything pays THREE times!" ,(format nil "It keeps ~A. It pays seldom, and then it pays a lot. I'm not allowed to play on it. I made a rule." (percent "STARFALL ONLINE")))
    (jacks "You get five cards. Hold the good ones, and draw the rest once. A pair of jacks gives you your bet back." ,(format nil "It keeps ~A if you hold the right cards, every time. Keep a pair before anything small. Don't chase." (percent "JACKS OR BETTER")))
    (deuces "The same, but every two is wild. So it takes three of a kind to get your bet back." ,(format nil "It keeps ~A from somebody who's perfect. Never throw away a two. Never. I've seen it happen." (percent "DEUCES WILD")))))
(defparameter *game-titles* '("BLACKJACK" "ROULETTE" "CRAPS" "BACCARAT" "MONEY WHEEL" "CHO-HAN" "CHERRY PIE" "LUCKY TANUKI" "TRIPLE BAR" "FRUIT SALAD" "PON'S CAPSULES" "STARFALL ONLINE" "JACKS OR BETTER" "DEUCES WILD"))

;;; ---- what is said at the tables ------------------------------------------------------------------------------------------------------------------------------------
;;; three lines of fifteen letters, and three of each: before a bet, when the guest wins, wins a lot, loses, and when nobody does.

(defparameter *quips*
  '((blackjack
     ("Place your bet. I've washed my hands." "Six decks, all shuffled. Your bet?" "Your bet, please. No hurry.")
     ("You win. There goes lunch." "Yours. Well played." "You won. Don't tell Mika.")
     ("Blackjack. I can only clap." "Oh, that was beautiful." "That's a lot of lunches.")
     ("Thank you. That's my lab fee." "Sorry. That was half a textbook." "The house wins. I'm the house.")
     ("A tie. Keep your chips." "The same. How awkward." "Nobody wins. Try again?"))
    (roulette
     ("Evening, babe. Where's it going?" "Pick one, babe. It suits you." "It all goes with red, babe.")
     ("Look at you, babe. Paid." "That's yours, babe. Pretty." "Knew it. You had the look.")
     ("On the NUMBER, babe! Sit down!" "Oh, babe. Oh, I need some air." "That's a whole roll of silk!")
     ("Never mind, babe. You lose so well." "That's a zipper. Thank you, babe." "Gone, babe. Chin up.")
     ("Even, babe. Go again?" "Nothing lost, babe." "Same as before, babe."))
    (craps
     ("DICE! I love dice! They're so SMALL!" "Put it ANYWHERE! It's all GREAT!" "Blow on them! No, don't! GERMS!")
     ("You WON! I'm so HAPPY! Mostly!" "WINNER! I'll make a LABEL!" "YES! Wait, is that OUR money?")
     ("Oh my GOSH! Kana! KANA!" "That's SO MUCH! I feel sick!" "I need to LIE DOWN!")
     ("Aww! That was the electric bill!" "Oh NO! For you! Yay! For us!" "Gone! Thank you! SORRY!")
     ("Nothing yet! So EXCITING!" "Again! AGAIN!" "Keep going! I can't LOOK!"))
    (baccarat
     ("Sit down. It's nearly ready." "Take your time. Good things do." "What'll it be?")
     ("There. Cooked just right." "Yours. You earned that. Sort of." "Good. Honest money.")
     ("Eight to one. I don't believe it." "That's a new stove, that is." "Well. I'm impressed.")
     ("Overdone. It happens." "Sorry. It looked better raw." "That's a good knife. Thanks.")
     ("A tie. You get it back." "Even. Like good rice." "Nobody eats. Again?"))
    (bigsix
     ("Warm up! Pick a color! Go!" "Round she goes! What's it on?" "Ready? I was BORN ready!")
     ("YES! High five! Mind the wheel!" "Winner! Do a lap!" "You did it! Stretch now!")
     ("NO WAY! Do TWO laps!" "That's my new shoes! Take them!" "It NEVER stops there!")
     ("Bad luck! Shake it off!" "So close! It wasn't, but still!" "That's half a running shoe!")
     ("Again! Again!" "Nearly!" "One more!"))
    (chohan
     ("Two dice in the dark. Even or odd?" "The cup is down. What do you hear?" "Cho? Or han? Say it softly.")
     ("Yes. You heard them too." "It's yours. I'll write it down." "The dice liked you.")
     ("So much, for so small a sound." "I'll need a longer poem." "That was brave.")
     ("No. But it was a good silence." "Thank you. That's a new pen." "Gone, like a blossom. Sorry.")
     ("Again?" "Once more?" "Even so."))))

;;; ---- everything as bytes -------------------------------------------------------------------------------------------------------------------------------------------------
(defun speech (who mood words)
  (append (list 1 (face-number who (if (find (list who mood) *faces* :key #'car :test (lambda (a b) (and (same (first a) (first b)) (same (second a) (second b))))) mood (error "~S can't look ~S" who mood)))) (wrap words 13 5) (list 0)))
(defparameter *talks* nil) (defparameter *longest* 0)
(defun add-talk (name lines who)
  (let ((bytes (append (loop for l in lines append (if (stringp (second l)) (speech who (first l) (second l)) (speech (first l) (second l) (third l)))) (list 0))))
    (setq *longest* (max *longest* (length bytes))) (push name *talks*) (asset (list 'talk name) bytes) (1- (length *talks*))))
(defun talk-number (name) (or (position name (reverse *talks*) :test #'equal) (error "There is no talk ~S" name)))
(defparameter *first-talk* (length *assets*))
(loop for (name . lines) in *other-talk* do (add-talk name lines nil))
(loop for g in *games* do (let ((a (assoc g *advice* :test #'same))) (add-talk (list 'advice g) (loop for text in (cdr a) for i from 0 collect (list 'kenji (if (and (cddr a) (= i (- (length a) 2))) 'sad 'calm) text)) nil)))
;; for each person: room, x, y, way, which figure of the room, what they do, the first talk and how many
(defparameter *cast-table*
  (loop for (room x y way who act . scripts) in *cast* for i from 0
        collect (let ((figures (remove-duplicates (loop for c in *cast* when (same (first c) room) collect (fifth c)) :from-end t :test #'same)))
                  (list (room-set room) x y way (position who figures :test #'same) (position act '(nil advice mirror croquette) :test #'same) (let ((n (length *talks*))) (loop for s in scripts for k from 0 do (add-talk (list i k) s who)) n) (length scripts)))))
(when (> *longest* 1000) (error "A talk is too long"))
(format t "~&~D talks, the longest ~D bytes~%" (length *talks*) *longest*)
(loop for r in *maps* do (let ((people (loop for c in *cast* when (same (first c) (room-name r)) collect (list (second c) (third c))))) (loop for (x y) in people do (unless (= 0 (does-in r x y)) (error "Somebody stands in something at ~D ~D of ~S" x y (room-name r)))) (walk-room r people)))

(defparameter *quip-bytes*
  (loop for g in '(blackjack roulette craps baccarat bigsix chohan)
        append (loop for kind in (cdr (assoc g *quips* :test #'same))
                     append (loop for q in kind
                                  append (let ((w (wrap q 15 3))) (when (find 12 w) (error "~S is too long to say at a table" q)) (append w (loop repeat (- 45 (length w)) collect 0)))))))

;;; ---- the figures of each room --------------------------------------------------------------------------------------------------------------------------------------------------------
;;; An asset for each: 48 bytes for the sprite palettes 2 to 7, and for each figure six frames of 8 tiles and then 24 numbers of palettes.
(loop for r in *maps*
      do (let* ((who (remove-duplicates (loop for c in *cast* when (same (first c) (room-name r)) collect (fifth c)) :from-end t :test #'same))
                (all (mapcar (lambda (w) (loop for side below 3 append (loop for step below 2 collect (map-figure w side step)))) who))
                (palettes (find-palettes (different-heaps (loop for frames in all append (loop for c in frames append (remove nil (sprite-heaps c 16 32))))) 6 3)))
           (setq palettes (mapcar (lambda (p) (append p (loop repeat (- 3 (length p)) collect *ink*))) (append palettes (loop repeat (- 6 (length palettes)) collect (list *ink* *w* *gold*)))))
           (asset (list 'cast (room-name r))
                  (append (sprite-colors palettes)
                          (loop for frames in all
                                append (let ((tiles nil) (flags nil)) (dolist (c frames) (multiple-value-bind (b w) (sprite-bytes c 16 32 palettes) (push b tiles) (push (mapcar (lambda (p) (+ p 10)) w) flags))) (append (flat (reverse tiles)) (flat (reverse flags)))))))))
