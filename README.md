# Gameboy-Lisp

Games for the Game Boy, written in the Lisp of the Game Boy Tool Kit in [NeoGenera](https://github.com/jhbadger/neogenera).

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
