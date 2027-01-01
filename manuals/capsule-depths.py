from booklet import *

b = Booklet('capsule-depths', 'Capsule Depths', 'Bungee', '#2b3360', '#e8488c', ink='#1a1c3a', size=15.5, pattern='checks')
def magic(face, name, throws, gentle, bold):
    return b.item(face, name + f' <span style="font-weight:700;color:#1a1c3a;font-size:9pt">throws {throws}</span>', f'<div style="font-size:9.8pt;line-height:1.28"><b>Gentle:</b> {gentle}<br><b>Bold:</b> {bold}</div>', 49, face=True, gap=6.5)
def small(shot, crop, name, text, size=34): return b.item(shot, name, f'<div style="font-size:9.8pt;line-height:1.28">{text}</div>', size, crop=crop, gap=6)

b.cover('title', (0, 0, 160, 113), 'Two streets, twelve heroes, one machine')

b.page('Before you go down',
    p('Thank you for choosing <b>Capsule Depths</b>. Please read this booklet before you put your head into a manhole.'),
    ol('The game is saved by itself, whenever you come up to Lantern Row and at every new floor. You need not do anything but wait until the picture is back before you switch off.', 'There is one saved game. A new game takes its place.',
       'After an hour underground, come up for ten minutes. Dr. Sartori insists.', 'Don’t put coins into machines that aren’t plugged in.', 'If you find an umbrella, somebody is missing it.'),
    box('This booklet tells you what your friends can do and what lives in the cellars. It doesn’t tell you what the machine wants. You could ask it.', 'No secrets here!'), toc=False)
b.contents()

b.page('The story',
    b.side('q4', p('It’s two in the morning. On one side of Lantern Row the cherries are in bloom. On the other side it’s snowing.'), p('Between them, plugged into nothing at all, stands a pink machine. It’s humming.'), width=175, crop=(0, 0, 160, 96)),
    p('<b>MIRACLE GACHA: A NEW YOU.</b> Old Pon’s capsule machine used to give people things. Now it only takes. It took the spring out of Sakuragaoka and the snow out of Twinbrook, and it has shaken them up together.'),
    p('It put the pieces in six capsules, and dug itself a cellar for each. Old Pon can’t get in. He’s too round.'),
    p('But you lot! Everybody on this street has a bit of magic. It’s whatever they’re good at: sewing, or baking, or being very quiet. Go down two by two, find what lives at the bottom, and bring back the capsules.'),
    p('<b>The alley is right behind him, and there’s a manhole in the snow. Now, who’s first?</b>'))

b.page('The controls', b.console('Walk', 'Throw, talk', 'Bold magic', 'Your two', 'Gentle magic', shot='f41'),
    table(['', 'In a dungeon', 'In Lantern Row'], [['Control Pad', 'Walk, in eight directions.', 'Walk. Walk into a door to go down.'], [key('A'), 'Throw. Hold it down, and you keep facing the same way as you walk.', 'Talk to whoever is near.'],
        [key('SELECT'), 'Gentle magic, for a cup of tea.', ''], [key('B'), 'Bold magic, for a coffee.', ''], [key('START'), 'Look at the one who goes first. There, ' + key('A') + ' changes places, and ' + key('B') + ' goes back up to the street.', 'The same, without going up.']], widths=[70, 180, None]))

b.page('Choosing your two',
    b.side('q0', p('Two of twelve go down together. First choose <b>who goes first</b>, then <b>who goes with them</b>. Left and right show you everybody, and ' + key('A') + ' chooses.'), p('Here you see how many hearts they have, how fast they are, what they throw, and what their gentle and their bold magic do.'), width=185),
    p('You aren’t married to them. Old Pon changes both of them whenever you like, and everybody else is standing about in Lantern Row. Talk to them and say YES, and they’ll come along.'),
    box('Some pairs have known each other for a long time. Listen to what they say to each other on their way down.', 'Friends.'), toc='Choosing your two')

b.page('In the dungeon',
    b.screen_parts('f41', [(1, 20, 130, 'l'), (2, 70, 141, 'b'), (3, 134, 131, 'r'), (4, 134, 141, 'r'), (5, 95, 62, 'r'), (6, 14, 18, 'l')], 224),
    b.legend((1, 'Who goes first.', 'And below, who follows.'), (2, 'Their hearts.', 'If the first one falls, the second takes over.'), (3, 'Tea and coffee.', 'One cup for each spell, nine at the most.'), (4, 'Coins,', 'and the key, when you have it.'),
        (5, 'A nest.', 'Break it, or they never stop coming.'), (6, 'A crate.', 'It breaks. There may be something behind it.')))

