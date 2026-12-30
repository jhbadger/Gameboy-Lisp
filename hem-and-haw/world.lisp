;;;; world.lisp -- all the maps, as letters, and somebody who walks through them while the game is built.
;;;;
;;;; A place is (name set song title rows . more).  In MORE, :MARKS gives a letter a name and perhaps a cell, :DOORS gives one a cell and where it
;;;; leads, :BUILD puts up houses, :LOOT says what is in the capsules, from the top left on, :PLATES which plates open which gate, and
;;;; :CHANGES what becomes of a cell once something has happened.

(in-package :gb-user)

(defparameter *letters-everywhere* '((#\. floor) (#\_ pit) (#\~ deep) (#\= tape) (#\$ capsule) (#\P post) (#\Space void)))
(defparameter *letters-of*
  '((rooms (#\c tiles) (#\W papered) (#\w pane) (#\q painting) (#\k books) (#\e goods) (#\C clothes) (#\K counter) (#\T till) (#\t table) (#\a seat) (#\s stove) (#\f fridge) (#\b bed-1) (#\B bed-2) (#\p plant) (#\m mirror) (#\v washer) (#\g arcade))
    (town (#\# brick) (#\y tree) (#\f petals) (#\u bush) (#\s sakura) (#\r road) (#\x crossing) (#\F fence) (#\i sign) (#\h bench) (#\l lamp) (#\j lantern) (#\G gacha) (#\, grass))
    (campus (#\# tree) (#\f flowers) (#\s sakura) (#\, petals) (#\: path) (#\w water) (#\W shore) (#\F fence) (#\i sign) (#\h bench) (#\l lamp) (#\H hall-wall) (#\I hall-window) (#\R hall-roof) (#\O hall-clock) (#\N notice) (#\Y bicycle) (#\u bush))
    (store (#\# plank-wall) (#\c crate) (#\r rack) (#\s shelf) (#\h heap) (#\n hole))
    (lab (#\# lab-wall) (#\B board) (#\b lab-bench) (#\k locker) (#\d desk) (#\v vent) (#\n hole) (#\M machine) (#\p plant))
    (river (#\# tree) (#\f flowers) (#\s sakura) (#\, petals) (#\: path) (#\w water) (#\W shore) (#\D dock) (#\S stone) (#\R reeds) (#\b boat) (#\F fence) (#\i sign) (#\h bench) (#\l lamp) (#\u bush))
    (socks (#\# lint-wall) (#\h sock-house) (#\H sock-house-2) (#\p pegs) (#\l line-post) (#\, bubbles) (#\b button-floor) (#\x hot) (#\n hole) (#\v washer))
    (palace (#\# palace-wall) (#\w palace-window) (#\c carpet) (#\p pillar) (#\d dummy) (#\r rope) (#\C curtain) (#\g gown) (#\m looking-glass) (#\n hole))))

(defparameter *world*
  '((flat rooms home "SAKURA HEIGHTS"
     ("WfsWwqWWmWWk"
      "......b...b."
      "......B...B."
      ".ta........."
      ".aa..1.2...p"
      "p..........."
      "     D      ")
     :marks ((#\1 middle) (#\2 right) (#\f fridge fridge) (#\m mirror mirror) (#\k books books)) :doors ((#\D mat (town heights))))
    (town town street "LANTERN ROW"
     ("############################################"
      "############################################"
      "############################################"
      "##########E#################################"
      "#..l....1...l...3l....4.l.......5.l......l.#"
      "#..........................................#"
      "#....j.......j......j......j......j......j.#"
      "A!rrrrrrrrxrrrrrrrrrrxrrrrrrrrrrrxrrrrrrrr##"
      "A?rrrr2rrrxrrrrrrrrrrxrr7rrrrrrrrxrrrr8rrr##"
      "#....j.......j......j......j....i..........#"
      "#................................s.......s.#"
      "###############################....h..h....#"
      "###############################...f..6..f..#"
      "###############################....h..h....#"
      "#..l....l......l......9l.....l...s.......s.#"
      "#..........................................#"
      "###################%&#######################"
      "###################BB#######################")
     :marks ((#\1 row-1) (#\2 road-1) (#\3 row-3) (#\4 row-4) (#\5 row-5) (#\6 plaza) (#\7 road-7) (#\8 road-8) (#\9 row-9) (#\! west-1 gate) (#\? west-2 gate) (#\% south-1 gate) (#\& south-2 gate) (#\i sign sign))
     :doors ((#\A exit (campus east)) (#\B exit (river north)) (#\E exit (alley out))
             (#\a door (flat out)) (#\b door (pharmacy out)) (#\c door (diner out)) (#\d shut (palace-1 out)) (#\e door (laundry out)) (#\f door (thrift out)) (#\g door (cafe out)) (#\h door (mart out)) (#\k door (arcade out)))
     :names ((#\A west) (#\B south) (#\E alley) (#\a heights) (#\b pharmacy) (#\c diner) (#\d boutique) (#\e laundry) (#\f thrift) (#\g cafe) (#\h mart) (#\k arcade))
     :build ((2 1 7 red nil #\a) (12 1 5 plum sign-leaf #\b) (18 1 5 blue sign-food #\c) (25 1 9 plum sign-dress #\d) (36 1 5 blue sign-wash #\e)
             (2 11 6 plum sign-coat #\f) (9 11 6 red sign-bow #\g) (16 11 6 blue sign-sun #\h) (23 11 6 red sign-game #\k))
     :changes ((west-1 west-open gate-open) (west-2 west-open gate-open) (south-1 south-open gate-open) (south-2 south-open gate-open) (boutique palace-open door)))
    (alley town street "TANUKI ALLEY"
     ("#########" "##..G..##" "##.....##" "##...1.##" "##..2..##" "##u...y##" "##.....##" "####A####")
     :marks ((#\1 pon) (#\2 front) (#\G machine gacha)) :doors ((#\A exit (town alley))) :names ((#\A out)))
    (thrift rooms shop "GORO'S THRIFT SHOP"
     ("WCCWCCWEWm" ".1........" "KTK....e.e" ".........." "e.e.2..e.e" "p........." "    A     ")
     :marks ((#\1 keeper) (#\2 guest)) :doors ((#\A mat (town thrift)) (#\E doorway (store-1 in))) :names ((#\A out) (#\E back)))
    (diner rooms shop "HINODE DINER"
     ("WqWwWsssWW" "...1.2...." "KKKKKKKKK." ".a.a.a.a.." ".........." "ta..3..at." "    A     ")
     :marks ((#\1 keeper) (#\2 cook) (#\3 guest)) :doors ((#\A mat (town diner))) :names ((#\A out)))
    (cafe rooms shop "RIBBON MAID CAFE"
     ("WqWmWqWwWW" "...1....p." "KKKTKKK..." "......2..." "ta.at..at." "p........." "    A     ")
     :marks ((#\1 keeper) (#\2 guest)) :doors ((#\A mat (town cafe))) :names ((#\A out)))
    (pharmacy rooms shop "KUSURI-YA"
     ("kkkkkkkkkk" "...1......" "KKKTKKKKK." "........2." "p........." "    A     ")
     :marks ((#\1 keeper) (#\2 guest)) :doors ((#\A mat (town pharmacy))) :names ((#\A out)))
    (mart rooms shop "SUNNYMART"
     ("eeeWeeWeee" ".1........" "KTK..e.e.." ".....e.e.2" ".........." "    A     ")
     :marks ((#\1 keeper) (#\2 guest)) :doors ((#\A mat (town mart))) :names ((#\A out)))
    (arcade rooms shop "GALAXY ARCADE"
     ("WgggWgggWW" ".........." ".1.gg.gg.." ".........." "p.....2.p." "    A     ")
     :marks ((#\1 keeper) (#\2 guest)) :doors ((#\A mat (town arcade))) :names ((#\A out)))
    (laundry rooms shop "WASH-O-RAMA"
     ("WvvEvvvWWq" "........1." "...2......" ".aaa..v..v" "p........." "    A     ")
     :marks ((#\1 keeper) (#\2 front) (#\E dryer washer)) :doors ((#\A mat (town laundry))) :names ((#\A out)))
    ;; ---- one: Goro's storeroom
    (store-1 store cellar "THE STOREROOM"
     ("####################E##"
      "#s.$#r..r#s....#......#"
      "#...#....#.....#.c..c.#"
      "#...#....#..3..#......#"
      "#..._...._.....=..4...#"
      "#c..#.2..#.c...#......#"
      "##_###############.####"
      "#...#s..s#$....#...r..#"
      "#.1.=....=..h..#......#"
      "#...#.h..#.....#..$...#"
      "#...############......#"
      "##A####################")
     :marks ((#\1 start) (#\2 f1) (#\3 f2) (#\4 f3)) :doors ((#\A doorway (thrift back)) (#\E doorway (store-2 in))) :names ((#\A in) (#\E on))
     :loot (onigiri raincoat tea) :foes ((f1 brolly (brolly)) (f2 pigeon (pigeon brolly)) (f3 squire (squire))))
    (store-2 store cellar "THE STOREROOM"
     ("#####################E##"
      "#......#s....s#.....#!##"
      "#..o...#......#..c..c..#"
      "#......|..1...#........#"
      "#......#......_....2...#"
      "#......#../...#........#"
      "##..####.....####.######"
      "#......#######s........#"
      "#.h....#$....=......p..#"
      "#......#.....#..3......#"
      "#...r..#..r..#...q.....#"
      "#..4...#######.........#"
      "##A#####################")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 tea) (#\o p1 plate) (#\| g1 gate) (#\p p2 plate) (#\q p3 plate) (#\! g2 gate) (#\/ lever lever))
     :doors ((#\A doorway (store-1 on)) (#\E doorway (store-3 in))) :names ((#\A in) (#\E on))
     :loot (button-pin) :plates ((p1 nil g1 nil) (p2 p3 g2 store-gate)) :changes ((g1 store-lever gate-open) (lever store-lever lever-on))
     :foes ((f1 teaphant (teaphant brolly)) (f2 squire (squire squire)) (f3 hatbox (hatbox))))
    (store-3 store cellar "THE MOP CUPBOARD"
     ("#############" "#s.s.r.s.s.s#" "#...........#" "#.....1.....#" "#...........#" "#..c..2..c..#" "#.........3.#" "#h.........h#" "######A######")
     :marks ((#\1 boss) (#\2 front) (#\3 side)) :doors ((#\A doorway (store-2 on))) :names ((#\A in)))
    ;; ---- two: the university
    (campus campus campus "THE UNIVERSITY"
     ("##############################"
      "#,s..RRRRRRRRRRRRRRRRRR..s.,.#"
      "#....HIHHIHHIHOHIHHIHHI......#"
      "#.s..HIHHIHHIHEHIHHIHHI..s...#"
      "#......l.....:::.....l.......#"
      "#..N.........:1:.........Y...#"
      "#.....8......:::............##"
      "#.u..h....h..:::...h..h..u...#"
      "#............:::......2......#"
      "#.:::::::::::::::::::::::::::A"
      "#.:::::::::::::::::::::::::::A"
      "#....s...6.......3....s......#"
      "#.~~$$.~~~~~~.P...s.......4..#"
      "#.~~P..~~~~~~................#"
      "#.~~~~~~~~~~~.....h..h...7...#"
      "#....s....f........f....s....#"
      "##############################")
     :marks ((#\1 steps) (#\2 poet) (#\3 student-1) (#\4 student-2) (#\6 f1) (#\7 f2) (#\8 student-3) (#\N notice notice))
     :doors ((#\A exit (town west)) (#\E door (lab-1 in))) :names ((#\A east) (#\E hall)) :loot (melon gym-kit)
     :foes ((f1 stapler (stapler)) (f2 stapler (stapler stapler))))
    (lab-1 lab lab "CHEMISTRY"
     ("####BBB########BBB####E##"
      "#k.....#v.....#....k#...#"
      "#......#......#.b.b.#...#"
      "#...P..~~~~..P#.....=.5.#"
      "#......#......#.b.b.#...#"
      "#..d.d.#..1...#.....#.$.#"
      "#......#......_..3..#...#"
      "##.#####M.b..b#..o..#$..#"
      "#......########.....|...#"
      "#..2...#$.....#..4..#..$#"
      "#......_......#.....#...#"
      "##A######################")
     :marks ((#\1 f1) (#\2 start) (#\3 f2) (#\4 f3) (#\5 f4) (#\o p1 plate) (#\| g1 gate)) :doors ((#\A doorway (campus hall)) (#\E doorway (lab-2 in))) :names ((#\A in) (#\E on))
     :loot (bandage latte thimble melon) :plates ((p1 nil g1 nil)) :foes ((f1 book (book flask)) (f2 flask (flask flask)) (f4 chalk (chalk))))
    (lab-2 lab lab "MORE CHEMISTRY"
     ("#########E###########"
      "#k......#|#.....M..k#"
      "#..b.b..#.#.........#"
      "#..o....#.#......p..#"
      "#.......#.#.........#"
      "#....1..#.#..2......#"
      "#..b.b..#.#..b...b..#"
      "####_####=####_######"
      "#...................#"
      "#..d..d.......d..d..#"
      "#......4......3.....#"
      "#########A###########")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 tea) (#\o p1 plate) (#\p p2 plate) (#\| g1 gate)) :doors ((#\A doorway (lab-1 on)) (#\E doorway (lab-3 in))) :names ((#\A in) (#\E on))
     :plates ((p1 p2 g1 lab-gate)) :foes ((f1 chalk (chalk stapler)) (f2 book (book book)) (f3 flask (flask book))))
    (lab-3 lab lab "LECTURE THEATER"
     ("###BBBBBBB###" "#k.........k#" "#.....1.....#" "#...........#" "#..d..2..d..#" "#.........3.#" "#..d.....d..#" "######A######")
     :marks ((#\1 boss) (#\2 front) (#\3 side)) :doors ((#\A doorway (lab-2 on))) :names ((#\A in)))
    ;; ---- three: the river
    (river river river "THE RIVER"
     ("##################AA##################"
      "#,.s.......s......::......s.....,..s.#"
      "#.................::.................#"
      "#..h..h...1.......::....2....h..h....#"
      "#::::::::::::::::::::::::::::::::::::#"
      "#::::::::::::6:::::::::::::::7:::::::#"
      "#.....F.F.........F..F.......3.......#"
      "#WWWWWWDWWWWWWWWWWWDDWWWWWWWWWWWWWWWW#"
      "#wwwwwwDwwwwwwwwwwwDDwwwwwwwRRwwwwwww#"
      "#RwwwwwDwwwwbwwwwwwDDwwwwwwwwwwwwwbww#"
      "#RwwwwwDwwwwwwwwwDDDDDDwwwwwwwwwwwwww#"
      "#wwwwDDDDD_S_S_DDDDDPDD~~~~~DDDPwwwww#"
      "#wwwwDwwwwwwwwwwwwwwwwwwwwwwwDwwwwwww#"
      "#wwwwDwwwwwwwwwwwwwwwwwwwwwwwDwwwwwww#"
      "#ww.......wwwwwwwwwww............wwww#"
      "#ww..s.4.s..wwwwwwww..............www#"
      "#ww.........wwwwwwww..............www#"
      "#ww..h...$..wwwwwwww....8......5..www#"
      "#www........wwwwwwww..............www#"
      "#wwww.,....wwwwwwwww.$..........f.www#"
      "#wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww#"
      "######################################")
     :marks ((#\1 angler) (#\2 runner) (#\3 friend) (#\4 tailor) (#\5 f3) (#\6 f1) (#\7 f2) (#\8 porch))
     :doors ((#\A exit (town south)) (#\e door (boat-1 in))) :names ((#\A north) (#\e boathouse)) :build ((22 14 5 red sign-sun #\e))
     :loot (bell sweater) :foes ((f1 duck (duck duck)) (f2 frisbee (frisbee)) (f3 goose (goose))))
    (boat-1 store cellar "THE BOATHOUSE"
     ("###########E##########"
      "#s....s#.....#$......#"
      "#......#..c..#...2...#"
      "#..1...#.....#.......#"
      "#......n..../#..c....#"
      "#......#.....#.......#"
      "#..c...|..3..=.......#"
      "#......#.....#.......#"
      "###.####.....######n##"
      "#......#.....#......$#"
      "#..h...#..$..#.......#"
      "#4.....#.....#.......#"
      "###A##################")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 tea) (#\| g1 gate) (#\/ lever lever)) :doors ((#\A doorway (river boathouse)) (#\E doorway (boat-2 in))) :names ((#\A in) (#\E on))
     :loot (cake yukata bento) :changes ((g1 boat-lever gate-open) (lever boat-lever lever-on)) :foes ((f1 hose (hose duck)) (f2 goose (goose goose)) (f3 frisbee (frisbee hose frisbee))))
    (boat-2 river river "THE FLAGSHIP"
     ("wwwwwwwwwwwwwwwww" "wwwwRwwwwwwwwRwww" "wwwDDDDDDDDDDDwww" "wwwDDDDDDDDDDDwww" "wwwDDDDD1DDDDDwww" "wwwDDDDDDDDDDDwww" "wwwDDDDD2DDD3Dwww" "wwwwwwwwDwwwwwwww" "wwwwwwwwDwwwwwwww" "wwwwwwwwAwwwwwwww")
     :marks ((#\1 boss dock) (#\2 front dock) (#\3 side dock)) :doors ((#\A exit (boat-1 on))) :names ((#\A in)))
    ;; ---- four: the kingdom of odd socks
    (socks-1 socks socks "KINGDOM OF ODD SOCKS"
     ("##########################"
      "#..h..H..#........#.h..h.#"
      "#........#..l..l..#......#"
      "#..1.....#........#...2..#"
      "#...5....=........=......#"
      "#..H..h..#...3....#..H...#"
      "###..#####........########"
      "#........_..bbbb.._......#"
      "#.l...l..#..bbbb..#......E"
      "#........#..bbbb..#...4..#"
      "#..$.....#...7....#......#"
      "#....6...#...V....#..8...#"
      "##########################")
     :marks ((#\1 king) (#\2 queen) (#\3 crier) (#\4 guard) (#\5 page) (#\6 baker) (#\7 landing) (#\8 tea) (#\V dryer washer)) :doors ((#\E sock-gate (socks-2 in))) :names ((#\E east))
     :loot (clover))
    (socks-2 socks socks "THE LINT MINES"
     ("####################E#####"
      "#.......#......./#.......#"
      "#..1....n........#...2...#"
      "#.......#........#.......#"
      "#.......|..3..P..~~~~..P.#"
      "#.......#........#.......#"
      "##..#####xxx_xxxx#...$...#"
      "#.......#........#########"
      "#..b.b..#........_.....$.#"
      "#.......#..4.....#...5...#"
      "#.......##################"
      "##A#######################")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 f4) (#\5 f5) (#\| g1 gate) (#\/ lever lever)) :doors ((#\A sock-gate (socks-1 east)) (#\E sock-gate (socks-3 in))) :names ((#\A in) (#\E on))
     :loot (heart-pin pajamas) :changes ((g1 mine-lever gate-open) (lever mine-lever lever-on))
     :foes ((f1 spirit (spirit)) (f2 lint (lint spirit)) (f3 peg (peg peg)) (f4 soap (soap)) (f5 soap (soap soap peg))))
    (socks-3 socks socks "THE TUMBLING STAIRS"
     ("###########E##########"
      "#.........#.#........#"
      "#..o......#.#......p.#"
      "#.........#.#........#"
      "#....1....#|#...2....#"
      "#.........#.#........#"
      "###_#######L######_###"
      "#....................#"
      "#....x..........x....#"
      "#......4...3.........#"
      "#.......x.....x......#"
      "###########A##########")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 tea) (#\o p1 plate) (#\p p2 plate) (#\| g1 gate) (#\L blank blank)) :doors ((#\A sock-gate (socks-2 on)) (#\E sock-gate (socks-4 in))) :names ((#\A in) (#\E on))
     :plates ((p1 p2 g1 mine-gate)) :changes ((blank mine-label gate-open)) :foes ((f1 lint (lint lint)) (f2 peg (peg spirit peg)) (f3 soap (soap lint))))
    (socks-4 socks socks "THE CRATER"
     ("#############" "#xx..xxx..xx#" "#x....x....x#" "#x....1....x#" "#...........#" "#x....2....x#" "#xx......3xx#" "#xxx.....xxx#" "######A######")
     :marks ((#\1 boss) (#\2 front) (#\3 side)) :doors ((#\A sock-gate (socks-3 on))) :names ((#\A in)))
    ;; ---- five: the palace
    (palace-1 palace palace "THE PALACE"
     ("##w##w####EE####w##w##"
      "#.......#.cc.#.......#"
      "#..d.d..#.cc.#..g.g..#"
      "#.......|.cc.!.......#"
      "#..1....#.cc.#....2..#"
      "#.......#pCCp#.......#"
      "#./.....#.cc.#.....$.#"
      "#.......#.cc.#.......#"
      "###n#####.cc.####_####"
      "#........pccp........#"
      "#..3......cc......4..#"
      "#....r....cc....r....#"
      "#.........cc.........#"
      "##########AA##########")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 f4) (#\| g1 gate) (#\! g2 gate) (#\/ lever lever)) :doors ((#\A exit (town boutique)) (#\E grand-door (palace-2 in))) :names ((#\A out) (#\E on))
     :loot (glasses) :changes ((g1 palace-lever gate-open) (g2 palace-lever gate-open) (lever palace-lever lever-on))
     :foes ((f1 handbag (handbag)) (f2 cushion (cushion hanger)) (f3 hanger (hanger hanger)) (f4 heel (heel hanger))))
    (palace-2 palace palace "THE LONG GALLERY"
     ("##m###m####E####m###m###"
      "#d.......#...#.......d.#"
      "#....1...#...#...2.....#"
      "#........L...M.........#"
      "#..g..g..#...#..g..g...#"
      "#........#####......$..#"
      "####=#############_#####"
      "#......................#"
      "#..p....p..5.p....p..$.#"
      "#...........3.......4..#"
      "#..p....p....p....p....#"
      "###########A############")
     :marks ((#\1 f1) (#\2 f2) (#\3 f3) (#\4 tea) (#\5 hall) (#\L blank-1 blank) (#\M blank-2 blank)) :doors ((#\A grand-door (palace-1 on)) (#\E grand-door (palace-3 in))) :names ((#\A in) (#\E on))
     :loot (ballgown cake) :changes ((blank-1 gallery-label floor) (blank-2 gallery-label-2 floor))
     :foes ((f1 iron (iron)) (f2 handbag (handbag heel)) (f3 iron (iron cushion))))
    (palace-3 palace palace "THE WORKROOM"
     ("####m##E##m####" "#g...........g#" "#......1......#" "#..d.......d..#" "#......2......#" "#.4........3..#" "#..d.......d..#" "#######A#######")
     :marks ((#\1 boss) (#\2 front) (#\3 side) (#\4 tea)) :doors ((#\A grand-door (palace-2 on)) (#\E grand-door (palace-4 in))) :names ((#\A in) (#\E on)))
    (palace-4 palace throne "THE RUNWAY"
     ("##w##CCCCC##w##" "#p....ccc....p#" "#d....c1c....d#" "#p....ccc....p#" "#d....ccc....d#" "#p....c2c..3.p#" "#d....ccc....d#" "#p....ccc....p#" "######AAA######")
     :marks ((#\1 boss carpet) (#\2 front carpet) (#\3 side)) :doors ((#\A grand-door (palace-3 on))) :names ((#\A in)))))

;;; ---- putting them together --------------------------------------------------------------------------------------------------------------------------------------

(defparameter *flags* '(nothing) "Everything that can have happened, in order.")
(defun flag (name) (or (position name *flags* :test #'same) (progn (setq *flags* (append *flags* (list name))) (1- (length *flags*)))))
(defstruct place name set song title wide high map marks doors more spots)
(defparameter *places* nil)
(defun place-at (p x y) (if (and (< -1 x (place-wide p)) (< -1 y (place-high p))) (aref (place-map p) (+ x (* y (place-wide p)))) (cell (place-set p) 'void)))
(defun place-lay (p x y name) (setf (aref (place-map p) (+ x (* y (place-wide p)))) (cell (place-set p) name)))
(loop for (name set song title rows . more) in *world*
      do (let* ((wide (length (first rows))) (p (make-place :name name :set set :song song :title title :wide wide :high (length rows) :more more :map (make-array (* wide (length rows)))))
                (loot (getf more :loot)) (tapes 0) (names (getf more :names)))
           (loop for row in rows for y from 0
                 do (unless (= (length row) wide) (error "In ~S row ~D is ~D wide, not ~D" name y (length row) wide))
                    (loop for ch across row for x from 0
                          do (let ((mark (assoc ch (getf more :marks))) (door (assoc ch (getf more :doors))) (letter (or (assoc ch *letters-everywhere*) (assoc ch (cdr (assoc set *letters-of* :test #'same))))))
                               (cond ((and door (not (getf more :build))) (place-lay p x y (second door)) (push (list (or (second (assoc ch names)) 'out) x y (third door)) (place-doors p)))
                                     ((and door (upper-case-p ch)) (place-lay p x y (second door)) (push (list (second (assoc ch names)) x y (third door)) (place-doors p)))
                                     (mark (place-lay p x y (or (third mark) 'floor)) (push (list (second mark) x y) (place-marks p))
                                           (when (and (null (third mark)) (same set 'town) (> x 0) (< y 9) (> y 6)) (place-lay p x y 'road))
                                           (when (and (null (third mark)) (or (and (same set 'river) (= y 5)) (and (same set 'campus) (= x 14)))) (place-lay p x y 'path)))
                                     (letter (place-lay p x y (second letter)))
                                     (t (error "What is ~S in ~S?" ch name)))
                               (when (char= ch #\=) (push (list x y (flag (intern (format nil "~A-TAPE-~D" name (incf tapes)))) 'cut nil) (place-spots p)))
                               (when (char= ch #\$) (unless loot (error "Nothing is in the capsule at ~D ~D of ~S" x y name))
                                 (push (list x y (flag (intern (format nil "~A-~A" name (first loot)))) 'opened (pop loot)) (place-spots p))))))
           (when loot (error "There is no capsule in ~S for ~S" name loot))
           (loop for (x y w color sign ch) in (getf more :build)
                 do (let ((middle (floor w 2)) (names-of (cdr (assoc color '((red red-l red-m red-r) (blue blue-l blue-m blue-r) (plum plum-l plum-m plum-r)) :test #'same))))
                      (dotimes (i w)
                        (let ((k (cond ((= i 0) 0) ((= i (1- w)) 2) (t 1))) (door (assoc ch (getf more :doors))))
                          (place-lay p (+ x i) y (nth k names-of))
                          (place-lay p (+ x i) (+ y 1) (if (and sign (= i middle)) sign (nth k '(wall-l wall-m wall-r))))
                          (place-lay p (+ x i) (+ y 2) (if (= i middle) (second door) (nth k '(win-l win-m win-r))))
                          (when (= i middle) (let ((named (second (assoc ch names)))) (push (list named (+ x i) (+ y 2) (third door)) (place-doors p)) (push (list named (+ x i) (+ y 2)) (place-marks p))))))))
           (setq *places* (append *places* (list p)))))
(defparameter *areas* (length *places*))
(defun place (name) (or (find name *places* :key #'place-name :test #'same) (error "There is no place ~S" name)))
(defun area (name) (position (place name) *places*))
(defun mark (area name) (or (cdr (assoc name (place-marks (place area)) :test #'same)) (error "There is no mark ~S in ~S" name area)))

(defun way-out (p x y)
  "The cell beside a door, and the way one faces there: 0 down, 1 up, 2 left, 3 right."
  (loop for (dx dy way) in '((0 1 0) (0 -1 1) (-1 0 2) (1 0 3))
        do (when (= (does (place-set p) (place-at p (+ x dx) (+ y dy))) 0) (return (list (+ x dx) (+ y dy) way)))
        finally (loop for (dx dy way) in '((0 1 0) (0 -1 1) (-1 0 2) (1 0 3)) for (a b) = (list (+ x dx) (+ y dy)) ; behind a gate
                      do (when (and (<= 0 a) (<= 0 b) (find-if (lambda (c) (equal (list a b) (cdr (assoc (first c) (place-marks p) :test #'same)))) (append (getf (place-more p) :changes) (mapcar #'cddr (getf (place-more p) :plates))))) (return-from way-out (list a b way))))
                (error "There is no way from the door at ~D ~D of ~S" x y (place-name p))))
(defun arrival (link)
  (destructuring-bind (area name) link
    (let* ((p (place area)) (door (or (find name (reverse (place-doors p)) :key #'first :test #'same) (error "There is no door ~S" link))))
      (cons (area area) (way-out p (second door) (third door))))))
(defparameter *doors* (loop for p in *places* for a from 0 append (loop for (nil x y link) in (place-doors p) collect (append (list a x y) (arrival link)))))
(defparameter *door-table* (flat *doors*))

;; X, Y, the flag, what the cell is then
(defun changes-of (p)
  (append (loop for (x y flag cell) in (reverse (place-spots p)) collect (list x y flag (cell (place-set p) cell)))
          (loop for (mark flag cell) in (getf (place-more p) :changes) append (destructuring-bind (x y) (mark (place-name p) mark) (list (list x y (flag flag) (cell (place-set p) cell)))))
          (loop for (nil b gate flag) in (getf (place-more p) :plates) when b append (destructuring-bind (x y) (mark (place-name p) gate) (list (list x y (flag flag) (cell (place-set p) 'gate-open)))))))
;; two plates (the second at 255 for none), the gate, and the flag (0 for none)
(defun plates-of (p)
  (loop for (a b gate flag) in (getf (place-more p) :plates) collect (append (mark (place-name p) a) (if b (mark (place-name p) b) '(255 255)) (mark (place-name p) gate) (list (if flag (flag flag) 0)))))
(defparameter *songs-of-places* '(home street shop cellar campus lab river socks palace throne))
(loop for p in *places* do (asset (list 'map (place-name p)) (coerce (place-map p) 'list)))
(let ((changes (mapcar #'changes-of *places*)) (plates (mapcar #'plates-of *places*)))
  (defparameter *change-count* (reduce #'+ (mapcar #'length changes))) (defparameter *plate-count* (reduce #'+ (mapcar #'length plates)))
  (defparameter *change-table* (flat (flat changes))) (defparameter *plate-table* (flat (flat plates)))
  (defparameter *change-from* (append (running changes) (list *change-count*))) (defparameter *plate-from* (append (running plates) (list *plate-count*))))

;;; ---- walking through them ------------------------------------------------------------------------------------------------------------------------------------------
;;; Whoever builds the game walks through each place from each of its doors, with everything the sisters can do in the end, and must find all the rest.

(defun walk-through (p) (dolist (door (place-doors p)) (walk-from p door)))
(defun walk-from (p from)
  (let* ((seen (make-hash-table :test #'equal)) (stack nil) (set (place-set p)) (gates (mapcar (lambda (c) (list (first c) (second c))) (changes-of p))))
    (dolist (g (plates-of p)) (push (list (fifth g) (sixth g)) gates))
    (flet ((ok (x y) (let ((d (does set (place-at p x y)))) (or (member d '(0 5 7)) (and (member (list x y) gates :test #'equal) (not (= (place-at p x y) (cell set 'capsule))) (not (= (place-at p x y) (cell set 'lever)))))))
           (d (x y) (does set (place-at p x y))))
      (push (subseq (way-out p (second from) (third from)) 0 2) stack)
      (loop while stack
            do (destructuring-bind (x y) (pop stack)
                 (unless (gethash (list x y) seen)
                   (setf (gethash (list x y) seen) t)
                   (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1))
                         do (let ((a (+ x dx)) (b (+ y dy)))
                              (cond ((ok a b) (push (list a b) stack))
                                    ((and (= (d a b) 3) (ok (+ a dx) (+ b dy))) (push (list (+ a dx) (+ b dy)) stack))
                                    ((and (= (d a b) 6) (ok (+ a dx) (+ b dy))) (push (list (+ a dx) (+ b dy)) stack))
                                    ((member (d a b) '(9 3))
                                     (loop for k from 1 to 9 do (when (= (d (+ x (* k dx)) (+ y (* k dy))) 8) (let ((c (+ x (* (1- k) dx))) (e (+ y (* (1- k) dy)))) (when (ok c e) (push (list c e) stack))) (return))))))))))
      (flet ((near (x y) (loop for (dx dy) in '((1 0) (-1 0) (0 1) (0 -1) (0 0) (0 2) (0 -2)) thereis (gethash (list (+ x dx) (+ y dy)) seen))))
        (loop for (name x y) in (append (place-marks p) (place-doors p)) do (unless (near x y) (error "In ~S one can't get to ~S" (place-name p) name)))
        (loop for (x y nil nil what) in (place-spots p) do (unless (near x y) (error "In ~S one can't get to ~S at ~D ~D" (place-name p) what x y)))))))
(mapc #'walk-through *places*)
(format t "~&~D places, ~D doors, ~D changes, ~D plates~%" *areas* (length *doors*) *change-count* *plate-count*)
