from booklet import *

b = Booklet('kanas-dream', 'Kana’s Dream', 'Cherry Bomb One', '#7a4a9c', '#f0a8c8', ink='#2a1c3c', size=22, upper=False, pattern='checks')
def thing(row, i, name, words): return b.item('ward', name, words, 44, crop=(16 + 24 * i, (16, 48, 72)[row], 16, 16))
def small(shot, x, y, name, words): return b.item(shot, name, words, 40, crop=(x, y, 16, 16))

b.cover('title', (0, 0, 160, 112), 'An adventure under the covers')

b.page('Before you nod off',
    p('Thank you for choosing <b>Kana’s Dream</b>. Please read this booklet while you’re still awake.'),
    ol('The game is saved by itself at every door and whenever you find something. You can also save in the wardrobe, with ' + key('SELECT') + '.', 'Don’t switch off while a door is opening.', 'There is one saved game. A new game takes its place.', 'After an hour of play, get up and stretch. Kana would, if she could.', 'Lay out your clothes for the morning.'),
    box('This booklet shows you the things you’ll wear and the first few creatures. It doesn’t tell you what waits inside the clock.', 'No secrets here!'), toc=False)
b.contents()

b.page('The story',
    b.side('intro', p('Kana only put her head down for five minutes. There was a skirt to hem, and a lecture at nine.'), p('Now there’s sand in her hair.'), width=170, crop=(0, 0, 160, 96)),
    p('This is <b>Counterpane</b>. It’s an island. It’s also the quilt that somebody has put over her.'),
    p('On Mount Nod stands a great clock, and it has stopped, because its five bells are gone. Until it rings, nobody on the island can wake up, and Kana least of all.'),
    p('Each bell is at the bottom of a house: a laundry basket, a shoe cupboard, places like that. And in front of each bell sits something that has been forgotten there for years, and isn’t happy about it.'),
    b.item('a39', 'Old Pon', '“You’ll want a needle. I saw one shining at the west end of this beach. Do go and be brave with it.”', 56, face=True))

b.page('The controls', b.console('Walk', 'Use, talk, lift', 'Use another thing', 'Wardrobe', 'Map', shot='wood'),
    p('<b class="t">Control Pad.</b> Walk, in eight directions. Push against a heavy stone to hear what Kana thinks of it.'),
    p('<b class="t">A Button.</b> Talk, read, open, lift and throw. If there is nothing of the kind in front of you, it uses the thing that is on A.'),
    p('<b class="t">B Button.</b> Uses the thing that is on B.'))

b.page('Starting the game',
    b.side('title', p('Press ' + key('A') + ' at the title. With a saved game you can choose between going on and a new game.'), p('You go on at the door that you last came through.'), width=150),
    b.side('beach', p('You wake up on the beach with nothing at all. Go <b>west</b> along the sand, and take the needle that lies there.'), p('The village is north of the beach, up the seam.'), width=150),
    box('Talk to everybody twice. People here say something else after each bell.'))

b.page('The screen',
    b.screen_parts('village', [(1, 14, 132, 'l'), (2, 12, 141, 'b'), (3, 62, 141, 'b'), (4, 102, 141, 'b'), (5, 116, 132, 'r'), (6, 152, 132, 'r')], 226),
    b.legend((1, 'Hearts.', 'Three to begin with.'), (2, 'Your two things,', 'on B and on A.'), (3, 'Magic.', 'The skirt needs it.'), (4, 'Bobbins.', 'So many are left.'), (5, 'Coins.', 'Mostly under bushes.'), (6, 'Bells.', 'Five make a clock.')))

b.page('The wardrobe',
    b.side('ward', p('Press ' + key('START') + '. Everything that you own hangs here, and the words below tell you what it does.'), p('<b>The top row</b> goes on a button. Press ' + key('A') + ' or ' + key('B') + ' to choose which.'), width=176),
    p('<b>The two rows below</b> are clothes. Press ' + key('A') + ' or ' + key('B') + ' to put one on or take it off. Of each pair you can wear one: the red one or the green one, but not both. A small heart shows what you’re wearing.'),
    p(key('SELECT') + ' saves the game, and ' + key('START') + ' closes the door again.'),
    box('Kana changes in here, with the door shut. All that anybody ever sees is the picture on the hanger.', 'Privacy, please.'))

b.page('Six things for two buttons',
    thing(0, 0, 'Needle of Nerve', 'Point it at what scares you. It also cuts bushes.'), thing(0, 1, 'Parasol of Parrying', 'Hold the button, and it stops what flies at you. From Mika.'),
    thing(0, 2, 'Boots of Bounding', 'One press, and you’re over a pit.'), thing(0, 3, 'Miniskirt of Magic', 'A twirl throws sparks in all directions, and lights lamps.'),
    thing(0, 4, 'Ribbon of Reach', 'Catches a post and pulls you over. It can also tie up a monster for a moment.'), thing(0, 5, 'Bobbins of Boom', 'Put one by a crack, and step back. Pon sells them.'))

