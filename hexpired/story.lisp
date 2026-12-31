;;;; story.lisp -- what there is in every place, what happens to it, and everything that is said.
;;;;
;;;; (THING NAME "what it is called" (x y w h) [:when flag] [:unless flag] (verb ...) ...) is something that the hand can point at; of two in the
;;;; same spot the later one counts.  A verb is LOOK TAKE OPEN TALK HIT GO, or the name of an item that is used on it or of a spell that is cast on
;;;; it, or a list of these.  Then comes what happens:
;;;;   "words"                         say them
;;;;   (if flags (...) ...)            FLAGS is a flag, (not flag), or (and ...) of them; the rest is done if they don't hold
;;;;   (get item) (lose item)          TAKE it from the picture for good; HAS-item says whether it is in the bag
;;;;   (set flag) (clear flag)
;;;;   (go place) (ending name)        both end the script
;;;;   (ask "question" ("answer" ...) ...)
;;;;   (sparkle) (flash) (beep) (hint)
;;;; Below, the build plays the story by itself: whatever anybody has done, it must still be possible to win.

(in-package :gb-user)

(defparameter *items*                           ; name, what it is called, three lines about it
  '((letter "BUREAU LETTER" "By midnight: a paw print, a potion, a gold coin.")
    (key "DOOR KEY" "Tastes of tea. You have wondered why. Now you know.")
    (book "SPELL BOOK" "POTION: egg, toadstool, milk. NO FEATHERS!!")
    (pail "PAIL" "It holds things now. A cow would be the next step.")
    (milk "PAIL OF MILK" "Fresh. Enough for one cat and one potion.")
    (corn "CORN" "Hens would sell their mothers for it. Some have.")
    (feather "FEATHER" "White. Not in the recipe. NOT in the recipe.")
    (egg "ROYAL EGG" "Laid by a Duchess. It feels superior.")
    (toadstool "TOADSTOOL" "Red with white spots. Smells of toad.")
    (bottle "EMPTY BOTTLE" "Found in an outhouse. Best not to think about it.")
    (potion "POTION" "It bubbles. Nothing has died yet. Your best one.")
    (bun "OLD BUN" "From last spring. Would dent an anvil.")
    (box "CAKE BOX" "For Miss Vane. It says: DO NOT DROP, PHILOMENA.")
    (coin "GOLD COIN" "The fee for the exam. All the money you have.")
    (mirror "HAND MIRROR" "A spell that meets a mirror goes home again.")
    (paw "PAW PRINT" "Signed by Mr. P. He spat on it, too.")
    (ticket "TICKET 4" "The last owner has stopped being in a hurry.")))
