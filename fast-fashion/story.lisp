;;;; story.lisp -- everything that is said.
;;;;
;;;; Before a race somebody says something about the track, and drives in it too; afterwards the same person says something about how it went.
;;;; A script is a list of (somebody mood "words"); long speeches become several pages.

(in-package :gb-user)

(defparameter *hosts*
  ;; for each track, who knows it, and what they say before the race
  '((mika "Right! From the gate, round the clock tower, and don't hit the freshmen. They're very new."
          "A goes. B hops, and if you keep it down round a bend, you drift. Let go when it sparkles!")
    (natsuki "I run this path every morning. It's shorter on wheels. That's cheating, so let's cheat.")
    (chouchou "Lantern Row, honeys! Narrow, sticky and full of admirers. Sparkle through the zigzag!")
    (ren "There are washing lines at the top. If something lands on your face, brake first and fold it later.")
    (kenji "Watch the puddles. One of them has no bottom. I have marked it on a map, which I dropped in it.")
    (kenji "I know this one. The yellow bit at the end pulls to the left. It always has.")
    (yui "The library shuts at six, so we have the whole avenue. I have asked the trees to be quiet.")
    (ren "The old bridge is steep. You can't see the other side from here. I find that you mostly don't.")
    (aya "Five lines of washing and not one straight hem. Drive fast, babe, so I don't have to look.")
    (kanzaki "Midnight. No customers, no excuses. Do try to arrive in one piece; I dislike alterations.")
    (yui "On the twenty-sixth they put the lanterns on the water. If you win, may I put your name on one?")
    (pon "Rain! Lovely. This is my alley. Mind the crates. Mind the machine. Mind me, I'm in the race.")
    (natsuki "It's snowing on the blossoms. My tires think it's hilarious. I'm still going first.")
    (aya "Nobody has beaten the high score since 1998. The initials are A.K. No, I won't say who that is.")
    (mika "Full moon, new snow, and my little sister out without a scarf. Come here. There. NOW you can race.")
    (pon "Nobody's ever driven round the inside before. Try not to turn anything. It might turn you.")))
(defparameter *afterwards*
  ;; who, when the player beat them, and when not
  '((kana "Well driven! I was looking at your collar. It's a very good collar." "I won? I won! Sorry. No, I'm not. I won!")
    (kenji "You took the inside line. I had a whole chart about that line." "It's only numbers. Large, beautiful numbers, all of them mine.")
    (yui "That was like the last page of something. I should like to read it again." "Oh! Were you behind me? I was thinking of a word.")
    (ren "You were better on the bends. Come by after. I'll make something hot." "Good race. You brake too early. Everybody does. Soup?")
    (natsuki "AGAIN. Right now. My shoe was... my wheel was untied." "Ha! You nearly had me. Nearly's my second favorite.")
    (aya "Fine. You won, and in THAT outfit. I'm taking notes." "It's the shoes, babe. It's always the shoes.")
    (mika "Look at you go! I'm telling everybody. I've already told everybody." "Big sisters go first. It's the law. Hug?")
    (chouchou "Oh, honey. I WEEP. Beaten, and by such style!" "Moe moe VROOM! From the diaphragm!")
    (kanzaki "Hm. Accomplished. Don't let it go to your hat." "The cut of your corners was generous. I don't do generous.")
    (pon "Did it suit you, winning? I never get to hear." "Hm, hm, hm! I had a paw on the wheel the whole time. Most of it.")))
