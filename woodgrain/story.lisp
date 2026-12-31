;;;; story.lisp -- everything that is said.  All of it is new; nothing is quoted from the two stories.

(in-package :gb-user)

(defparameter *speakers* (loop for (name) in *friends* collect (list name (case (position name '(pell sartori pon) :test #'same) (0 "MRS. PELL") (1 "DR. SARTORI") (2 "OLD PON") (t (string-upcase (string name)))))))
(defun wrap (text wide lines)
  "TEXT as pages of LINES lines, with line feeds between lines and form feeds between pages."
  (let ((rows nil) (row ""))
    (dolist (w (words-of text))
      (when (> (length w) wide) (error "~S is too long for a line" w))
      (if (and (plusp (length row)) (> (+ (length row) 1 (length w)) wide)) (progn (push row rows) (setq row w)) (setq row (if (zerop (length row)) w (concatenate 'string row " " w)))))
    (push row rows)
    (loop for r in (reverse rows) for i from 0 append (append (when (> i 0) (list (if (= (mod i lines) 0) 12 10))) (map 'list #'char-code r)))))

(defparameter *said*
  '((jungle
     (kana glad "Thirty-two treasures in 256 screens, and twenty minutes. I packed a sandwich.")
     (kiki laugh "LEFT and RIGHT run, A jumps, also onto a vine. DOWN lets go, and climbs down a ladder!")
     (kana calm "Spools roll, irons burn, and the zippers in the pond bite. You can stand on one while it's SHUT.")
     (kana glad "One screen in the cellar is three up here. The brick walls are the trouble."))
    (tanks
     (ren glad "I made a tank from a biscuit tin. Then everybody wanted one.")
     (kenji glad "LEFT and RIGHT turn, UP drives, DOWN backs up, A fires. Five hits win a match!")
     (ren calm "In some rooms a shot bounces off the walls. Yes, yours too. Ask me how I know."))
    (floors
     (natsuki glad "Ren went up to buy one tie, and the shop dummies won't let him leave. Five floors. Good, I need the exercise.")
     (natsuki calm "A punches, B kicks. UP jumps, DOWN ducks. When they hug you, wriggle LEFT and RIGHT.")
     (aya smug "Hats come high or low, babe. And there's a floor manager on every floor.")
     (ren sad "I only wanted a TIE."))
    (prix
     (aya smug "A is the pedal, B is the brake. UP for the high gear, DOWN for the low one. Start in the LOW one, babe.")
     (tim calm "The first lap decides your place on the grid. After that every lap gives you more time, but less each time. I checked.")
     (aya glad "Passing people pays. Hitting them doesn't. I know, it's unfair."))
    (ginger
     (tamsin glad "Four gingerbread houses, one hot currant. Keep it out of yours.")
     (fergus laugh "The ARROWS walk your tray round the house. Hold A to catch, let go to throw!")
     (tamsin stern "Don't hold it long. It's HOT. And the last house standing gets the icing."))
    (snowed
     (tim sad "Somebody follows a rabbit down the old mine EVERY time it snows.")
     (morwenna smug "It was a really good rabbit.")
     (tim calm "Hold UP to fly, A for the lamp beam, and DOWN on the ground lays a firecracker. Then step BACK.")
     (sartori stern "Glowing rock burns. Mind the lanterns: touch one, and it goes out. And the battery is NOT endless."))
    (moths
     (mika laugh "Moths! Thirty-two of them! And they're after Kana's jumpers!")
     (kana shock "Not the JUMPERS!")
     (mika calm "LEFT, RIGHT, and A throws a mothball. The fewer there are, the faster they come. The luna moth is worth a lot."))
    (joust
     (kerensa glad "The gulls here let you ride them if you've got chips.")
     (kerensa calm "A flaps. Whoever is HIGHER wins the bump. Then pick up the egg before it hatches.")
     (bea calm "Don't go near the water. There's a claw."))
    (wool
     (fergus laugh "The gate's open and the whole flock's away! Hup, pony!")
     (fergus calm "UP and DOWN change the lane, A throws the rope. If you ride into one, it runs on a bit.")
     (dale calm "Black sheep are slow and stop a lot, but count most. Three that get away and it's over. I'm counting."))
    (berserk
     (kenji shock "The robots that sweep the arcade think I'm dirt!")
     (kenji calm "Arrows run, A shoots the way you're looking. The walls are LIVE. They walk into them. Robots aren't clever.")
     (yui calm "If you stay too long, the big button comes. It smiles. It goes through walls. Do not wait for it."))
    (beginning
     (pon calm "Evening. I found this behind the freezer. 1977. The front is wood. They don't make them with wood now.")
     (kana glad "And ten cartridges! There's nothing on the labels.")
     (pon calm "The labels fell off. So we had to guess what's in them.")
     (tamsin glad "We each took one home, sugar. Then it got a bit out of hand.")
     (kenji glad "We're IN them now! And the machine keeps the three best scores for every game. Ours are in there already.")
     (aya smug "Take them off us, babe. If you can."))
    (ending
     (kenji shock "All ten. You've got the crown on ALL TEN!")
     (kana glad "I practiced for weeks! You're terrible. I'm so proud.")
     (tamsin glad "I baked a cartridge. It's gingerbread. Don't blow in it.")
     (pon calm "There's a switch at the back for black and white. You don't need it. I just like the click."))))
(defun speech (who mood words)
  (unless (find-if (lambda (f) (and (same (caar f) who) (same (cadar f) mood))) *faces*) (error "~S can't look ~S" who mood))
  (append (list 1 (face-number who mood)) (wrap words 13 5) (list 0)))
(defparameter *talks* nil) (defparameter *first-talk* (length *assets*))
(defun add-talk (name lines)
  (let ((bytes (append (loop for (who mood words) in lines append (speech who mood words)) (list 0)))) (when (> (length bytes) 1500) (error "~S is ~D bytes" name (length bytes))) (push name *talks*) (asset (list 'talk name) bytes)))
(defun talk-number (name) (or (position name (reverse *talks*) :test #'equal) (error "There is no talk ~S" name)))
(loop for (name . lines) in *said* do (add-talk name lines))
