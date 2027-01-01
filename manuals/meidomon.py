from booklet import *

b = Booklet('meidomon', 'Meidomon', 'Chewy', '#c8306c', '#f09a28', ink='#2c1830', size=22, upper=False, pattern='stripes')
NAMES = 'Cindling Cinderell Hearthelle Bubblet Sudsette Launderine Sproutle Trellisse Rosalady Dustbun Haretidy Chirpette Plumaid Kittea Purrlour Moppup Mopdame Truffette Toadame Honibuzz Regibee Fuzzap Staticia Puddina Parfaidy Flurrisse Glaciella Spoonette Cutleria Battine Nocturna Wispette Phantomaid Teakettie Samovara Tickette Chronomaid Chandeline Drakette Celestine'.split()
def maid(name, size=56, kind='', words=''):
    n = NAMES.index(name)
    return f'<div class="c" style="line-height:1.2">{b.img("a%d" % (140 + n), size, style="border-radius:6pt;outline:1.4pt solid #c8306c")}<div style="font-size:9.6pt;margin-top:3.5pt"><b class="t">{name}</b>{"<br>" + kind if kind else ""}{"<br>" + words if words else ""}</div></div>'
COLORS = dict(TIDY='#8a7a90', HEARTH='#d8602c', SUDS='#3c86cc', GARDEN='#439a3c', STATIC='#b8940c', FROST='#5a94c4', NIGHT='#74489c', SILVER='#707088', SWEET='#d0588c')
def kind(name): return f'<span style="display:inline-block;background:{COLORS[name]};color:#fff;font-weight:900;font-size:7.6pt;line-height:1.5;padding:0 5pt;border-radius:6pt;margin:1pt 1.5pt">{name}</span>'

b.cover('title', (0, 0, 160, 116), 'Little spirits of the household')

b.page('Before you play',
    p('Thank you for choosing <b>Meidomon</b>! Please read this booklet from front to back, wipe your feet, and don’t leave it lying in tall grass.'),
    ol('Choose <b>SAVE</b> from the menu before you switch off. You can save anywhere, but not in the middle of a battle.', 'Wait for the word “Saved.” before you touch the power switch.',
       'There is one saved game. A new game takes the place of the old one as soon as you save it.', 'After an hour of play, have a rest and a cup of tea. Every meidomon will tell you the same.', 'Always ring for a tired one. It’s only manners.'),
    box('This booklet doesn’t tell you who waits at the top of the stairs, or what comes down at night in the snow.', 'No secrets here!'), toc=False)
b.contents()

b.page('Welcome to Teacup City',
    b.side('city', p('Who lights the fire before anybody is up? Who dusts the tops of things that nobody sees? In Teacup City they know the answer: <b>meidomon</b>, the little spirits of the household.'),
        p('Nothing makes a meidomon prouder than a good battle.'), width=180),
    p('This morning, Professor Earlgrey has asked for you. Three young ones at the laboratory are looking for a trainer, and your neighbor Basil has been hopping about in front of them since dawn.'),
    p('Out in the wild there are more of them, forty kinds in all. In four houses live four masters, and each of them keeps a crest. Whoever has all four may climb the stairs of the Grand Manor and face its Housekeeper, who hasn’t lost in eleven years.'),
    p('<b>Straighten your collar. The laboratory is the long blue roof, just south of your home!</b>'))

b.page('The controls', b.console('Walk, choose', 'Talk, yes, go on', 'Run, no, back', 'Menu', '', shot='meadow'),
    p('<b class="t">Control Pad.</b> Walk, and choose from lists.'), p('<b class="t">A Button.</b> Talk to people, read signs, open the trunk, choose.'),
    p('<b class="t">B Button.</b> Hold it down as you walk, and you run. In lists it takes you back, and it says no for you.'), p('<b class="t">START.</b> Opens the menu (page 8).'))

b.page('Starting the game',
    b.side('title', p('Press ' + key('A') + ' at the title. If there is a saved game, you can <b>CONTINUE</b> it. Otherwise it’s <b>NEW GAME</b>.'), width=122),
    b.side('look', p('First you choose who you are: <b>Robin</b> or <b>Wren</b>. The adventure is the same for both of them.'), width=122),
    b.side('home', p('You wake up at home. Your mother is the best doctor in town, and the trunk by the wall is yours.'), width=122))

