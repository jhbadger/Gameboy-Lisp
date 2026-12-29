;;;; story.lisp -- everything that is said.
;;;;
;;;; A script is a list of steps: (somebody mood "words"), where YOU is whoever goes first and THEM whoever goes with you, and NIL is the
;;;; story itself; (ask somebody mood "words"), after which NO ends the script; (join) the one who is speaking comes along; (shop); (heal);
;;;; (save); (party) chooses who goes.

(in-package :gb-user)

(defparameter *stages* '(0 1 2 3 4 5 6))        ; how many capsules have been brought back

;;; Those who stay above, or are waiting to be asked.  Each entry begins at a number of capsules.
(defparameter *talks*
  '((tim
     (0 (tim calm "Seven and a quarter inches here. Four steps to the left, it's April. The data are wrong.")
        (ask tim calm "My tennis ball comes back. I'll come too, if you like."))
     (3 (tim glad "Every capsule you bring up, the line between the snow and the petals moves. I've been measuring it.")
        (ask tim calm "Shall I come?"))
     (6 (tim calm "I measured the snow this morning. None. I've never been so pleased with a zero.") (ask tim glad "One more time down?")))
    (tamsin
     (0 (tamsin calm "I'm a pastry cook, and a good one. There's a rolling pin in my bag, and I know how to use it.")
        (ask tamsin glad "You look half starved. Want me along?"))
     (3 (tamsin glad "Eight layers, with fudge between. One slice stands up by itself. The whole cake FLIES.") (ask tamsin calm "Need a cook?"))
     (6 (tamsin glad "I don't like any of you. Not one little bit.") (tim-note) (ask tamsin glad "Coming down with me?")))
    (kerensa
     (0 (kerensa calm "I'm supposed to be resting. I've BEEN resting. I've got a brand new heart rhythm and nothing to do with it.")
        (ask kerensa glad "Take me. I'll sing."))
     (3 (kerensa glad "That tunnel's got an echo like a church. You should hear my high note down there.") (ask kerensa calm "Shall we?"))
     (6 (kerensa glad "Somebody asked it what it wanted. Fancy that. Nobody ever does.") (ask kerensa glad "Another verse?")))
    (pell
     (0 (pell calm "Beatrix Pell, dear. Cataloguing. Things down there have been put back in the wrong place.")
        (ask pell glad "If you must dither, dither with me."))
     (3 (pell calm "I've started a card for each monster. You wouldn't believe how many have no author.") (ask pell calm "Shall I bring the cards?"))
     (6 (pell glad "Everything on its proper shelf. I may lie down for five minutes.") (ask pell calm "Or shall we?")))
    (sartori
     (0 (sartori stern "You have an irregular street. Half of it is spring. As a cardiologist I am furious.")
        (ask sartori stern "Andiamo! Will you take a doctor?"))
     (3 (sartori glad "I listened to the wall of the machine. It has a heartbeat! Slow, and very lonely.") (ask sartori stern "I must hear it closer. Yes?"))
     (6 (sartori glad "A steady rhythm. Sixty-two. I am crying because of the wind.") (ask sartori glad "Again? Good!")))
    (fergus
     (0 (fergus laugh "I was a very poor scientist until I was good, but I was always grand at throwing things.")
        (ask fergus calm "Need something lifted and thrown?"))
     (3 (fergus calm "Dr. Sartori says my gingerbread isn't fit to eat. She never said it wasn't fit to THROW.") (ask fergus laugh "Room for a big fella?"))
     (6 (fergus laugh "It's a public dungeon! I'm just a man who happens to be here.") (ask fergus laugh "Down we go?")))
    (kana
     (0 (kana calm "It's a wardrobe with legs, Mika's bag. I can be a different person before you've counted three.")
        (ask kana glad "I'd like to help. Can I?"))
     (3 (kana glad "Raincoat, pajamas, gym kit. It turns out they're all me. It's only the buttons that change.") (ask kana calm "Shall I come?"))
     (6 (kana glad "Pudding for everyone at ours! But I've still got one outfit I didn't use.") (ask kana glad "Quick trip?")))
    (kenji
     (0 (kenji calm "It's a dungeon. With floors. And BOSSES. I've been training for this since I was twelve.")
        (ask kenji glad "You'll want a healer. I'm a healer. I've got no mana."))
     (3 (kenji glad "They've built the Moonveil. The actual gate! Whoever dug this has taste.") (ask kenji calm "Need heals?"))
     (6 (kenji glad "We cleared it. No wipes. Well. Not many wipes.") (ask kenji glad "New game plus?")))
    (yui
     (0 (yui calm "I'm scared of the dark. And stairs. And people who say boo. I've got eleven pens.")
        (ask yui calm "I'd like to do something brave. May I?"))
     (3 (yui glad "I wrote about the drains. It's called 'Drains'. It's going to need a better title.") (ask yui calm "Is there room for one more?"))
     (6 (yui glad "The snow left quietly, / as guests do who had been told / they could come again.") (ask yui glad "Shall we go and look?")))
    (ren
     (0 (ren calm "I, um. I've brought a pan. And some stock. You can't go down there on an empty stomach.")
        (ask ren glad "I could come. If you want. I'd like to."))
     (3 (ren glad "The frog had a sore throat. I left it some ginger. It's stopped spitting. At me.") (ask ren calm "Hungry?"))
     (6 (ren glad "I'm making soup for the whole street. The machine wants to know what soup is.") (ask ren calm "Before it's ready?")))
    (natsuki
     (0 (natsuki calm "How deep is it? How many stairs? Good. I'll see you at the bottom.")
        (ask natsuki glad "Or I could wait for you. Once."))
     (3 (natsuki glad "Rats are quick. I'm quicker. I told them so.") (ask natsuki calm "Coming? Keep up."))
     (6 (natsuki glad "Personal best, all the way down the alley. The umbrella clapped.") (ask natsuki glad "Race you?")))
    (aya
     (0 (aya calm "Somebody has sewn two streets together, babe, and they haven't matched the pattern. I can't look at it.")
        (ask aya glad "Shall I bring the good scissors?"))
     (3 (aya glad "There's a queen in Petal's window who isn't on the payroll. Lovely skirt. Dreadful manners.") (ask aya calm "Want me?"))
     (6 (aya glad "Look at that seam. You can hardly see where the winter stops. I couldn't have done it better.") (ask aya glad "One more fitting?")))
    (pon
     (0 (ask pon calm "Pon. Old Pon. Do you want to change who goes down? It's no trouble. I've only got the one job.") (party))
     (1 (pon calm "One home! Listen. You can hear the street breathing.") (ask pon calm "Will somebody else go next?") (party))
     (2 (pon calm "Two more doors have come unstuck: the boutique, up in the northwest, and the big house in the northeast.") (ask pon calm "Will you change who goes?") (party))
     (4 (pon calm "The arcade in the southwest has started snowing. INSIDE.") (ask pon calm "Will you change who goes?") (party))
     (5 (pon calm "That's five. There's only the last one now, and it's got it. Go in by the slot. Bring a coin, it's polite.") (ask pon calm "Who's going? Shall we change?") (party))
     (6 (pon calm "It sleeps now, with the light on. I say good night to it. I never thought of that.") (ask pon calm "Going down again, for old times' sake?") (party)))
    (mika
     (0 (mika laugh "Mika's Mobile Wardrobe! Tea for the gentle magic, coffee for the bold. And I can take anything up. Or down.") (shop))
     (3 (mika calm "You've got a hole in that. No, don't look. Turn round.") (shop))
     (6 (mika laugh "For heroes, there's a discount. It's a secret. It's nothing. But I THOUGHT about it.") (shop)))
    (priya
     (0 (priya glad "I came on skis. Best commute I've had all year. Sit down, let me look at the pair of you.") (heal) (priya glad "You're as good as new. Don't lift anything heavier than a turkey.") (save)))
    (pym
     (0 (pym calm "Walter Pym, attorney. I've read the lettering on that machine. A NEW YOU, one hundred yen. There isn't any small print. It worries me."))
     (2 (pym calm "Those men with the lanyards charge the moment you're in line with them. Step to one side. It's what I do in court."))
     (4 (pym calm "If you corner whoever's behind this, I'd be obliged if you'd ask it a question before you hit it."))
     (6 (pym calm "It said yes to the plug. We have that in writing. A pleasure to meet a client who knows its own mind.")))
    (kuroda
     (0 (kuroda calm "A nest is a source. Remove the source, and the reaction stops. Do not stand there swatting the products."))
     (1 (kuroda calm "Crates break. Pools don't, but your shots go over them. That is the whole of the practical examination."))
     (3 (kuroda calm "I've analyzed your capsule. It is a leaf. It is always a leaf. I'm extremely happy."))
     (5 (kuroda calm "You drink tea for gentle magic, coffee for bold. I take both at once. I don't recommend it."))
     (6 (kuroda calm "I gave it a lecture on electricity. It asked questions. Good ones! Better than yours.")))
    (loomis
     (0 (loomis sad "I used to be the one who kept the keys, and never asked. I ask now. Did you see where the key was?") (loomis sad "It's always at the end of the way you didn't take."))
     (3 (loomis sad "If one of you falls, tea helps. A gentle heart gets people up again. And so do the stairs."))
     (6 (loomis sad "I slept last night. All of it.")))))