b.page('Ten things to wear',
    row(thing(1, 0, 'Panties of Power', 'You can lift stones, and hit harder.'), thing(2, 0, 'Panties of Plenty', 'Every coin counts twice.'), gap=10),
    row(thing(1, 1, 'Bra of Bravery', 'Everything hurts half as much.'), thing(2, 1, 'Bra of Blessings', 'Hearts come back, little by little.'), gap=10),
    row(thing(1, 2, 'Stockings of Speed', 'You run like Natsuki. Nearly.'), thing(2, 2, 'Socks of Silence', 'Nobody hears you until you’re close.'), gap=10),
    row(thing(1, 3, 'Swimsuit of the Sea', 'Deep water is only water now.'), thing(2, 3, 'Nightgown of Night', 'You see in the dark, and magic comes back.'), gap=10),
    row(thing(1, 4, 'Bow of Beauty', 'Monsters leave more hearts.'), thing(2, 4, 'Beret of Brilliance', 'Magic costs half as much.'), gap=10))

b.page('It pays to match',
    p('Aya has always said so. Wear all three of one color, and there is a present:'),
    row('<div style="display:flex;gap:6pt;justify-content:center">' + ''.join(b.img('ward', 48, crop=(16 + 24 * i, 48, 16, 16)) for i in range(3)) + '</div>' + p('<b class="t">The red three.</b> While Kana has all her hearts, her needle throws sparks.'),
        '<div style="display:flex;gap:6pt;justify-content:center">' + ''.join(b.img('ward', 48, crop=(16 + 24 * i, 72, 16, 16)) for i in range(3)) + '</div>' + p('<b class="t">The green three.</b> Magic comes back twice as fast, and so do hearts.'), gap=16),
    space(6), b.item('a37', 'Aya', '“Nobody can see what you’ve got on underneath. You can, though. It changes how you walk into a room.”', 56, face=True),
    box('The clothes that a set is made of are never in one place. Two come from friends or from a shop, and the rest from holes in the ground.'))

b.page('The map of Counterpane',
    b.side('map', p('Press ' + key('SELECT') + '. You see where you’ve been, and where Kana is now.'), p('The numbers are the six houses. The two lines at the bottom say which one is next, and how to get in.'), width=176),
    p('Inside a house, the map shows its rooms instead.'),
    table(None, [['<b>The beach</b>', 'In the south. The needle, some pegs, and Old Pon.'], ['<b>Hemstitch</b>', 'The village. Everybody lives here.'], ['<b>Drowsy Wood</b>', 'North of the village, behind the bushes.'], ['<b>The heath</b>', 'In the east. Natsuki is running round in it.'], ['<b>The hills and the lake</b>', 'In the north, over stones, pits and water.']], widths=[118, None]))

b.page('Hemstitch, a village',
    grid([b.scr('mika', 112, cap='<b>Mika</b> has a parasol,<br>and tea.'), b.scr('aya', 112, cap='<b>Aya</b> does the clothes<br>round here.'), b.scr('yui', 112, cap='<b>Yui</b> has read it.<br>Ask her.'),
          b.scr('shop', 112, cap='<b>The shop.</b> Bobbins at 30<br>coins, then 10 for ten.'), b.scr('ren', 112, cap='<b>Ren</b> can’t say a word,<br>but there’s soup.'), b.scr('kenji', 112, cap='<b>Kenji</b> fills up your<br>hearts for nothing.')], 3, 10),
    box('Mika has a spool of red thread for Aya. Aya has something for Yui, and so it goes on from door to door. What comes back in the end is worth all the walking.', 'Swapping.'))

b.page('People you know',
    p('Everybody that Kana knows is on this island. None of them finds it odd.'),
    b.item('a27', 'Kana', 'Asleep. She’s nineteen, and she’s got a lecture at nine.', 47, face=True), b.item('a31', 'Yui', 'Has read everything here, even the kettle.', 47, face=True), b.item('a33', 'Ren', 'Has lost his voice. He’d like to say something about your bow.', 47, face=True),
    b.item('a29', 'Kenji', '“I’m a healer. Hold still, this is mostly soup.”', 47, face=True), b.item('a35', 'Natsuki', 'Runs in the east. She has something for those who have two bells.', 47, face=True), b.item('a37', 'Aya', 'Come back when you’ve done something worth dressing for.', 47, face=True))

b.page('Getting about',
    row(b.scr('twirl', 118, cap='<b>Twirl.</b> Lamps catch.'), b.scr('ribbon', 118, cap='<b>Ribbon.</b> Post to post.'), b.scr('stones', 118, cap='<b>Stones and cracks.</b>'), gap=9),
    ul('<b>Bushes</b> can be cut. Some have a coin or a heart underneath.', '<b>Round stones</b> are too heavy for ordinary underwear. Then ' + key('A') + ' lifts one, and ' + key('A') + ' throws it.', '<b>Pits.</b> Jump with the boots. If you fall, you’re back at the edge, and a little poorer in hearts.', '<b>A crack in a wall</b> wants a bobbin.', '<b>Two cold lamps</b> in front of a shutter want a twirl.', '<b>Posts</b> on the far side want a ribbon.'))