b.page('Your first meidomon',
    p('Talk to Professor Earlgrey, and choose one of three. You can look at each of them before you say yes. Basil takes the one that beats yours, and then he wants to try her out.'),
    grid([maid('Cindling', 104, kind('HEARTH'), 'Warms cold hands<br>for a living.'), maid('Bubblet', 104, kind('SUDS'), 'Blows bubbles when<br>she is nervous.'), maid('Sproutle', 104, kind('GARDEN'), 'Waters herself,<br>then the plants.')], 3, 12), space(10),
    box('Hearth beats garden, garden beats suds, and suds beat hearth. All three are good friends to have. If your first battle goes wrong, that’s all right: it was a friendly one.', 'Which one?'))

b.page('The menu',
    b.side('menu', p('Press ' + key('START') + ' while you’re walking about.'), p('<b class="t">MEIDOMON.</b> Look at her, or let her lead. The first in the list goes out first.'), p('<b class="t">BAG.</b> Use what you carry.'), p('<b class="t">ALBUM.</b> All that you’ve seen.'), width=170),
    p('<b class="t">MAP.</b> The world, with a mark where you are. &nbsp; <b class="t">SAVE.</b> Keeps everything as it is now.'),
    b.side('summ', p('<b class="t">LOOK AT HER</b> shows her kind, her level, her heart, strength, guard and speed, how much experience she needs for the next level, and her moves with their power.'), width=170))

b.page('The world',
    b.scr('map', 252, crop=(0, 0, 160, 128), style='margin-left:auto;margin-right:auto'),
    table(None, [['<b>Teacup City</b>', 'In the middle. Home, laboratory, tea room, shop, and the Manor.'], ['<b>West gate</b>', 'Daisy Meadow, and Whisper Wood to the north of it.'], ['<b>South gate</b>', 'Mirror Lake, with a pavilion in it.'],
        ['<b>North gate</b>', 'Rusty Scree, the Old Cellars, and the Linen Fields in the snow.'], ['<b>East gate</b>', 'The Moonlit Maze, where it’s always midnight.']], widths=[84, None], small=True))

b.page('Out in the wild',
    b.side('grass', p('In tall grass, wild meidomon may jump out at you. Please say hello. In the Old Cellars it can happen anywhere.'), p('Each place has its own. Come back later, and look again.'), width=160),
    b.side('scree', p('If a trainer sees you, there will be a battle. They look only straight ahead, and you can sometimes slip by behind them.'), p('Each of them wants to battle only once.'), width=160),
    box('Guards stand at the gates. They let you by when you have the right crest, and they tell you which one that is.', 'The guards.'))

b.page('Battles',
    b.screen_parts('w1', [(1, 30, 16, 'l'), (2, 118, 30, 'r'), (3, 26, 74, 'l'), (4, 140, 58, 'r'), (5, 130, 113, 'r')], 214),
    b.legend((1, 'Her name, level and heart.', ''), (2, 'The other one.', 'A small bell beside her level means that you have one like her.'), (3, 'Yours.', 'You stand behind her, of course.'), (4, 'Her heart.', 'When it’s empty, she faints, and somebody else must go.'),
        (5, 'What will you do?', '<b>BATTLE</b>, change <b>MEIDOMON</b>, look into the <b>BAG</b>, or <b>RUN</b>. One can’t run from a trainer.')))

b.page('Moves',
    b.side('b8', p('She can know up to four moves. Beside each is its kind, and how many times she can still use it before she needs a rest.'), p('The faster one goes first. Quick moves go before all others.'), width=150),
    p('Some moves do more than hurt:'),
    table(None, [['<b>Scorched</b>', 'It hurts a little at the end of every turn.'], ['<b>Asleep</b>', 'She does nothing until she wakes up.'], ['<b>Flustered</b>', 'Now and then she is too flustered to move.'], ['<b>Rolled-up sleeves, apron up</b>', 'More strength, more guard, until the battle is over.'], ['<b>Tut-tut</b>', 'The other one loses heart, and hits less hard.']], widths=[126, None]),
    p('When she wants to learn a fifth move, you choose which one she forgets. If all her moves are used up, she can still flail. It hurts her too.'))