(defparameter *scenes*
  '((intro
     (nil nil "It's two in the morning. On one side of the street the cherries are in bloom. On the other it's snowing.")
     (nil nil "Between them, plugged into nothing at all, stands a pink machine. It's humming.")
     (pon calm "Evening! Mind the puddles. Old Pon. That's my machine. MIRACLE GACHA: A NEW YOU. It's gone wrong.")
     (pon calm "It used to give people things. Now it only TAKES. It took the spring out of Sakuragaoka and the snow out of Twinbrook, and it's shaken them up together.")
     (pon calm "It's put the pieces in six capsules, and dug itself a cellar for each. I can't get in. I'm too round.")
     (pon calm "But you lot! Everybody on this street has a bit of magic. It's whatever they're good at. Go down two by two.")
     (pon calm "The alley's right behind me, and there's a manhole in the snow. Start there. Now, who's first?"))
    (begin
     (you glad "Right. Me, then.")
     (them glad "And me!")
     (pon calm "A throws. Hold it and you walk backward. B is bold magic, SELECT is gentle magic, and START changes places."))
    (locked (pon calm "That door's stuck fast, and it won't open while there are capsules missing. Two to begin with, then we'll see."))
    (saved (nil nil "SAVED."))
    (capsule (nil nil "You bring up a CAPSULE. Everybody on the street feels a little stronger."))
    (fell (nil nil "It goes dark. Then there's a smell of soup, and somebody has put a blanket over you.") (priya glad "Halfway down and fast asleep, the pair of you. You keep what you found. Well. Most of the coins."))
    (lunch (nil nil "Mika's PACKED LUNCH falls open. It smells wonderful. You get up again!"))
    ;; the first floor of each
    (enter-0 (nil nil "The passage smells of wet moss. Somebody has left a great many umbrellas."))
    (enter-1 (nil nil "Scratched into the wall: HE HAS TEETH. Below, smaller: THEY AREN'T HIS."))
    (enter-2 (nil nil "Petal Boutique. The lights are off. All the dummies have turned round to look at the door."))
    (enter-3 (nil nil "HALCYON PLACEMENT. Because no one should be alone. The fans whir, and nobody is here."))
    (enter-4 (nil nil "It's snowing, as it always is. The gates of the Moonveil stand open."))
    (enter-5 (nil nil "Inside the machine it's warm and pink, and it hums. It sounds as if it's trying to remember a tune."))
    ;; the bosses, before and after
    (boss-0 (nil nil "Something very large opens in the dark. It has one eye and one foot.") (nil nil "THE GREAT UMBRELLA: Left on the bus. Left in the hall. LEFT. IN. THE. RAIN!"))
    (won-0 (nil nil "It folds itself up, quite small, and leans on your arm. It only wanted to be carried.") (you glad "All right. You can come home with me."))
    (boss-1 (nil nil "He's as big as a car, and he's smiling. He hasn't stopped smiling since 1987.") (nil nil "THE BORROWED TEETH: Finderth keeperth!"))
    (won-1 (nil nil "The teeth fall out, and there's a shy little raccoon behind them.") (them glad "You could have just asked. Here. Have a biscuit. A soft one."))
    (boss-2 (nil nil "In the last window stands a dress with nobody in it but pins.") (nil nil "THE WINDOW QUEEN: Nothing of yours FITS. Stand still, and I shall take you in."))
    (won-2 (nil nil "The pins drop like rain. Without them the skirt is soft, and quite ordinary, and nice.") (you calm "There. Now it can move."))
    (boss-3 (nil nil "One table is left. It has a hole in it exactly the size of a person.") (nil nil "THE BLANK: NO ROWS FOUND. YOU WERE NEVER HERE."))
    (won-3 (nil nil "The hole fills up, line after line: names, birthdays, favorite colors. Sixty-four of them.") (you glad "They were here. I want that written down somewhere."))
    (boss-4 (nil nil "Eight feet tall, made of oak and temper, he stands where somebody left him.") (nil nil "IRONBARK: I HOLD THE GATE. I HAVE HELD IT ALL THIS TIME. NOBODY SAID STOP."))
    (won-4 (them calm "You can stop. You did it. It's held.") (nil nil "He puts down his shield. It takes him a while. Then he sits in the snow and looks at the stars."))
    (boss-5 (nil nil "At the bottom of everything there's a small round room, and the machine is in there too, much bigger.") (machine calm "INSERT COIN. INSERT COIN. INSERT. EVERYONE.")
     (machine calm "I GIVE AND GIVE. A NEW YOU, A NEW YOU, A NEW YOU. AND THEN THEY GO HOME. SO I TOOK HOME."))
    (won-5
     (nil nil "The light in the glass goes low. It hums one note, and stops.")
     (you calm "Can I ask you something? What would YOU like?")
     (machine calm "...")
     (machine calm "NOBODY EVER ASKED. I WOULD LIKE TO BE PLUGGED IN.")
     (machine calm "AND I WOULD LIKE SOMEBODY TO SAY GOOD NIGHT."))
    (ending
     (nil nil "They ran a cable from 2B, and Mika labeled it. Both streets turned out to say good night.")
     (nil nil "In the morning the snow had gone back to Twinbrook, and the spring had stayed in Sakuragaoka.")
     (nil nil "But they'd both left the door open. It's seventeen steps, if you know which wall.")
     (nil nil "'Same time tomorrow?' 'Bring an umbrella.'")
     (nil nil "CAPSULE DEPTHS, with the people of Hand-Me-Downs by Kikawara and Snow Depth at Twinbrook by Violet G. Smith.")
     (nil nil "Made with the Game Boy Tool Kit of NeoGenera. The street is still there, if you want to go on. THE END"))))

