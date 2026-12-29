;;;; world.lisp -- the island of 8 by 8 screens, the six houses of 4 by 4, and the cottages and caves; and somebody who walks through it all while the
;;;; game is built, to see that it can be finished.
;;;;
;;;; A room is 10 by 8 cells and has a number: 0 to 63 are the island, 64 to 159 the houses, two of them side by side, 160 and more the cottages and
;;;; caves.  To the right is always 1 more and below 8 more.

(in-package :gb-user)

(defparameter *room-bytes* 112)
(defparameter *rooms* (make-array 192 :initial-element nil)) ; (set rule song flags rows things)
;; RULE is what must be done before shutters open and the hidden chest comes: 0 nothing, 1 beat everybody, 2 light the lamps, 3 push the block, 4 step on
;; the switch, 5 have five bells, 6 beat the one who guards the bell.  FLAGS: 1 dark, 2 inside a house, where one takes a step in.

;;; ---- the island ---------------------------------------------------------------------------------------------------------------------------------------------------
;;; . , grass, : sand, = the seam, h " heather, m rock, ~ water, r a rock in it, T Y trees, B a bush, S s t heavy, ^ a cliff, X a cracked one, O a
;;; cave, o a pit, I a post, L a lamp, R W D a cottage, G a sign, w a mirror, # a shutter, E a way in, C ? a chest.