STRONG = [('HEARTH', 'GARDEN FROST SILVER', 'HEARTH SUDS'), ('SUDS', 'HEARTH SWEET', 'SUDS GARDEN'), ('GARDEN', 'SUDS STATIC', 'GARDEN HEARTH'), ('STATIC', 'SUDS SILVER', 'STATIC GARDEN'), ('FROST', 'GARDEN NIGHT', 'FROST HEARTH'),
          ('NIGHT', 'TIDY NIGHT', 'SILVER'), ('SILVER', 'NIGHT FROST', 'SILVER HEARTH'), ('SWEET', 'STATIC TIDY', 'SUDS SWEET'), ('TIDY', '', 'SILVER')]
b.page('The nine kinds',
    p('Every meidomon has a kind, and so has every move. What counts is the kind of the <b>move</b> and the kind of <b>whoever it hits</b>.'),
    table(['A move of kind', 'is very strong against', 'and hardly minded by'], [[kind(a), ''.join(map(kind, s.split())) or 'nobody', ''.join(map(kind, w.split()))] for a, s, w in STRONG], widths=[90, 160, None]),
    box('“Just the thing: very strong!” is twice as good. “She hardly minds.” is half as good. “Spotless hit!” is plain luck.', 'Listen!'))

b.page('Ring a bell',
    b.side('w5', p('Is there a wild one you would like to have with you?'), ol('Weaken her, but don’t let her faint.', 'Choose <b>BAG</b>, and a bell.', 'Hold your breath.'), width=160),
    ul('The less heart she has left, the more easily she says yes.', 'Scorched and sleeping ones say yes more easily, too.', 'A silver bell is better than a brass one, and hardly anybody can resist gold.', 'The young ones are easier than the grown-up ones.'),
    p('Six can travel with you. The others wait in the trunk, where there is room for thirty. There’s a trunk at home, and one in the tea room, and they are the same trunk. Don’t ask how.'),
    box('You can’t ring for somebody else’s meidomon. One mustn’t.'))

b.page('Growing up',
    p('Winning brings experience: all of it to those who took part, and half to the others. At a new level she gets stronger, and at some levels she learns a new move. When she is old enough, she is <b>promoted</b>, and gets a new headdress:'),
    row(maid('Dustbun', 92, kind('TIDY')), '<div class="c" style="font-size:26pt;font-weight:900;color:#f09a28;padding-top:32pt">▶</div>', maid('Haretidy', 92, kind('TIDY')), widths=[None, 40, None]),
    row(maid('Kittea', 92, kind('SWEET')), '<div class="c" style="font-size:26pt;font-weight:900;color:#f09a28;padding-top:32pt">▶</div>', maid('Purrlour', 92, kind('SWEET')), widths=[None, 40, None]),
    p('Most are promoted once, the first three twice, and one or two never. It’s nothing to be sad about.'))

b.page('The shop',
    table(['', 'Coins', 'What it does'], [['Brass bell', '100', 'A wild one may come with you.'], ['Silver bell', '300', 'Rings clearer than brass.'], ['Gold bell', '700', 'Few can resist it.'], ['Scone', '60', 'Gives back 30 heart.'], ['Cream cake', '200', 'Gives back 80 heart.'], ['Royal tea', '500', 'All heart, and cures everything.'],
        ['Mint drop', '80', 'Cures scorch, sleep and fluster.'], ['Strong coffee', '400', 'Wakes the fainted, with half her heart.'], ['Lavender', '150', 'Wild ones keep away for 100 steps.'], ['Taxi ticket', '100', 'Back to where you last had a rest.']], widths=[90, 48, None]),
    b.side('shopin', p('You begin with 500 coins. Trainers pay you when you win, and the masters pay well.'), p('Parcels lie about in the grass and behind trees. Whatever is in them is yours.'), width=132, crop=(8, 30, 152, 100)))