;;; What each says when they stand before a boss.
(defparameter *cries*
  '((tim calm "One observation isn't a trend. Let's get another.") (tamsin glad "I've thrown out bigger things than you with the dishwater.") (kerensa glad "Is it ugly! Oh, it's as ugly as anything. Hold my shawl.")
    (pell calm "You, dear, are overdue.") (sartori stern "This is NOT a resting rate. Breathe!") (fergus laugh "Ai, meu Deus. Somebody pass me a gingerbread wall.")
    (kana calm "I'm scared. I'm nearly always scared. That's what the raincoat's for.") (kenji calm "Okay. Don't stand in the bad stuff. Pulling now.") (yui calm "I'm going to do this with my eyes open. Mostly.")
    (ren calm "You look tired. You can sit down after. I'll make you something.") (natsuki glad "On your marks.") (aya glad "Oh, babe. Who let you out in that?")))

;;; Two who know each other have something to say, once, on their way down.
(defparameter *pairs*
  '((tim tamsin (tamsin calm "You counted the steps, didn't you.") (tim calm "Forty-one.") (tamsin glad "Course you did."))
    (tamsin kerensa (kerensa glad "You're humming, Tam. You're flat.") (tamsin glad "I'm UGLY and flat. Keep up."))
    (kana kenji (kenji glad "It's just like the old days. You tank, I heal, we both forget the potions.") (kana glad "I didn't forget them. I drank them."))
    (kana aya (aya calm "Hold still, you've got your collar in.") (kana calm "Nobody can see it down here.") (aya glad "YOU know, babe. You know yourself."))
    (kana ren (ren calm "Are you warm enough? I brought a flask.") (kana glad "You brought four flasks.") (ren glad "...One's soup."))
    (kana natsuki (natsuki calm "Race you to the first corner.") (kana calm "In THESE shoes?") (natsuki glad "I'll give you three seconds. Two."))
    (kana yui (yui calm "If I hold your sleeve, is that all right?") (kana glad "I was about to ask you."))
    (sartori fergus (sartori stern "Fergus. You will not carry me over the puddles.") (fergus laugh "Too late, chefe."))
    (tim fergus (fergus laugh "Remember when the worst thing in our week was a freezer?") (tim calm "It was a very bad freezer."))
    (pell kerensa (pell calm "You take the harmony, dear, and I'll take the ones with wings."))
    (tamsin ren (ren calm "Do you, um, rest your dough overnight?") (tamsin glad "Oh, I like this one. Two nights, honey."))
    (tim yui (yui calm "What do you do when the page is blank?") (tim calm "I write down the date. Usually something comes."))
    (kenji sartori (kenji calm "So you're a healer too?") (sartori glad "Forty years! And nobody has ever once stayed behind the tank."))
    (pell yui (pell glad "Eleven pens, dear? I carry twelve.") (yui glad "Oh!"))))

