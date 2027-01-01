# Gameboy-Lisp

Games for the Game Boy, written in the Lisp of the Game Boy Tool Kit in [NeoGenera](https://github.com/jhbadger/neogenera).

## Manuals

Every game has an instruction booklet in the manner of those that lay in the boxes of Game Boy games: [Matching Pair](manuals/matching-pair.pdf), [Meidomon](manuals/meidomon.pdf), [Capsule Depths](manuals/capsule-depths.pdf), [Kana's Dream](manuals/kanas-dream.pdf), [Falling Tide](manuals/falling-tide.pdf), [Fast Fashion](manuals/fast-fashion.pdf), [Hem & Haw](manuals/hem-and-haw.pdf), [Hexpired](manuals/hexpired.pdf), [Kana's Casino](manuals/kanas-casino.pdf), [Penny Pennant](manuals/penny-pennant.pdf), [Pins & Kneads](manuals/pins-and-kneads.pdf) and [Woodgrain](manuals/woodgrain.pdf).

The pages are square, and their number can be divided by four, so they can be printed as a booklet and stapled. To make one again after changing it, run `python3 manuals/matching-pair.py`. That needs Python 3 with Pillow, and Chromium or Chrome; the fonts are fetched the first time.

## Matching Pair

A tennis RPG for the Game Boy Color, with the people of *Hand-Me-Downs: A Pick Your Path*. You are Kana. Ren coaches the tennis club and needs a partner for the Lantern Cup, so you climb the club ladder, one friend after another, and then play doubles with him.

![The title, Aya in town, the shopping street, the mirror, a match against Natsuki, and doubles against Goro and Chouchou](docs/matching-pair.png)

`matching-pair.gbc` is the finished ROM. It runs in any emulator that knows the Game Boy Color, and saves with a battery (MBC5, 256 KB). To build it yourself, start NeoGenera in this folder:

```lisp
(load "matching-pair.lisp")
(gb:write-rom "matching-pair.gbc")
```

### In town

| Button | What it does |
|---|---|
| Arrows | walk |
| A | talk, or look at something |
| START | the mirror: see and change what you wear |
| B | say no, or leave a shop |

The beds at home save the game. If you don't know where to go next, talk to Mika at home or to Ren on the campus. The practice court pays a little, and is good for levels.

### On the court

| Button | What it does |
|---|---|
| Arrows | run, and aim once Kana winds up |
| A | topspin: fast, and it leaps after it bounces |
| B | slice: slow and low |
| A, then B | a lob |
| B, then A | a drop shot |

- **Charge.** Get to the ball early and press early: the longer Kana waits with the racket back, the harder she hits. Smash a high ball by standing under it.
- **Star shots.** Every shot fills the star meter. When it is full, a fully charged shot is a star shot. The outfit decides which one.
- **Serving.** A throws the ball up, and A again hits it. Hit it at the top.
- **Doubles.** Winding up tells Ren that the ball is yours. If you don't, he takes what he can reach.

### Clothes

There are eight things to wear: racket, top, bottom, shoes, socks, hair, bra and knickers. They change your five numbers: **P**ower, **S**peed, **C**ontrol, spin (**V**) and **H**eart, which fills the star meter. A full outfit adds a bonus of its own, and many bring a star shot.

A bra and knickers that match have a bonus too, and make Kana **calm**: whenever a game can be won or lost with the next point, all five numbers go up by two and the star meter is at least half full. As Aya says, even if nobody else can see, you know yourself.

Goro's shop is the cheapest, Kiki sells what goes in your hair, and Ms. Kanzaki sells what costs too much. New things come in as the story goes on. The gacha machine has a few things that nobody sells.

### The files

| File | What is in it |
|---|---|
| `matching-pair.lisp` | the main file, which loads the others |
| `matching-pair/pen.lisp` | the pen that draws every picture while the game is built, and packs them into banks |
| `matching-pair/faces.lisp`, `figures.lisp`, `places.lisp` | portraits, players and townspeople, maps and courts |
| `matching-pair/wardrobe.lisp` | everything to wear, what it does, and what goes together |
| `matching-pair/story.lisp` | everything that is said, who stands where, and how good each opponent is |
| `matching-pair/tennis.lisp` | the match itself, the opponents, and practice |
| `matching-pair/engine.lisp`, `town.lisp`, `shop.lisp`, `music.lisp`, `main.lisp` | text and saving, walking, shops, tunes, and the title |

Of the 256 KB, 32 KB hold the code and the tables that it needs at every moment, and those are nearly full (139 bytes are left). The pictures and words are in the other banks, where about 54 KB are free, so there is room for more people, clothes and story, but little for new rules.

## Meidomon

A monster-collecting RPG for the Game Boy Color. Meidomon are small spirits of the household who look like maids: they light the fires, dust the stairs, and like nothing better than a good battle. You live in Teacup City. Choose your first meidomon at Professor Earlgrey's laboratory, find more of them in the tall grass, beat the four masters for their crests, and climb the stairs of the Grand Manor to face its Housekeeper.

![The title, the fountain of Teacup City, a battle against a wild Honibuzz, Launderine in the album, Mirror Lake, and the map](docs/meidomon.png)

`meidomon.gbc` is the finished ROM (Game Boy Color only, MBC5, 256 KB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "meidomon.lisp")
(gb:write-rom "meidomon.gbc")
```

| Button | What it does |
|---|---|
| Arrows | walk, and choose from lists |
| B, held | run |
| A | talk, look at something, go on |
| B | go back, or say no |
| START | the menu: your meidomon, the bag, the album, the map, and SAVE, which works anywhere |

- **Where to go.** West to Daisy Meadow and Whisper Wood, then south to Mirror Lake, north over Rusty Scree and through the Old Cellars to the Linen Fields, and east to the Moonlit Maze. Guards let you on when you have the right crest.
- **Catching.** Weaken a wild one, then ring a bell from the bag. Scorched or sleeping ones say yes more easily, and silver and gold bells are better than brass. Six can travel with you, and thirty more wait in the trunk at home or in the tea room.
- **Resting.** The tea room, your mother, and the picnics on the way make everybody well again. That is also where you wake up after losing.
- **Growing up.** There are 40 meidomon with 45 moves. The young ones are promoted to a new form when they reach a certain level.

| Kind | Strong against | Its moves are weak against |
|---|---|---|
| Hearth | garden, frost, silver | hearth, suds |
| Suds | hearth, sweet | suds, garden |
| Garden | suds, static | garden, hearth |
| Static | suds, silver | static, garden |
| Frost | garden, night | frost, hearth |
| Night | tidy, night | silver |
| Silver | night, frost | silver, hearth |
| Sweet | static, tidy | suds, sweet |
| Tidy | | silver |

| File | What is in it |
|---|---|
| `meidomon.lisp` | the main file, which loads the others |
| `meidomon/pen.lisp` | the pen that draws every picture while the game is built, and packs them into banks |
| `meidomon/maids.lisp`, `people.lisp`, `places.lisp`, `pictures.lisp` | the 40 meidomon, everybody else, the world and its rooms, and the title and map |
| `meidomon/rules.lisp` | kinds, moves, what each meidomon can do, where the wild ones live, things to buy, and every trainer's team |
| `meidomon/story.lisp` | everything that is said, and who stands where |
| `meidomon/battle.lisp`, `world.lisp`, `menus.lisp` | battles, walking about, and the pages behind START |
| `meidomon/engine.lisp`, `music.lisp`, `main.lisp` | text and saving, tunes, and the title |

The code and the tables that it needs at every moment fill their 32 KB almost entirely (239 bytes are left), and about 76 KB are free in the other banks. New people, words, pictures and trainers fit easily; new rules hardly do. The build stops with an error if somebody stands in a wall or in the only way to somewhere.

## Capsule Depths

A dungeon game for the Game Boy Color in the manner of *Dungeon Explorer* (1989), with the people of *Hand-Me-Downs* and of *Snow Depth at Twinbrook*. Old Pon's capsule machine has gone wrong. It took the spring out of Sakuragaoka and the snow out of Twinbrook, shook them up together, and dug itself six cellars. Choose two of twelve people, go down, and bring back the six capsules.

![The title, choosing Kana, Lantern Row, the Halcyon server, the Window Queen, and Ironbark](docs/capsule-depths.png)

`capsule-depths.gbc` is the finished ROM (Game Boy Color only, MBC5, 256 KB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "capsule-depths.lisp")
(gb:write-rom "capsule-depths.gbc")
```

| Button | In a dungeon | In Lantern Row |
|---|---|---|
| Arrows | walk, in eight directions | walk |
| A | throw; held, you keep facing the same way as you walk | talk |
| SELECT | gentle magic, for a cup of tea | |
| B | bold magic, for a coffee | |
| START | see what you can do; A changes who goes first, B goes back up to the street | the same |

- **Magic is whatever they are good at.** Everybody has two kinds:

| Who | Throws | Gentle magic | Bold magic |
|---|---|---|---|
| Tim | a tennis ball, which comes back | Null result: nothing happens, to you | Snow day: everything stops |
| Tamsin | a rolling pin | Hot biscuits: small monsters become breakfast | Eight layers: cake in all directions |
| Kerensa | a song, through walls | Falling tide: heals, and washes monsters away | High note: hurts them all |
| Mrs. Pell | index cards | Shhh! | Withdrawn: takes out the strongest one |
| Dr. Sartori | a heartbeat | Steady rhythm: hearts come back slowly | Clear! |
| Fergus | gingerbread | Bagpipes: they run, and you are stronger | Collapse: a gingerbread house comes down |
| Kana | buttons | Raincoat, Gym kit, Cloud pajamas | Ribbon Maid, Oak armor, Party dress |
| Kenji | sparks from a game pad | Healer main: a great many hearts | Burnt soup: smoke |
| Yui | pens | Haiku: they sit down to listen | Last line: straight to the biggest heart |
| Ren | dumplings, three at a time | Hot soup: heals, and you are stronger | Flambe: fire in all directions |
| Natsuki | running shoes, which come back | Second wind: faster | Hill sprints: run right through them |
| Aya | needles | The big coat: nothing gets through | On the bias: scissors in all directions |

- **Kana changes her clothes** with every spell, so the next one is a different one. The page behind START names only the first two.
- **Two go together.** The second one follows and throws at whatever is in line. If the first one falls, the second takes over; gentle magic that heals, or the next stairs, gets the other one up again. If both fall you wake up in Lantern Row without a quarter of your coins.
- **The way down.** Find the key, open the gate, take the stairs. There are three floors, and the third has somebody large on it. Nests make more monsters until they are broken. You can start again from the lowest floor you have reached.
- **Lantern Row.** Everybody you can choose is there, and comes along if you ask. Old Pon lets you choose both. Mika sells tea, coffee, lunch, and three things that last. The alley and the manhole are open from the beginning; the other doors open when you have enough capsules, and each capsule makes everybody stronger.
- **Saving** happens by itself, in Lantern Row and at every new floor.

| File | What is in it |
|---|---|
| `capsule-depths.lisp` | the main file, which loads the others |
| `capsule-depths/pen.lisp` | the pen that draws every picture while the game is built, and packs them into banks |
| `capsule-depths/heroes.lisp`, `creatures.lisp`, `pictures.lisp` | the people and their faces, the 24 monsters, six bosses and everything that flies, and the two pictures |
| `capsule-depths/places.lisp` | the cells of each place, the machine that digs the floors, and Lantern Row |
| `capsule-depths/rules.lisp` | every number: hearts, weapons, spells, bosses, prices |
| `capsule-depths/story.lisp` | everything that is said, also between certain pairs |
| `capsule-depths/dungeon.lisp` | walking, fighting, monsters, magic, bosses |
| `capsule-depths/engine.lisp`, `music.lisp`, `main.lisp` | text, pages and saving, tunes, and the course of the game |

The code and the tables that it needs at every moment leave about 1.2 KB of their 32 KB, and about 125 KB are free in the other banks. While it builds, the game walks through each floor it has dug, and digs again if a key or the stairs cannot be reached.

## Kana's Dream

An adventure for the Game Boy Color in the manner of *Link's Awakening* (1993), with the people of *Hand-Me-Downs*. Kana has fallen asleep over her sewing. She wakes on Counterpane, an island that is also the quilt on top of her, and can only wake up properly when its clock has its five bells back. There are 64 screens of island, six houses to get to the bottom of, and a great many things to wear.

![The title, the wardrobe with a matching set, Old Pon on the beach, a twirl on the heath, the mirror, and the moth in the clock](docs/kanas-dream.png)

`kanas-dream.gbc` is the finished ROM (Game Boy Color only, MBC5, 256 KB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "kanas-dream.lisp")
(gb:write-rom "kanas-dream.gbc")
```

| Button | What it does |
|---|---|
| Arrows | walk, in eight directions |
| A | talk, read, open, lift, throw; if there is nothing to do, use what is on A |
| B | use what is on B |
| START | the wardrobe: A or B puts a thing on that button, or puts clothes on and takes them off; SELECT saves |
| SELECT | the map, and where to go next |

Six things go on the buttons:

| Thing | What it does |
|---|---|
| Needle of Nerve | fights, and cuts bushes; there is a golden one |
| Parasol of Parrying | held, it stops what flies at you |
| Boots of Bounding | jump over a pit |
| Miniskirt of Magic | a twirl throws sparks in all directions and lights lamps, for a little magic |
| Ribbon of Reach | catches a post and pulls you over, or ties a monster up for a moment |
| Bobbins of Boom | open cracked walls |

Ten are worn, one of each pair at a time:

| | First | Second |
|---|---|---|
| Panties | of Power: lift stones, hit harder | of Plenty: coins count twice |
| Bra | of Bravery: half the hurt | of Blessings: hearts come back slowly |
| Feet | Stockings of Speed | Socks of Silence: nobody hears you |
| Dress | Swimsuit of the Sea: swim | Nightgown of Night: see in the dark, and magic comes back |
| Hair | Bow of Beauty: more hearts from monsters | Beret of Brilliance: magic for half |

- **It pays to match.** With red panties, bra and stockings, and all her hearts, Kana's needle throws sparks. With the green three, magic comes back twice as fast. Underwear is only ever a small picture in the wardrobe.
- **Each house** has small keys, a big key, something to wear or use, and somebody large in front of the bell. Each bell is worth a heart. So are four heart patches, and there are eight patches.
- **Swapping.** Mika has a spool of red thread that Aya needs, and it goes on from there.
- **If you run out of hearts** you wake at the door you last came through, and keep everything.
- **Saving** happens at every door and every find, and with SELECT in the wardrobe.

| File | What is in it |
|---|---|
| `kanas-dream.lisp` | the main file, which loads the others |
| `kanas-dream/pen.lisp` | the pen that draws every picture while the game is built, and packs them into banks |
| `kanas-dream/people.lisp`, `things.lisp`, `pictures.lisp` | Kana, her friends and their faces; the clothes, 16 monsters and the six large ones; the title and the ending |
| `kanas-dream/places.lisp`, `world.lisp` | the cells of each place, and all the maps, as letters |
| `kanas-dream/story.lisp` | everything that is said, and when |
| `kanas-dream/play.lisp` | walking, the six things, monsters, the large ones |
| `kanas-dream/engine.lisp`, `music.lisp`, `main.lisp` | text and saving, tunes, and going from room to room, the wardrobe and the map |

The code and the tables that it needs at every moment leave about 0.8 KB of their 32 KB, and about 136 KB are free in the other banks. While it builds, somebody walks through all the maps with what Kana would have by then; if anything cannot be reached, or two screens don't fit together, the build stops.

## Falling Tide

A farming game for the Game Boy Color in the manner of *Harvest Moon*, set after *Snow Depth at Twinbrook* by Violet G. Smith. Tamsin, Tim and their triplets have moved to the house on Smith Island where Tamsin grew up, to farm, to fish and crab, and to bake. The year has four seasons of 14 days, and on its last day the island votes on whether to stay.

![The title, the field in summer, baking an eight-layer cake, Morwenna at the Crab Feast, a crab pot by the big dock in fall, and the lane in winter](docs/falling-tide.png)

`falling-tide.gbc` is the finished ROM. It runs in any emulator that knows the Game Boy Color, and saves with a battery (MBC5, 256 KB). To build it yourself, start NeoGenera in this folder:

```lisp
(load "falling-tide.lisp")
(gb:write-rom "falling-tide.gbc")
```

| Button | What it does |
|---|---|
| Arrows | walk; a tap only turns |
| A | talk, pick, look, and yes |
| B | use what is in hand on whatever is ahead |
| SELECT | the next thing for B: hoe, can, rod, crab pot, and each kind of seed you have |
| START | the bag, the tide book, the people, and the eight layers |

You choose Tamsin or Tim, and the two of them can trade places now and then. Baking is easier for Tamsin. She is also quicker at the rod.

- **Farm.** Hoe, plant, and water every dry day. There are nine crops, sold in bags of five, and each has its season. Time passes out of doors, about two and a half seconds for ten minutes, and stops indoors.
- **Watch the tide.** It moves on every day as it does in the Bay. At low tide you can walk out over the flats, to the oyster beds and an old graveyard. Fish bite sooner and crabs come in greater numbers when it is falling.
- **Crab.** Elwood has two pots to spare. Set them with bait from a dock or a bank, and look again in the morning. Peelers go into the shedding float by the home dock and are soft crabs the next day.
- **Fish.** Press A at the bite, then hold A to reel, and let go before the line breaks.
- **Bake.** There are 15 dishes. Press A when the arrow is over the full part, once for each layer. After three of the same dish in a day it sells for half, because they have all already had it.
- **Sell.** The crate on the big dock pays the next morning. Captain Marsh is there from 12:30 to 15:30 and pays at once, a quarter more for anything baked. The notice board by the store pays double for what somebody wants.
- **People.** Hold something in the bag, and give it to somebody. Everybody has a favorite. On the island they say things backward when they mean them, so the more they like you, the ruder they get.
- **The triplets.** Dale is a red-haired boy who measures everything. Bea is shy and has black hair and cat's ears. Morwenna is a calico with her mother's ears the other way around, and she did it, whatever it was. When they are fond enough of you they start to help.
- **Nine special days**, from the Blessing of the Fleet to the vote. One of them is a storm, and the low end of the field floods unless you have bought a bulkhead.
- **Eight layers.** The year is counted as a cake is, in eight layers. How many you have decides how the vote goes. You can carry on after it.
- **Saving** happens when you go to bed.

| File | What is in it |
|---|---|
| `falling-tide.lisp` | the main file, which loads the others |
| `falling-tide/pen.lisp` | the pen that draws every picture while the game is built, and packs them into banks |
| `falling-tide/people.lisp`, `things.lisp`, `pictures.lisp` | everybody and their faces, with the triplets first; crops, catches, dishes and prices; the title and the ending |
| `falling-tide/places.lisp` | the island and its six rooms, as letters, and the colors of the seasons |
| `falling-tide/story.lisp` | everything that is said, and who is where and when |
| `falling-tide/world.lisp`, `farm.lisp`, `trades.lisp` | walking, the tide and the hours; the field, the pots and the night; fishing, baking, shops and pages |
| `falling-tide/engine.lisp`, `music.lisp`, `main.lisp` | text and saving, tunes, and the course of the year |

The code and the tables that it needs at every moment leave about 1.1 KB of their 32 KB, and about 136 KB are free in the other banks. The build stops if somebody stands in a wall, a door leads nowhere, or a script is too long.

## Fast Fashion

A kart race for the Game Boy Color in the manner of *Mario Kart*, with the people of *Hand-Me-Downs*. Kana and seven others race round the campus, the river, Lantern Row and the inside of a capsule machine, for four cups and for buttons, which buy clothes. The road bends, climbs and comes closer line by line, at 30 pictures a second.

![The title, Natsuki on Lantern Row, Aya in the rain, Kana at the arcade, Old Pon on Lantern Row, and Chouchou by the river](docs/fast-fashion.png)

`fast-fashion.gbc` is the finished ROM (Game Boy Color only, MBC5, 256 KB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "fast-fashion.lisp")
(gb:write-rom "fast-fashion.gbc")
```

| Button | What it does |
|---|---|
| A | go |
| Left, right | steer |
| B | hop; keep it down round a bend to drift, and let go when it sparks for a push |
| UP or SELECT | use a gift |
| DOWN | brake |
| START | pause; there, SELECT gives up |

Gift boxes hold one of eight things. The further back you are, the better they get:

| Gift | What it does |
|---|---|
| Coffee | a push |
| Button | rolls straight ahead, and spins whoever it meets |
| Needle | finds the one in front of you |
| Sock | stays on the road behind you |
| Umbrella | stops the next thing that hits you |
| Wash | everybody else shrinks for a while |
| Ribbon | nothing can stop you for a while |
| Swap | you and the one in front change places |

- **Ten drivers** differ in how fast they are, how quickly they get there, how well they hold the road and how heavy they are. Old Pon joins after a gold in any of the first three cups, and Ms. Kanzaki after a medal in the Moon Cup.
- **Sixteen tracks** in four cups, each at a stroll, a jog or a dash. The Moon Cup opens with a medal in each of the others. There is also a single race, and a race against the clock that keeps your records.
- **A good start:** press A with the third button light, and keep it down. Much too early, and you spin.
- **Clothes** cost the buttons you pick up on the road. There are eight things to wear and four to wear underneath, and each helps in its own way: the raincoat doesn't mind puddles, the party dress counts buttons twice, the Ribbon Maid starts with coffee.
- **A matching set** helps with everything on the last lap. Nobody can see it, but you know yourself. It is only ever a line in the wardrobe.

| File | What is in it |
|---|---|
| `fast-fashion.lisp` | the main file, which loads the others |
| `fast-fashion/road.lisp` | the road: what each line of the screen shows, and the interrupt that shows it |
| `fast-fashion/pen.lisp` | the pen that draws every picture while the game is built, and packs them into banks |
| `fast-fashion/karts.lisp`, `faces.lisp`, `things.lisp` | who drives, their faces, and what stands or flies on the way |
| `fast-fashion/places.lisp`, `tracks.lisp` | eight places, and sixteen tracks as lists of bends and slopes |
| `fast-fashion/story.lisp`, `pictures.lisp`, `music.lisp` | what is said, the title and the end, and the tunes |
| `fast-fashion/race.lisp` | driving, the five others, gifts |
| `fast-fashion/engine.lisp`, `main.lisp` | text and saving, and the menus, the wardrobe and the cups |

The code and the tables that it needs at every moment leave about 2.6 KB of their 32 KB, and about 140 KB are free in the other banks.

## Hem & Haw

A comedy for the Game Boy Color in the manner of *Mario & Luigi: Superstar Saga*, with Kana and her sister Mika from *Hand-Me-Downs*. Mika has bought a label maker, and whatever it labels becomes what the label says. Now somebody has stolen it, along with a pudding: a shop dummy that is labeled BARONESS, and means it. The sisters go after her through Lantern Row, the campus, the river, the Kingdom of Odd Socks and a palace, and can't do any of it alone.

![The title, Kana at the fridge, Yui on the campus, a gap for the tape measure, a leg-up against Prof. Vending, and Kana folded into a paper plane](docs/hem-and-haw.png)

`hem-and-haw.gbc` is the finished ROM (Game Boy Color only, MBC5, 2 MB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "hem-and-haw.lisp")
(gb:write-rom "hem-and-haw.gbc")
```

| Button | What it does |
|---|---|
| Arrows | walk |
| A | Kana: talk, open, hop, cut tape with the needle, fold up and slip through a hole |
| B | Mika: talk, open, hop, throw the tape measure round a post |
| SELECT | change who goes first; or who you are, while they are apart |
| START | the sisters, their clothes, the bag and the duo acts |

- **Every fight is about timing, on both sides.** Each sister does everything with her own button. Press it again as she lands on a foe for a second hop, press it when the needle or the tape glints, and jump over whatever comes back. Landing on a foe that charges hits it.
- **Seven duo acts** cost yarn. The notes run along a line, some for A and some for B, and each one that you catch in the ring makes the act stronger.
- **Labels stick to people, too.** With BACKWARDS on, A is B and B is A until it wears off, or until you use some soap.
- **Apart and together:** gates need two people on two plates, holes only fit a folded Kana, and gaps need Mika's tape measure and somebody to hold the other end.
- **Hand-me-downs:** there are ten outfits and eight pins. Clothes that Mika has worn in five battles are better on Kana. A matching set makes duo acts cheaper.
- **A new level** adds to everything, and then you choose one thing for the wheel to add a little more to.
- **Old Pon's tea** heals and saves. If you lose to a boss, you can try again at once.
- **Things with the wrong label on** stand about in town. Peel all five, and somebody will be grateful.

| File | What is in it |
|---|---|
| `hem-and-haw.lisp` | the main file, which loads the others |
| `hem-and-haw/pen.lisp` | the pen that draws every picture while the game is built |
| `hem-and-haw/people.lisp`, `foes.lisp`, `things.lisp` | everybody's figures and faces; 23 foes and 8 bosses; food, clothes, shops, duo acts |
| `hem-and-haw/places.lisp`, `world.lisp` | what the maps are made of, and 28 maps as letters, with somebody who walks through them all while the game is built |
| `hem-and-haw/story.lisp`, `pictures.lisp`, `music.lisp` | everything that is said, three large pictures, 16 tunes |
| `hem-and-haw/engine.lisp`, `rules.lisp` | saving, text, faces and lists; hearts, clothes and levels |
| `hem-and-haw/walk.lisp`, `battle.lisp`, `menus.lisp`, `main.lisp` | the map and its scripts, the fights, the pages behind START, the title and the end |

This is the first game here in a 2 MB cartridge, with code outside the first 32 KB. Its code and the tables that it needs at every moment take about 39 KB, of which 24 KB lie in banks and are fetched when they are called, and the pictures, maps, words and tunes take about 235 KB more. The first 16 KB are nearly full (419 bytes are left), but the banks still have about 1.8 MB free, for code as well.

## Hexpired

A comedy to point at for the Game Boy Color, in the manner of *Shadowgate*, *Uninvited* and *Deja Vu*, and with characters of its own. Philomena Botch is thirty-four, has failed the witch's exam eleven times, and her learner's licence runs out at midnight. She needs her cat's paw print, a potion that works and a gold coin, and then she has to pass, with Griselda Vane, who never failed anything, in her way.

![The title, the kitchen, the bakery, and Philomena as half a teapot, as a cow and as a cake](docs/hexpired.png)

`hexpired.gbc` is the finished ROM (Game Boy Color only, MBC5, 1 MB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "hexpired.lisp")
(gb:write-rom "hexpired.gbc")
```

| Button | What it does |
|---|---|
| Arrows | move the hand; down past the picture, or B, to the verbs |
| A | do it |
| B | the verbs: LOOK, TAKE, OPEN, USE, TALK, HIT, CAST, GO |
| SELECT | the hand goes on to the next thing |
| START | ask the cat what to do, look into the bag, see the endings again |

- **Fourteen endings.** In eleven of them Philomena becomes something else, by her own mistake or by somebody else's wand: a teapot, an outhouse, a chicken, a cow, a ewe, a pair of lace panties, a cake, a doormat, a garden gnome, a toad or a rubber stamp. Each has a picture of it happening, a picture of her new life, and a few words about it.
- **An ending is not the end.** TRY AGAIN goes back to just before the mistake, and the endings that have been seen are kept, also through a new game.
- **Three spells:** GLOW, MEND and CHANGE. The book is quite clear about who shouldn't use the third.
- **No dead ends.** Whatever has been done, the game can still be won, and the clock only moves when Philomena gets somewhere. Every room is saved on the way in.
- **The cat knows.** Mr. Pemberton always has a hint for the next step.

| File | What is in it |
|---|---|
| `hexpired.lisp` | the main file, which loads the others |
| `hexpired/story.lisp` | sixteen places, what can be done to everything in them, and everything that is said, as one list |
| `hexpired/works.lisp` | turns the story into tables, and plays it sixty times while the game is built, to see that it can be won from anywhere and that every ending can be reached |
| `hexpired/pen.lisp`, `art.lisp` | the pen that draws every picture while the game is built and finds its colors; the hat, the cat, and everybody else |
| `hexpired/rooms.lisp`, `changes.lisp`, `endings.lisp` | the places in all their versions; Philomena half way; and what becomes of her |
| `hexpired/music.lisp` | nine tunes |
| `hexpired/engine.lisp`, `main.lisp` | copying, words, lists and sparks; the hand, the verbs, scripts and endings |

The code and the tables that it needs at every moment leave about 7 KB of the first 32 KB, and about 630 KB are free in the other banks.

## Kana's Casino

A casino to wander around in, for the Game Boy Color. Kana and her friends from *Hand-Me-Downs: A Pick Your Path* need money for the university, so they have opened one: Kana deals blackjack, Aya has the roulette wheel, Mika shouts at the craps table, Ren deals baccarat, Natsuki spins the money wheel, and Yui keeps a quiet game of cho-han in the back room. You are none of them. You are a guest with ¥10,000, and they would like it, please.

![The title, the mirror, blackjack with Kana, roulette with Aya, craps with Mika, and a machine with twenty lines](docs/kanas-casino.png)

`kanas-casino.gbc` is the finished ROM (Game Boy Color only, MBC5, 1 MB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "kanas-casino.lisp")
(gb:write-rom "kanas-casino.gbc")
```

| Button | What it does |
|---|---|
| Arrows | walk; at a table, move the hand; at a machine, change the bet |
| A | talk, play, put a chip down, pull, hold a card |
| B | go back, take a chip off, leave |
| SELECT | at a table, another size of chip |
| START | how the evening goes; at a table, roll, spin or deal; at a machine, what it pays, or draw the new cards |

- **The guest.** A man or a woman, with six skin tones, eight haircuts, eight hair colors, and eight outfits in eight colors. Kiki in the cloakroom changes all of it later.
- **Six tables.** Blackjack with six decks (the dealer stands on 17, blackjack pays 3 to 2, one split, double on any two cards), roulette with one zero, craps with odds, place bets and hard ways, baccarat, the money wheel, and cho-han.
- **Three one-armed bandits** with three reels, one line and one to five coins.
- **Three machines with many lines.** Fruit Salad has nine; Old Pon's Capsules and Starfall Online have twenty. They have wild symbols, scatters and free games in which everything pays double or triple, and Old Pon has capsules to open.
- **Two video poker machines,** Jacks or Better and Deuces Wild.
- **Kenji at INFO** explains each game, and says what it costs. The board in the lobby shows what your losses have paid for.
- **Going home.** The door is behind Goro. What you have is kept for the next evening, and if it is under ¥1,000, you come back with the next wages.

Nothing is rigged, and nothing has to be. This is what the house keeps of every yen in the long run. `odds.lisp` works it out exactly while the game is built, and stops the build if a game would favor the guests:

| Game | The house keeps |
|---|---|
| Blackjack | roughly half a percent for a perfect player, and a good deal more for the others (known for these rules, not worked out here) |
| Baccarat: banker, player, tie | 1.06 %, 1.24 %, 14.36 % (the known figures) |
| Craps: pass, don't pass, field | 1.41 %, 1.36 %, 2.78 % |
| Craps: the numbers, the hard ways, any craps, any seven | 1.52 to 6.67 %, 9.09 to 11.11 %, 11.11 %, 16.67 % |
| Cho-han | 2.50 % |
| Roulette | 2.70 % |
| Deuces Wild, Jacks or Better | 2.42 %, 2.70 % for a perfect player |
| Pon's Capsules, Starfall Online, Fruit Salad | 9.01 %, 9.86 %, 10.23 % |
| Triple Bar, Cherry Pie, Lucky Tanuki | 9.69 %, 11.10 %, 14.25 % |
| Money wheel | 11.11 to 24.07 % |

| File | What is in it |
|---|---|
| `kanas-casino.lisp` | the main file, which loads the others |
| `kanas-casino/odds.lisp` | what everything pays, and what the house keeps |
| `kanas-casino/tables.lisp`, `slots.lisp`, `poker.lisp` | the rules of the six tables, the slot machines, and video poker |
| `kanas-casino/story.lisp` | the people and everything they say |
| `kanas-casino/places.lisp` | the five rooms as letters, with a check that everything in them can be reached |
| `kanas-casino/pen.lisp`, `people.lisp`, `art.lisp`, `scenes.lisp` | the pen that draws every picture while the game is built; faces and figures; cards, dice and symbols; the tables and machines |
| `kanas-casino/music.lisp` | seven tunes |
| `kanas-casino/engine.lisp`, `walk.lisp`, `main.lisp` | chance, money, words and lists; walking about; the mirror, the title and the evenings |

The first 16 KB have 283 bytes left, but rules and pictures go into other banks by themselves, and about 845 KB are free there.

## Penny Pennant

Baseball for the Game Boy Color, inspired by *Baseball Stars* on the NES. Penny has bought a ball club for one penny, and it was a fair price. Win games, take the ticket money, train your players and hire better ones, and win the pennant. Or skip all that and play a single game between any two of eight clubs.

![The title, the club's office, Tamsin at bat, the robots against the grandmothers, a home run, and a throw to third](docs/penny-pennant.png)

`penny-pennant.gbc` is the finished ROM (Game Boy Color only, MBC5, 256 KB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "penny-pennant.lisp")
(gb:write-rom "penny-pennant.gbc")
```

| | At bat | On the mound | On the bases | In the field |
|---|---|---|---|---|
| Arrows | move in the box; up or down with A for a fly or a grounder | move; left or right while the ball flies for a curve | which runner is meant | run |
| A | swing | pitch; with down a fast one, with up a slow one | everybody runs on; with an arrow, only the runner for that base | jump or dive; with the ball, throw to the best base, or to the one of the arrow |
| B | hold to bunt | | everybody goes back; with an arrow, only one | |
| SELECT | steal | | | |
| START | pinch hitter, or leave | another pitcher, or leave | | |

In the field, right is first base, up second, left third, and down home.

- **Eight clubs.** Yours, the Hemliners (Kana and friends from *Hand-Me-Downs*), the Tides (Tamsin and friends from *Snow Depth at Twinbrook*), Nine Lives (cats), the Grans, the Tin Cans (robots), the Night Shift (monsters), and the Old Glories, who have been champions since anyone remembers. Each has something it is good at, and something it is not.
- **Six numbers for everybody.** Contact, power, running, defense, luck and prestige; for pitchers, speed, curve, control and stamina in place of the first four. Prestige sells tickets. Pitchers tire during a game and need rest after it, so you have four.
- **A season** of 7, 14 or 28 games. The first two of the table play for the pennant, best of three. The other clubs go easy on a new one, and are a little better each season.
- **The office.** Training, free agents, the batting order, the table, and everybody's statistics.
- **Options.** Three, six or nine innings, and fielders who run to the ball by themselves or don't. A lead of ten runs can end a game early.
- **Going home** in the middle of a game is allowed. It goes on from the start of that half inning.

There is a designated hitter, so pitchers don't bat. There are no balks, and no infield fly rule.

| File | What is in it |
|---|---|
| `penny-pennant.lisp` | the main file, which loads the others |
| `penny-pennant/teams.lisp` | the clubs, 132 players and their numbers |
| `penny-pennant/duel.lisp` | the pitcher against the batter, and how the computer plays both |
| `penny-pennant/play.lisp` | a ball in play: nine fielders, the runners, and the throws |
| `penny-pennant/game.lisp`, `league.lisp` | innings and substitutions; the season, the money and the office |
| `penny-pennant/pen.lisp`, `figures.lisp`, `faces.lisp`, `grounds.lisp` | the pen that draws every picture while the game is built; the players; the faces; the park and the plate |
| `penny-pennant/music.lisp` | six tunes, one of them *Take Me Out to the Ball Game* (1908) |
| `penny-pennant/engine.lisp`, `state.lisp`, `main.lisp`, `words.lisp` | words, menus and chance; what is remembered; the title, options and help; the table of all texts |

The first 16 KB have 453 bytes left, but rules and pictures go into other banks by themselves, and about 139 KB are free there.

## Pins & Kneads

A pinball game and a pinball construction set for the Game Boy Color, after Bill Budge's *Pinball Construction Set* of 1983. Old Pon has bought a pinball machine that came in a bag, so Kana and her friends from *Hand-Me-Downs: A Pick Your Path* and Tamsin and hers from *Snow Depth at Twinbrook* put it together. Half of them have pins, half of them knead. There are eight finished tables, and a workshop to take them apart in or to build your own.

![The title, the tables Starfall and The Triplets, a wall being pulled, Dr. Sartori being moved, and the looks of a table](docs/pins-and-kneads.png)

`pins-and-kneads.gbc` is the finished ROM (Game Boy Color only, MBC5, 1 MB, saves with a battery). To build it yourself, start NeoGenera in this folder:

```lisp
(load "pins-and-kneads.lisp")
(gb:write-rom "pins-and-kneads.gbc")
```

| Button | At a table | In the workshop |
|---|---|---|
| Left, A | the left and the right flipper | move the hand; pick up, put down, use a tool |
| A, held | pulls the launcher | |
| B | nudges the table; three nudges in a hurry are a tilt | throws away what the hand holds, or goes to the bin |
| SELECT | | hops between the table and the bin |
| START | pause | try it, the world, looks, wires, name, undo, save, clear, leave |

- **Eight tables:** Button Box, Eight Layers, Lantern Row, Snow Depth, Starfall, The Triplets, Shop Window and Heartbeat. Each has a host, three best scores with initials, and a score that earns a star. All eight stars bring everybody together.
- **Eighteen friends are bumpers,** and each does something else after enough hits. Kana raises what every point is worth, Mika throws in a ball, Ren saves one, Tamsin bakes eight layers and then you get an extra ball, Dr. Sartori gives a second wind, Fergus throws the ball up the table. Of the triplets, Dale adds to the bonus, Bea hides, and Morwenna swaps the flipper buttons while everything counts three times.
- **The parts bin** has 26 more parts: flippers, bumpers, kickers, targets, drop targets, lamps, spinners, gates, fans, magnets, chutes, catchers for multi-ball, capsules and so on.
- **Walls are shapes with corners,** as in the original. The arrow pulls a corner, the hammer adds one, the scissors snip one off, and the brush changes the color. The ball rolls along whatever comes out.
- **Wires.** Lamps and targets go on one of four wires, and when all of a wire is lit, it does one of eight things.
- **The world** has gravity, speed, bounce and kick from 1 to 8. The looks have eight color schemes, floors, pictures and six tunes.
- **A shelf for eight tables of your own.** They can begin empty, with the basics, or as a copy of a ready table.

A table can have 40 parts, 16 walls with 100 corners, 4 flippers, 4 magnets and 6 different friends.

| File | What is in it |
|---|---|
| `pins-and-kneads.lisp` | the main file, which loads the others |
| `pins-and-kneads/tables.lisp` | the eight tables, as lists of walls and parts |
| `pins-and-kneads/story.lisp` | everything they say |
| `pins-and-kneads/pen.lisp`, `people.lisp`, `parts.lisp`, `scenes.lisp` | the pen that draws every picture while the game is built; faces; parts, tools and floors; the title and the other scenes |
| `pins-and-kneads/music.lisp` | eight tunes and the noises |
| `pins-and-kneads/walls.lisp`, `ball.lisp`, `play.lisp` | walls as tiles; how the ball moves; the parts, the friends and the score |
| `pins-and-kneads/workshop.lisp` | the bin, the tools, and the shelf |
| `pins-and-kneads/engine.lisp`, `main.lisp` | memory, words and lists; the title, the menus and the stars |

The first 16 KB have 561 bytes left, but most rules and all pictures go into other banks by themselves, and about 920 KB are free there. There are about 370 bytes of memory left for variables.

## Woodgrain

Ten small games on one cartridge for the Game Boy Color, each after a game for the Atari 2600 that people still like to play. Old Pon found a machine from 1977 behind the freezer, with a wooden front and ten cartridges without labels. Kana and her friends from *Hand-Me-Downs: A Pick Your Path* and Tamsin and hers from *Snow Depth at Twinbrook* had to guess what was in them.

![The title, the shelf, and the ten games: Zipper Jungle, Biscuit Tanks, Five Floors Up, Lantern Prix, Gingerbread War, Snowed Under, Moths!, Gull Joust, Wool Rush and Button Berserk](docs/woodgrain.png)

`woodgrain.gbc` is the finished ROM (Game Boy Color only, MBC5, 1 MB, saves with a battery). To build it yourself, start NeoGenera in this folder. It takes about half a minute, most of it for fitting the pictures to the palettes:

```lisp
(load "woodgrain.lisp")
(gb:write-rom "woodgrain.gbc")
```

Everything is for one player. Where the old game wanted two or four, the Game Boy plays the others. On the shelf, left and right go through the cartridges, A plays, and SELECT explains the buttons again. START makes a pause in every game, and SELECT in the pause gives up.

| Game | After | Who plays | What to do |
|---|---|---|---|
| Zipper Jungle | Pitfall! | Kana | Find 32 treasures in 256 screens in twenty minutes. A jumps, also onto a vine and off it; DOWN lets go of it, or climbs down a ladder, and LEFT or RIGHT steps off at the top. One screen in the cellar is three above. |
| Biscuit Tanks | Combat | Ren | Five hits win a match against one or two tanks. LEFT and RIGHT turn, UP and DOWN drive, A fires. In some rooms the shots bounce. |
| Five Floors Up | Kung-Fu Master | Natsuki | Punch (A) and kick (B) through five floors of a department store, past shop dummies, hatters, wind-up bears and five managers, and get Ren out. |
| Lantern Prix | Pole Position | Aya | A is the pedal, B the brake, UP and DOWN the gears. Qualify, then race against the clock on four courses. |
| Gingerbread War | Warlords | Tamsin | Four houses in four corners, and a hot currant. The arrows move the tray, A catches and throws. |
| Snowed Under | H.E.R.O. | Tim | Fly down a mine with a lamp and firecrackers, and bring out whoever is lost, in twenty levels. |
| Moths! | Space Invaders | Mika | Thirty-two moths are after the jumpers. |
| Gull Joust | Joust | Kerensa | A flaps, and whoever is higher wins. Then get the egg before it hatches. |
| Wool Rush | Stampede | Fergus | Rope the sheep in six lanes. Three that get away, and it is over. |
| Button Berserk | Berzerk | Kenji | Rooms without end, live walls, robots that sweep, and a button that smiles. |

- **Three best scores for each game,** with initials, are kept when the console is off. At first they belong to Kana, Tamsin and their friends. If the best one is yours, the cartridge gets a crown, and ten crowns bring everybody together.
- **Every game goes on** until the lives or the time are up, and gets harder on the way. Only the jungle has an end: all 32 treasures.

| File | What is in it |
|---|---|
| `woodgrain.lisp` | the main file, which loads the others |
| `woodgrain/games.lisp` | the ten games, the scores to beat, and the short messages |
| `woodgrain/story.lisp` | everything they say |
| `woodgrain/pen.lisp`, `people.lisp`, `covers.lisp` | the pen that draws every picture while the game is built; faces and figures; the title and the labels |
| `woodgrain/art-jungle.lisp` and nine more | the pictures of each game, and its maps |
| `woodgrain/jungle.lisp` and nine more | the rules of each game |
| `woodgrain/music.lisp` | eleven tunes |
| `woodgrain/engine.lisp`, `main.lisp` | what all games share: sprites, scores, lives, lines and saving; the title, the shelf and the results |

The first 16 KB have about 680 bytes left, but rules and pictures go into other banks by themselves, and about 840 KB are free there.
