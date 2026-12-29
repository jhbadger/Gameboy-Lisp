;;;; story.lisp -- everything that is said, who stands where and when, and whom one can play.
;;;;
;;;; A script is a list of steps:
;;;;   (somebody mood "words")      somebody speaks; long speeches become several pages
;;;;   (ask somebody mood "words")  the same, with YES and NO after it; NO ends the script
;;;;   (chapter n) (yen n) (give "item") (snack n) (match name) (drill n) (shop name) (wardrobe) (save) (gacha) (picture name) (go area x y way) (finish)
;;;;   (owned "item" script)        go on with another script if she has the item

(in-package :gb-user)

;;; Chapters: 0 the morning, 1 to find Ren, 2 Kenji, 3 Yui, 4 Mika, 5 Natsuki, 6 Aya, 7 Ren, 8 to 10 the Lantern Cup, 11 the river, 12 afterwards.
(defparameter *scripts*
  '((intro
     (mika laugh "Rise and shine, little sister! It's Monday, it's spring, and there's a notice on the avenue.")
     (mika calm "THE LANTERN CUP. Mixed doubles, on festival night, by the river. Every pair in Sakuragaoka.")
     (kana sad "I played tennis for one term, when I was fourteen. It was mostly bending down.")
     (mika laugh "You've got long legs now! Well. Legs. Here: my gym things, my old racket, and my plimsolls. Hand-me-downs!")
     (kana calm "Who would I even play with?")
     (mika calm "They say Ren Saeki has lost his partner again. He's on the campus court every day. Go right along the avenue.")
     (mika calm "The mirror is for changing clothes. The bed is for saving. Shout if you get stuck!")
     (chapter 1))
    (mika-1 (mika calm "Ren Saeki, campus court. Out of the door, along the avenue, and right at the end. Have you got a hanky?"))
    (mika-2 (mika laugh "You're on the ladder? My little sister, on a LADDER? I'm going to label everything you own."))
    (mika-4
     (mika calm "So you've beaten two of them, and I'm next. Did nobody tell you I was captain at school?")
     (kana sad "You never said!")
     (mika laugh "You never asked! The clay court, by the river. I won't go easy. I've waited twenty years for this.")
     (ask mika calm "Shall we?") (match mika))
    (mika-win
     (mika sad "Out! It was out! It was... no. It was in. It was in by a sock.")
     (mika laugh "Oh, LOOK at you. You turned round before I'd even hit it. I taught you that. I'm sure I did.")
     (mika calm "Natsuki is next. She runs laps down by the river, past the bridge. She's fast, so make her stop.")
     (chapter 5))
    (mika-lose (mika calm "Up you get. It's your feet. You wait to see where it's going, and then you go. Go first, and see after."))
    (mika-again (mika laugh "A rematch? Get your shoes!") (ask mika calm "To the river?") (match mika))
    (mika-more (mika laugh "Again! Again! No, wait, I've got a stitch."))
    (mika-cup (mika laugh "I've made a banner. It's nine metres long. You're not allowed to be embarrassed, it's a rule."))

    (bed (ask nobody calm "Mika's old quilt. Save the game?") (save))
    (mirror (wardrobe))
    (gacha
     (ask nobody calm "MIRACLE GACHA: A NEW YOU! 100 yen. It isn't plugged into anything. Put in a coin?") (gacha))
    (notice (nobody calm "THE LANTERN CUP. Mixed doubles by the river. Only pairs who have climbed the club ladder may enter."))
    (lantern (nobody calm "A paper lantern. It isn't lit yet."))

    ;; Ren
    (ren-1
     (ren calm "Sorry! String went. Did it get you? You're new. I'd have remembered you.")
     (ren sad "That sounded like a line. I'll start again. Hi. Could I have my ball?")
     (kana calm "Here. I'm Kana. I heard that you need a partner.")
     (ren calm "My last one said that it was like playing with a very polite wall. I cover everything. I go for all of them.")
     (kana glad "I've been a wall for six years. Teach me, and I'll tell you when to stop.")
     (ren glad "Ha! All right. A or B to swing. Press early, and the shot is stronger. Hold the pad to aim it.")
     (ren calm "A is topspin: fast. B is slice: slow and low. Press A then B for a lob, B then A for a drop shot.")
     (ren calm "To serve, press A to throw it up, and A again at the top. Try it! I'll hit them to you. Three misses and we stop.")
     (drill 0))
    (ren-taught
     (ren glad "You've got hands. Now listen. To enter the Cup we both need to be on the club ladder.")
     (ren calm "Five rungs. Kenji Ota is the first; he'll be in the arcade. Then Yui, your sister, Natsuki, and Aya.")
     (kana sad "And after Aya?")
     (ren calm "After Aya there's me. Come back any time to practise. And look in the shops. Clothes matter more than people think.")
     (yen 500) (chapter 2))
    (ren-drill
     (ren calm "Want to hit some? It's good for you, and I've got nobody else to be polite to.")
     (ask ren glad "A long rally?") (drill 0))
    (drill-done (ren calm "Good. Same time tomorrow? Or now. Now's fine too."))
    (ren-7
     (ren calm "All five. I watched you beat Aya. You weren't looking at her. You were looking at where she'd be.")
     (kana calm "You taught me that.")
     (ren glad "So this is the last lesson, and I'm not going to be polite.")
     (ask ren calm "The captain's place, best of the evening light. Ready?") (match ren))
    (ren-win
     (ren glad "You passed me. You looked left, and you went right, and you passed me. Nobody's ever...")
     (ren calm "Listen. I cover everything. It's not being good. It's being scared that if I stopped, it would all fall over.")
     (kana calm "Then stop. When it's mine, I'll shout.")
     (ren glad "Here. It's my racket. It knows the way. Tonight, by the river, when they light the lanterns.")
     (give "Captain's") (chapter 8))
    (ren-lose (ren calm "Closer than it looked. You had me at the net, twice. Have something to eat, and come and do it again."))
    (ren-again (ask ren glad "You against me? I'd like that. Shout at me again.") (match ren))
    (ren-more (ren glad "That was amazing. My face hurts. Is that smiling? I think that's smiling."))

    (ren-8
     (ren sad "They're all here. My father's here. I can't feel my hands.")
     (kana glad "I've got two spare. What do we do?")
     (ren calm "Doubles. You take what's yours, and I take the rest. When you wind up for a ball, that's you shouting MINE, and I'll stay out of it.")
     (ask ren glad "First round: the second-years. Shall we?") (match second))
    (second-win
     (second stern "What's got into the captain? He looked like he was having fun.")
     (ren glad "Six games I've played with that boy, and he never once saw me stand still.")
     (yen 500) (chapter 9))
    (ren-9
     (ren calm "The semi-final. It's Goro and Chouchou. Goro was a wrestler. Chouchou was a bouncer, before he was a butterfly.")
     (chouchou glad "SPARKLE, honeys! From the DIAPHRAGM! We shall be merciless!")
     (ask goro calm "Good clothes, those. Ready when you are.") (match goro))
    (goro-win
     (chouchou glad "I weep! I weep with JOY! Goro, my hanky! No, the big one!")
     (kana glad "One more. Ren, it's only one more.")
     (chapter 10))
    (ren-10
     (aya calm "Well, babe. Here we are. I've made us matching jackets, and she won't wear hers.")
     (natsuki glad "It's got SLEEVES. I can't run in sleeves! Kana! Best of luck! Lose!")
     (ren calm "Kana. Whatever happens, thank you for calling me off.")
     (ask kana glad "Don't you dare say goodbye to me before a tiebreak. Ready?") (match cup))
    (cup-win
     (picture cup)
     (ren glad "We won. Kana, we won! I stood still for HALF of it!")
     (mika laugh "THAT'S MY SISTER! THAT'S MY LITTLE SISTER! THOSE ARE MY OLD PLIMSOLLS! Probably!")
     (aya glad "You were magnificent. Your hem's coming down. I've never seen anything so good.")
     (natsuki glad "Rematch! Tomorrow! Seven o'clock! No? Eight?")
     (kana calm "They're lighting the lanterns. Ren's gone down to the water.")
     (yen 5000) (chapter 11))
    (cup-lose (ren calm "It's all right. They're going to let us try again; Chouchou has threatened to weep on the umpire."))
    (ren-11
     (picture river)
     (ren calm "I come here most Fridays, when the sun goes down. I never asked anybody before.")
     (kana calm "What did your father say?")
     (ren glad "He said that my partner has a very loud voice. Then he said, good. And he had two bowls of soup.")
     (kana glad "I used to think that being behind somebody, or in front of them, was all there was.")
     (ren calm "And what is it, then?")
     (kana calm "Knowing where the other person is.")
     (ren calm "You've got odd socks on.")
     (kana glad "You can't see everything that matches, you know.")
     (nobody calm "One lantern after another goes out on the water, and nobody is keeping score.")
     (chapter 12) (finish))
    (ren-12 (ren glad "Morning. I've made too much lunch again. After practice? You can be as loud as you like."))
    ;; Kenji
    (kenji-0 (kenji sad "This crane owes me eleven thousand yen. I'm not leaving till it says sorry."))
    (kenji-2
     (kenji glad "You're on the ladder? I'm on the ladder! I'm the bottom of it. I hold it steady.")
     (kana calm "You heal in games. What do you do in tennis?")
     (kenji calm "I get it back. That's all. High and slow, and then the other person makes a mistake and I say sorry.")
     (ask kenji glad "There's a court on the roof. Now?") (match kenji))
    (kenji-win
     (kenji glad "GG! You stopped waiting for me to miss. That's when I knew.")
     (kenji calm "Here, take my hoodie. You'll get cold up here. It's got pockets. It's got a lot of pockets.")
     (give "Big Hoodie")
     (kenji calm "Yui's next. She's in the library. She won't look like she's winning. She'll just be winning.")
     (chapter 3))
    (kenji-lose (kenji sad "Sorry! I mean, GG. Tip from a healer: lobs come down in the end. Stand under it, and smash it."))
    (kenji-again (ask kenji glad "Best of whatever, on the roof? I've been practising against a wall. It won.") (match kenji))
    (kenji-more (kenji glad "I'll get the drinks. One of each flavor, like always."))

    ;; Yui
    (yui-0 (yui calm "Shh. Oh! It's all right, it's only me here. I was shushing myself."))
    (yui-3
     (yui calm "Ren said that you'd come. I wrote it down, in case I was asleep.")
     (kana calm "I didn't know you played.")
     (yui calm "I don't like hitting it. I like where it lands. There's always one place where nobody is.")
     (ask yui glad "The garden court is empty at this hour. Would you?") (match yui))
    (yui-win
     (yui glad "Oh, that was lovely! The last one. It had a door in it, and you just went through.")
     (yui calm "Aya's been looking for you, outside. She said that it was a matter of some urgency. And your sister is next.")
     (yen 200) (chapter 4))
    (yui-lose (yui calm "It's only that I always knew where you'd put it. You look there first. Try looking at the heron instead."))
    (yui-again (ask yui calm "Again? I've got a new pen. I thought I might hit a comma.") (match yui))
    (yui-more (yui glad "I'm going to write about that. I'll change your name. No. I won't."))

    ;; Aya
    (aya-3
     (owned "Striped Bra" aya-talk)
     (aya calm "Stop. Stand there. White on top and stripes below. Don't ask me how I know, babe, I always know.")
     (kana sad "It's under my clothes! Nobody can see it!")
     (aya calm "That's the entire point. It's not for anybody. Even if nobody else can see, you know yourself.")
     (aya glad "You walk about all day, knowing. And then it's match point, and your knees go, and there it is. You match.")
     (aya calm "Here. Stripes, to go with your stripes. Put them both on in front of the mirror, and see what happens to you.")
     (give "Striped Bra")
     (nobody calm "A MATCHING PAIR beneath makes her calm: when a game can be won or lost, all she does is better."))
    (aya-talk (aya calm "Shoulders down. Breathe out. You've got as much right to the court as anybody. Everything else is just shopping."))
    (aya-0 (aya calm "Good bones, terrible shorts. Come and see me when you've beaten somebody."))
    (aya-6
     (aya calm "I wondered when it would be me. I don't lose, babe. I've never had a hair out of place.")
     (kana calm "Doesn't that get tiring?")
     (aya sad "...")
     (aya calm "Ms. Kanzaki has had the runway chalked. There'll be people. Good. I like people.")
     (ask aya glad "Ready to be looked at?") (match aya))
    (aya-win
     (aya sad "My lipstick's on my chin. My plait's come down. Everybody saw.")
     (aya glad "And I got to that last ball! Did you see me run? I've never RUN before! I looked like a goose!")
     (kana glad "You looked wonderful.")
     (aya glad "Go on. Up the ladder. He's on the campus court, pretending not to wait for you.")
     (chapter 7))
    (aya-lose (aya calm "You were playing the clothes, babe. Play me. And do something about the bag."))
    (aya-again (ask aya glad "The runway's free, and I've got flat shoes on. Shall we?") (match aya))
    (aya-more (aya glad "Look at my hair! No, look at it! It's a DISGRACE!"))

    ;; Natsuki
    (natsuki-0 (natsuki glad "Can't stop! Lap six! Come back when you're quicker!"))
    (natsuki-5
     (natsuki glad "You came! Is it my turn? It's my turn! I've been running round and round waiting for it to be my turn!")
     (kana calm "Do you ever stop?")
     (natsuki calm "I go great till lap nine. Then I sort of hear myself. So I just don't play long points.")
     (ask natsuki glad "The grass court! Race you!") (match natsuki))
    (natsuki-win
     (natsuki glad "I heard myself! At thirty-forty! And I thought, what if I just carry on? And I hit it into a tree!")
     (natsuki glad "It was GREAT. Here, that's for chicken. Aya's next. She'll be at Petal, being perfect.")
     (yen 600) (chapter 6))
    (natsuki-lose (natsuki glad "Good run! Drop it short, and then go deep. I hate that. Don't tell anyone that I hate that."))
    (natsuki-again (ask natsuki glad "Quarter past, and someone's here! Grass court?") (match natsuki))
    (natsuki-more (natsuki glad "Same time tomorrow! And the day after! And the day after that!"))

    ;; the shops and the town
    (goro-shop (goro calm "Everything in here's had one owner already. I call them hand-me-downs. Good clothes deserve a second go. So do people.") (shop second))
    (kiki-shop (kiki laugh "Hiii! You're BACK! Everything sparkles today! I dusted!") (shop twinkle))
    (kanzaki-shop (kanzaki stern "You may touch the clothes. The clothes will decide whether they like it.") (shop petal))
    (moe-mart
     (ask moe sad "Sorry! Welcome! Sorry. A can of Dragon Volt is 150 yen. It gives you half a star at the start of a match. Would you like one?") (snack 1))
    (natsuki-mart
     (ask natsuki glad "Fried chicken! I made it! 200 yen, and you'll hit like a truck, for one match!") (snack 2))
    (hino-diner
     (ask hino calm "Sit! You're all elbows. Okonomiyaki, however you like it, 300 yen. You'll run on it for a whole match.") (snack 3))
    (saeki-diner (saeki stern "My son is to go into a bank. ...He made this soup himself, you say? Hm. It's hot. It's very good."))
    (saeki-after (saeki stern "Rice with tea poured over it, and a plum. My father made that. I have asked Ren to teach me."))
    (chouchou-cafe (chouchou glad "Welcome HOME! Cute is the uniform, honey. Sparkle is the job. A full star and a long press, and your shot will SPARKLE!"))
    (chouchou-after (chouchou glad "A pair. A MATCHING pair. I've waited nine years for a matching pair!"))
    (kuroda-lab (kuroda calm "Two atoms share a pair of electrons. Neither one gives up its own. A perfectly stable arrangement. I recommend it, for doubles."))
    (kuroda-spin (kuroda calm "Topspin dips, and leaps up after it bounces. A slice floats, and hardly rises. It is the air that does it. Do write that down."))
    (sato-1 (sato calm "Ah, the new one. Socks and shoes, dear, tops and bottoms: things that belong together know it. Wear a whole set, and see."))
    (sato-2 (sato calm "On some nights an old man puts up his machine beside Sakura Heights. He's very good. He never asks whether it will fit."))
    (tanaka-1 (tanaka calm "Beautiful evening! I used to run. Now I watch other people run. It's much better for the knees."))
    (tanaka-2 (tanaka calm "I've sold forty rice balls to the front row alone. They're all here for you two!"))
    (second-0 (second stern "The captain's court. You want to stand behind the line and hit it early. That's what he tells us. Every day."))
    (junior-0 (second stern "When your star meter is full, hold the swing until it flashes. Then stand well back."))
    (pon-hint (pon calm "Hm hm hm. I'm waiting for the festival to be over. An old man likes a quiet court."))
    (pon-12
     (pon calm "A customer! No? A challenger? In the alley, at my age? Pon. Old Pon. I've been old for a long time.")
     (ask pon calm "I've been a teapot. I've been a drainpipe. Shall I be a tennis player?") (match pon))
    (pon-win
     (pon calm "Hm! Hm hm hm. Everybody asks me which one's the real one. I don't stock that. I just do the two that fit.")
     (pon calm "This goes with this. You'll know what to do.")
     (give "Tanuki Bra") (give "Tanuki Pair"))
    (pon-lose (pon calm "You looked at the hat. They all look at the hat."))
))