b.page('Rest a while',
    b.side('tea', p('The hostess in the tea room makes all of your meidomon well again, and it costs nothing. So does your mother, and so does your own bed.'), p('On the way there are picnics with the same hostess, or her sister. Nobody is sure.'), width=165),
    h2('If everybody faints'), p('You run back to the place where you last had a rest, and drop a quarter of your coins on the way. You keep your experience and everything in your bag.'),
    b.item('a231', 'The hostess', '“Pressed, brushed and full of cake. Off you go!”', 60, crop=(6, 6, 44, 44)))

b.page('People you’ll meet',
    b.item('a226', 'Professor Earlgrey', 'Studies meidomon, and has too much tea in the house.', 50, face=True), b.item('a224', 'Basil', 'Your rival. No hard feelings! He’ll be first in the Manor. Second at the latest.', 50, face=True),
    b.item('a252', 'Fern, Head Gardener', 'Keeps the Leaf Crest, in a lodge in Whisper Wood. She talks to plants. They say: more water.', 50, face=True), b.item('a254', 'Marina, Bathmaster', 'Keeps the Wave Crest. Everything comes out in the wash.', 50, face=True),
    b.item('a256', 'Klaus, the Ice Butler', 'Keeps the Ice Crest. You are four minutes late.', 50, face=True), b.item(None, 'And others', 'The fourth master, a certain Baron who was once made to tidy his room twice, and the Housekeeper.', 50))

b.page('A few you may find',
    grid([maid('Chirpette', 66, kind('TIDY')), maid('Honibuzz', 66, kind('SWEET')), maid('Truffette', 66, kind('GARDEN')), maid('Battine', 66, kind('NIGHT')), maid('Moppup', 66, kind('SUDS')), maid('Puddina', 66, kind('SWEET')), maid('Fuzzap', 66, kind('STATIC')), maid('Spoonette', 66, kind('SILVER')),
          maid('Teakettie', 66, kind('HEARTH')), maid('Tickette', 66, kind('SILVER')), maid('Flurrisse', 66, kind('FROST')), maid('Wispette', 66, kind('NIGHT'))], 4, 9), toc='A few you may find')

b.page('My album', p('Tick the box when she comes with you. The numbers are the same as in the ALBUM.'),
    '<div style="columns:4;column-gap:8pt;font-size:9.6pt;line-height:2.45">' + ''.join(f'<div style="white-space:nowrap"><span style="display:inline-block;width:10pt;height:10pt;border:1.3pt solid #c8306c;border-radius:2pt;vertical-align:-1.5pt;margin-right:4pt"></span><span style="opacity:.6">{i + 1}</span> <b>{n if n != "Celestine" else "?????"}</b></div>' for i, n in enumerate(NAMES)) + '</div>')

b.page('Hints from the trunk',
    ul('Don’t send the same one every time. The masters each like one kind, so bring two or three that are strong against it.', 'The first in your list goes out first. Let a young one lead and then change: everybody who took part gains the whole experience, and the rest half.', 'A sleeping one can’t hit back, and is easier to ring for.', 'Put coffee in your bag before you go anywhere with a master in it.',
       'Lavender is for walking home with tired feet.', 'People in houses give presents. Not everyone at once: some would like to see a crest first.', 'Static beats suds. Rub your feet on a carpet and find out.', 'Stuck? The Professor always knows what comes next, and so do the guards.'),
    b.item('a228', 'Mum', '“Rest whenever you like, dear.”', 50, face=True))

b.page('Trainer’s notes', lines(14, ['Name', 'Level', 'Where I met her', 'Best move'], [92, 44, 140, 104], ['Kittea', '5', 'Daisy Meadow', 'Sprinkles']))
b.credits(p('All of its creatures, people, pictures, tunes<br>and words were made for this game.'), '256 KB cartridge with one saved game.', picture='a149', width=90)
b.back('<div style="display:flex;gap:14pt">' + ''.join(b.img('a%d' % n, 96) for n in (180, 183, 186)) + '</div>Who gets up first, and lights the fire?')
b.done()