b.page('The way down',
    p('Every dungeon has three floors, and it goes the same way on each of them:'),
    b.item('a201', 'Find the key, open the gate', 'The gate is somewhere in the way. The key is at the end of the way you didn’t take.', 44), b.item('a202', 'Take the stairs', 'Whoever has fallen gets up again on the next floor, and the game is saved.', 44),
    b.item('a200', 'Look out for pools', 'You can’t walk through them, but what you throw flies over. So does what they throw.', 44),
    b.item('B0a', 'Meet somebody large', 'On the third floor there are no more gates. The bar at the bottom of the screen is theirs, not yours.', 58, crop=(46, 22, 54, 54)),
    box('Next time, you begin on the lowest floor that you have reached in that dungeon.'))

b.page('Things you’ll find',
    b.item('f50', 'Bun', 'Still warm. Good for both of you, and best for whoever picks it up.', 40, crop=(27, 40, 10, 10)), b.item('f41', 'Tea', 'For one gentle spell. ' + key('SELECT'), 40, crop=(123, 12, 10, 10)), b.item('f41', 'Coffee', 'For one bold spell. ' + key('B'), 40, crop=(107, 12, 10, 10)),
    b.item('f11', 'Coin', 'Three yen’s worth. Monsters sometimes leave one behind.', 40, crop=(131, 85, 10, 10)), b.item('f00', 'Gem', 'As good as four coins.', 40, crop=(75, 106, 10, 10)),
    box('Each capsule that you bring up makes everybody on the street a little stronger, also those who stayed above.', 'Capsules!'))

b.page('From Sakuragaoka',
    magic('a122', 'Kana', 'buttons', 'Raincoat, and then others: she changes.', 'Ribbon Maid, and then others.'),
    magic('a124', 'Kenji', 'sparks from a game pad', '<i>Healer main.</i> A great many hearts.', '<i>Burnt soup.</i> The smoke alarm is the timer.'),
    magic('a126', 'Yui', 'pens. She has eleven', '<i>Haiku.</i> They all sit down to listen.', '<i>Last line.</i> Straight to the biggest heart.'),
    magic('a128', 'Ren', 'dumplings, three at a time', '<i>Hot soup.</i> Heals, and you hit harder.', '<i>Flambé.</i> Fire in all directions.'),
    magic('a130', 'Natsuki', 'running shoes, which come back', '<i>Second wind.</i> Faster, and a few hearts.', '<i>Hill sprints.</i> Through them, not round them.'),
    magic('a132', 'Aya', 'needles, right through them', '<i>The big coat.</i> Nothing gets through.', '<i>On the bias.</i> Scissors in all directions.'))
b.page('From Twinbrook',
    magic('a110', 'Tim', 'a tennis ball, which comes back', '<i>Null result.</i> Nothing happens. To you, that is.', '<i>Snow day.</i> Everything stops for the weather.'),
    magic('a112', 'Tamsin', 'a rolling pin. Short, but hard', '<i>Hot biscuits.</i> Small monsters turn into breakfast.', '<i>Eight layers.</i> Cake, in all directions.'),
    magic('a114', 'Kerensa', 'a song, through any wall', '<i>Falling tide.</i> Washes them away, and does you good.', '<i>High note.</i> Hold on to your glasses.'),
    magic('a116', 'Mrs. Pell', 'index cards, fast and tidy', '<i>Shhh!</i> She was a librarian for forty years.', '<i>Withdrawn.</i> Takes out the strongest one.'),
    magic('a118', 'Dr. Sartori', 'a heartbeat, right through them', '<i>Steady rhythm.</i> Hearts come back, beat by beat.', '<i>Clear!</i> Everybody stand back.'),
    magic('a120', 'Fergus', 'gingerbread. It didn’t rise', '<i>Bagpipes.</i> They run, and you feel ten feet tall.', '<i>Collapse.</i> His gingerbread house comes down.'))