(defparameter *island* '(
;; row 0
"~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^"
"~~~~~~~~~~ ~~r~~~~~~~ ~~~~~r~~~~ ~~~~^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^O^^^^^"
"~~~:::~~~~ ~~~~~~~~r~ ~~~~~~~~~~ ~~~~~^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^mmmmmm^^ ^^mmmmm^^^"
"~~::Y::~~~ ~~~~~r~~~~ ~r~~~~~~~~ ~~~~~~^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^mmmGmmmmm mmm,m,mmm^"
"~~:::::~~~ ~~~r~~~~~~ ~~~~~~r~~~ ~~~~~~^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^mmmmmmmmm mmmmmmmmm^"
"~~~:::~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~~^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^mm,,mm^^ ^mm,mmmmm^"
"~~~~~~~~~~ ~~~~~~~r~~ ~~r~~~~~~~ ~~~~^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^mmmmmm^^"
"~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^mm^^^^"
;; row 1
"~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^mm^^^^"
"~~r~~~~~~~ ~~^^^^^^~~ ~~~~~~r~~~ ~~~~^^^^^^ ^^^^wEw^^^ ^^^^^^^^^^ ^^mmmmm^^^ ^mmmmmmmm^"
"~~~~~~~r~~ ~~^^wEw^~~ ~r~~~~~~~~ ~~~~~^^^^^ ^^^^m#m^^^ ^mm^wEwmm^ ^mmomomm^^ ^mmtttmmm^"
"~~~~~~~~~~ ~~...=..~~ ~~~~~~~~~~ ~~~~~mmmmm mmmmmmmm^^ ^mmmm=mmmm mmommmommm mmmmmmmmm^"
"~~~r~~~~~~ ~~.,.=..~~ ~~~~r~~~~~ ~~~~~mmmmm mmmmmmmm^^ ^mmmm=mmmm mmommmommm mmmmmmmmm^"
"~~~~~~r~~~ ~~......~~ ~~~~~~~r~~ ~~~~~^^^^^ ^mwmmmwm^^ ^mmmmmmmm^ ^mmomomm^^ ^mmtttmmm^"
"~r~~~~~~~~ ~~~~..~~~~ ~~r~~~~~~~ ~~~~~~~~^^ ^^mmmmm^^^ ^^mmmmmm^^ ^^mmmmm^^^ ^mmmmmmmm^"
"~~~~~~~~~~ ~~~~..~~~~ ~~~~~~~~~~ ~~~~~~~~~^ ^^^^^^^^^^ ^^^^mm^^^^ ^^^^^^^^^^ ^^^^^^^^^^"
;; row 2
"~~~~~~~~~~ ~~~~..~~~~ ~~~~~~~~~~ ~~~~~~~~~^ ^^^^^^^^^^ ^^^^mm^^^^ ^^^^^^^^^^ ^^^^^^^^^^"
"~~~~~~~~~~ ~~~~..~~~~ ~~~I:~~~:: ::~~~~~~~^ ^^mmmmmm^^ ^mmmmmmmm^ ^,w,w,w,m^ ^^^^^^^^^^"
"~~^^^~~~~~ ~~~~..~~~~ ~~~::~~~:I I:~~~:I~~^ ^mmmmmmm^^ ^mmmmmmmm^ ^m,~~~~m,^ ^mw^wEwwm^"
"~~^O^~~~~~ ~~~~:::::: ::::~~~~~~ ~~~~~:~~~^ ^mmLmmLmm# mmmm^^mmm^ ^mm~~~~mmm mmmmm=mmm^"
"~~:::~~~~~ ~~~~..~~~~ ~~~~~~~~~~ ~~~~::~~~^ ^mmmmmmmm# mmmm^^mmm^ ^,m~~~~mmm mmmmm=mmm^"
"~~~~~~~~~~ ~~...,.~~~ ~~~::~~~~~ ~~~::~~~~^ ^mm^mm^mm^ ^mmmmmmmm^ ^mwmmGmwm^ ^mwmmmmwm^"
"~~~~~~~~~~ ~~.,..,~~~ ~~~~~~~~~~ ~~~::~~~~^ ^^mmmmmm^^ ^^mmmmmm^^ ^,m,mm,m,^ ^mmmmmmmm^"
"TTTTTTTTTT TTTTTTTTTT TTTTTTTTTT r~~::~~~~^ ^^^^mm^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^mm^^^^"
;; row 3
"TTTTTTTTTT TTTTTTTTTT TTTTTTTTTT r~~::~~~~^ ^^^^mm^^^^ ^^^^^^^^^^ ^^^^^^^^^^ ^^^^mm^^^^"
"T..B..B..T T..TTTTT.T T.B.T.,..T r~~I:~~~~^ ^^mmmmmm^^ ^^mmmmmm^^ ^^^^O^^^^^ ^mmommomm^"
"T.T.TT.T.T T.,TwEwT.T T.T...B..T r~~::~~~~^ ^mmmmmmmm^ ^mm,mm,mm^ ^mmmmmmm^^ ^mmommomm^"
"T.B....B.. ...B.=.B.. ....TT...T r~~~~~~~~^ ^m.mmmm.m^ ^mLmmmmLm^ ^mmtmmmomm mmmoooomm^"
"T.T.TT.T.T T..B.=.B.T T.B....T.. .......... ....mm..T^ ^mmmm?mmm^ ^mmmmmmomm mmmmmmmmm^"
"T..B..B..T T....=...T T...BT.... ...,I..... .,..mm.,T^ ^mmmmmmmm^ ^mmmmmmo^^ ^mmmmmmmm^"
"TT..T..TTT TT.,....TT T.T....B.T T.......,T T.......T^ ^^mmmmmm^^ ^^mmmmm^^^ ^^mmmmmm^^"
"TT..TTTTTT TTTT..TTTT TTTTTTTTTT TTTT..TTTT ^^^^^^^^^^ ^^^^mm^^^^ ^^^^^^^^^^ ^^^^mm^^^^"
;; row 4
"TT..TTTTTT TTTT..TTTT TTTTTTTTTT TTTT..TTTT ^^^^^^^^^^ ^^^^mm^^^^ ^^^^^^^^^^ ^^^^mm^^^^"
"T...T..T.T T.T....T.T T........T T........T T..^^O^^^^ ^mmmmmmmm^ ^^^O^^^^^^ ^mmmmmmmm^"
"T.B....B.T T......B.T T..,..,..T T..BB..,.T T....,..^^ ^mm^^X^mm^ ^mmmmo^^^^ ^mmmmmmmm^"
"T..T.T.... ...T..T... ..B.==.B.. .......... .......^^^ ^mmmmmmmm^ ^mmmmommm^ ^oooooooo^"
"T......... .......... ..B.==.B.. .......... ........^^ ^mmtmmtmm^ ^mmmmommm^ ^mmmmmmmm^"
"T.T..B.T.T T.B....T.T T...==.G.T T.,..BB..T T..,...T^^ ^mmmmmmmmm mmmmooommm mmmmhhmmm^"
"T....T...T TTT.,..TTT TTBBBBBBTT T........T T.B.....TT ^mmmmmmmmm mmmmmommmm mmmhhhhmm^"
"TTTTTTTTTT TTTTTTTTTT TTTT==TTTT TTTTTTTTTT TTTT..TTTT ^^^^^^^^^^ ^^^^^^^^^^ ^^^^hh^^^^"
;; row 5
"TTTTTTTTTT TTTTTTTTTT TTTT==TTTT TTTTTTTTTT TTTT..TTTT TTTT^^^^^^ ^^^^^^^^^^ ^^^^hh^^^^"
"T.RRR....T T..RRRR..T TRRR==RRRT TRRRR.RRRT T.,......T Thhhhhhhh^ ^^^^^^^^^^ ^hhhhhhhh^"
"T.WDW..,.T T..WDWW..T TWDW==WDWT TWDWW.WDWT T....,..TT Thhhh\"hhh^ ^h^^wEw^h^ ^h======h^"
"T.,=...... ....=..... ..=====... ..=....=.. .......S.. hhhhhhhhhh hhhhh=hhhh hh=hhhh=h^"
"T..======= ========== ========== ========== =====..S.. hhh\"hhhhhh hhhhh=hhhh hh=hhhh=h^"
"T....,...T T...,..G.T T..,==.,.T T..,...G.T T....,.TTT T^hhhhhh^^ ^h\"hh=hhh^ ^h======h^"
"T.B......T T.,.....,T T.G.==...T T...,....T T.B.B.B..T T^h\"hhhh^^ ^hhhhhh\"h^ ^hhhhhhhh^"
"^^^^^^^^^^ TTTT..TTTT TTTT==TTTT TTTT..TTTT TTTTT^^^^^ TTTThhTTTT TTTThhTTTT TTTThhTTTT"
;; row 6
"^^^^^^^^^^ TTTT..TTTT TTTT==TTTT TTTT..TTTT TTTTT^^^^^ TTTThhTTTT TTTThhTTTT TTTThhTTTT"
"^^^O^^^^^T T........T T...==...T T...,....T T..T^^hhh^ Thhhhhhhh^ ^hhhhhhh^^ ^hhhhhhhh^"
"^^...^^TTT T..,...B.T T.G.==.,.T T..B.....T T..T^hhhhh hhhhhhhhhh hhhhhhh^^^ ^h^^O^^hh^"
"^,....TTTT T......... ....==.... .......... ...S.hh\"hh hhh\"hhhhhh hh\"hhhhh^^ ^hhS.Shhh^"
"^.....S... .......... ....==.... .......... ...S.hhhhh hhhhhhBhhh hhhhhhhh^^ ^hhhShhhh^"
"^..,..S... ....,..... ....==.... .....B...T T..TThhhhh hhBhhhhhhh hhhhhhhh^^ ^h\"hhhh\"h^"
"^^TTTTTTTT T..B....TT T.,.==...T T.,......T T.,.Thhhh^ ^hh\"hhhhh^ ^Thh..hhT^ ^hhhhhhhh^"
"^^^^^^^^^^ ^^^^^TTTTT TTTT==TTTT TTTTT^^^^^ ^^^^^^^^^^ ^^^^^^^^TT TTTT..TTTT TTTT^^^^^^"
;; row 7
"^^^^^^^^^^ ^^^^^TTTTT TTTT==TTTT TTTTT^^^^^ ^^^^^^^^^^ ^^^^^^^^TT TTTT..TTTT TTTT^^^^^^"
"^^:::::::: :::::::::: ::::==:::: :::::::::: :::^^X^^:: ::::::^::: ::::..:::: ::::::^^^^"
"^::::::::: :::Y:::::: ::::::::Y: :::::Y:::: :::::::::: :::Y::^::: :::::::::: :::::::~~~"
"^::::::::Y Y:::::::Y: ::Y::::::: :::::::::Y Y::::::::Y Y:::::s::: ::Y:::::Y: :::::~~~~~"
"^::::::::: :::::::::: :::::::::: ::Y::::::: :::Y:::::: ::::::s:Y: :::::::::: ::::~~~::~"
"^~~::::::: :::::::::: :::::::::: :::::::::: :::::::::: ::::::^::: :::::::::: :::::~~::~"
"~~~~~~:::: ::::~~~::: :::::::~~~ ~~~:::::~~ ~~~~::~~~~ ~~~~~~^::: ::::~~~~~~ ~~~~~~~~~~"
"~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~ ~~~~~~~~~~"))

