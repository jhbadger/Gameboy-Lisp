;;;; rules.lisp -- what the sisters are made of: hearts, power, clothes, levels, and what they own.

(in-package :gb-user)

;; at the first level and what each level adds, in quarters: hearts, power, guard, speed, flair
(defdata born (array u8 2 5) '(20 5 2 6 4   23 4 3 4 6))
(defdata grows (array u8 2 5) '(16 6 4 4 3   18 5 5 3 5))
(defroutine wears ((who u8) (thing u8) (k u8)) (:returns u8)
  "What a thing adds to number K: 1 power to 4 flair.  What Mika has worn in is good for more when Kana has it on."
  (let ((v (aref wear-data (- thing 8) (- k 1))))
    (when (and (= who 0) (< thing 18) (> v 0) (>= (aref worn-in (- thing 8)) 5)) (incf v (+ 1 (ash v -2))))
    v))
(defroutine stat ((who u8) (k u8)) (:returns u8)
  "0 hearts, 1 power, 2 guard, 3 speed, 4 flair."
  (let ((v (+ (aref born who k) (u8 (ash (* (u16 (aref grows who k)) (- (aref level who) 1)) -2)) (aref extra who k))))
    (when (> k 0) (incf v (+ (wears who (+ 8 (aref outfit who)) k) (wears who (+ 18 (aref pin who)) k))))
    v))
(defgbmacro most-hearts (who) `(stat ,who 0))
(defroutine most-yarn () (:returns u8) (min 99 (+ 10 (aref level 0) (aref level 1))))
(defroutine match-p () (:returns bool) (and (= (aref outfit 0) (aref outfit 1)) (/= (aref outfit 0) 0)))
(defroutine act-cost ((n u8)) (:returns u8)
  (let ((c (aref act-data n 0)))
    (when (match-p) (decf c))
    (when (or (= (aref pin 0) (known-as (- (thing 'safety-pin) *first-pin*))) (= (aref pin 1) (known-as (- (thing 'safety-pin) *first-pin*)))) (decf c))
    c))
(defroutine next-level ((who u8)) (:returns u16) (let ((l (u16 (aref level who)))) (+ 6 (* 6 l l))))
(defroutine heal ((who u8) (n u8)) (let ((m (most-hearts who))) (setf (aref hearts who) (if (> n (- m (aref hearts who))) m (+ (aref hearts who) n)))))
(defroutine add-yarn ((n u8)) (setf yarn (min (most-yarn) (+ yarn n))))
(defroutine heal-all () (dotimes (i 2) (setf (aref hearts i) (most-hearts i))) (setf yarn (most-yarn)))
(defroutine earn ((n u16)) (setf buttons (min 9999 (+ buttons n))))
(defroutine get-thing ((n u8) (many u8)) (setf (aref bag n) (min 99 (+ (aref bag n) many))))

(defroutine use-food ((n u8) (who u8)) (:returns bool)
  "False if it would do nothing."
  (let ((hp (aref food-data n 0)) (y (aref food-data n 1)) (how (aref food-data n 2)) (down (= (aref hearts who) 0)) (did nil))
    (case how
      (1 (dotimes (i 2) (when (and (> (aref hearts i) 0) (< (aref hearts i) (most-hearts i))) (heal i hp) (setf did t))))
      (2 (when down (heal who hp) (setf did t)))
      (t (when (and (not down) (< (aref hearts who) (most-hearts who))) (heal who hp) (setf did (> hp 0)))
         (when (and (> y 0) (< yarn (most-yarn))) (add-yarn y) (setf did t))
         (when (and (= how 4) (/= (aref spell who) 0)) (setf (aref spell who) 0 did t))))
    (when did (decf (aref bag n)))
    did))
(defram spell (array u8 2))                     ; what a label has done to her: 1 CHAIR, 2 BACKWARDS

(defroutine new-game ()
  (dotimes (i 200) (setf (aref flags i) 0)) (dotimes (i 27) (setf (aref bag i) 0)) (dotimes (i 10) (setf (aref worn-in i) 0)) (dotimes (i 7) (setf (aref acts i) 0))
  (dotimes (i 2) (setf (aref level i) 1 (aref learned i) 0 (aref outfit i) 0 (aref pin i) 0) (dotimes (k 5) (setf (aref extra i k) 0)))
  (setf buttons 10 played 0 clock-in 0 area 0 way 0
        (aref bag (known-as (thing 'onigiri))) 3 (aref bag (known-as (thing 'bandage))) 1 (aref bag (known-as (thing 'plain))) 2 (aref bag (known-as (thing 'no-pin))) 2)
  (setf px (known-as (first (mark 'flat 'middle))) py (known-as (second (mark 'flat 'middle))) rest-area 0 rest-x px rest-y py)
  (heal-all))