(defparameter *spells*
  '((glow "GLOW" "Makes a light. The only one you get right.") (mend "MEND" "Puts together what is broken, mostly in the right order.") (change "CHANGE" "Turns one thing into another. The book says DON'T.")))

(defparameter *places* nil)                     ; (name title song intro things), the last one first
(defmacro defplace (name title song intro &rest things) `(push (list ',name ,title ',song ,intro ',things) *places*))

(defplace kitchen "YOUR KITCHEN" home "Your kitchen. It has only been on fire twice this week."
  (thing "wall" (0 0 160 96) (look "Stone, on purpose. The wooden one burned down."))
  (thing "ladder" (4 0 24 72) (look "Up to the bedroom. The stairs were a frog for a while, and hopped off.") ((go open take) (go bedroom)) (hit "It rattles. So do you."))
  (thing "jars" (30 6 44 13) (look "NEWT, OLDER NEWT, SALT, and one that hums.") ((take open) "The last time you opened one, Tuesday happened again."))
  (thing "skull" (72 6 16 14) (look "Aunt Agatha. She always said she'd keep an eye on you.") (talk "\"Sit up straight,\" says Aunt Agatha.") (take "She bites.") (hit "\"I felt that,\" says Aunt Agatha.") (mend "\"I am NOT broken, I'm retired,\" says Aunt Agatha."))
  (thing "window" (94 8 30 28) (look "Dark, with a moon. In the distance, Crookspire Tower, where your exam is.") (open "It opens into the garden. So does the door, and with less glass in your knees."))
  (thing "cauldron" (38 28 42 46)
    (look (if potion ("Scraped clean. You are a little proud.") (if brewed ("It is green, it bubbles, and it hasn't exploded. Quick, put it in something!") ("Hot water, waiting for a recipe. There is one in your spell book."))))
    (talk "It says \"bloop\". It has always been a good listener.") (take "It weighs more than you do. You've had that argument.") (hit "BONG. The cat dreams of a church.")
    (egg "You crack the egg into the cauldron. Some of the shell goes along for the ride." (lose egg) (set in-egg) (sparkle) (call brew))
    (toadstool "In goes the toadstool, spots first." (lose toadstool) (set in-toadstool) (sparkle) (call brew))
    (milk (if in-milk ("There's milk in it already. It's a potion, not a pudding.") ("You pour in half of the milk." (set in-milk) (sparkle) (call brew))))
    (feather "The book says NO FEATHERS, underlined, with your name beside it."
      (ask "Put the feather in?" ("GO ON THEN" "It turns pink! It smells of Sunday lunch. A good cook always has a taste..." (ask "Have a taste?" ("SLURP" (ending chicken)) ("NO!" "You fish the feather out again, and throw it out of the window. The wind takes it back to the hens." (lose feather) (clear feather)))) ("NO" "You feel almost responsible.")))
    (bottle (if brewed ("Glug, glug, glug. One POTION OF COMPETENCE. It even has a cork." (lose bottle) (get potion)) ("You fill the bottle with hot water, and pour it back. That was fun.")))
    (bun "The bun sinks and takes the bottom out of the... no. It just sits there. You get it back.")
    (change "The cauldron becomes a slightly different cauldron. Nobody will ever know."))
  (thing "table" (84 48 48 36) (look "Three legs are oak. The fourth is hope.") (hit "The teapot jumps."))
  (thing "teapot" (84 32 32 22) (look (if has-key ("Your best teapot. It's empty, apart from tea.") (if door-open ("Your best teapot. It's empty, apart from tea.") ("Something in it goes clink. Tea doesn't, as a rule."))))
    ((open take) (if key ("There's nothing in it but tea.") ("You turn it over. Out come cold tea and the DOOR KEY. That's where a sensible witch keeps it, so why did you?" (get key)))) (talk "\"I'm a little...\" No. It's just a teapot. For now.") (hit "It has done nothing to you. Yet."))
  (thing "letter" (112 46 18 9) :unless letter (look "It's for you, from the Bureau of Witchcraft. TAKE it and read it.")
    ((take open) (get letter) "\"DEAR MISS BOTCH, your learner's licence hexpires at midnight. You are 34. This has gone on long enough." "For the exam, bring: 1. your familiar's paw print. 2. A potion that works. 3. One gold coin. - DAME QUILLFEATHER\""))
  (thing "Mr. Pemberton" (4 58 38 36)
    (look (if cat-awake ("Your familiar. He's awake, and disappointed.") ("Your familiar, asleep since Thursday. A saucer of something might wake him."))) ((talk open) (if cat-awake ("\"If you must know,\" says Mr. Pemberton,") ("Without opening an eye, he says:")) (hint))
    (take "He goes limp, then heavy, then sharp.") (hit "You'd never. And he'd win.")
    (milk (if cat-awake ("He has had his. He pretends otherwise.") (if letter ("One ear, one eye, then all of him. He empties the saucer and puts his paw on the form, where it says FAMILIAR." (set cat-awake) (get paw)) ("He'd sign anything for that. You ought to have something for him to sign. What about that letter?"))))
    (egg "\"Raw?\" he says. \"What am I, a weasel?\"") (glow "\"Turn that OFF,\" says Mr. Pemberton.") (mend "\"There's nothing wrong with me,\" he says. \"Try yourself.\"") (change "He looks at you. You put your hand down again, slowly.") (mirror "\"Yes,\" says Mr. Pemberton. \"Quite right.\""))
  (thing "door" (134 18 26 60) (look (if door-open ("The way to the garden.") ("The way to the garden. It's locked, to keep you in. That was the village's idea.")))
    ((open go key) (if door-open ((go garden)) (if has-key ("The key turns, with a little tea." (lose key) (set door-open) (go garden)) ("Locked. Now where does one keep a key?"))))
    (hit "You hit the door. The door wins on points.") (change "For a moment it's a rather nice curtain. Then it's a locked door that is cross with you.") (mend "It isn't broken. It's shut.")))

(defplace bedroom "YOUR BEDROOM" home "Your bedroom, under the roof. Mind your hat."
  (thing "wall" (0 0 160 96) (look "Purple. You ran out of ideas, not of paint."))
  (thing "round window" (52 8 28 28) (look "A moon goes by. It doesn't stop.") (open "Painted shut. You painted it."))
  (thing "bed" (2 34 68 54) (look (if book ("It has lain down. You know how it feels.") ("Three legs and a book. It has been that way since the woodworm."))) (go "If you lie down now, you'll wake up without a licence.") (mend "All its feathers move to one end. It was fine before, for a bed."))
  (thing "old book" (54 78 24 13) :unless book (look "It holds up the bed. The title is SPELLS FOR THE SLOW.")
    ((take open) "You pull it out. CRASH, says the bed." (get book) "It's your SPELL BOOK! Three spells have no jam on them: GLOW, MEND and CHANGE. Pick CAST to use them."))
  (thing "wardrobe" (78 20 36 60) (look "Seven purple robes, for every day of the week. All of them say TUESDAY.") ((open take) "You're wearing the clean one. That's the sad part.") (go "You've tried that. There's no snow, just moths.") (talk "\"Occupied,\" say the moths."))
  (thing "long mirror" (118 26 26 56) (look (if mended ("There you are. All in one piece, which doesn't help.") ("There are two of you, a left one and a right one. Both need a comb."))) (talk "\"Who is the fairest of them all?\" \"How long have you got?\" says the mirror.") (hit "Seven more years of bad luck. You can't tell the difference.")
    (mend (if mended ("It's as good as new, and wishes it weren't.") ("The crack closes! You did a spell right! You look round, but nobody saw it." (sparkle) (set mended))))
    (change "Your nose becomes a turnip, then a nose. Spells do bounce off mirrors. That's worth knowing!") (take "It's as tall as you are. A smaller one would be handy, though."))
  (thing "ladder" (114 80 46 16) (look "Down to the kitchen.") ((go open take) (go kitchen))))

(defplace garden "THE GARDEN" outside "The garden. It's tidy where nothing grows."
  (thing "sky" (0 0 160 58) (look "Stars. One of them is falling, and good for it."))
  (thing "grass" (0 58 160 38) (look "You planted it yourself. It came up as grass, which was a surprise."))
  (thing "moon" (100 2 24 24) (look "Full, and it's looking at you. Let it.") (take "You and every witch before you."))
  (thing "cottage" (0 14 30 60) (look "Home. The door is open, because now you know how it works.") ((go open) (go kitchen)))
  (thing "outhouse" (34 16 32 58) (look "It leans, and it sighs when you walk by.") (go (go outhouse)) (open (go outhouse)) (hit "\"Ow,\" says the outhouse.")
    (talk "\"Good evening. Barnaby, warlock. I got a spell wrong in 1612. If you know CHANGE, do have a go at me. I do get lonely.\"")
    (change "A witch who was good at this could help him. The book says: NEVER ON ANYTHING BIGGER THAN YOU." (ask "Cast CHANGE anyway?" ("OF COURSE" (ending outhouse)) ("NO" "\"Another four hundred years, then,\" says the outhouse.")))
    (mend "You straighten him. \"Oh, my back!\" says the outhouse. \"Thank you!\" He leans again, out of habit."))
  (thing "henhouse" (70 18 42 60) (look "HENS, it says. They can't read it, so it must be for you.") ((go open) (go henhouse)) (talk "\"Password?\" says a hen. \"Buk,\" you say. \"That was yesterday's. Oh, come in.\""))
  (thing "gate" (112 44 48 30) (look "It goes to the lane, or stays here and creaks.") ((go open) (go lane)))
  (thing "garden gnome" (112 58 16 36) (look (if gnome-cross ("He's looking right at you. He wasn't.") ("He was here when you came. You've never seen him blink. Nor has anybody seen him NOT blink.")))
    ((take hit) (if gnome-cross ("\"I did warn you,\" says the gnome." (ending gnome)) ("\"Do that ONE more time,\" says somebody very short. You look round. There's only the gnome." (set gnome-cross)))) (talk "He says nothing, in a tone that you don't like.")
    (change "\"Oh no, my girl,\" says the gnome. \"AFTER you.\"" (ending gnome)) (mend "\"Do I LOOK broken?\" says somebody very short.") (bun "He doesn't take it. Later, it has a tooth mark."))
  (thing "pail" (62 68 20 26) :unless pail (look (if pail-ok ("A good pail, without a hole. Almost a pity.") ("A pail with a hole. It holds everything but things.")))
    (take (if pail-ok ("You have a PAIL, and somebody has mended it, and it was YOU." (get pail)) ("With that hole you'd only be carrying a draft. Somebody ought to mend it.")))
    (mend (if pail-ok ("It's whole. You check again, because it's you.") ("The hole closes with a pop! It's a pail again, and not a turnip. You bow to the gnome." (sparkle) (set pail-ok)))) (hit "Now it has a hole and a dent.") (change "It becomes a hole with a pail in it. You change it back, quick.")))

(defplace outhouse "THE OUTHOUSE" outside "It's dark in here. Things are looking at you, in pairs."
  (thing "dark" (0 0 144 96) :unless glowing ((look take open talk hit) "It's too dark. The eyes are hoping you'll come closer. If only you had a light!") (glow "\"GLOW!\" A small sun pops out of your thumb. The eyes say \"Aaah!\" and leave by the crack." (set glowing) (sparkle)) (mend "Something in the dark is now mended. You'll never know what.") (change "Something in the dark says \"RIBBIT?\", and is upset."))
  (thing "walls" (0 0 144 96) :when glowing (look "Boards. They're warm. Best not to think why.") (talk "\"Not while you're in here,\" says Barnaby. \"It's awkward for both of us.\""))
  (thing "light" (66 2 28 26) :when glowing (look "Your own GLOW. You could look at it all night, but then you'd see spots.") (take "Hot! Hot, hot, hot."))
  (thing "writing" (2 10 62 40) :when glowing (look "\"THE GARGOYLE LETS NOBODY IN, SO BE NOBODY.\" Wisdom, if you know where to look for it."))
  (thing "seat" (46 54 68 32) :when glowing (look "One seat. There's a cushion, for guests.") (go "\"I'd rather you didn't,\" says Barnaby.") ((open take) "It goes down a long way. Somebody down there says \"Hello?\"") (hit "\"OW,\" says Barnaby."))
  (thing "newspaper" (116 48 20 28) :when glowing (look "THE DAILY CAULDRON, 1612: WARLOCK MISSING. Under it: OUTHOUSE FOUND.") (take "You only need one sheet at a time."))
  (thing "bottle" (128 20 14 23) :when glowing :unless bottle (look "An empty bottle. It says TONIC, and somebody has added: NOT ANY MORE.") (take "You have an EMPTY BOTTLE. You wipe it on your robe. Now you need a new robe." (get bottle)))
  (thing "way out" (144 50 16 46) (look "The garden, with air in it.") ((go open) (go garden))))

(defplace henhouse "THE HENHOUSE" outside "Four hens stop talking. It was about you."
  (thing "straw" (0 66 160 30) (look "Straw. You lost a shoe in here in spring.") (take "You're already full of it."))
  (thing "wall" (0 0 160 66) (look "Somebody has scratched EGGS ARE A CHOICE."))
  (thing "three hens" (6 16 90 30) (look "Doris, Maureen and Little Maureen. They've got opinions about your hat.") (talk "\"She's got it on crooked.\" \"It IS crooked, Doris.\" \"So's she.\"") (take "It's like picking up a pillow that hates you.") (hit "There are three of them, and they know where you live.") (corn "They'd like to, but they look at the Duchess. She goes first. She always goes first.") (change "Doris becomes Maureen, and Maureen becomes Doris. Nobody will know but you."))
  (thing "nest" (96 42 48 32) :when fed (look (if egg ("Warm straw. The Duchess will notice, in a week or so.") ("One egg, all by itself."))) (take "You couldn't live in it. You've thought about it."))
  (thing "the Duchess" (96 20 48 54) :unless fed (look "The Duchess. She's sitting on an egg, and on her dignity.") (talk "\"We are not getting up,\" says the Duchess. \"Unless there is CORN.\"") (take "PECK. She doesn't even look.") (hit "One does not hit a Duchess. She'd have you plucked.") (corn "\"Corn? For US?\" She gets down, one royal foot at a time, and forgets the egg." (lose corn) (set fed)) (bun "\"We asked for food,\" says the Duchess.") (change "She's a duck, for a second. She's a duck with a title. She's NOT pleased."))
  (thing "the Duchess" (44 56 30 32) :when fed (look "She's eating. It isn't pretty.") (talk "\"Mmf,\" says the Duchess, royally.") ((take hit) "PECK. PECK. PECK."))
  (thing "egg" (112 36 16 15) :when fed :unless egg (look "A royal egg. It has a tiny crest on it.") (take "You have a ROYAL EGG. You hold it as if it were your career." (get egg)) (hit "And then what would you put in the potion?"))
  (thing "feather" (10 76 22 18) :unless feather (look "A white feather. Hens drop them so that somebody will trip.") (take "You have a FEATHER. The book says something about feathers. You'll remember in a minute." (get feather)))
  (thing "way out" (146 38 14 58) (look "The garden.") ((go open) (go garden))))

(defplace lane "THE CROSSROADS" outside "Four ways, and you've been lost on all of them."
  (thing "sky" (0 0 160 50) (look "It's late up there, too."))
  (thing "Crookspire Tower" (100 0 24 42) (look "Crookspire Tower, home of the Bureau. It's through the wood and over the bridge. The lights are on until midnight.") (go "It's too far to jump. You have tried. Ask your knees."))
  (thing "road" (0 50 160 46) (look "It goes everywhere, and it doesn't mind where."))
  (thing "signpost" (48 10 74 68) (look "HOME, WOOD, VILLAGE, FARM. Somebody has carved NOT HER under VILLAGE.") (talk "It points.") (hit "Now the village is up."))
  (thing "farm" (62 66 44 30) (look "The path down to the farm. It smells like one.") (go (go meadow)))
  (thing "garden" (0 72 54 24) (look "Your fence. The paint is yours, and so are the gaps.") ((go open) (go garden)))
  (thing "wood" (0 14 48 42) (look "Bramble Wood. It's darker than it needs to be.") (go (go wood)))
  (thing "village" (124 40 36 26) (look "Little Mumbling. Forty people, and one job for a witch.") (go (go village)))
  (thing "crow" (72 2 24 18) (look "A crow. It's thinking of a rude word.") (talk "\"Hexpired!\" says the crow. That was the word.") (take "It takes off. So does your dignity.") (hit "You miss, by a wide margin and one tooth.") (bun "The crow tries the bun, and then tries another beak.") (corn "You'd have to answer to the Duchess.") (change "The crow becomes two crows. Now they can agree with each other.")))

(defplace meadow "THE MEADOW" outside "A meadow. The cow has seen you, and is making the best of it."
  (thing "sky" (0 0 160 42) (look "The cow has jumped over that moon. She doesn't like to talk about it."))
  (thing "grass" (0 42 160 54) (look "Dinner, if you're her.") (take "You're not that hungry. You check. No."))
  (thing "fence" (0 40 160 20) (look "It keeps the cow in, or the world out. She's never said."))
  (thing "sheep" (18 36 58 28) (look "Two ewes. They're counting something. Oh. People.") (talk "\"Baa,\" says one. \"That's what SHE said,\" says the other.") (take "Wool first, then regret.") (change "They swap. They've been waiting for that for years."))
  (thing "cow" (46 46 72 48) (look "Buttercup. She has the eyes of somebody who could have gone to college.") (talk "\"Moo,\" says Buttercup. She means it.") (take "She takes YOU, four yards to the left.") (hit "She has four stomachs, and no time for you.")
    (pail "Squirt, squirt, squirt. You have a PAIL OF MILK! And she only sat on you once." (lose pail) (get milk)) (milk "She'd like to know what you want with it.") (corn "\"I'm on grass,\" say her eyes.")
    (change "Buttercup looks interested. She steps right up to your nose. Is she reading the book?" (ask "Cast CHANGE on the cow?" ("CHANGE!" (ending cow)) ("BETTER NOT" "Buttercup looks let down.")))
    (mend "She wasn't broken. Now she's EXTREMELY not broken."))
  (thing "scarecrow" (118 24 40 70) (look (if corn ("He looks better without all that corn.") ("He's the best-dressed man in Little Mumbling. There's corn in his pocket."))) (talk "\"I used to be a tax collector,\" says the scarecrow. \"This is better.\"") (hit "Straw. It's like hitting breakfast.") (take (call corn)) (open (call corn)) (change "He's a tax collector again. He asks about last year, so you change him back."))
  (thing "stile" (0 58 26 38) (look "Back to the lane, with one leg at a time.") ((go open) (go lane))))

(defplace wood "BRAMBLE WOOD" outside "Bramble Wood. The trees lean over to read your letter."
  (thing "trees" (0 0 160 68) (look "They're bare. It's a look.") (talk "\"Leaf us alone,\" say the trees. You didn't come here for that.") (glow (call moths)) (change "One becomes a chair. The others are horrified."))
  (thing "path" (0 68 160 28) (look "It's going to the bridge. So could you."))
  (thing "owl" (2 32 18 20) (look "Two eyes in a hole. It's an owl, or a hole that takes an interest.") (talk "\"Who?\" \"Philomena Botch.\" \"No, I mean WHO let you out?\"") (take "\"WHO do you think you are?\"") (glow (call moths)))
  (thing "toadstool" (62 50 40 30) :unless toadstool (look (if moths ("A fine red one with spots, and nobody on it.") ("A fine red one with spots. Somebody is sitting on it.")))
    (take (if moths ("You have a TOADSTOOL. It's still warm. Never mind." (get toadstool)) ("\"Excuse me,\" says the toad. \"This is a SEAT.\" He won't get up for you. He might for a snack."))) (glow (call moths)) (change "Now it's blue with red spots. No, that's you. You need a sit-down."))
  (thing "small toadstools" (104 80 32 16) (look "Too small. They're toadlets' stools.") (take "They're not ripe, and they giggle."))
  (thing "toad" (68 32 30 22) :unless moths (look "A toad with the air of a man who owns land.") (talk (call kiss)) (take "He's damp. He's all the way damp.") (hit "He's softer than he looks, and he looks soft.") (glow (call moths)) (bun "\"I'd rather have something that flutters,\" says the toad.") (corn "\"Do I look like a hen?\" says the toad.") (change "For a second he's a prince. He starts to tell you about his horse. You change him back."))
  (thing "toad" (34 74 30 22) :when moths (look "He's having moths. He chews with his eyes.") (talk (call kiss)) ((take hit) "He goes \"Glup.\" You leave it at that.") (change "For a second he's a prince. He starts to tell you about his horse. You change him back."))
  (thing "lane" (0 54 26 42) (look "Back to the lane.") (go (go lane)))
  (thing "bridge" (108 44 52 38) (look "BRIDGE, says the sign, and under it in small letters: TROLL.") ((go open) (go bridge))))

(defplace bridge "TROLL BRIDGE" tower "A bridge, and somebody on it who IS it, more or less."
  (thing "sky" (0 0 160 44) (look "It's getting late. The tower still has its lights on."))
  (thing "river" (24 62 112 34) (look "Cold, wet and quick. It'd make a good witch.") (go "Witches float. You've been told that you're the exception."))
  (thing "bridge" (12 48 138 30) (look "Good stone. Some of it has been licked.") (go (call cross)))
  (thing "tower road" (122 4 38 92) (look "The road to Crookspire Tower.") (go (call cross)))
  (thing "troll" (44 0 72 60) :unless fed-troll (look "Eight feet of troll. TOLL, says his sign. He's holding it upside down, but it's a word that gets by.") (talk "\"TOLL,\" says the troll. \"SOMETHING NICE FOR TEA. NOT SOFT. SOFT FOOD IS FOR BABIES.\"") (hit "He looks to see where the breeze came from.") (take "You could start with a toe.")
    (bun "CRUNCH. \"OH,\" says the troll. \"OH, THAT'S LIKE MOTHER'S GRAVEL.\" He takes it under the bridge, to be alone with it." (lose bun) (set fed-troll)) (coin "\"TOO SOFT,\" says the troll. Just as well. You'll need it.") (egg "\"SOFT IN THE MIDDLE,\" says the troll.") (corn "\"BITS,\" says the troll, sadly.") (milk "\"THAT'S JUST WET,\" says the troll.") (potion "\"MOTHER SAID NO,\" says the troll.")
    (change "He's a slightly larger troll. You decide to stop there.") (mend "His sign is the right way up now. He turns it round again."))
  (thing "troll" (60 66 40 28) :when fed-troll (look "He's under the bridge, chewing with his eyes shut.") (talk "\"MMM,\" says the troll. \"WHO MADE IT? I WANT TO MARRY THEM.\"") ((hit take) "Let him have this."))
  (thing "wood" (0 50 24 46) (look "Back into the wood.") (go (go wood))))

(defplace gate "TOWER GATE" tower "Crookspire Tower. The door has a face, and the face has a mood."
  (thing "wall" (0 0 160 82) (look "Built by goblins, who were paid by the stone. There are a lot of stones."))
  (thing "torches" (22 38 116 36) (look "They burn all night. They're on a permit."))
  (thing "gate" (38 4 84 82) (look (if open ("It's open, and holding a grudge.") ("Oak and iron. It has no keyhole. It has a gargoyle."))) ((go open) (if open ((go hall)) ((call gargoyle)))) (hit (if open ("You've won already.") ("\"I'm a KNOCKER,\" says the gargoyle. \"Use the ring, you savage.\""))))
  (thing "gargoyle" (62 20 38 52) :unless open (look "A gargoyle with a ring in its mouth. It hears badly, because of the ring, and won't admit it.") ((talk open go) (call gargoyle)) (take "It's attached, and not to you.") (hit "\"I'm a KNOCKER,\" says the gargoyle. \"Use the ring, you savage.\"") (bun "\"With MY teeth?\"") (mirror "\"Good heavens,\" says the gargoyle. \"Who let THAT in?\"") (change "The spell slides off. \"Anti-witch paint,\" says the gargoyle, \"two coats.\""))
  (thing "bridge" (0 84 160 12) (look "Back over the bridge.") (go (go bridge))))

(defplace village "MUMBLING" village "Little Mumbling. Everybody's asleep, or pretending to be, since it's you."
  (thing "sky" (0 0 160 40) (look "The moon's full. So was the village's patience."))
  (thing "houses" (56 36 48 36) (look "The lights go out, one after the other, as you look at them."))
  (thing "square" (0 72 160 24) (look "You've been thrown out of better ones.") (go (go lane)))
  (thing "bakery" (0 6 58 64) (look "Mrs. Crumb starts at eleven at night. It smells of bread and forgiveness.") ((go open) (go bakery)))
  (thing "Vane's house" (102 0 58 72) (look "Griselda Vane's house. Even her hedges look down on you.")
    ((go open) (if (and has-box) ("\"A DELIVERY,\" you say. The door opens before you can fall over." (go parlour)) (if delivered ((go parlour)) ("\"Deliveries only,\" says a voice like cold cutlery. The baker does deliveries, doesn't she?")))) (hit "The knocker hits back.") (talk "\"We're out,\" says the house, \"to YOU.\""))
  (thing "notice board" (44 54 26 32) (look "\"WANTED: ONE village witch, WITH licence. Ask at the Bureau.\" Under it: \"It will be me. - G. VANE\"") (take "Somebody has used six nails."))
  (thing "fountain" (66 48 36 44) (look "A stone lady pours water, night and day. She looks as if she'd like to sit down.") (take "There are coins at the bottom, and a sign: WE COUNT THEM.") (talk "\"Psst! What's a chair LIKE?\" says the stone lady.") (coin "You wish for a licence. The fountain gives the coin back. It has its pride.") (mend "The water runs up for a while. The lady gets a rest."))
  (thing "lane" (58 82 100 14) (look "Back to the lane.") (go (go lane))))

(defplace bakery "CRUMB'S BAKERY" village "Mrs. Crumb's bakery. She's the only one who still says good evening."
  (thing "wall" (0 0 160 66) (look "Little loaves are painted on it. You licked one once."))
  (thing "shelves" (106 2 54 30) (look "Tomorrow's bread. You're not to touch it. There's a sign with a drawing of you.") (take "Tap, tap, goes Mrs. Crumb's rolling pin."))
  (thing "oven" (52 6 50 46) (look "It's hot, it's big, and it makes any witch nervous.") ((open go) "There's a song about that. It doesn't end well."))
  (thing "counter" (34 66 122 30) (look "Oak, with a hundred years of flour in it."))
  (thing "Mrs. Crumb" (92 14 38 52) (look "Mrs. Crumb. She has flour up to her elbows, and a soft spot for you, somewhere near the back.")
    (talk (if box ("\"Off you go, dear. And try one of the old buns. Somebody must like them HARD.\"") ("\"Philomena! Would you take a box to Miss Vane? She'll pay you. She pays everybody, so that they go away.\"" (get box) "You have a CAKE BOX."))) (hit "She has kneaded bigger things than you.") (take "She's needed here. Or kneaded. No, SHE does that.") (change "She was changed once, by a man called Derek. She doesn't recommend it.") (feather "\"Not near the food, dear.\""))
  (thing "wishing cake" (36 40 34 27) (look "\"ONE WISH. NO REFUNDS.\" A candle burns on it. You've always wished that somebody, anybody, would want you around.") ((take open go talk) (call wish)) (hit "It's softer than your head, and it didn't start it.") (glow "It has a light already."))
  (thing "old buns" (70 44 28 24) (look "\"OLD BUNS. FREE. NOT FOR EATING.\" Somebody uses them to mend the road.") (take (if bun ("One was enough for your back.") ("You have an OLD BUN. The floor is glad to see it go." (get bun)))) (hit "You've broken a nail. The bun is fine.") (mend "It's still a bun. It was never well."))
  (thing "cake box" (134 50 22 16) :unless box (look "A box with a red bow, for Miss Vane.") (take "\"Ask first, dear,\" says Mrs. Crumb."))
  (thing "door" (2 14 26 58) (look "Back out to the square.") ((go open) (go village))))

(defplace parlour "VANE'S PARLOUR" vane "Griselda Vane, in her own parlour. Nothing here has ever been spilled."
  (thing "wall" (0 0 160 66) (look "It matches her dress, or she matches it."))
  (thing "rug" (26 78 98 18) (look "It used to be somebody. She says it's better this way."))
  (thing "portrait" (50 4 30 34) (look "Griselda, painted by a great artist. He's the hat stand now.") (talk "The portrait looks past you, at something nicer."))
  (thing "stairs" (122 4 38 68) (look "They go up to her dressing room.") ((go open) (if delivered ("She's busy with the cake. You go up on tiptoe, which squeaks." (go dressing)) ("\"And WHERE do you think you're going?\" says Griselda."))))
  (thing "Griselda" (74 0 42 90) (look "Griselda Vane. She passed at her first try, at the age of nine. She's the reason you know what \"poise\" means.")
    (talk (if delivered ("\"Still here?\" says Griselda. \"There can only be one witch in this village, and one of us is good at it. Do have some TEA.\"") ("\"Botch. You're dripping on my air. Have you brought my cake, or just yourself?\"")) (ask "What do you say?" ("YES, TEA PLEASE" (ending teapot)) ("I'M NOT THIRSTY" "\"Pity,\" says Griselda. \"I have such a nice set, and it's one short.\"")))
    (box (call deliver)) ((hit change) "You swing. She lifts one eyebrow." "\"Do let me show you how it's DONE,\" says Griselda." (ending mat)) (take "She isn't yours to take. She's hardly hers.") (mend "\"I am PERFECT,\" says Griselda. The spell agrees, and goes out.") (glow "\"Yes, I do, don't I?\" says Griselda.") (coin "\"Is that a tip? For ME?\"") (bun "\"What is that? Does it have papers?\""))
  (thing "table" (28 58 54 34) (look "Lace on silk on teak on somebody.") (box (call deliver)))
  (thing "tea set" (34 38 40 24) (look "A lovely teapot and one cup, poured for you. It's steaming, and it's smiling. Tea shouldn't smile.") ((take open go talk) "It does smell nice. Griselda is watching you. She's watching you VERY kindly." (ask "Drink the tea?" ("DRINK IT" (ending teapot)) ("LEAVE IT" "The tea looks disappointed."))) (hit "Smash it, and you'd be paying until you're ninety."))
  (thing "cake" (72 48 18 14) :when delivered (look "It says CONGRATULATIONS ON PASSING, GRISELDA, AGAIN.") (take "She has a fork, and she knows how to use it."))
  (thing "door" (2 8 28 64) (look "Out to the square, and to people who sweat.") ((go open) (go village))))

(defplace dressing "DRESSING ROOM" vane "Griselda's dressing room. It smells of roses who knew their place."
  (thing "wallpaper" (0 0 160 68) (look "Hand-painted dots. They're all exactly the same. So was the painter, by the end."))
  (thing "carpet" (0 68 160 28) (look "You've left footprints. They're purple. How are they purple?"))
  (thing "sign" (14 16 36 13) (look "PRIVATE. The paint's still wet. Did she know you were coming?"))
  (thing "drawers" (6 28 50 52) (look "Griselda's smallest things, in her tallest drawers. A bit of lace is peeping out of the top one. It looks lonely.")
    ((open take) "It says PRIVATE. You're alone. What could possibly happen?" (ask "Open the top drawer?" ("JUST A PEEK" "Lace! So much lace! And behind you, somebody clears her throat." "\"If you're so fond of my drawers,\" says Griselda, \"you may JOIN them.\"" (ending panties)) ("CERTAINLY NOT" "You're a lady. It says so on none of your papers."))) (hit "Everything in there is too well folded to notice.") (talk "\"Shhh,\" says the lace."))
  (thing "dressing table" (64 34 48 46) (look "Creams for the day, creams for the night, and one for in between."))
  (thing "big mirror" (68 6 38 40) (look "Even your reflection stands up straight in here.") (talk "\"She's the fairest,\" it says. \"She checks.\"") (change "The spell bounces, and hits a jar. It's a jar of a different cream now."))
  (thing "hand mirror" (86 36 22 16) :unless mirror (look "A small gold mirror. She holds it up whenever somebody casts something at her. Clever.") (take "You have a HAND MIRROR. It isn't stealing if you're too scared to enjoy it." (get mirror)))
  (thing "wardrobe" (118 12 38 66) (look "Forty dresses in one green, each of them sure that it's the original.") (open "Locked. \"She's out,\" say the dresses.") (go "It's full of people who are better dressed than you."))
  (thing "stairs" (58 82 48 14) (look "Down to the parlour.") ((go open) (go parlour))))

(defplace hall "BUREAU, ROOM 1" tower "The Bureau of Witchcraft. Please take a number. Please sit down. Please."
  (thing "wall" (0 0 160 66) (look "Yellow stripes. They were white once, and so was the hope."))
  (thing "floor" (0 66 160 30) (look "It's cleaner in the middle, where people have paced."))
  (thing "sign" (60 2 72 18) (look (if served ("NOW SERVING 4. That's you!") ("NOW SERVING 3. It has been, for some time."))))
  (thing "skeleton" (28 32 28 52) (look "Number 5. He brought a book, and a hat, and then a will.") (talk "\"Any day now,\" says the skeleton.") (take "He's saving that seat. He IS that seat.") (mend "His ribs go back in order. \"Ooh,\" he says. \"Lovely.\""))
  (thing "skeleton" (2 32 24 52) (look (if ticket ("He has nothing to wait for now. He looks at peace.") ("He's holding TICKET 4. He was next. He was SO nearly next."))) (talk "\"You go ahead, dear,\" he says. \"I've lost the feeling in everything.\"") ((take open) (if ticket ("You've taken enough from him.") ("\"May I?\" His fingers come off with it. You give those back. You have TICKET 4!" (get ticket)))) (hit "He falls apart. It takes you a minute to do the puzzle. There's a piece left over."))
  (thing "ticket" (12 56 14 11) :unless ticket (look "It's number 4!") (take "\"May I?\" His fingers come off with it. You give those back. You have TICKET 4!" (get ticket)))
  (thing "Mr. Dribble" (56 22 56 48) (look "Mr. Dribble, clerk, third class. He's asleep with his eyes open. It's in his contract.") ((talk open letter paw potion coin ticket) (call clerk)) (hit "He stamps your fist.") (take "He'd need a form for that.") (change "\"That's form 9,\" says Mr. Dribble. He doesn't change. He never has."))
  (thing "ticket machine" (106 50 32 42) (look "TAKE A NUMBER.") (hit "It says \"BZZT\", and takes a number off YOU.") (mend "It prints an apology. It's number 9,413.")
    ((take open) "Bzzzt. It's number 9,412. There's an empty chair beside the skeletons, and it's so very warm in here." (ask "Sit down and wait?" ("SIT DOWN" (ending waiting)) ("NO TIME!" "You eat the ticket. That'll show them."))))
  (thing "exam room" (130 8 28 76) (look (if served ("EXAMS. It's green now. You're not. You're a sort of gray.") ("EXAMS. It's locked until the clerk calls you."))) ((go open) (if served ((go exam)) ("\"Papers first,\" says Mr. Dribble, without moving.")))) 
  (thing "way out" (0 86 130 10) (look "Out through the gate, like most people's dreams.") (go (go gate))))

(defplace exam "THE EXAM ROOM" tower "It's you, a very high desk, and Dame Quillfeather."
  (thing "wall" (0 0 160 62) (look "There are names on it, of witches who passed. Below, there's a mop."))
  (thing "floor" (0 62 160 34) (look "It has been scrubbed after every exam. You can see where."))
  (thing "banners" (22 0 20 56) (look "The arms of the Bureau: a sun, on red tape."))
  (thing "magic circle" (38 66 84 28) (look "It's to keep the magic in. It's scorched on the OUTSIDE.") (go "You stand in it. You feel examined."))
  (thing "Dame Quillfeather" (48 2 66 66) (look "The Examiner. She has failed queens. She failed her own mother.") (hit "You'd need a ladder, and a lawyer.") (take "She's not going anywhere, and nor are you.")
    ((talk open) (if cosy ("\"Well, well,\" says Dame Quillfeather. \"A clean return. That's a PASS, Miss Botch." "Though a witch is known by what she MENDS. Do you want to leave Miss Vane like that?\"" (ask "What do you say?" ("LEAVE HER" (ending licensed)) ("LET ME THINK" "\"You have until midnight,\" she says. \"That's not long.\"")))
                     (if rival ("\"Never mind ME, girl,\" says Dame Quillfeather. \"Mind HER!\"") ("\"Miss Botch. Again. Show me ONE proper transformation, and...\"" (flash) (set rival) "BANG! The door! \"There's room for ONE witch in Little Mumbling,\" says Griselda Vane, and lifts her wand. She's pointing it at YOU."))))
    (change "\"I've been a newt,\" says Dame Quillfeather. \"I didn't care for it. Put that down.\""))
  (thing "Griselda" (98 0 60 94) :when rival :unless cosy (look "She has her wand up, and she never misses. If only you had something to send a spell home with!")
    (mirror "Griselda casts CHANGE. You hold up the mirror, and shut your eyes, and scream a little." (flash) (set cosy) "PING! \"Oh, for...\" says Griselda, and then she's a tea cosy, in teal, with a pompon.")
    ((talk hit take change mend glow bun) "You're quick. She's quicker, and she has been to finishing school. She finishes." (ending stamp)))
  (thing "tea cosy" (124 64 30 32) :when cosy (look "A teal tea cosy. It's very well made. It's livid.") (talk "\"Mmmf,\" says the tea cosy. It's a rude one.") (take "It's warm. It bites.") (hit "Pomf.") (change "Now she's a tea cosy with sleeves. That's worse. You change it back.") (glow "She glows. She'd say that she always did.")
    (mend "You take a deep breath. You think of the pail, and of how it felt to get it right." (ask "Cast MEND on Griselda?" ("MEND!" (ending best)) ("IN A MINUTE" "The cosy tuts."))))
  (thing "way out" (0 54 14 42) (look "The way out. It's popular.") ((go open) (if (and rival (not cosy)) ("You duck under Griselda's arm, and run. \"I can WAIT, Botch!\"" (go hall)) ((go hall))))))

(defparameter *shared*                          ; scripts that several things have in common
  '((brew (if (and in-egg in-toadstool in-milk) ("It goes FWOOMP. It goes green. It goes quiet, and doesn't explode. You've made a POTION! Now for a bottle." (set brewed)) ("The cauldron says \"bloop\". It wants something more.")))
    (corn (if corn ("His pockets are empty. He was a tax collector. It suits him.") ("\"Take it,\" says the scarecrow. \"It itches.\" You have some CORN." (get corn))))
    (moths (if moths ("You've got enough moths.") ("\"GLOW!\" Every moth in the wood wants to see. So does the toad. HOP, says the toad. The toadstool is free!" (sparkle) (set moths))))
    (kiss "\"Madam,\" says the toad, \"I'm Duke Humphrey. One kiss, and we'll both be very happy.\"" (ask "Kiss the toad?" ("PUCKER UP" (ending toad)) ("NO, THANKS" "\"They all say that,\" says the toad. \"They're all single.\"")))
    (cross (if fed-troll ((go gate)) ("\"TOLL,\" says the troll. There's a lot of him, and not much bridge.")))
    (gargoyle "\"HALT!\" says the gargoyle, round its ring. \"WHO GOES IN?\"" (ask "\"WHO GOES IN?\"" ("ME, OF COURSE" "\"They ALL say that,\" says the gargoyle. \"I never let ME in. Company rule.\"") ("AFTER YOU!" "\"After EWE?\" says the gargoyle. \"What ewe? I don't see any... oh, I SEE. One moment.\"" (ending ewe)) ("NOBODY" "\"Nobody?\" It looks at its list. \"NOBODY MAY ENTER. Well, that's you. In you go, Nobody.\"" (set open))))
    (wish "The candle flickers. You take a deep breath. You know just what to wish for." (ask "Make a wish?" ("BLOW!" "\"I wish that everybody wanted a piece of me!\"" (ending cake)) ("NOT TODAY" "You breathe out through your nose, very carefully.")))
    (deliver "\"Put it there. Not THERE. There.\" She drops a GOLD COIN into your hand from a height, so as not to touch you. Then she sees the icing, and forgets you." (lose box) (set delivered) (get coin))
    (clerk (if served ("\"Through the green door,\" says Mr. Dribble. \"Mind the mop.\"") (if (and (not has-ticket)) ("\"Number,\" says Mr. Dribble. You haven't got the right one. He's about to call number 4.")
      (if (and (not has-paw)) ("\"Four. Form 13. There's no PAW PRINT on it,\" says Mr. Dribble. \"Has your familiar resigned?\"") (if (and (not has-potion)) ("\"Four. Where's the POTION?\" says Mr. Dribble. \"No, soup doesn't count.\"") (if (and (not has-coin)) ("\"Four. That's one GOLD COIN,\" says Mr. Dribble. \"No, not buttons.\"")
        ("STAMP. STAMP. STAMP. \"Paw print, potion, coin. All in order,\" says Mr. Dribble. He sounds shaken. \"Exams, green door.\"" (lose ticket) (lose paw) (lose potion) (lose coin) (set served))))))))))

(defparameter *hints*                           ; the first whose flag isn't there
  '((letter "\"There's a letter on the table. It has your name on it, so it can't be good.\"") (door-open "\"The key is in the teapot. It's always in the teapot.\"") (book "\"Your spell book is holding up your bed. That's the most use it has ever been.\"")
    (pail-ok "\"There's a pail in the garden with a hole in it. You know MEND, in theory.\"") (glowing "\"The outhouse is dark. GLOW is the spell for that. It's in the name.\"") (bottle "\"There's a bottle in the outhouse. A potion wants one.\"") (milk "\"A pail, a cow. I'll let you work it out. The farm is down the lane.\"") (cat-awake "\"Bring me a drop of that milk, and I'll sign whatever you like.\"")
    (corn "\"The scarecrow in the meadow has corn on him. Hens like corn.\"") (egg "\"The Duchess gets up for corn, and for nothing else. Then take the egg.\"") (moths "\"Toads like moths, and moths like light. Think, Philomena.\"") (toadstool "\"The toadstool in the wood is free. Go and get it before he's back.\"")
    (brewed "\"Egg, toadstool, milk, into the cauldron. NOT the feather. I shall say that again. NOT the feather.\"") (potion "\"Put the potion in the bottle before it eats the spoon.\"") (bun "\"Take one of Mrs. Crumb's old buns. I know a troll with strong teeth.\"") (delivered "\"You need a gold coin. Mrs. Crumb has work, if you ask her. Take the box to Miss Vane. DON'T drink the tea.\"")
    (mirror "\"A spell that meets a mirror goes home. Miss Vane keeps a small one upstairs. DON'T open the drawers.\"") (fed-troll "\"Give the troll that bun.\"") (open "\"The gargoyle lets NOBODY in. Tell it so.\"") (ticket "\"Never wait in that room. Number 4 won't need his ticket.\"") (served "\"Talk to the clerk. You have everything. I'm as surprised as you are.\"")
    (rival "\"Go in and talk to the Examiner. Stand up straight.\"") (cosy "\"USE THE MIRROR! ON GRISELDA! NOW!\"") (nil "\"You could leave her like that. Or you could MEND her. I know which one I'd put on your report.\"")))

;; name, title, what is said over the picture half way, and then three things over the last one
(defparameter *endings*
  '((teapot "A NICE POT OF TEA" "It's very good tea. It goes right down to your toes, which are porcelain. \"Two sugars?\" says Griselda."
     "Philomena is a teapot now. She's short, she's stout, and people have stopped saying it behind her back." "She comes out for guests, and she's always full of something warm. \"Best thing you ever poured yourself into,\" says Griselda."
     "Now and then somebody lifts her lid and looks in. \"Nothing up there,\" says Griselda. It's what her teachers always said, but now it only means that she wants filling.")
    (outhouse "ROOM FOR ONE" "Your feet are planks! Your back is planks! There's a DRAFT! \"Oh dear,\" says Barnaby. \"You did it just the way I did.\""
     "Philomena is an outhouse now, right beside Barnaby. They have so much in common, such as a view and a smell." "She has never had so many visitors. Nobody stays long, but they all leave happier than they came."
     "Barnaby has proposed. They can't hold hands, so they lean. They've put their names down for a little shed, and they hope that it takes after her side.")
    (chicken "THE NEW GIRL" "You SAID no feathers! It tickles! It itches! It BUKS! Your last thought in English is \"I should have used a spoon.\""
     "Philomena is a chicken now. Doris says that her hat's too much, and Maureen says it isn't enough." "But she's up before the sun for the first time in her life, and on Tuesday she laid an egg. It was her first success, and she told EVERYBODY."
     "There's a rooster on the next farm who crows her name every morning. He gets it wrong, but nobody has ever got up so early for her before.")
    (cow "THE OTHER CANDIDATE" "The spell goes through the cow, turns round, and comes back with horns. Something heavy lands on your... no, that's YOU."
     "Philomena is a cow now. She has four stomachs and no worries, and somebody comes twice a day with a pail and a kind word." "Buttercup got the hat, the broom and the brains. She passed the exam at the first try. The village says that she's a great improvement."
     "She has met a bull called Kevin. He's a big, quiet fellow with a ring already, and that saves time. She's never been so sure about anybody, and she has thought it over in all four stomachs.")
    (ewe "AFTER EWE" "\"Ewe it is,\" says the gargoyle. You open your mouth to explain what a pun is. \"BAA,\" you say, and it proves his point."
     "Philomena is a ewe now. Her hair has finally found its purpose. In May she became two cardigans and a sock." "People count her at night to fall asleep. It works at once. She always knew that she had that effect."
     "She has also met a handsome ram with lovely curls. They're expecting very cute lambs in spring. Two of them already kick crooked, so they'll take after their mother.")
    (panties "THE TOP DRAWER" "You shrink! You're pink! You've got TRIM! Your robe falls down, and there's nobody in it. The rest of you is very, very delicate."
     "Philomena is a pair of lace panties now, the best in the drawer. For the first time in her life, she's described as \"fine\"." "She's washed by hand and dried in the sun, and she only goes out on special occasions, which is more than she did before. There's a bow."
     "She and Griselda were never close before. Now she's often as close to her as anybody can be. They still don't talk, but it's the longest that Philomena has ever hung on to a job.")
    (cake "A PIECE OF HER" "WHOOSH goes the candle. It's a good wish. It's going to your head, in layers. You're getting very sweet, and rather wide."
     "Philomena is a cake now, and everybody wants a piece of her. She ought to have said how." "She's three days old and at half price. Mrs. Crumb won't let anybody cut her. \"She's got such a nice face,\" she says. \"For a sponge.\""
     "The gingerbread man in the window has asked her out. He's a bit stiff, and he snaps, but he says that she's the sweetest thing he's ever met, and he has met the jam.")
    (mat "WELCOME" "You're getting flatter. And wider. And your chin says WELCO. Griselda waits politely for the ME."
     "Philomena is a doormat now. People always did walk all over her, but now they wipe their feet as well." "She knows everybody in the village by their boots. And whenever Griselda goes out in the rain, the mat moves. Just an inch."
     "The boot scraper next to her is a widower, and very well mannered. They've agreed to grow old together. She's fraying already, and he says that it suits her.")
    (gnome "SMALL WORLD" "Your chin itches, and then it REALLY itches. That's a beard. The ground is so much closer than it was!"
     "Philomena is a garden gnome now. She stands by the pond, and she fishes. She has never caught a thing, and nobody minds." "At night, when no one looks, the two of them play cards. He cheats. She's never been so relaxed. She couldn't bend if she tried."
     "The other gnome has finally told her his name. It's Norman. He carved hers on the big toadstool, with a heart round it, and spelled it with an F. She says that it's perfect.")
    (toad "HAPPILY EVER WARTY" "SMACK. You wait for the prince. The toad waits, too. \"Ah,\" he says. \"I should have said that it works the OTHER way round.\""
     "Philomena is a toad now, and a Duchess. It's a small estate, but it has a roof, and it has spots." "He tells her every evening that she's the prettiest thing in the whole wood. Then they eat a moth from both ends."
     "They're expecting, too. About four thousand. He wants to name them all after his uncles, and she's up to Humphrey the Ninetieth. The pond has asked for a word with them.")
    (stamp "MAKING HER MARK" "The spell hits you in the hat. You go stiff, and wooden, and a bit inky below. \"Oh, GOOD,\" says Dame Quillfeather. \"We were out of those.\""
     "Philomena is a rubber stamp now. She only says one word, but nobody has ever dared to argue with it." "She sees every exam in the country, from quite close up. After all these years, she has made an impression at last."
     "She's grown rather fond of the ink pad. They meet forty times a day, and it leaves a mark on her every time. Dame Quillfeather says she's the most reliable witch she has ever had in her hand.")
    (waiting "NOW SERVING 32" "You sit down, just for a minute. The chair's so soft. The clock says two to twelve. The clock says it for a very long time."
     "Philomena is number 9,412 now. They've reached 32. She has lost some weight, and all of the rest." "She's made friends, though. They're good listeners. They're nothing BUT listeners. And her posture has never been better."
     "The gentleman on her left has been holding her hand since March. It may be stuck. It's the longest that anybody has ever stayed, and he has such good bones.")
    (licensed "LICENSED!" "\"PASS,\" says Dame Quillfeather, at one minute to twelve. She has to look up how to spell it."
     "Philomena Botch is a witch, with a licence, a cat and a job in Little Mumbling. The village has bought a second fire engine." "She has a very fine tea cosy, too. It keeps the pot hot, mostly by seething. Now and then Mr. Pemberton says: \"You COULD mend her, you know.\""
     "And she's a VERY good tea cosy. Philomena's teapot has never been cosier. Griselda always had to be the best at everything, and it would be a shame to stop her now.")
    (best "HEXTRAORDINARY" "You say MEND, and you mean it. The pompon is the last thing to go. Griselda stands there with her mouth open. \"You put me BACK?\""
     "\"PASS,\" says Dame Quillfeather, \"with honors. Any fool can turn a woman into a cosy. It takes a witch to turn a cosy into a woman.\"" "Little Mumbling has two witches now. One of them's good at it. The other one is good. They have tea on Tuesdays, from a pot that's just a pot. They always check."
     "Griselda still sits very close to the teapot. She can't say why. When it's cold, she puts both arms round it and hums. Nobody mentions it. Philomena has knitted her a pompon.")))

(defparameter *defaults*                        ; three for each verb, one after the other, for what isn't said above
  '((look "It's just what it looks like, for once." "Nothing odd about it. That IS odd." "You look at it. It looks away first.")
    (take "It wouldn't go with anything you have." "It's staying, and so is your back." "You've got enough to trip over.")
    (open "It doesn't open. You've asked it nicely." "There's no lid, no door and no hope." "You look for the handle. There's no handle.")
    (talk "It doesn't answer. It heard you, though." "You have a nice chat. It's a bit one-sided." "You talk about the weather. It wins.")
    (hit "Ow. No, it's fine. OW." "Violence isn't the answer. It wasn't even the question." "You miss. It's better for both of you.")
    (go "You're as close as you need to be." "That's not a way. It's a thing." "You walk into it. It holds.")
    (use "They don't go together. Nor does anything you own." "You try it one way round, then the other. No." "An interesting idea, says nobody.")
    (glow "It's lit up nicely. It'd rather not be." "It glows a little, out of politeness." "There. Now everybody can see that nothing happened.")
    (mend "It wasn't broken. It's a bit broken now." "It's mended. It was also fine." "Something goes click. You hope that it's good.")
    (change "It turns into itself, only more so." "PUFF! It's a hat. PUFF! It isn't. Who's to know?" "Your left shoe is a trout. You wait. It's a shoe again.")))

(defparameter *intro* '("Philomena Botch is thirty-four, and she's still a learner. She has failed the witch's exam eleven times." "Once, she even failed it by post." "Tonight there's a letter. It's five past eleven..."))
(defparameter *no-spells* "You don't know any spells by heart. You had a book of them. What did you put it under?")
(defparameter *no-things* "Your bag is empty, apart from a biscuit. That's not for using.")