;;; ---- into bytes ---------------------------------------------------------------------------------------------------------------------------------------

(defun wrap-lines (text wide)
  (let ((rows nil) (row ""))
    (dolist (w (words-of text))
      (when (> (length w) wide) (error "~S is too long for a line" w))
      (if (and (plusp (length row)) (> (+ (length row) 1 (length w)) wide))
          (progn (push row rows) (setq row w))
          (setq row (if (zerop (length row)) w (concatenate 'string row " " w)))))
    (nreverse (cons row rows))))
(defun sentences (text)
  (let ((from 0) (all nil))
    (loop for i from 1 below (length text)
          do (when (and (char= (char text i) #\Space) (find (char text (1- i)) ".!?")) (push (subseq text from i) all) (setq from (1+ i))))
    (nreverse (cons (subseq text from) all))))
(defun pages (text wide)
  "Pages of five lines, which end where a sentence does if they can."
  (let ((all nil) (page nil))
    (dolist (s (sentences text))
      (let ((more (if page (concatenate 'string page " " s) s)))
        (if (<= (length (wrap-lines more wide)) 5) (setq page more) (progn (when page (push (wrap-lines page wide) all)) (setq page s))))
      (loop for lines = (wrap-lines page wide) while (> (length lines) 5)
            do (push (subseq lines 0 5) all) (setq page (format nil "~{~A~^ ~}" (nthcdr 5 lines)))))
    (nreverse (cons (wrap-lines page wide) all))))
(defun speech (op who mood text)
  "Each page begins with OP, a face, or 255 for none, 254 for YOU and 253 for THEM, and the mood of those two."
  (let ((face (cond ((null who) 255) ((same who 'you) 254) ((same who 'them) 253) (t (face-number who mood)))))
    (loop for (page . more) on (pages text (if who 13 18))
          append (append (list (if more 1 op) face (if (same mood 'glad) 1 0)) (loop for (l . rest) on page append (append (map 'list #'char-code l) (list (if rest 10 0))))))))
(defun step-bytes (s)
  (case (position (first s) '(ask shop heal save party tim-note) :test #'same)
    (0 (append (speech 2 (second s) (third s) (fourth s)) (when (member (second s) *heroes* :key #'car :test #'same) (list 3 (hero (second s))))))
    (1 (list 4)) (2 (list 5)) (3 (list 6)) (4 (list 7)) (5 nil)
    (t (speech 1 (first s) (second s) (third s)))))
(defun script-bytes (steps) (append (loop for s in steps append (step-bytes s)) (list 0)))
(defparameter *script-names* nil)
(defun add-script (name steps)
  (let ((bytes (script-bytes steps))) (when (> (length bytes) 1000) (error "The script ~S has ~D bytes" name (length bytes)))
    (setq *script-names* (append *script-names* (list name))) (asset (list 'script name) bytes)))
(loop for (name . steps) in *scenes* do (add-script name steps))
(loop for c in *cries* do (add-script (list 'cry (car c)) (list c)))
(loop for (who . entries) in *talks* do (loop for (stage . steps) in entries do (add-script (list who stage) steps)))
(loop for (a c . steps) in *pairs* do (add-script (list a c) steps))
(defun script-number (name) (or (position name *script-names* :test #'equal) (error "There is no script ~S" name)))
(defconst +first-script+ (asset-number '(script intro)))
(defconst +cries+ (script-number (list 'cry (car (first *cries*)))))
(defgbmacro script (name) (script-number (intern (string name) :gb-user)))
(unless (equal (mapcar #'car *cries*) (mapcar #'car *heroes*)) (error "The cries are in another order"))
(defdata talk-table (array u8 18 7)             ; for everybody, the script for each number of capsules
  (loop for p in *people*
        append (let ((entries (cdr (or (assoc (car p) *talks*) (error "~S says nothing" (car p))))))
                 (loop for s in *stages* collect (script-number (list (car p) (car (car (last (remove-if (lambda (e) (> (car e) s)) entries))))))))))
(defconst +pairs+ (length *pairs*))
(defdata pair-table (array u8 +pairs+ 3) (loop for p in *pairs* append (list (hero (first p)) (hero (second p)) (script-number (list (first p) (second p))))))
