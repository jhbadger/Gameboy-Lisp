;;;; story.lisp -- everything that is said.
;;;;
;;;; A topic is somebody, or NIL for a thing one looks at, and entries that begin with a condition; the first that holds is said.  Conditions:
;;;; (stage n) at least N bells, (trade n) exactly that far with the swapping, (have item), (lack item), and T.  The steps of an entry:
;;;; (somebody mood "words"), or with NIL for nobody; (ask somebody mood "words"), after which NO ends it; (give item); (pay n), which ends it
;;;; when there are too few coins; (heal); (trade n) from now on.

(in-package :gb-user)

(defparameter *scenes*
  '((intro
     (kana calm "Mm. Five more minutes. I only put my head down for...")
     (kana calm "That isn't my sewing table. That's the sea.")
     (pon calm "Awake! Well. No. The other thing. You're asleep, miss, and this is Counterpane, the island on top of you.")
     (pon calm "The great clock on Mount Nod has stopped. It's lost its five bells. Until it rings, nobody here wakes up. You least of all.")
     (kana calm "I've got a lecture at nine!")
     (pon calm "Then you'll want a needle. I saw one shining at the west end of this beach. Do go and be brave with it."))
    (poor (nil calm "You count your coins. Then you count them again. There aren't enough."))
    (locked (nil calm "It's locked. A small key would do it."))
    (big-locked (nil calm "It's very locked. This wants the big key."))
    (heavy (kana calm "Hnngh. No. I'd need to be wearing something much stronger."))
    (cracked (nil calm "There's a crack in it, and a draft. Something with a boom might help."))
    (fell (kana calm "Ow. I dreamed I was falling. You always wake up just before the..." ) (kana glad "Oh. You wake up HERE. All right. Again."))
    (boss-0 (nil calm "THE ODD SOCK! It has been alone at the bottom of the basket for years, and it blames you."))
    (boss-1 (nil calm "THE STILETTO! It jumps. Don't be where it lands."))
    (boss-2 (nil calm "THE LOOKING GLASS!") (nil calm "\"You're not the girl I was expecting,\" it says. \"You never are.\"") (kana glad "I know! Isn't it great?"))
    (boss-3 (nil calm "THE PINCUSHION! It has been jabbed every day of its life. Now it's somebody else's turn."))
    (boss-4 (nil calm "THE STEAM IRON! It would like you flat, with a crease down the front."))
    (boss-5 (moth calm "Every stitch comes out, you know. Sit still long enough and I unpick you all.")
            (kana calm "You're what ate Mika's good cardigan.")
            (moth calm "You don't even know which of you is dreaming, the boy or the girl.")
            (kana glad "Both! And we're BOTH late for chemistry!"))
    (ending
     (nil calm "The five bells ring. All over Counterpane the seams light up, one after another, like streets at evening.")
     (nil calm "Mount Nod turns over. It isn't a mountain. It's a knee, under a patchwork quilt."))
    (awake
     (nil calm "It's morning. There's a button stuck to your cheek. Somebody has put a blanket round you.")
     (nil calm "Mika is making toast. Ren left soup. There's a note from Aya about your hems, a pen from Yui, and Natsuki is shouting in the street.")
     (nil calm "On the sewing table is a needle, and it's gold. You don't remember buying that.")
     (nil calm "THE END. Thank you for playing. Kana and her friends are from Hand-Me-Downs."))))