b.page('Inside a house',
    row(b.scr('h1', 118, cap='The laundry basket'), b.scr('h2', 118, cap='The shoe cupboard'), b.scr('h3', 118, cap='The mirrors'), gap=9),
    ul('<b>A shutter</b> goes up when everybody in the room is gone, when the lamps are lit, or when you find what can be pushed or trodden on.', '<b>A locked door</b> takes a small key, and keeps it.', '<b>The largest door</b> takes the big key.', '<b>A chest</b> sometimes appears only when the room is empty.', 'Each house has something to <b>wear or use</b> in it. You’ll need it before you get to the bottom.'),
    box('A bell is worth another heart. So are four heart patches, and there are eight patches on the island.', 'More hearts!'))

b.page('Who lives here',
    row(small('wood', 20, 80, 'Dust bunny', 'Wanders. Means no harm. Harms.') + small('wood', 86, 10, 'Lost sock', 'Thinks it’s a snake.') + small('heath', 38, 58, 'Spool', 'Wanders about and drops things.') + small('stones', 86, 50, 'Scissors', 'Wait, and then run at you.') + small('h2', 85, 50, 'Clockwork mouse', 'Fast, and bounces off walls.'),
        small('h3', 63, 69, 'Shard', 'Throws bits of itself.') + small('mirr', 80, 21, 'Bedsheet', 'Goes through walls. It’s a ghost.') + small('h5', 38, 35, 'Bubble', 'Lives in the bath.') + small('h6', 68, 68, 'Gear', 'In a great hurry.') + b.item(None, 'And more', 'Thistles, pegs, hangers, knights.', 40), gap=12),
    box('Most of them leave something behind: a heart, a coin, a little magic, some bobbins.'))

b.page('Somebody forgotten',
    p('In front of each bell, somebody large is waiting. It has been lying there for years, and it blames you.'),
    grid(['<div class="c">' + b.img('a105', 88) + '<br><b class="t">The Odd Sock</b><br>It hops after you.</div>', '<div class="c">' + b.img('a106', 88) + '<br><b class="t">The Stiletto</b><br>Don’t be where it lands.</div>', b.item(None, 'Four more', '', 60)], 3, 8), space(6),
    ul('The bar at the bottom shows how much is left of it.', 'Watch for a while before you do anything. Each of them moves in its own way.', 'If it throws things, the parasol stops them.', 'Those who flicker can’t be hurt for the moment, and that goes for you as well.', 'If you run out of hearts, you wake at the last door. You keep everything that you’ve found, and the shutters stay up.'))

b.page('Questions in the dark',
    h2('I can’t get any farther!'), p('Press ' + key('SELECT') + ' and read the two lines, or ask Old Pon. There’s one of him on the beach, one in the shop and one in a burrow. He’s only got the one job, but he’s got it in several places.'),
    h2('The A Button lifts things when I want to fight!'), p('Then put the needle on ' + key('B') + '. That one never talks to anybody.'),
    h2('My skirt does nothing!'), p('No magic left. Small gold stars bring some back, and so does the nightgown. The beret makes it last.'),
    h2('I’ve got a coin purse full of coins!'), p('Look at the counter in the shop, from left to right. There’s something green on it.'))

b.page('Hints from under the covers',
    ul('Keep the needle on one button, and change the other.', 'Panties of Power also make the needle stronger.', 'Before a big door, put on what is brave, and fill up at Kenji’s.', 'There is a fountain in the hills. Sit down a moment. Nobody is keeping score.', 'A stone thrown at a monster counts for more than one needle.', 'If you see something and can’t reach it, make a cross on your map. Clothes will come along for that.', 'Sparks from a twirl go in all directions. Wait until you’re surrounded.'),
    b.item('a40', 'Mika', '“Knickers, bra AND socks. Put on a whole set and see what happens.”', 56, face=True))

b.page('Heart patches', p('There are eight of them. Write down where each one was, so you can tell your friends.'), lines(9, ['', 'Where', 'What I needed'], [24, 190, 170], None))
b.page('Dream diary', p('Write it down before you forget it.'), lines(13, ['Date', 'What I dreamed'], [70, 314], ['Monday', 'I was late for chemistry, and also an island']))
b.credits(p('With the people of <i>Hand-Me-Downs</i> by Kikawara'), '256 KB cartridge with one saved game.<br>In the manner of <i>Link’s Awakening</i> (1993).', picture='a27', width=84)
b.back(b.scr('nod', 230, crop=(0, 0, 160, 112), style='margin:0 auto') + '<br>Five more minutes.')
b.done()