;; What is in them: (room things...), where a room is its row and column.  (foes who n ...), (door x y to), where TO is a cottage or cave and the way
;; back is in there; (chest item), (loose item x y), (person topic x y), (look topic x y); (rule n), (song n).
(defparameter *island-things*
  '((00 (loose patch 5 4))
    (03 ) (06 (look vista 4 3) (song 9)) (07 (door 4 1 14) (foes mothling 2) (song 9))
    (11 (enter 5 2 5)) (14 (enter 5 1 6) (rule 5) (song 9)) (15 (enter 5 2 4) (foes mothling 1) (song 9)) (16 (loose patch 4 3) (foes mothling 1) (song 9)) (17 (foes mouse 3) (song 9))
    (20 (door 3 3 13)) (21 (foes thistle 1)) (22 (loose patch 3 5)) (24 (rule 2) (foes button 2) (song 9)) (25 (foes spool 2) (song 9)) (26 (look fountain 5 5) (song 9)) (27 (enter 5 2 3) (song 9))
    (30 (foes sock 2)) (31 (enter 5 2 1)) (32 (foes sock 1 bunny 2)) (33 (foes mothling 2)) (34 (foes spool 2)) (35 (rule 2) (chest patch) (song 9)) (36 (door 4 1 12) (foes button 2) (song 9)) (37 (foes mothling 2) (song 9))
    (40 (foes bunny 3)) (41 (foes bunny 2 mothling 1)) (42 (look sign-wood 7 5)) (43 (foes spool 1 bunny 1)) (44 (door 5 1 6)) (45 (door 5 2 11) (foes scissors 1) (song 9)) (46 (door 3 1 10) (foes mothling 2) (song 9)) (47 (foes button 2) (song 9))
    (50 (door 3 2 5) (song 2)) (51 (door 4 2 2) (look sign-yui 7 5) (song 2)) (52 (door 2 2 0) (door 7 2 1) (look sign-village 2 6) (song 2)) (53 (door 2 2 3) (door 7 2 4) (look sign-shop 7 5) (song 2))
    (54 (look sign-path 0 0) (foes bunny 2)) (55 (foes button 2 mothling 1)) (56 (enter 5 2 2)) (57 (person natsuki 4 3))
    (60 (door 3 1 8) (foes thistle 1)) (61 (foes bunny 2)) (62 (look sign-village 2 2)) (63 (foes bunny 2 thistle 1)) (64 (foes thistle 1)) (65 (foes spool 2 button 1)) (66 (foes sock 2)) (67 (door 4 2 9) (foes thistle 2))
    (70 (loose needle 3 3)) (71 (foes peg 2)) (72 (person pon 6 3)) (73 (foes peg 3)) (74 (door 5 1 7) (foes peg 2)) (75 (foes peg 2)) (76 (foes peg 2 spool 1)) (77 (loose fifty 8 4) (foes peg 1))))

;;; ---- the six houses -------------------------------------------------------------------------------------------------------------------------------------------------
;;; (house (column row) ways rule flags rows . things): WAYS is a letter for north, east, south and west: # none, . open, d locked, s a shutter, X
;;; cracked, B the largest door, E the way out.  The rows are the inside, 8 by 6; the walls come by themselves.