(defparameter *topics*
  '((pon pon
     ((stage 5) (pon calm "All five! Swim west of the mountain, then up the bank. The door on Mount Nod will know you.") (pon calm "Mind the one inside. It eats wool, and worse, it eats plans."))
     ((stage 4) (pon calm "One left. The bath house stands in the lake. With posts and a good ribbon, who needs a boat?"))
     ((stage 3) (pon calm "The sewing box is up in the hills, past two cold lamps. North from the lake shore, on the right. Give the lamps a twirl."))
     ((stage 2) (pon calm "The mirrors are in the far northeast, above Natsuki's track. There are holes in the way. Your boots won't mind."))
     ((stage 1) (pon calm "Next is the shoe cupboard, east of the village, past the stones. You look as if you could lift a stone. I didn't ask how."))
     ((have needle) (pon calm "Begin in Drowsy Wood, north of the village, behind the bushes. There's a laundry basket, and it's humming."))
     (t (pon calm "The needle's at the west end of the beach. West is left. Then the village is north, up the seam.")))
    (mika mika
     ((lack parasol) (mika laugh "There you are, sleepyhead! It rains pins on this island. Don't argue. Take my parasol.") (give parasol)
      (mika calm "Press START to look in your wardrobe. A thing goes on A or on B, and clothes just go on."))
     ((trade 0) (mika calm "Aya was asking for red thread. I've a whole spool. Would you run it over? She's next door.") (give spool) (trade 1))
     ((trade 6) (mika laugh "A golden THIMBLE? Oh, give me your needle. Give it here. Two minutes!") (give golden) (trade 7) (mika laugh "There. Go and be sharp at somebody."))
     ((stage 5) (mika calm "When the clock rings, I'll be gone, won't I? And then I'll be in the kitchen. That's all right, then."))
     ((stage 3) (mika laugh "Red goes with red, and green with green. Knickers, bra AND socks. Put on a whole set and see what happens."))
     ((stage 1) (mika laugh "A bell! And you've done your hair. I'm labeling this day."))
     (t (mika calm "Eat something first. No? Then come home for tea. The wood is north, past the bushes.")))
    (aya aya
     ((trade 1) (aya glad "RED. Babe, you've saved a hem. Take this magazine. I've read the pictures.") (give magazine) (trade 2))
     ((have bow) (aya calm "Nobody can see what you've got on underneath. You can, though. It changes how you walk into a room."))
     ((stage 1) (aya glad "You rang a sock's bell in THAT bow? No. Wear this one. Things will simply hand you their hearts.") (give bow))
     (t (aya calm "I'm Aya. I do the clothes here. Come back when you've done something worth dressing for.")))
    (yui yui
     ((trade 2) (yui glad "Is that for me? I've read everything here, even the kettle. I've got eleven pens. Have one.") (give pen) (trade 3))
     ((stage 4) (yui calm "It says the island is a quilt, and each field is a patch off something you used to wear. I'm sitting on your old pajamas."))
     ((stage 2) (yui glad "I looked it up. If a matching red set is worn with a full heart, the needle throws sparks. In green, magic comes twice as fast."))
     (t (yui calm "This book is about cracks. It says they want bobbins. The shop next door has some that go boom.")))
    (kenji kenji
     ((trade 3) (kenji glad "A pen that WORKS? I can write notes to patients! Here. The first one is throat sweets.") (give sweets) (trade 4))
     (t (kenji calm "Clinic's open. I'm a healer. Hold still, this is mostly soup.") (heal) (kenji glad "Full hearts! Come back any time. I've got no queue.")))
    (ren ren
     ((trade 4) (nil calm "Ren takes a sweet. He clears his throat.") (ren glad "Um. Thank you. I'd lost my voice. I wanted to say I like your bow. Here. I made you this.") (give rice) (trade 5))
     ((trade 5) (ren glad "Natsuki runs on those. Up on her track, in the east. But you could eat it. If you wanted."))
     ((trade 7) (ren calm "If this is a dream, it's a good one. I'd like to be told about it. In the morning.") (heal))
     (t (nil calm "Ren opens his mouth, goes pink, and points at his throat. Then he gives you some soup.") (heal)))
    (natsuki natsuki
     ((trade 5) (natsuki glad "Is that one of REN'S? Swap you! I found this on the track. It's a cup for ants, I think.") (give thimble) (trade 6))
     ((have speed) (natsuki glad "Left, right, left, right! You've got it. You've nearly got it!"))
     ((stage 2) (natsuki glad "Two bells already? You run like somebody with somewhere to be. Take my lucky stockings.") (give speed))
     (t (natsuki calm "Forty laps so far. I can't find the finish line. Come back with two bells and I'll show you something.")))
    (shopkeeper pon
     (t (pon calm "Yes, me again. I've only got the one job, but I've got it in several places. Look at the counter.")))
    (ware-bobbins nil
     ((lack bobbins) (ask nil calm "Bobbins of Boom, with ten to begin with. Thirty coins?") (pay 30) (give bobbins))
     (t (ask nil calm "Ten more bobbins. Ten coins?") (pay 10) (give refill)))
    (ware-plenty nil
     ((have plenty) (nil calm "There's nothing left on this end but a price tag."))
     (t (ask nil calm "Panties of Plenty, in green. Every coin counts twice. A hundred coins?") (pay 100) (give plenty)))
    (mirror nil (t (kana glad "That's me. Hello, me. Hands on hips. Very nice.")))
    (till nil (t (nil calm "It's a counter. There's a biscuit on it. Somebody has already bitten the biscuit.")))
    (fountain nil (t (nil calm "NAP FOUNTAIN. Sit down a moment. Nobody is keeping score.") (heal)))
    (vista nil (t (nil calm "From up here you can see all of Mount Nod.") (kana calm "It's got a knee. Mountains don't have knees.")))
    (sign-village nil (t (nil calm "HEMSTITCH, a village. North: Drowsy Wood. South: the beach. Mind the seam.")))
    (sign-shop nil (t (nil calm "On the left: the shop. On the right: Ren's kitchen. Please come in, he'd like it.")))
    (sign-yui nil (t (nil calm "LIBRARY. West of here: Kenji's clinic. Quiet, please, somebody is asleep.")))
    (sign-wood nil (t (nil calm "DROWSY WOOD. The bushes are only bushes. A needle goes right through.")))
    (sign-path nil (t (nil calm "East: stones, heather, a shoe cupboard. Bring somebody strong.")))))

