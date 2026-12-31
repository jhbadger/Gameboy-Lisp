;;;; works.lisp -- turns the story into tables, and plays it while the game is built, to see that it always can be won.

(in-package :gb-user)

(setq *places* (reverse *places*))

;;; ---- flags ----------------------------------------------------------------------------------------------------------------------------------------
;;; First come HAS-item, in the order of the items, then item, which says that it has been taken; the others as they are met.

(defparameter *flags* nil)
(defun known (name) "NAME as a symbol of this package." (intern (symbol-name name) :gb-user))
(defun has (item) (intern (format nil "HAS-~A" (symbol-name item)) :gb-user))
(setq *flags* (append (loop for (i) in *items* collect (has i)) (loop for (i) in *items* collect (known i))))
(defparameter *set-somewhere* (copy-list *flags*))
(defun flag (name) (unless (member name *flags* :test #'same) (setq *flags* (append *flags* (list (known name))))) (position name *flags* :test #'same))
(defun item-number (name) (or (position name *items* :key #'car :test #'same) (error "There is no item ~S" name)))
(defun place-number (name) (or (position name *places* :key #'car :test #'same) (error "There is no place ~S" name)))
(defun ending-number (name) (or (position name *endings* :key #'car :test #'same) (error "There is no ending ~S" name)))

;;; ---- words ----------------------------------------------------------------------------------------------------------------------------------------

(defun wrapped (text wide)
  "The lines of TEXT."
  (let ((lines nil) (line ""))
    (dolist (w (words-of text))
      (when (> (length w) wide) (error "The word ~S is too long" w))
      (if (or (string= line "") (<= (+ (length line) 1 (length w)) wide)) (setq line (if (string= line "") w (concatenate 'string line " " w))) (progn (push line lines) (setq line w))))
    (reverse (cons line lines))))
(defparameter *texts* nil) (defparameter *texts-long* 0) (defparameter *text-places* (make-hash-table :test #'equal))
(defparameter *chunk* 12000)                    ; the words are cut into assets of this size
(defun paged (text) "Letters, with 10 for a new line, 12 for a new page of six lines, and 0 at the end."
  (append (loop for line in (wrapped text 19) for n from 0 append (append (cond ((= n 0) nil) ((= (mod n 6) 0) '(12)) (t '(10))) (map 'list #'char-code line))) '(0)))
(defun text-place (text)
  "Three bytes: which part of the words, and where in it."
  (or (gethash text *text-places*)
      (let* ((bytes (paged text)) (n (length bytes)))
        (when (> n 480) (error "~S is too long" text))
        (when (/= (floor *texts-long* *chunk*) (floor (+ *texts-long* n) *chunk*))
          (let ((gap (- (* *chunk* (1+ (floor *texts-long* *chunk*))) *texts-long*))) (push (loop repeat gap collect 0) *texts*) (incf *texts-long* gap)))
        (multiple-value-bind (part at) (floor *texts-long* *chunk*)
          (push bytes *texts*) (incf *texts-long* n)
          (setf (gethash text *text-places*) (list part (logand at 255) (ash at -8)))))))

;;; ---- scripts ---------------------------------------------------------------------------------------------------------------------------------------

(defparameter *script* (list 0)) (defparameter *script-long* 1) ; the last byte first; script 0 is none
(defparameter *answers* nil)
(defun out-bytes (&rest bytes) (dolist (b bytes) (push b *script*) (incf *script-long*)))
(defun hole () "Room for an address." (out-bytes 0 0) *script*)
(defun fill-hole (hole) (setf (second hole) (logand *script-long* 255) (first hole) (ash *script-long* -8)))
(defun shared (name) (or (cdr (assoc name *shared* :test #'same)) (error "There is no script ~S" name)))
(defun conditions (c) (cond ((symbolp c) (list c)) ((same (car c) 'and) (cdr c)) (t (list c))))
(defun branch (b) "One form or a list of them." (if (and (consp b) (symbolp (car b))) (list b) b))
(defun condition-byte (c) (if (symbolp c) (flag c) (+ 128 (flag (second c)))))
(defun compile-form (form)
  (if (stringp form)
      (apply #'out-bytes 1 (text-place form))
      (let ((what (known (car form))))
        (case what
          (if (let ((cs (conditions (second form))) (else nil) (end nil))
                (out-bytes 2 (length cs)) (dolist (c cs) (out-bytes (condition-byte c)))
                (setq else (hole))
                (mapc #'compile-form (branch (third form))) (out-bytes 10) (setq end (hole)) (fill-hole else)
                (mapc #'compile-form (branch (fourth form))) (fill-hole end)))
          (set (pushnew (known (second form)) *set-somewhere*) (out-bytes 3 (flag (second form))))
          (clear (out-bytes 4 (flag (second form))))
          (get (out-bytes 5 (item-number (second form)))) (lose (out-bytes 6 (item-number (second form))))
          (go (out-bytes 7 (place-number (second form)))) (ending (out-bytes 8 (ending-number (second form))))
          (ask (when (> (length (wrapped (second form) 19)) 2) (error "~S is too long" form))
               (apply #'out-bytes 9 (text-place (second form))) (out-bytes (length (cddr form)) (length *answers*))
               (let ((holes nil) (ends nil))
                 (dolist (a (cddr form)) (setq *answers* (append *answers* (list (car a)))) (push (hole) holes))
                 (loop for a in (cddr form) for h in (reverse holes) do (fill-hole h) (mapc #'compile-form (cdr a)) (out-bytes 10) (push (hole) ends))
                 (mapc #'fill-hole ends)))
          (call (mapc #'compile-form (shared (second form))))
          (sparkle (out-bytes 11)) (flash (out-bytes 12)) (hint (out-bytes 13)) (beep (out-bytes 14))
          (t (error "What is ~S?" form))))))
(defun compile-script (forms) (let ((start *script-long*)) (mapc #'compile-form forms) (out-bytes 0) start))

;;; ---- places and things -------------------------------------------------------------------------------------------------------------------------------

(defparameter *verbs* '(look take open use talk hit cast go))
(defun verb-key (name)
  "0 to 7 for a verb; an item from 16, a spell from 48."
  (let ((v (position name *verbs* :test #'same)) (i (position name *items* :key #'car :test #'same)) (s (position name *spells* :key #'car :test #'same)))
    (cond ((member v '(3 6)) (error "~S needs a thing" name)) (v v) (i (+ 16 i)) (s (+ 48 s)) (t (error "There is no verb ~S" name)))))
(defun thing-parts (thing)
  "Its name, its place, WHEN, UNLESS and its verbs."
  (destructuring-bind (name spot &rest more) (cdr thing)
    (let ((when nil) (unless nil))
      (loop while (keywordp (car more)) do (if (eq (car more) :when) (setq when (second more)) (setq unless (second more))) (setq more (cddr more)))
      (list name spot when unless more))))
(defparameter *thing-size* 64)
(defparameter *all-things* (loop for p in *places* append (mapcar #'thing-parts (fifth p))))
(defparameter *thing-bytes*
  (loop for (name spot when unless verbs) in *all-things*
        append (let ((plain (loop repeat 16 collect 0)) (keyed nil))
                 (loop for (keys . forms) in verbs
                       do (let ((at (compile-script forms)))
                            (dolist (k (if (listp keys) keys (list keys)))
                              (let ((n (verb-key k)))
                                (if (< n 8) (setf (nth (* 2 n) plain) (logand at 255) (nth (1+ (* 2 n)) plain) (ash at -8)) (setq keyed (append keyed (list n (logand at 255) (ash at -8)))))))))
                 (let ((all (append spot (list (if when (flag when) 255) (if unless (flag unless) 255)) plain keyed)))
                   (when (> (length all) *thing-size*) (error "Too many verbs for ~S" name))
                   (unless (and (= (length spot) 4) (<= (+ (first spot) (third spot)) 160) (<= (+ (second spot) (fourth spot)) 96)) (error "~S is out of the picture" name))
                   (append all (loop repeat (- *thing-size* (length all)) collect 0))))))
(defparameter *most-things* (reduce #'max (mapcar (lambda (p) (length (fifth p))) *places*)))

;;; ---- somebody who plays the story ----------------------------------------------------------------------------------------------------------------------
;;; FLAGS here are a list of symbols.  ANSWERS says which answer to give to each question; the first one when there are no more.

(defparameter *here* nil) (defparameter *have* nil) (defparameter *end* nil) (defparameter *replies* nil)
(defun true-p (c) (every (lambda (c) (if (symbolp c) (member c *have* :test #'same) (not (member (second c) *have* :test #'same)))) (conditions c)))
(defun put-flag (f) (pushnew (known f) *have*))
(defun drop-flag (f) (setq *have* (remove f *have* :test #'same)))
(defun live (forms)
  (dolist (form forms)
    (unless (or *end* (stringp form))
      (case (known (car form))
        (if (live (branch (if (true-p (second form)) (third form) (fourth form))))) (set (put-flag (second form))) (clear (drop-flag (second form)))
        (get (put-flag (second form)) (put-flag (has (second form)))) (lose (drop-flag (has (second form))))
        (go (setq *here* (second form))) (ending (setq *end* (second form)))
        (ask (live (cdr (nth (min (or (pop *replies*) 0) (1- (length (cddr form)))) (cddr form))))) (call (live (shared (second form)))) (t)))))
(defun here () (loop for x in (fifth (find *here* *places* :key #'car :test #'same)) for p = (thing-parts x) when (and (or (null (third p)) (true-p (third p))) (or (null (fourth p)) (not (true-p (fourth p))))) collect p))
(defun can-p (key) (cond ((find key *items* :key #'car :test #'same) (true-p (has key))) ((find key *spells* :key #'car :test #'same) (true-p 'book)) (t t)))
(defun act (thing key &rest replies)
  "Do KEY to the thing with that name, if it is here."
  (let ((clause (some (lambda (p) (and (string= (first p) thing) (find-if (lambda (c) (member key (if (listp (car c)) (car c) (list (car c))) :test #'same)) (fifth p)))) (reverse (here)))))
    (setq *replies* replies)
    (when (and clause (can-p key)) (live (cdr clause)) t)))
(defun walk-to (place)
  "By the ways that are open now."
  (let ((seen (list *here*)) (from (list *here*)) (have *have*) (found (same *here* place)))
    (loop while (and from (not found))
          do (let ((r (pop from)))
               (setq *here* r)
               (dolist (p (here))
                 (setq *here* r *have* have)
                 (act (first p) 'go) (setq *end* nil)
                 (unless (member *here* seen :test #'same) (push *here* seen) (setq from (append from (list *here*))) (when (same *here* place) (setq found t) (return))))))
    (unless found (setq *have* have))
    (when found (setq *here* place) t)))
(defparameter *solution*
  '((kitchen "letter" take) (kitchen "teapot" open) (kitchen "door" open) (bedroom "old book" take) (garden "pail" mend) (garden "pail" take) (outhouse "dark" glow) (outhouse "bottle" take) (meadow "cow" pail) (meadow "scarecrow" take) (kitchen "Mr. Pemberton" milk)
    (henhouse "the Duchess" corn) (henhouse "egg" take) (wood "toad" glow) (wood "toadstool" take) (kitchen "cauldron" egg) (kitchen "cauldron" toadstool) (kitchen "cauldron" milk) (kitchen "cauldron" bottle) (bakery "old buns" take) (bakery "Mrs. Crumb" talk)
    (parlour "Griselda" box) (dressing "hand mirror" take) (bridge "troll" bun) (gate "gargoyle" talk 2) (hall "ticket" take) (hall "Mr. Dribble" talk) (exam "Dame Quillfeather" talk) (exam "Griselda" mirror) (exam "tea cosy" mend)))
(defun solve-story () (loop for (place thing key . replies) in *solution* do (when (walk-to place) (apply #'act thing key replies))) *end*)
(let ((ends nil) (met nil))
  (setq *seed* 5)
  (dotimes (game 60)
    (setq *here* 'kitchen *have* nil *end* nil)
    (dotimes (i (* 25 (mod game 12)))
      (let* ((p (let ((h (here))) (nth (chance (length h)) h))) (clause (and (fifth p) (nth (chance (length (fifth p))) (fifth p)))) (keys (if (listp (car clause)) (car clause) (list (car clause)))))
        (when (can-p (car keys)) (setq *replies* (list (chance 3) (chance 2))) (live (cdr clause)) (when *end* (pushnew *end* ends :test #'same) (setq *end* nil)))
        (pushnew (first p) met :test #'string=)))
    (unless (same (or (solve-story) 'nothing) 'best) (error "The story can't be won from here: in ~S with ~S" *here* *have*)))
  (loop for (place thing key . replies) in '((kitchen "cauldron" feather 0 0) (garden "outhouse" change 0) (meadow "cow" change 0) (gate "gargoyle" talk 1) (dressing "drawers" open 0) (bakery "wishing cake" take 0) (parlour "Griselda" hit) (parlour "Griselda" talk 0) (garden "garden gnome" change)
                                             (wood "toad" talk 0) (exam "Griselda" hit) (hall "ticket machine" take 0) (exam "Dame Quillfeather" talk 0) (exam "tea cosy" mend 0))
        do (setq *end* nil *here* 'kitchen *have* nil)
           ;; as far as it takes
           (loop for (p th k . r) in *solution*
                 do (setq *end* nil)
                    (when (and (true-p 'has-book) (not (true-p 'has-feather)) (string= thing "cauldron")) (walk-to 'henhouse) (act "feather" 'take))
                    (when (and (walk-to place) (apply #'act thing key replies) *end*) (pushnew *end* ends :test #'same) (return))
                    (setq *end* nil) (when (walk-to p) (apply #'act th k r))))
  (loop for (e) in *endings* do (unless (member e ends :test #'same) (error "Nobody gets to the ending ~S" e)))
  (format t "~&The story has been won 60 times out of 60, and all ~D endings have been seen.~%" (length *endings*)))

;;; ---- the rest of the words, and the pictures ------------------------------------------------------------------------------------------------------------

(defparameter *intro-places* (mapcar #'text-place *intro*))
(defparameter *hint-bytes* (loop for (f text) in *hints* append (cons (if f (flag f) 255) (text-place text))))
(defparameter *default-bytes* (loop for k in '(look take open use talk hit look go glow mend change) append (loop for text in (cdr (assoc k *defaults*)) append (text-place text))))
(defparameter *place-intros* (loop for p in *places* append (text-place (fourth p))))
(defparameter *ending-texts* (loop for (nil nil . texts) in *endings* append (progn (unless (= (length texts) 4) (error "~S" texts)) (loop for text in texts append (text-place text)))))
(defparameter *no-spells-place* (text-place *no-spells*)) (defparameter *no-things-place* (text-place *no-things*))
(dolist (f *flags*) (unless (member f *set-somewhere*) (error "The flag ~S is never set" f)))
(when (> (length *flags*) 100) (error "~D flags" (length *flags*)))

(dolist (s (reverse *scenes*)) (scene-assets s))
(defun scene-number (name) (asset-number (list 'scene (symbol-name name) 0)))
(defun named (prefix name) (intern (format nil "~A-~A" prefix (symbol-name name)) :gb-user))
(let ((all (flat (reverse *texts*))))
  (loop for part from 0 while (< (* part *chunk*) (length all))
        do (asset (list 'words part) (append (subseq all (* part *chunk*) (min (length all) (* (1+ part) *chunk*))) (loop repeat 500 collect 0))))
  (format t "~&~D bytes of words, ~D of scripts, ~D flags, ~D things~%" (length all) *script-long* (length *flags*) (length *all-things*)))
(defparameter *first-words* (asset-number '(words 0)))