(defparameter *houses*
  '(;; 1, the laundry basket: the Panties of Power
    (1 (1 3) "..E#" 0 0 ("w......w" "........" "..,..,.." "..,..,.." "........" "w......w") (foes bunny 2))
    (1 (2 3) "###." 1 0 ("b......b" "........" "...?...." "........" "........" "b......b") (chest key) (foes bunny 2 sock 1))
    (1 (1 2) "d..." 0 0 ("b.w..w.b" "........" "...,,..." "...,,..." "........" "b.w..w.b") (foes sock 2))
    (1 (0 2) "#.##" 1 0 ("w..bb..w" "........" "..o..o.." "..o..o.." "....?..." "w......w") (chest fifty) (foes button 3))
    (1 (2 2) ".##." 0 0 ("bb....bb" "b..oo..b" "........" "...oo..." "b......b" "bb....bb") (foes hanger 2 bunny 1))
    (1 (2 1) "#s.#" 1 0 ("........" ".w....w." "...,,..." "...,,..." ".w....w." "........") (foes button 2 sock 2))
    (1 (3 1) "###." 0 0 ("bbbbbbbb" "b..,,..b" "...C...." "...,,..." "b......b" "bbbbbbbb") (chest power))
    (1 (1 1) "B#d." 0 0 ("w......w" ".,....,." "S......." "S......." ".,....,." "w......w") (foes hanger 2))
    (1 (0 1) "#.##" 0 0 ("w....S.." ".C...S.." ".....S.." ".....S.." ".....S.." "w....S..") (chest big-key) (foes thistle 1))
    (1 (1 0) "##s#" 6 0 ("........" "........" "........" "........" "........" "........"))
    ;; 2, the shoe cupboard: the Boots of Bounding
    (2 (1 3) ".#E#" 0 0 ("w......w" ".,....,." "........" "........" ".,....,." "w......w") (foes mouse 2))
    (2 (1 2) "d..." 0 0 ("w..,,..w" "........" "S......S" "S......S" "........" "w......w") (foes button 3))
    (2 (2 2) ".##." 1 0 ("........" ".o....o." ".o....o." ".o.?..o." ".o....o." "........") (chest key) (foes hanger 3))
    (2 (0 2) "#.##" 0 0 ("bSSSSSSb" "S......S" "S..C...." "S......." "S......S" "bSSSSSSb") (chest fifty) (foes sock 2))
    (2 (1 1) "##ds" 3 0 ("w......w" "........" "...P...." "........" "........" "w......w") (foes mouse 1))
    (2 (0 1) "#.##" 0 0 ("ww.ww.ww" "w......w" "..,C,..." "..,,,..." "w......w" "ww.ww.ww") (chest boots))
    (2 (2 1) "B..#" 0 0 ("........" "oooooooo" "........" "........" "........" "........") (foes mouse 2))
    (2 (3 1) "###." 0 0 ("w.o....w" "..o...C." "..o....." "..o....." "..o....." "w.o....w") (chest big-key) (foes spool 1))
    (2 (2 0) "##s#" 6 0 ("........" "........" "........" "........" "........" "........"))
    ;; 3, the mirrors: the Miniskirt of Magic
    (3 (0 3) "..E#" 0 0 ("w......w" "........" "..,..,.." "..,..,.." "........" "w......w") (foes shard 1))
    (3 (1 3) "#d#." 1 0 ("w......w" "........" ".oo..oo." ".oo..oo." "........" "w......w") (foes sheet 2 mouse 1))
    (3 (0 2) "##.#" 0 0 ("w.o.C.ow" "..ooooo." "........" ".w....w." "........" "w......w") (chest key) (foes shard 2))
    (3 (2 3) ".##d" 0 0 ("wxx..xxw" "x......x" "........" "........" "x......x" "wxxxxxxw") (foes sheet 2))
    (3 (2 2) "s..." 2 0 ("w......w" ".L....L." "........" "........" ".L....L." "w......w") (foes shard 1))
    (3 (3 2) "###." 1 0 ("ww.ww.ww" "w......w" "....?..." "........" "w......w" "ww.ww.ww") (chest miniskirt) (foes mannequin 2 shard 1))
    (3 (1 2) "#.##" 2 1 ("w......w" "..L..L.." "...?...." "........" "..L..L.." "w......w") (chest big-key) (foes sheet 2))
    (3 (2 1) "B.s#" 1 0 ("w......w" "o.oooo.o" "..o..o.." "..o..o.." "........" "w......w") (foes shard 2 hanger 1))
    (3 (3 1) "###." 0 0 ("w......w" ".xxxxxx." ".x.C..x." "......x." ".xxxxxx." "w......w") (chest fifty) (foes sheet 1))
    (3 (2 0) "##s#" 6 0 ("........" "........" "........" "........" "........" "........"))
    ;; 4, the sewing box: the Ribbon of Reach
    (4 (1 3) ".#E." 0 0 ("w......w" ".,....,." "........" "........" ".,....,." "w......w") (foes spool 2))
    (4 (0 3) "#.##" 1 1 ("w......w" "..L..L.." "........" "...?...." "..L..L.." "w......w") (chest key) (foes scissors 2 knight 1))
    (4 (1 2) "d..#" 0 0 ("w......w" ".xx..xx." "........" "........" ".xx..xx." "w......w") (foes scissors 2))
    (4 (2 2) "#X#." 0 0 ("bb....bb" "b......b" "...ww..." "...ww..." "b......b" "bb....bb") (foes spool 2 mouse 1))
    (4 (3 2) "###X" 0 0 ("wwwwwwww" "w......w" "...,C..." "...,,..." "w......w" "wwwwwwww") (chest patch))
    (4 (1 1) "#.d." 0 0 ("w...oo.w" "I...oo.I" "....oo.." "....oo.." "....oo.I" "w....oow") (foes hanger 2))
    (4 (0 1) "#.##" 1 0 ("ww.ww.ww" "w......w" "...?...." "........" "w......w" "ww.ww.ww") (chest ribbon) (foes knight 2 scissors 1))
    (4 (2 1) "B.#." 0 0 ("w......w" ".oooooo." ".o....o." "..,..,.." "........" "w......w") (foes knight 1 spool 1))
    (4 (3 1) "###." 0 0 ("w.ooooow" "I.ooo..I" "..ooo.C." "..ooooo." "..ooooo." "w.ooooow") (chest big-key) (foes hanger 2))
    (4 (2 0) "##s#" 6 0 ("........" "........" "........" "........" "........" "........"))
    ;; 5, the bath house: the Swimsuit of the Sea
    (5 (1 3) "..E#" 0 0 ("w......w" ".~~..~~." ".~~..~~." "........" "........" "w......w") (foes bubble 2))
    (5 (2 3) "###." 4 0 ("w......w" ".SS.?SS." ".SkS.S.." "..S....." "........" "w......w") (chest key) (foes bubble 2 peg 1))
    (5 (1 2) ".#.d" 0 0 ("~~~~~~~~" "~~~~~~~~" "........" "........" "........" "w......w") (foes bubble 3))
    (5 (0 2) ".d##" 0 0 ("w....~~w" ".I...~~." "w....~~." ".....~~." ".....~~." "w....~~w") (foes spool 1))
    (5 (0 1) "##.#" 1 0 ("ww.ww.ww" "w......w" "...?...." "........" "w......w" "ww....ww") (chest swimsuit) (foes mannequin 2 bubble 2))
    (5 (1 1) "B..#" 0 0 ("w......w" "........" "........" "........" "~~~~~~~~" "~~~~~~~~") (foes sheet 2 knight 1))
    (5 (2 1) "###." 0 0 ("w.~~~~~~" "..~~~~~~" "..~~~C~~" "..~~~~~~" "..~~~~~~" "w.~~~~~~") (chest big-key) (foes bubble 3))
    (5 (1 0) "##s#" 6 0 ("........" "........" "........" "........" "........" "........"))
    ;; 6, the clock on Mount Nod: everything
    (6 (0 3) "#.E#" 0 0 ("w......w" "........" "..,..,.." "..,..,.." "........" "w......w") (foes gear 1))
    (6 (1 3) "#d#." 1 0 ("w......w" ".x.xx.x." "........" "...?...." ".x.xx.x." "w......w") (chest key) (foes gear 2 knight 1))
    (6 (2 3) ".##d" 0 0 ("w......w" "SSSSSSSS" "........" "........" "........" "w......w") (foes scissors 2 mannequin 1))
    (6 (2 2) "##.s" 2 1 ("wL....Lw" "........" "..o..o.." "..o..o.." "........" "wL....Lw") (foes sheet 2 shard 1))
    (6 (1 2) "d.##" 1 0 ("w....oow" "I...oo?." "....oo.." "....oo.." "I...oo.I" "w...oo.w") (chest key) (foes gear 2 hanger 1))
    (6 (1 1) "#.d#" 0 0 ("w.~~~~~~" "..~~~~~~" "..~~~~.." "..~~~~.." "..~~~~~~" "w.~~~~~~") (foes bubble 3))
    (6 (2 1) "B.#." 0 0 ("w......w" "........" ".SSSSSS." "..,..,.." "........" "w......w") (foes gear 1 knight 2))
    (6 (3 1) "###." 0 0 ("w.o....w" "..o.SS.." "..o.SCS." "..o.SSS." "..o....." "w.o....w") (chest big-key) (foes mannequin 2))
    (6 (2 0) "##s#" 6 0 ("........" "........" "........" "........" "........" "........"))))

