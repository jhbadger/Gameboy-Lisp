;;;; matching-pair.lisp -- Matching Pair, a tennis RPG for the Game Boy Color, with the people of Hand-Me-Downs.
;;;;
;;;; Kana, nineteen, has her sister's old racket and her sister's old clothes.  Ren coaches the tennis club, and needs a partner for the
;;;; Lantern Cup.  She climbs the club's ladder, one friend after another; dresses for it; and finds out that what matches beneath makes
;;;; her calm when a game can be won or lost, even if nobody else can see it.
;;;;
;;;; In town: arrows walk, A talks and looks, START is the mirror.  The bed at home saves the game.
;;;; On the court: arrows run, and aim once she winds up.  A topspin, B slice, A then B a lob, B then A a drop shot.  The earlier the
;;;; button, the harder the shot; with a full star and a full charge it is a star shot.  To serve, A throws the ball up, and A hits it
;;;; at the top.
;;;;
;;;; Write the ROM, in NeoGenera, from the folder this file is in, with
;;;;   (load "matching-pair.lisp") (gb:write-rom "matching-pair.gbc")
;;;;
;;;; What to look at: pen.lisp packs all the pictures and words into banks; story.lisp is everything that is said, who stands where, and
;;;; how good everybody is; wardrobe.lisp is all there is to wear, and what goes together; tennis.lisp is the game itself.

(in-package :gb-user)

(defgame matching-pair :title "MATCHING PAIR" :size 256 :color :only)

(defparameter *folder* "matching-pair/" "Where the other files are.")
(dolist (file '("pen" "faces" "figures" "places" "wardrobe" "music" "story" "engine" "town" "shop" "tennis" "main"))
  (load (concatenate 'string *folder* file ".lisp")))