b.page('Kana’s wardrobe',
    b.side('f02', p('Kana’s magic is whatever she has on. After each spell she is somebody else, so the next one is a different one. Tea and coffee each go round three outfits:'), width=150, crop=(0, 20, 160, 124)),
    table(['Tea ' + key('SELECT'), ''], [['<b>Raincoat</b>', 'Yellow. Nothing gets through.'], ['<b>Cloud pajamas</b>', 'So soft that everyone nods off, and hearts come back.'], ['<b>Gym kit</b>', 'Mika’s old one. Faster, and nine hearts better.']], widths=[100, None]),
    table(['Coffee ' + key('B'), ''], [['<b>Ribbon Maid</b>', 'Moe moe kyun! Works on monsters.'], ['<b>Party dress</b>', 'It twirls. Get out of the way.'], ['<b>Oak armor</b>', 'Eight feet tall, in her heart. Walk right into them.']], widths=[100, None]),
    p('“Raincoat, pajamas, gym kit. It turns out they’re all me. It’s only the buttons that change.”', 'font-style:italic;text-align:center'))

b.page('Two go together',
    b.side('walk', p('You move the first one. The second follows, and throws at whatever is in line.'), p('Change places at any time: ' + key('START') + ', then ' + key('A') + '. Then the other one’s magic is on the buttons.'), width=160),
    h2('If one of you falls'), p('The other one takes over. Gentle magic that heals gets the fallen one up again, and so do the next stairs.'),
    h2('If both of you fall'), p('You wake up in Lantern Row under a blanket, and there’s a smell of soup. A quarter of your coins is gone. Everything else is still yours. And if you have one of Mika’s packed lunches with you, it falls open, and you get up again on the spot.'))

b.page('Lantern Row',
    b.side('k74', p('This is where you begin, and where you always come back to. One half is spring in Sakuragaoka, the other is winter in Twinbrook.'), width=140, crop=(0, 0, 160, 96)),
    b.item('a133', 'Old Pon', 'Lets you choose both of your two again.', 41, face=True), b.item('a135', 'Mika', 'Sells what you need. See the next page.', 41, face=True), b.item('a136', 'Priya', 'A nurse, on skis. She looks you both over and saves the game.', 41, face=True),
    b.item('a138', 'Prof. Kuroda', 'Explains nests, crates and pools. That is the whole of the examination.', 41, face=True), b.item('a137', 'Walter Pym, attorney', 'Has read the lettering on the machine. There isn’t any small print. It worries him.', 41, face=True))

b.page('Mika’s mobile wardrobe',
    b.side('mika3', p('Mika has tea, coffee, and three things that last for good. She can take anything up. Or down.'), p('Press ' + key('A') + ' to buy, and ' + key('B') + ' when that’s all.'), width=165),
    table(['', 'Coins', 'What it’s for'], [['Cup of tea', '12', 'For gentle magic.'], ['Strong coffee', '15', 'For bold magic.'], ['Packed lunch', '40', 'Gets you up again when both have fallen.'], ['Warm lining', '90', 'Monsters hurt less. You can have three.'], ['Sharper edge', '120', 'You hurt them more. You can have three.'], ['Let-down hem', '100', 'Four more hearts. You can have three.']], widths=[92, 46, None]),
    box('Those three help everybody on the street, whoever goes down.'))

b.page('Six cellars',
    p('Two of them are open from the beginning. The others have stuck doors. They come loose when you bring back capsules.'),
    grid([b.scr('e%d' % i, 118, crop=(0, 0, 160, 128), cap=f'<b class="t">{n}</b><br>{t}') for i, n, t in [(0, 'Tanuki Alley', 'Open. Wet moss, and umbrellas.'), (1, 'Storm Drains', 'Open. HE HAS TEETH.'), (2, 'Petal by Night', 'Two capsules. Who’s looking?'),
        (3, 'Halcyon Server', 'Two capsules. Nobody is here.'), (4, 'Moonveil Keep', 'Four capsules. Dress warmly.'), (5, 'The Machine', 'Five. Go in by the slot.')]], 3, 12))

b.page('Watch out!',
    row(small('f00', (27, 23, 16, 16), 'Frog', 'Has a sore throat, and spits.') + small('f11', (32, 20, 16, 17), 'Rats’ hole', 'A nest. One rat is never alone.') + small('f20', (77, 55, 17, 17), 'Mannequin', 'Turns round to look at you.') + small('f20', (88, 1, 16, 16), 'Tape measure', 'Throws its pins.') + small('f30', (92, 43, 16, 17), 'Null', 'There’s nothing in there, and it’s angry.'),
        small('f30', (15, 107, 16, 16), 'Static', 'Very fast. Don’t stand in line with it.') + small('f41', (62, 50, 17, 17), 'Drift', 'Snow shouldn’t wander about.') + small('f41', (88, 85, 17, 17), 'Knight', 'Slow, and takes a lot.') + small('f41', (38, 104, 17, 17), 'Mage', 'Throws ice from far away.') + small('f41', (87, 54, 17, 18), 'Snow gate', 'A nest as well. Go for it first.')),
    box('A nest is a source. Remove the source, and the reaction stops. Do not stand there swatting the products.', 'Prof. Kuroda:'),
    p('Whatever stops flickering can be hit again. That goes for you, too.'))