(defun script-key (name) (list 'script (string name)))
(defparameter *ops* '(end talk ask chapter yen give snack match drill shop wardrobe save gacha picture finish owned))
(defun op (name) (position name *ops* :test #'same))

;;; ---- whom one can play ----------------------------------------------------------------------------------------------------------------------------------
;;; name, foes, court, games to win, chapter, the scripts after winning for the first time, losing, and winning again; prize, experience, star shot;
;;; then for the foes: stats (power speed control spin heart), how often of 256 a shot goes wrong, how far from the net they stand, and how many of
;;; 256 shots are slices, lobs and drops.

(defparameter *matches*
  '((kenji   (kenji)            rooftop   2 2  kenji-win   kenji-lose   kenji-more   500  50 comet  (1 2 2 1 2) 42 96 60 110 10)
    (yui     (yui)              garden    2 3  yui-win     yui-lose     yui-more     700  70 swerve (1 3 5 3 2) 22 88 110 20 50)
    (mika    (mika)             riverside 2 4  mika-win    mika-lose    mika-more    900  90 petals (4 4 4 2 3) 20 92 50 25 15)
    (natsuki (natsuki)          trackside 3 5  natsuki-win natsuki-lose natsuki-more 1200 120 skid  (4 8 4 2 4) 18 94 30 20 15)
    (aya     (aya)              runway    3 6  aya-win     aya-lose     aya-more     1500 150 comet (7 5 7 3 5) 13 92 60 20 35)
    (ren     (ren)              sunset    3 7  ren-win     ren-lose     ren-more     2000 180 swerve (7 7 7 5 5) 11 84 60 25 40)
    (second  (second junior)    festival  2 8  second-win  cup-lose     ren-more     1200 120 comet (6 6 5 3 4) 18 84 50 30 20)
    (goro    (goro chouchou)    festival  2 9  goro-win    cup-lose     ren-more     1600 150 petals (7 4 5 3 6) 22 88 40 20 20)
    (cup     (aya natsuki)      festival  3 10 cup-win     cup-lose     ren-more     3000 200 comet (8 8 8 5 6) 8 84 60 25 40)
    (pon     (pon)              alley     3 99 pon-win     pon-lose     pon-win      2500 220 swerve (9 9 9 9 9) 7 86 80 30 50)))
(defconst +matches+ (length *matches*))
(defun match-number (name) (or (position name *matches* :key #'car :test #'same) (error "There is no match ~S" name)))
(defparameter *shown-names* '((second . "2NDS") (junior . "2NDS") (goro . "GORO") (natsuki . "NATSU") (cup . "AYA")))
(deftexts match-names "KENJI" "YUI" "MIKA" "NATSU" "AYA" "REN" "2NDS" "GORO" "AYA" "PON")

;;; ---- who is where ------------------------------------------------------------------------------------------------------------------------------------------
;;; who (or NIL for a thing), area, x y, which way (0 down, 1 up, 2 left, 3 right), from chapter to chapter, script

(defparameter *places*
  '((nil flat 0 1 0 0 99 bed) (nil flat 0 2 0 0 99 bed) (nil flat 2 1 0 0 99 bed) (nil flat 2 2 0 0 99 bed) (nil flat 4 0 0 0 99 mirror)
    (mika flat 6 4 0 0 1 mika-1) (mika flat 6 4 0 2 3 mika-2) (mika flat 6 4 0 4 4 mika-4) (mika flat 6 4 0 5 7 mika-again) (mika flat 6 4 0 12 99 mika-again)
    (nil avenue 4 2 0 0 11 gacha) (nil avenue 4 2 0 12 99 gacha) (pon avenue 5 3 0 12 99 pon-12)
    (sato avenue 10 5 0 0 3 sato-1) (sato avenue 10 5 0 4 99 sato-2) (tanaka avenue 2 10 3 0 7 tanaka-1) (nil avenue 4 5 0 0 99 lantern) (nil avenue 0 4 0 0 99 lantern)
    (aya avenue 12 4 0 1 2 aya-0)
    (second campus 13 11 2 0 1 second-0) (second campus 13 11 2 6 7 junior-0) (ren campus 3 12 0 0 1 ren-1) (ren campus 3 12 0 2 6 ren-drill) (ren campus 3 12 0 7 7 ren-7) (ren campus 3 12 0 12 99 ren-again)
    (aya campus 7 4 0 3 5 aya-3)
    (nil campus 14 9 0 0 99 notice)
    (natsuki river 11 9 2 0 4 natsuki-0) (natsuki river 11 9 2 5 5 natsuki-5) (natsuki river 11 9 2 6 7 natsuki-again) (natsuki river 11 9 2 12 99 natsuki-again)
    (pon river 3 10 3 3 7 pon-hint)
    (ren river 8 7 0 8 8 ren-8) (ren river 8 7 0 9 9 ren-9) (ren river 8 7 0 10 10 ren-10) (ren river 8 11 0 11 11 ren-11)
    (mika river 6 9 0 8 10 mika-cup) (tanaka river 10 11 2 8 11 tanaka-2)
    (goro second 2 1 0 0 99 goro-shop) (kiki twinkle 3 1 0 0 99 kiki-shop) (kanzaki petal 4 1 0 0 99 kanzaki-shop)
    (aya petal 7 3 2 6 6 aya-6) (aya petal 7 3 2 7 7 aya-again) (aya petal 7 3 2 12 99 aya-again)
    (moe mart 7 1 0 0 99 moe-mart) (natsuki mart 2 3 3 3 4 natsuki-mart) (kenji mart 2 3 3 6 6 kenji-again)
    (hino diner 4 1 0 0 99 hino-diner) (saeki diner 9 5 2 6 10 saeki-diner) (saeki diner 9 5 2 11 99 saeki-after)
    (ren diner 6 1 0 12 99 ren-12)
    (chouchou cafe 4 1 0 0 8 chouchou-cafe) (chouchou cafe 4 1 0 11 99 chouchou-after)
    (kenji arcade 5 4 1 0 1 kenji-0) (kenji arcade 5 4 1 2 2 kenji-2) (kenji arcade 5 4 1 3 5 kenji-again) (kenji arcade 5 4 1 7 99 kenji-again)
    (yui library 5 3 0 0 2 yui-0) (yui library 5 3 0 3 3 yui-3) (yui library 5 3 0 4 99 yui-again)
    (kuroda lab 4 1 0 0 4 kuroda-spin) (kuroda lab 4 1 0 5 99 kuroda-lab)
    (second lab 7 3 3 2 99 junior-0)
    (junior campus 8 8 0 2 99 ren-target)))
(setq *scripts* (append *scripts* '((ren-target (second stern "The captain's painted marks on the practice court. Every hit is good for you, he says.") (ask second stern "Want a go at them?") (drill 1)))))

;;; ---- packing it ------------------------------------------------------------------------------------------------------------------------------------------------

(defconst +talk-wide+ 14) (defconst +talk-rows+ 5)
(defconst +most-script+ 1200)
(defun speech (op who mood text)
  (let* ((lines (wrapped text 14)) (face (if (same who 'nobody) 255 (face-number who mood))) (pages nil))
    (loop while lines do (push (loop repeat 5 while lines collect (pop lines)) pages))
    (setq pages (nreverse pages))
    (loop for (page . more) on pages
          append (append (list (if more (op 'talk) op) face)
                         (loop for (l . rest) on page append (append (map 'list #'char-code l) (list (if rest 10 0))))))))
(defun step-bytes (step)
  (let ((a (second step)))
    (case (position (first step) *ops* :test #'same)
      (2 (speech (op 'ask) (second step) (third step) (fourth step)))
      (4 (list 4 (logand a 255) (ash a -8)))
      (5 (list 5 (item-number a)))
      (7 (list 7 (match-number a)))
      (9 (list 9 (position a *shops* :test #'same)))
      (13 (list 13 (asset-number (list 'court (car (assoc a *pictures* :test #'same))))))
      (15 (list 15 (item-number a) (script-number (third step))))
      ((3 6 8) (list (op (first step)) a))
      ((10 11 12 14) (list (op (first step))))
      (t (speech (op 'talk) (first step) (second step) (third step))))))
(defun script-number (name) (or (position name *scripts* :key #'car :test #'same) (error "There is no script ~S" name)))
(let ((heard (append (mapcar (lambda (p) (car (last p))) *places*) (loop for m in *matches* append (list (sixth m) (seventh m) (eighth m))) (loop for s in *scripts* append (loop for st in (cdr s) when (same (car st) 'owned) collect (third st))) '(intro ren-taught drill-done))))
  (loop for (name . steps) in *scripts*
        do (unless (member name heard :test #'same) (format t "~&Nobody says ~S~%" name))
           (let ((bytes (append (loop for s in steps append (step-bytes s)) (list 0))))
             (when (> (length bytes) 1200) (error "The script ~S has ~D bytes" name (length bytes)))
             (asset (script-key name) bytes))))
(defconst +first-script+ (asset-number (script-key 'intro)))
(defgbmacro script (name) (script-number name))

(deftexts speaker-names "KANA" "REN" "KENJI" "YUI" "MIKA" "NATSUKI" "AYA" "GORO" "CHOUCHOU" "KIKI" "MRS. HINO" "MRS. SATO" "MS. KANZAKI" "PROF. KURODA" "MOE" "MR. SAEKI" "MR. TANAKA" "SECOND-YEAR" "OLD PON")
(defdata face-speaker u8 (mapcar (lambda (f) (position (caar f) '(kana ren kenji yui mika natsuki aya goro chouchou kiki hino sato kanzaki kuroda moe saeki tanaka second pon) :test #'same)) *faces*))

(defconst +places+ (length *places*))
(defdata places-who u8 (mapcar (lambda (p) (if (first p) (person-number (first p)) 255)) *places*))
(defdata places-at (array u8 +places+ 7)        ; area, x, y, way, from, to, script
  (flat (mapcar (lambda (p) (list (area-number (second p)) (third p) (fourth p) (fifth p) (sixth p) (seventh p) (script-number (eighth p)))) *places*)))
(dotimes (c 13)                                 ; is the room for four palettes and seven people enough?
  (loop for (area) in *areas*
        do (let ((here (loop for p in *places* when (and (first p) (same (second p) area) (<= (sixth p) c (seventh p))) collect (first p))))
             (when (> (length here) 3) (error "In chapter ~D there are too many people in ~S: ~S" c area here)))))

;; foe 1, foe 2 or 255, court, games, chapter, scripts, prize, experience, star, stats, wrong, home, slices, lobs, drops
(defdata match-table (array u8 +matches+ 22)
  (flat (mapcar (lambda (m)
                  (destructuring-bind (nil foes court games chapter win lose again prize experience star stats wrong home slices lobs drops) m
                    (append (list (far-figure (first foes)) (if (second foes) (far-figure (second foes)) 255) (court-number court) games chapter (script-number win) (script-number lose) (script-number again)
                                  (logand prize 255) (ash prize -8) experience (position star *star-shots* :test #'same))
                            stats (list wrong home slices lobs drops))))
                *matches*)))
(defdata match-people (array u8 +matches+ 2) (flat (mapcar (lambda (m) (list (person-number (first (second m))) (person-number (or (second (second m)) (first (second m)))))) *matches*)))

;;; Can she get to everybody?  In every chapter each person and thing must have a free cell beside it, or across a counter below it, to which one
;;; can walk from the first door, and so must every door.
(defun solid-cells (area)
  (let* ((bytes (cdr (assoc (list 'area area) *assets* :test #'equal))) (cells (make-array 256)))
    (dotimes (i 256 cells) (setf (aref cells i) (aref bytes (+ 2112 i))))))
(defun reached (cells starts blocked)
  (let ((seen (make-array 256 :initial-element nil)) (todo nil))
    (flet ((visit (x y) (when (and (< -1 x 16) (< -1 y 16) (not (aref seen (+ x (* 16 y)))) (/= (aref cells (+ x (* 16 y))) 1) (not (member (list x y) blocked :test #'equal)))
                          (setf (aref seen (+ x (* 16 y))) t) (push (list x y) todo))))
      (loop for (x y) in starts do (visit x y))
      (loop while todo do (destructuring-bind (x y) (pop todo) (when (or (/= (aref cells (+ x (* 16 y))) 2) (member (list x y) starts :test #'equal)) (visit (1+ x) y) (visit (1- x) y) (visit x (1+ y)) (visit x (1- y))))))
    seen))
(loop for (area) in *areas* for n from 0
      do (let ((cells (solid-cells area)) (starts (loop for d in *doors* when (= (fourth d) n) collect (list (fifth d) (sixth d)))))
           (dotimes (c 13)
             (let* ((here (loop for p in *places* when (and (same (second p) area) (<= (sixth p) c (seventh p))) collect p))
                    (seen (reached cells (list (first starts)) (loop for p in here when (first p) collect (list (third p) (fourth p))))))
               (flet ((free (x y) (and (< -1 x 16) (< -1 y 16) (aref seen (+ x (* 16 y))))))
                 (dolist (p here)
                   (let ((x (third p)) (y (fourth p)))
                     (unless (or (free (1+ x) y) (free (1- x) y) (free x (1+ y)) (free x (1- y)) (and (= (length (first (third (assoc area *areas*)))) 10) (free x (+ y 2))))
                       (error "In chapter ~D nobody can get to ~S in ~S" c (or (first p) (eighth p)) area))))
                 (dolist (d *doors*) (when (= (first d) n) (unless (free (second d) (third d)) (error "In chapter ~D nobody can get to the door ~S of ~S" c d area)))))))))