(defparameter *occasions*
  '((welcome (mika laugh "You're up! Good. The street committee has bought twenty karts. Nobody knows why.")
             (mika calm "There are four cups. Pick up buttons on the way, and spend them on something to wear. It helps. Clothes do."))
    (gold (mika laugh "GOLD! I'm going to have it framed. You can't frame a cup? Watch me."))
    (silver (mika calm "Second! That's the one with the nicer color, if you ask me. It goes with everything."))
    (bronze (mika calm "Third is a medal. A medal is a brooch with ambition. Hold still while I pin it."))
    (none (mika calm "No cup today. There's pudding, though. Pudding, and then another go."))
    (moon (mika calm "I've opened something for you: the Moon Cup. Old Pon keeps the keys. He says to bring a coat."))
    (the-end (mika laugh "All the cups! Where are we going to put them all?")
             (aya calm "On the windowsill, behind the good curtains. Obviously.")
             (ren glad "I've made too much soup again. There's room for everybody.")
             (natsuki glad "One more. One more race. Just to the soup.")
             (kana glad "Nobody can see what I've got on under this coat. But I know. Race you!"))))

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
(defun speech (who mood text)
  "Each page begins with 1 and a face, and ends with 0."
  (loop for page in (pages text 13)
        append (append (list 1 (face-number who mood)) (loop for (l . rest) on page append (append (map 'list #'char-code l) (list (if rest 10 0)))))))
(defun add-script (name steps)
  (let ((bytes (append (loop for (who mood text) in steps append (speech who mood text)) (list 0))))
    (when (> (length bytes) 600) (error "The script ~S has ~D bytes" name (length bytes)))
    (asset (list 'script name) bytes)))
(defun has-face (who mood) (find-if (lambda (f) (and (same (caar f) who) (same (cadar f) mood))) *faces*))
(loop for (who . pages) in *hosts* for n from 0 do (add-script n (loop for p in pages collect (list who nil p))))
(loop for (who lost won) in *afterwards*
      do (add-script (list who 0) (list (list who nil lost)))
         (add-script (list who 1) (list (list who (cond ((has-face who 'glad) 'glad) ((has-face who 'laugh) 'laugh)) won))))
(loop for (name . steps) in *occasions* do (add-script name steps))
(defconst +first-script+ (asset-number '(script 0)))
(defgbmacro script (name) (- (asset-number (list 'script (intern (string name) :gb-user))) (asset-number '(script 0))))
(defdata track-host u8 (mapcar (lambda (h) (driver (first h))) *hosts*) :near t)

;;; ---- the wardrobe ------------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *clothes*
  ;; name, price, and two lines about it; the first eight go outside, the others underneath
  '(("WHAT I CAME IN" 0 "No help at all," "but very comfy.") ("GYM KIT" 40 "Quicker off" "the mark.") ("RAINCOAT" 50 "Puddles don't" "bother it.")
    ("CLOUD PAJAMAS" 60 "You land softly:" "shorter spins.") ("PARTY DRESS" 90 "Every button" "counts twice.") ("RIBBON MAID" 120 "Coffee is served" "at every start.")
    ("OAK ARMOR" 150 "Nobody pushes an" "oak. Bit faster.") ("MOONVEIL GOWN" 180 "The magic of a" "ribbon lasts.")
    ("WHAT WAS CLEAN" 0 "Odd ones. They" "were in the dark.") ("GOOD COTTON" 40 "Sits well: holds" "the road better.") ("SPORTS SET" 60 "Supportive." "Speeds up well.") ("A MATCHING SET" 200 "Nobody sees it." "You know. LAP 3!")))
(defdata cloth-names (array u8 12 16) (flat (mapcar (lambda (c) (padded (first c) 16)) *clothes*)))
(defdata cloth-prices u8 (mapcar #'second *clothes*) :near t)
(defdata cloth-words (array u8 12 40) (flat (mapcar (lambda (c) (append (padded (third c) 20) (padded (fourth c) 20))) *clothes*)))
(defparameter *about*
  '("Kana: long hair, short straws, good hands." "Kenji: has a chart for everything." "Yui: light as a haiku. Corners like one." "Ren: steady. Smells of soup." "Natsuki: one speed, and it's all of it."
    "Aya: famous next year. Fast this year." "Mika: everybody's big sister. No bad days." "Chouchou: a butterfly of great weight." "Ms. Kanzaki: never late. Never early." "Old Pon: a tanuki. Nobody has said so."))
(defdata about-words (array u8 10 60) (flat (mapcar (lambda (a) (let ((l (wrap-lines a 18))) (when (> (length l) 3) (error "~S is too long" a)) (loop for i below 3 append (padded (or (nth i l) "") 20)))) *about*)))