b.page('Somebody large',
    row(b.img('a141', 84, style='margin:0 auto') + '<p class="c" style="margin-top:4pt"><b class="t">The Great Umbrella</b><br>Left on the bus. Left in the hall.</p>', b.img('a142', 84, style='margin:0 auto') + '<p class="c" style="margin-top:4pt"><b class="t">The Borrowed Teeth</b><br>He hasn’t stopped smiling since 1987.</p>', '<div class="q" style="width:84pt;height:84pt;font-size:52pt;line-height:84pt;margin:0 auto">?</div><p class="c" style="margin-top:4pt"><b class="t">Four more</b><br>We’d rather not say.</p>'),
    ul('They have a great many hearts, and throw things in all directions. Keep moving, and stay a little off to the side.', 'Bold magic hurts them too, so bring all nine coffees.', 'Those who charge have to stop at the wall. That’s your moment.', 'Some call for small monsters. Now and then those leave a bun.'),
    b.item('a137', 'Mr. Pym', '“If you corner whoever’s behind this, I’d be obliged if you’d ask it a question before you hit it.”', 50, face=True))

b.page('Questions for Old Pon',
    h2('The door won’t open!'), p('It’s stuck fast while there are capsules missing. Two to begin with, then we’ll see. The alley and the manhole always open.'),
    h2('My magic does nothing!'), p('Look at the cups at the bottom of the screen. No tea, no gentle magic. No coffee, no bold magic. Mika has both, and there are some lying about below.'),
    h2('I can’t find the gate!'), p('It’s in front of the stairs, always. Look for the end of the map that is farthest from where you came in.'),
    h2('Can I go home in the middle?'), p('Press ' + key('START') + ', then ' + key('B') + '. You keep what you’ve found, and next time you begin on the same floor.'),
    b.item('a133', 'Old Pon', '“It’s no trouble. I’ve only got the one job.”', 50, face=True))

b.page('Hints from the street',
    ul('Hold ' + key('A') + ' and walk backward. It’s the best way to meet a rat.', 'Take one who heals and one who hurts. Kenji and Tamsin are a good start.', 'Kerensa’s song goes through walls. She can clear a room from the corridor.', 'Tea first, coffee when it’s serious.', 'If a room is too full, go back to the door. They have to come one by one.',
       'Buy the warm lining early.', 'The boutique is in the northwest of the street, and the big house in the northeast.', 'Bring a coin for the last one. It’s polite.'),
    b.item('a139', 'Loomis', '“I used to be the one who kept the keys, and never asked. I ask now. Did you see where the key was?”', 50, face=True))

b.page('Expedition log', p('Tim would like everyone to write down what they found.'), lines(12, ['Who went', 'Where', 'Floor', 'Remarks'], [110, 100, 40, 130], ['Kana + Tamsin', 'Tanuki Alley', '3', 'an umbrella!']))
b.page('Which capsules are home?', p('Color one in for every capsule you bring back.'),
    '<svg viewBox="0 0 380 240" style="width:380pt;height:240pt;display:block">' + ''.join(f'<g transform="translate({65 + 125 * (i % 3)} {60 + 118 * (i // 3)})"><circle r="38" fill="#fff" stroke="#1a1c3a" stroke-width="2.5"/><path d="M-38 0H38" stroke="#1a1c3a" stroke-width="5"/><circle r="8" fill="#fff" stroke="#1a1c3a" stroke-width="2.5"/><text y="56" text-anchor="middle" font-size="10.5" font-weight="900" fill="#1a1c3a">{n}</text></g>' for i, n in enumerate(['Tanuki Alley', 'Storm Drains', 'Petal by Night', 'Halcyon Server', 'Moonveil Keep', 'The Machine'])) + '</svg>',
    box('With all six at home, you can still go down again, for old times’ sake.'), toc='My capsules')

b.credits(p('With the people of <i>Hand-Me-Downs</i> by Kikawara<br>and <i>Snow Depth at Twinbrook</i> by Violet G. Smith'), '256 KB cartridge with one saved game.<br>In the manner of <i>Dungeon Explorer</i> (1989).', picture='a146', width=84)
b.back(b.img('a313', 290, (0, 0, 160, 110)) + 'It’s seventeen steps,<br>if you know which wall.')
b.done()