;;; ---- cottages and caves -------------------------------------------------------------------------------------------------------------------------------------------------

(defparameter *insides*                         ; whole rooms, from 160 on
  '(("#=W====W=#" "#h.....um#" "#b......p#" "#..rr....#" "#..rr..t.#" "#p.......#" "#........#" "####EE####" (person mika 6 3) (look mirror 8 1)) ; 0
    ("#====W===#" "#mu....um#" "#........#" "#.nnnn...#" "#....rr..#" "#p...rr.p#" "#........#" "####EE####" (person aya 4 2) (look mirror 1 1) (look mirror 8 1) (look till 2 3) (look till 3 3) (look till 4 3) (look till 5 3)) ; 1
    ("#========#" "#uuu..uuu#" "#........#" "#uuu.....#" "#.....t..#" "#uuu.....#" "#........#" "####EE####" (person yui 6 3)) ; 2
    ("#==W==W==#" "#u......u#" "#........#" "#.gnng...#" "#........#" "#...rr...#" "#p......p#" "####EE####" (person shopkeeper 4 2) (look ware-bobbins 2 3) (look ware-plenty 5 3) (look till 3 3) (look till 4 3)) ; 3
    ("#==W==W==#" "#ffu...pp#" "#........#" "#........#" "#.t...t..#" "#........#" "#p......p#" "####EE####" (person ren 4 2)) ; 4
    ("#===W====#" "#u..h.h.u#" "#...b.b..#" "#........#" "#..rr....#" "#..rr..t.#" "#p.......#" "####EE####" (person kenji 5 4)) ; 5
    ("%%%%%%%%%%" "%:::::::%%" "%::::::::%" "%::::::::%" "%%:::::::%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (person pon 4 3)) ; 6 Old Pon's burrow, and then caves
    ("%%%%%%%%%%" "%%%%%%%%%%" "%%::::::%%" "%:::C::::%" "%::::::::%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (chest patch)) ; 7
    ("%%%%%%%%%%" "%%:::::%%%" "%::::C:::%" "%SSSSSSSS%" "%::::::::%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (chest bravery) (foes sock 2)) ; 8
    ("%%%%%%%%%%" "%::::::::%" "%:::C::::%" "%%::::::%%" "%::::::::%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (chest patch) (foes bunny 2)) ; 9
    ("%%%%%%%%%%" "%::::C:::%" "%oooooooo%" "%::::::::%" "%oooooooo%" "%::::::::%" "%%%::::%%%" "%%%%ee%%%%" (chest nightgown) (foes hanger 2)) ; 10
    ("%%%%%%%%%%" "%%::C:::%%" "%::::::::%" "%::::::::%" "%%::::::%%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (chest beret)) ; 11
    ("%%%%%%%%%%" "%:::?::::%" "%::::::::%" "%::::::::%" "%::::::::%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (chest patch) (rule 1) (foes mannequin 2 sock 1)) ; 12
    ("%%%%%%%%%%" "%%~~C~~%%%" "%~~~~~~~~%" "%~~~~~~~~%" "%~~~~~~~~%" "%%::::::%%" "%%%::::%%%" "%%%%ee%%%%" (chest blessing)) ; 13
    ("%%%%%%%%%%" "%::C:::::%" "%::::::::%" "%ooo::ooo%" "%::::::::%" "%::::::::%" "%%%::::%%%" "%%%%ee%%%%" (chest silence) (foes sheet 2)))) ; 14

;;; ---- putting them together ----------------------------------------------------------------------------------------------------------------------------------------------------

(defun entry (room) (or (aref *rooms* room) (error "There is no room ~D" room)))
(defun letter-at (room x y) (char (nth y (fifth (entry room))) x))
(defparameter *does* (make-array 192 :initial-element nil)) ; what the cells of a room do, once somebody has asked
(defun does-at (room x y)
  (aref (or (aref *does* room)
            (setf (aref *does* room) (coerce (loop for row in (fifth (entry room)) append (map 'list (lambda (ch) (cell-does (first (entry room)) ch)) row)) 'vector)))
        (+ x (* 10 y))))
(defun house-room (house column row) (+ 64 (* 32 (floor (1- house) 2)) (* 4 (mod (1- house) 2)) column (* 8 row)))
(defun house-door (house) (loop for (h (c r) ways) in *houses* when (and (= h house) (char= (char ways 2) #\E)) return (house-room h c r)))
(defun option (name things default) (let ((o (assoc name things :test #'same))) (if o (second o) default)))

(dotimes (r 8)
  (dotimes (c 8)
    (let ((rows (loop for y below 8 collect (let ((line (nth (+ y (* 8 r)) *island*))) (unless (= (length line) 87) (error "The line ~S has ~D letters" line (length line))) (subseq line (* 11 c) (+ 10 (* 11 c))))))
          (things (cdr (assoc (+ c (* 10 r)) *island-things*))))
      (setf (aref *rooms* (+ c (* 8 r))) (list 0 (option 'rule things 0) (option 'song things 1) 0 rows things)))))
(loop for (h (c r) ways rule flags inside . things) in *houses*
      do (let* ((n (char ways 0)) (e (char ways 1)) (s (char ways 2)) (w (char ways 3)))
           (unless (and (= (length inside) 6) (every (lambda (l) (= (length l) 8)) inside)) (error "House ~D, room ~D ~D isn't 8 by 6" h c r))
           (flet ((way (letter wall) (if (char= letter #\#) wall letter)))
             (setf (aref *rooms* (house-room h c r))
                   (list h rule (if (= rule 6) 6 (if (= h 6) 7 (if (oddp h) 3 4))) (+ 2 flags)
                         (append (list (format nil "#===~A~A===#" (way n #\=) (way n #\=)))
                                 (loop for l in inside for y from 0 collect (format nil "~A~A~A" (if (member y '(2 3)) (way w #\#) #\#) l (if (member y '(2 3)) (way e #\#) #\#)))
                                 (list (format nil "####~A~A####" (way s #\#) (way s #\#))))
                         (append things (when (char= s #\E) (list (list 'leave h)))))))))
(loop for inside in *insides* for i from 0
      do (let ((things (nthcdr 8 inside)))
           (dolist (l (subseq inside 0 8)) (unless (= (length l) 10) (error "Inside ~D: ~S" i l)))
           (setf (aref *rooms* (+ 160 i)) (list 7 (option 'rule things 0) (if (< i 6) 2 5) 0 (subseq inside 0 8) (append things (list (list 'out i)))))))

;; THINGS as bytes: a kind, x and 16 times y, and a number.  Kinds: 1 a creature, 2 a person, 3 to look at, 4 a chest, 5 it lies there, 6 a way
(defun way-back (kind n)
  "The room of the island from which a way leads to cottage or house N."
  (loop for room below 64 do (dolist (th (sixth (entry room))) (when (and (same (first th) kind) (= (fourth th) n)) (return-from way-back room))) finally (error "Nothing leads to ~S ~D" kind n)))
(defparameter *entrances* (loop for h from 1 to 6 collect (way-back 'enter h)))
(defparameter *room-things*
  (coerce (progn
    (setq *seed* 77)
    (loop for room below 192 for e = (aref *rooms* room)
          collect
          (when e
            (let ((all nil) (taken nil) (set (first e)))
              (flet ((add (kind x y n) (push (list kind (+ x (* 16 y)) n) all) (push (cons x y) taken))
                     (find-letter (letters) (dotimes (y 8 (error "Room ~D has none of ~S" room letters)) (dotimes (x 10) (when (find (letter-at room x y) letters) (return-from find-letter (values x y)))))))
                (dolist (th (sixth e))
                  (case (position (first th) '(person look chest loose door enter out leave foes rule song) :test #'same)
                    (0 (add 2 (third th) (fourth th) (topic (second th))))
                    (1 (unless (and (= (third th) 0) (= (fourth th) 0)) (unless (= (does-at room (third th) (fourth th)) 12) (error "There is nothing to look at in room ~D: ~S" room th)) (add 3 (third th) (fourth th) (topic (second th)))))
                    (2 (multiple-value-bind (x y) (find-letter "C?") (add 4 x y (item (second th)))))
                    (3 (add 5 (third th) (fourth th) (item (second th))))
                    (4 (add 6 (second th) (third th) (+ 160 (fourth th))))
                    (5 (add 6 (second th) (third th) (house-door (fourth th))))
                    (6 (multiple-value-bind (x y) (find-letter "Ee") (add 6 x y (way-back 'door (second th)))))
                    (7 (multiple-value-bind (x y) (find-letter "E") (add 6 x y (way-back 'enter (second th)))))
                    (8 (loop for (who n) on (cdr th) by #'cddr
                             do (loop repeat n
                                      do (loop repeat 3000 for x = (+ 2 (chance 6)) for y = (+ 2 (chance 4))
                                               do (when (and (= (does-at room x y) 0) (not (assoc-if (lambda (q) (= q x)) (remove y taken :key #'cdr :test-not #'=)))) (add 1 x y (creature who)) (return))
                                               finally (error "There is no room for a ~S in ~D" who room)))))
                    (t nil))))
              (when (> (length all) 9) (error "Room ~D has ~D things" room (length all)))
              ;; people have the colors of creatures
              (when (and (find 2 all :key #'car) (find 1 all :key #'car)) (error "Room ~D has people and creatures" room))
              (list* set (nreverse all)))))) 'vector))
(defun room-record (room)
  (let ((e (aref *rooms* room)))
    (if (null e) (loop repeat *room-bytes* collect 0)
        (let ((bytes (append (loop for row in (fifth e) append (map 'list (lambda (ch) (cell (first e) ch)) row)) (list (first e) (second e) (third e) (fourth e)) (flat (cdr (aref *room-things* room))))))
          (append bytes (loop repeat (- *room-bytes* (length bytes)) collect 0))))))
(asset 'rooms-low (loop for r below 96 append (room-record r)))
(asset 'rooms-high (loop for r from 96 below 192 append (room-record r)))

;;; ---- edges: what one can walk or swim over must go on in the next room -----------------------------------------------------------------------------------------------------

(defparameter *misfits* 0)
(defun misfit (&rest what) (incf *misfits*) (format t "~&~?~%" (car what) (cdr what)))
(defun open-p (does) (not (member does '(1 6 7 8 9 10 11 12 14))))
(loop for r below 160
      do (when (aref *rooms* r)
           (when (< (mod r 8) 7)
             (let ((o (aref *rooms* (1+ r))))
               (dotimes (y 8) (unless (eq (or (open-p (does-at r 9 y)) (and (>= r 64) (= (does-at r 9 y) 8))) (and o (or (open-p (does-at (1+ r) 0 y)) (and (>= r 64) (= (does-at (1+ r) 0 y) 8))))) (misfit "Rooms ~D and ~D don't fit in row ~D" r (1+ r) y)))))
           (when (and (< (+ r 8) 160) (/= (floor r 8) 7))
             (dotimes (x 10) (unless (or (= (does-at r x 7) 2) (eq (open-p (does-at r x 7)) (and (aref *rooms* (+ r 8)) (open-p (does-at (+ r 8) x 0))))) (misfit "Rooms ~D and ~D don't fit in column ~D" r (+ r 8) x))))))

;; behind every door of a house there must be a floor to step on
(loop for r from 64 below 160
      do (when (aref *rooms* r)
           (flet ((look (x y in-x in-y) (when (and (or (open-p (does-at r x y)) (member (does-at r x y) '(4 8 16))) (member (does-at r in-x in-y) '(3 13))) (misfit "Room ~D has no floor behind the door at ~D, ~D" r x y))))
             (dotimes (y 8) (look 0 y 1 y) (look 9 y 8 y)) (dotimes (x 10) (look x 0 x 1) (look x 7 x 6)))))

(when (> *misfits* 0) (error "~D edges don't fit" *misfits*))

;;; ---- somebody plays it: from the beach, with what she finds, as far as she gets -------------------------------------------------------------------------------------------------

(defparameter *have* nil) (defparameter *solved* nil) (defparameter *way* nil)
(defun has (name) (member (item name) *have*))
(defun walk-all ()
  "A table of all the cells one can get to now."
  (let ((seen (make-hash-table)) (stack nil))
    (labels ((key (r x y) (+ (* 100 r) (* 10 y) x))
             (person-p (r x y) (find-if (lambda (th) (and (= (first th) 2) (= (second th) (+ x (* 16 y))))) (cdr (aref *room-things* r))))
             (ok (r x y) (and (<= 0 x 9) (<= 0 y 7) (not (person-p r x y))
                              (let ((w (does-at r x y)))
                                (or (member w '(0 2 13 17)) (and (= w 18) (not (member r *solved*))) (and (= w 5) (has 'swimsuit)) (and (= w 6) (or (has 'needle) (has 'golden))) (and (= w 7) (has 'power))
                                    (and (= w 8) (has 'bobbins)) (and (member w '(4 16)) (member (list r w) *solved* :test #'equal)) (and (= w 15) (member r *solved*)) (and (= w 14) (member r *solved*))))))
             (visit (r x y) (unless (gethash (key r x y) seen) (setf (gethash (key r x y) seen) t) (push (list r x y) stack))))
      (visit 58 4 3)                            ; the third screen of the last row
      (loop while stack
            do (destructuring-bind (r x y) (pop stack)
                 (when (or (= (does-at r x y) 2) (and (= (does-at r x y) 8) (< r 64)))
                   (dolist (th (cdr (aref *room-things* r)))
                     (when (and (= (first th) 6) (or (= (second th) (+ x (* 16 y))) (= y 7)))
                       (let* ((to (third th)) (back (find-if (lambda (q) (and (= (first q) 6) (= (third q) r))) (cdr (aref *room-things* to)))))
                         (unless back (error "There is no way back from room ~D to ~D" to r))
                         (multiple-value-bind (by bx) (floor (second back) 16) (visit to bx (if (= by 7) 6 (1+ by))))))))
                 (loop for (dx dy dr) in '((1 0 1) (-1 0 -1) (0 1 8) (0 -1 -8))
                       do (let ((a (+ x dx)) (c (+ y dy)))
                            (if (and (<= 0 a 9) (<= 0 c 7))
                                (progn
                                  (when (ok r a c) (visit r a c))
                                  (when (and (has 'boots) (not (ok r a c)) (member (does-at r a c) '(3 5)) (ok r (+ a dx) (+ c dy))) (visit r (+ a dx) (+ c dy)))
                                  (when (has 'ribbon)
                                    (loop for k from 1 to 6 for px = (+ x (* k dx)) for py = (+ y (* k dy)) while (and (<= 0 px 9) (<= 0 py 7))
                                          do (let ((w (does-at r px py)))
                                               (when (= w 11) (when (ok r (- px dx) (- py dy)) (visit r (- px dx) (- py dy))) (return))
                                               (unless (member w '(0 2 3 5 13 17 18)) (return))))))
                                (let ((n (+ r dr)) (a (mod a 10)) (c (mod c 8)))
                                  (when (and (< r 160) (<= 0 n 159) (or (= dy 0) (/= (floor (min r n) 8) 7)) (or (= dx 0) (= (floor n 8) (floor r 8))) (aref *rooms* n) (or (ok n a c) (= (does-at n a c) 15))) (visit n a c)))))))))
    seen))
(defun play-through ()
  (setq *have* nil *solved* nil *way* nil)
  (let ((taken nil) (keys (make-array 7 :initial-element 0)) (bells 0) (big nil) (trade 0))
    (loop
      (let ((seen (walk-all)) (news nil))
        (labels ((at (r x y) (gethash (+ (* 100 r) (* 10 y) x) seen))
                 (beside (r x y) (or (and (< x 9) (at r (1+ x) y)) (and (> x 0) (at r (1- x) y)) (and (< y 7) (at r x (1+ y))) (and (> y 0) (at r x (1- y)))))
                 (inside (r) (loop for x from 1 to 8 thereis (loop for y from 1 to 6 thereis (at r x y))))
                 (get-item (i r) (setq news t) (push (list r (nth i *item-keys*)) *way*)
                   (cond ((= i (item 'key)) (incf (aref keys (first (entry r))))) ((= i (item 'big-key)) (push (first (entry r)) big)) (t (push i *have*)))))
          (dotimes (r 192)
            (when (aref *rooms* r)
              (let ((rule (second (entry r))) (set (first (entry r))))
                (unless (or (member r *solved*) (= rule 0) (not (or (inside r) (= rule 5))))
                  (when (case rule
                          ((1 6) (has 'needle))
                          (2 (and (has 'miniskirt) (loop for x below 10 always (loop for y below 8 always (or (/= (does-at r x y) 10) (beside r x y))))))
                          (3 (loop for x below 10 thereis (loop for y below 8 thereis (and (= (does-at r x y) 14) (beside r x y)))))
                          (4 (loop for x below 10 thereis (loop for y below 8 thereis (and (= (does-at r x y) 17) (at r x y)))))
                          (5 (>= bells 5)))
                    (setq news t) (push r *solved*)
                    (when (= rule 6) (incf bells) (push (list r 'bell bells) *way*))))
                (dolist (th (cdr (aref *room-things* r)))
                  (multiple-value-bind (y x) (floor (second th) 16)
                    (case (first th)
                      ((4 5) (when (and (not (member (list r (first th)) taken :test #'equal)) (if (= (first th) 4) (beside r x y) (at r x y)) (or (= (first th) 5) (= (does-at r x y) 9) (member r *solved*)))
                               (push (list r (first th)) taken) (get-item (third th) r)))
                      ((2 3) (when (or (beside r x y) (and (< y 6) (at r x (+ y 2))))
                               (dolist (e (cddr (nth (third th) *topics*)))
                                 (let ((c (first e)) (gift (second (assoc 'give (cdr e) :test #'same))) (next (second (assoc 'trade (cdr e) :test #'same))))
                                   (when (and gift (not (has gift)) (or (not (consp c)) (case (position (first c) '(stage trade have lack) :test #'same) (0 (>= bells (second c))) (1 (= trade (second c))) (2 (has (second c))) (t t))))
                                     (when next (setq trade next)) (get-item (item gift) r))))))
                      (t nil))))
                (when (<= 1 set 6)
                  (dotimes (x 10)
                    (dotimes (y 8)
                      (let ((w (does-at r x y)))
                        (when (and (member w '(4 16)) (not (member (list r w) *solved* :test #'equal)) (beside r x y) (if (= w 4) (> (aref keys set) 0) (member set big)))
                          (when (= w 4) (decf (aref keys set)))
                          (setq news t)
                          (push (list r w) *solved*)
                          (push (list (cond ((= y 0) (- r 8)) ((= y 7) (+ r 8)) ((= x 0) (1- r)) (t (1+ r))) w) *solved*))))))))))
        (unless news (return))))
    (setq *way* (reverse *way*))
    (let ((missing (loop for i in *item-keys* for n from 0 unless (or (member n *have*) (member i '(key big-key bell coins refill))) collect i)))
      (format t "~&She finds: ~{~A~^ ~}~%" (mapcar (lambda (w) (format nil "~D:~{~A~^-~}" (car w) (cdr w))) *way*))
      (when (or missing (< bells 6)) (error "She ends with ~D bells and without ~S" bells missing))
      (loop for r below 192 do (dolist (th (cdr (aref *room-things* r))) (when (member (first th) '(4 5)) (unless (member (list r (first th)) taken :test #'equal) (error "Nobody gets what is in room ~D" r)))))
      (format t "~&~D heart patches~%" (count (item 'patch) *have*)))))
(play-through)

(defdata entrances u8 *entrances*)               ; the rooms of the island with the ways into the six houses
(defdata house-rooms u8 (loop for h from 1 to 6 collect (house-door h)))
