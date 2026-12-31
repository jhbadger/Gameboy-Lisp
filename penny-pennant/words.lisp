;;;; words.lisp -- all the words that the routines have collected.  It must be the last file.

(in-package :gb-user)

(defdata message-words (array u8 #.(length *messages*) 20) (loop for text in (reverse *messages*) append (padded text 20)))