(defparameter *hints*                           ; on the map, for each number of bells
  '(("The wood north of" "the village: 1") ("East, past the" "heavy stones: 2") ("Northeast, over" "the pits: 3") ("North of the shore," "light two lamps: 4") ("From post to post" "over the lake: 5") ("Swim to Mount Nod," "and ring: 6")))
(defdata hint-words (array u8 6 40) (loop for (a c) in *hints* append (append (padded a 20) (padded c 20))))

;;; ---- turning it into bytes -----------------------------------------------------------------------------------------------------------------------------------

(defun wrap-lines (text wide)
  (let ((rows nil) (row ""))
    (dolist (w (words-of text))
      (when (> (length w) wide) (error "~S is too long a word" w))
      (if (string= row "") (setq row w) (if (> (+ (length row) 1 (length w)) wide) (progn (push row rows) (setq row w)) (setq row (concatenate 'string row " " w)))))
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
  "Each page begins with OP and a face, or 255 for none."
  (loop for (page . more) on (pages text (if who 13 18))
        append (append (list (if more 1 op) (if who (face-number who mood) 255)) (loop for (l . rest) on page append (append (map 'list #'char-code l) (list (if rest 10 0)))))))
(defun step-bytes (s)
  (case (position (first s) '(ask give pay heal trade) :test #'same)
    (0 (speech 2 (second s) (third s) (fourth s)))
    (1 (list 3 (item (second s)))) (2 (list 4 (second s))) (3 (list 5)) (4 (list 6 (second s)))
    (t (speech 1 (first s) (second s) (third s)))))
(defparameter *script-names* nil)
(defun add-script (name steps)
  (let ((bytes (append (loop for s in steps append (step-bytes s)) (list 0))))
    (when (> (length bytes) 1000) (error "The script ~S has ~D bytes" name (length bytes)))
    (setq *script-names* (append *script-names* (list name))) (asset (list 'script name) bytes)
    (1- (length *script-names*))))
(loop for (name . steps) in *scenes* do (add-script name steps))
(defun script-number (name) (or (position name *script-names* :test #'equal) (error "There is no script ~S" name)))
(defconst +first-script+ (asset-number '(script intro)))
(defgbmacro script (name) (script-number (intern (string name) :gb-user)))
;; for each topic: who, and then a kind of condition, its number, and a script, again and again
(defparameter *topic-bytes*
  (loop for (name who . entries) in *topics*
        collect (cons (if who (figure who) 255)
                      (loop for (condition . steps) in entries for k from 0
                            append (list (if (consp condition) (1+ (position (first condition) '(stage trade have lack) :test #'same)) 0)
                                         (if (consp condition) (if (numberp (second condition)) (second condition) (item (second condition))) 0)
                                         (add-script (list name k) steps))))))
(defun topic (name) (or (position name *topics* :key #'car :test #'same) (error "There is no topic ~S" name)))
(defdata topic-data u8 (flat *topic-bytes*))
(defdata topic-start u16 (running *topic-bytes*))
