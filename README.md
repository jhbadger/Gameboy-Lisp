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
