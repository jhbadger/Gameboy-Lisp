from booklet import *

b = Booklet('pins-and-kneads', 'Pins & Kneads', 'Titan One', '#c83058', '#f0b830', ink='#201838', size=21, upper=False, pattern='checks')
A, B, ST, SE = key('A'), key('B'), key('START'), key('SELECT')
def friend(f, face, name, hits, does): return b.item(face, name + f' <span style="font-weight:400;font-size:8.5pt">· {hits}</span>', does, 40, face=True)
def part(n, name, text): return b.item(f'a{n}', name, f'<small>{text}</small>', 24)
def tables(*two): return grid([f'<div style="width:138pt">{b.scr(f"full{i}", 138)}</div><b class="t" style="font-size:12pt">{name}</b><br><small>{words}<br><b>A star at</b> {star}</small>' for i, name, star, words in two], 2, gap=26)

b.cover('tt', (0, 0, 160, 105), 'Eight tables, one workshop, and 4,000 parts in a bag')

b.page('Before you pull the launcher',
    p('Thank you for choosing <b>Pins & Kneads</b>. Please read this booklet before the first ball. Afterward you won’t have a hand free.'),
    ol('This game is for the Game Boy Color only.', 'Your stars and best scores are saved after every game. A table of your own is saved when you choose <b>SAVE</b> in the workshop, and only then.', 'Don’t switch off while the game says SAVED.', 'Nudge the table in the game. Don’t nudge the Game Boy. It has no table.', 'One more game is never only one more game. Rest your eyes now and then.'),
    box('This booklet shows all eight tables from top to bottom, and tells you what every friend and every part does. How to keep the ball up there is your business.', 'No secrets here!'), toc=False)
b.contents()

b.page('It came in a bag',
    b.scr('bag', 250, crop=(0, 0, 160, 96), style='margin:0 auto'), space(4),
    p('Old Pon has bought a pinball machine. It came in a bag: four thousand parts, and no picture on the box.'),
    p('So Pon called the two people in the world who’d know what to do. Kana sews, and has pins. Tamsin bakes, and kneads. Everybody else came along to hold things.'),
    p('There was enough in the bag for eight tables, and a good deal left over. What’s left is in the workshop at the back, and it’s for you.'),
    b.item('a027', 'Old Pon', '“Play first, or build first. It’s all one to the ball.”', 52, face=True))

b.page('The controls', b.console('Left flipper', 'Right flipper', 'Nudge', 'Pause', 'Table or bin', shot='g0-10'),
    table(['', 'At a table', 'In the workshop'], [['Left', 'Left flipper', 'Move the hand'], [A, 'Right flipper. Hold it and let go for the launcher', 'Pick up, put down, use the tool'], [B, 'Nudge the table', 'Throw away what you hold. With an empty hand, go to the bin'], [SE, '', 'Hop between the table and the bin'], [ST, 'Pause', 'The menu']], widths=[52, 150, None], small=True),
    p('The title has four lines. <b>Play a table</b> and <b>The workshop</b> are the two halves of the game. <b>How it works</b> explains it all again, in many voices. <b>The eight stars</b> shows which ones you’ve got.'))

b.page('What you see',
    b.screen_parts('star2', [(1, 18, 75, 'l'), (2, 64, 49, 't'), (3, 104, 130, 'l'), (4, 148, 16, 'r'), (5, 150, 50, 'r'), (6, 150, 75, 'r'), (7, 150, 92, 'r'), (8, 150, 109, 'r')], 190),
    b.legend((1, 'The ball.', 'Don’t look at anything else.'), (2, 'A friend.', 'Bump into them.'), (3, 'Cushions.', 'Pins stuck in red. Light them.'), (4, 'The host.', 'Cheers, and suffers with you.'), (5, 'Your score.', 'It goes up to 99,999,999.'), (6, 'Ball and times.', 'Which ball it is, and what points are worth.'), (7, 'The bonus.', 'Paid when the ball is lost.'), (8, 'News.', 'What has just happened, and why.')),
    p('A table is nearly twice as high as the screen. The picture follows the ball, so it’s where you are.'))

b.page('The ball',
    b.side('bot0', p('<b class="t">Off you go.</b> Hold ' + A + ' to pull the launcher, and let go. The longer, the harder.'), p('<b class="t">Keep it up.</b> Left is the left flipper, and ' + A + ' the right one. Hold a flipper up, and the ball can rest in it while you think.'), width=142),
    b.side('g0-10', p('<b class="t">Nudge.</b> ' + B + ' gives the table a knock, and the ball hops a little. It’s allowed, and it saves balls.'), p('But three in a hurry and it goes <b>TILT</b>. Then the flippers are dead, nothing counts, and the bonus is gone.'), width=142),
    ul('You have <b>three balls</b> to a game.', 'For about the first <b>ten seconds</b> a lost ball comes straight back. The machine is kind, but not for long.', 'If a ball lies down somewhere, it hops up by itself after three seconds or so. A nudge wakes it sooner.'))

b.page('Points, lamps and stars',
    ul('<b>Times</b> is what everything is worth. At TIMES 4, a button pays four times as much. It can go up to 8, and starts from 1 again with each ball.', 'Each lamp you light and each cushion you hit makes the <b>bonus</b> a thousand bigger. When the ball is gone, it’s paid out, and TIMES counts there too.'),
    row(b.item('a191', 'Lamp', '<small>Roll over it. 100 points.</small>', 24), b.item('a175', 'Cushion', '<small>Hit it. 500 points.</small>', 24), b.item('a183', 'Cake', '<small>Hit it, and it’s eaten. 500 points.</small>', 24), gap=6),
    p('These three stay lit, or eaten. When <b>all</b> that hang on one wire are done, the wire does something nice. Then they all come back. Which wire does what, you’ll see on the next pages.'),
    b.side('res0', p('<b class="t">A star</b> is waiting on each of the eight tables, for a score that’s on the table’s card. You keep it, whatever happens to the ball afterward.'), p('The <b>three best scores</b> of a table stay there with your initials. Up and down change a letter.'), width=138),
    p('People say that something happens when you have all eight.'))

b.page('The eight tables', tables((0, 'Button Box', '80,000', 'Kana’s button tin, without the lid. The lamps at the top are for TIMES +1, the cushions for the ball saver.'), (1, 'Eight Layers', '60,000', 'Tamsin’s shelf. Eat all the cake for an extra ball. Or bump into Tamsin, eight times.')))
b.more(tables((2, 'Lantern Row', '500,000', 'Ren’s street at night. Lamps open a capsule, cushions bring three balls. The chutes go from end to end.'), (3, 'Snow Depth', '60,000', 'Tim’s. Everything falls slowly. Lamps high up make you float, and the low ones with the cushion pay 20,000. Bea’s in there, twice.')))
b.more(tables((4, 'Starfall', '500,000', 'Kenji’s last dungeon. Fill both catchers for three balls. Steam at the sides blows you up again.'), (5, 'The Triplets', '500,000', 'Three of them, so three balls: light the four lamps, or fill both catchers. The cake is an extra ball. Watch out for Morwenna.')))
b.more(tables((6, 'Shop Window', '150,000', 'Aya’s. A third flipper on the left, which listens to the left button too. A magnet, and a capsule slot.'), (7, 'Heartbeat', '400,000', 'Dr. Sartori’s. Four chambers, four flippers. Kerensa sings in there, and Fergus throws.')))

b.page('Friends are bumpers', p('Bump into them often enough, and they do what they do. The number is how many bumps it takes.'),
    grid([friend(0, 'a001', 'Kana', '3 bumps', 'TIMES goes up by 1.'), friend(0, 'a005', 'Mika', '6 bumps', 'Throws in another ball.'), friend(0, 'a008', 'Ren', '4 bumps', 'Saves your ball for 20 seconds.'), friend(0, 'a011', 'Aya', '4 bumps', 'Buttons, pies and thimbles pay triple for 20 seconds.'), friend(0, 'a015', 'Kenji', '5 bumps', 'Cheats. Everything lights up at once.'), friend(0, 'a019', 'Yui', '3 bumps', 'Dreams. The ball floats for 12 seconds.'), friend(0, 'a022', 'Natsuki', '1 bump', 'Makes the ball faster. Much.'), friend(0, 'a025', 'Kiki', '1 bump', 'Sparkles: 100, then 200, then 400, up to 12,800.'), friend(0, 'a027', 'Old Pon', '3 bumps', 'Opens a capsule. See what’s in it!')], 2, gap=9))
b.more(grid([friend(0, 'a028', 'Tamsin', '8 bumps', 'Eight layers, and an extra ball.'), friend(0, 'a032', 'Tim', '1 bump', 'Measures how fast you were. Faster pays more.'), friend(0, 'a035', 'Kerensa', '4 bumps', 'Sings. For 12 seconds even the walls pay, 500 a knock.'), friend(0, 'a038', 'Mrs. Pell', '2 bumps', 'Hush! The ball is slow for 8 seconds.'), friend(0, 'a041', 'Dr. Sartori', '5 bumps', 'Second wind: your next lost ball comes back.'), friend(0, 'a044', 'Fergus', '1 bump', 'Throws the ball back up. 500.'), friend(0, 'a047', 'Dale', '2 bumps', 'Writes it down. 5,000 more bonus.'), friend(0, 'a050', 'Bea', '1 bump', '5,000, and hides for a while.'), friend(0, 'a053', 'Morwenna', '3 bumps', 'Swaps the flipper buttons for 8 seconds. All counts triple.')], 2, gap=9),
    space(5), box('There’s one extra ball for each ball you play. After that you get 10,000 points instead, which isn’t nothing.'))

b.page('The workshop',
    b.side('ws0', p('Here you make tables. On the left is yours, and on the right the <b>bin</b>, with six tools at the top and seven pages of parts below.'), p('Choose something in the bin with ' + A + ', go to the table, and put it down with ' + A + '. At the bottom you read what it is.'), width=134),
    b.side('from', p('Your shelf has room for <b>eight</b> tables. A new one begins empty, with only the basics, or as a copy of any of the eight. The copy is yours. The original doesn’t mind.'), p('<b>Take it apart</b> on a table’s card does the same.'), width=134),
    p('Your tables are at the end of the list under PLAY A TABLE, and each remembers its best score.'),
    b.item('a015', 'Kenji', '“START, then TRY IT. When it’s awful, go back and move one thing. That’s all that building is.”', 50, face=True))

b.page('The six tools',
    table(None, [[b.img('a317', 26), '<b>Hand</b>', 'Picks up a part, a friend or a whole wall with ' + A + ', and puts it down again. ' + B + ' throws it away.'], [b.img('a318', 26), '<b>Arrow</b>', 'Pulls one <b>corner</b> of a wall. ' + A + ' to take it, ' + A + ' to let go.'], [b.img('a319', 26), '<b>Hammer</b>', 'Adds a corner to an edge.'], [b.img('a320', 26), '<b>Scissors</b>', 'Snip a corner off. A wall with three corners is gone altogether.'], [b.img('a321', 26), '<b>Brush</b>', 'Gives a wall the next of three colors.'], [b.img('a322', 26), '<b>Wires</b>', 'Hangs a lamp, a cushion or a cake on wire A, B, C, D, or none.']], widths=[36, 62, None]),
    row(b.scr('arrow', 132, cap='With the arrow you see all the corners.'), b.scr('wires1', 132, cap='With the wires, each part shows its letter.'), gap=16))

b.page('What’s in the bin',
    p('Everything on a table is made of these. Most come in one size, and all of them come without a manual. So here it is.'),
    grid([part(330, 'Button', 'A bumper. 100.'), part(331, 'Pie', 'A bigger fuss. 150.'), part(171, 'Thimble', 'A small one. 50.'), part(327, 'Kickers', 'Over the flippers. They kick.'), part(324, 'Flippers', 'Left and right. Up to four.'), part(148, 'Launcher', 'You need one. Only one.'), part(175, 'Cushion', 'Upright or lying down.'), part(183, 'Cake', 'Drops when you hit it.'), part(191, 'Lamp', 'You roll over it.'), part(195, 'Spinner', 'Turns, and pays each time.')], 2, gap=13))
b.more(grid([part(199, 'Catcher', 'Keeps a ball. When all are full, three balls!'), part(203, 'Capsule slot', 'Swallows the ball, and opens a capsule.'), part(205, 'Laundry chute', 'In at one, and out at the next.'), part(207, 'Magnet', 'Pulls, rests, pulls. Up to four.'), part(209, 'Steam', 'Blows up, left or right.'), part(215, 'One way', 'A little door. Up, left or right.'), part(221, 'Pin', 'Small, and in the way.'), part(223, 'Spring', 'Throws the ball back up.')], 2, gap=13),
    space(3), p('The last three pages of the bin are the friends. All <b>eighteen</b> are in there, but only six different ones fit on a table.'))

b.page('Walls are only cloth',
    b.side('wall1', p('There are eight shapes to start with: a block, a post, two rails, two rounded corners, a gem and an arch.'), p('None of them has to stay that way. Take the <b>arrow</b> and pull. Take the <b>hammer</b>, and a square becomes a five-cornered thing.'), width=180),
    '<div style="display:flex;gap:16pt;justify-content:center;margin:6pt 0 8pt">' + ''.join(f'<div class="c">{b.img(f"a{n}", 34)}</div>' for n in (369, 370, 371, 372, 373, 374, 375)) + '</div>',
    table(['There’s room for', ''], [['<b>Parts</b>', '40, friends included'], ['<b>Walls</b>', '16'], ['<b>Corners</b>', '100, all walls together'], ['<b>Different friends</b>', '6, but as many of each as you like'], ['<b>Flippers, magnets</b>', '4 of each']], widths=[130, None], small=True),
    p('The menu counts parts and corners for you. If it says <b>TOO MANY EDGES</b>, there are too many slants and curves. Make something straight.'))

b.page('Wires and rewards',
    b.side('wires', p('Under <b>WIRES</b> in the menu you decide what each of the four does when everything on it is lit.'), width=150),
    table(['Reward', ''], [['<b>5,000</b> or <b>20,000</b>', 'Points.'], ['<b>Times +1</b>', 'As from Kana.'], ['<b>Ball saver</b>', 'For 20 seconds.'], ['<b>Three balls</b>', 'Two more, all at once.'], ['<b>Extra ball</b>', 'Once for each ball.'], ['<b>A capsule</b>', 'Points, TIMES +1, a saver or another ball.'], ['<b>Floating</b>', 'For 12 seconds.']], widths=[120, None], small=True),
    ul('Things on <b>no wire</b> pay 5,000 when all of them are lit.', 'Few lamps on a wire: it’s easy. Many: it’s an event.'))

b.page('The world, and its looks',
    b.side('world', p('<b>THE WORLD</b> has four numbers from 1 to 8.'), p('<b>Gravity</b>, how hard the ball falls. <b>Speed</b>, how fast time goes. <b>Bounce</b>, how hard the walls are. <b>Kick</b>, how rude the bumpers are.'), width=150),
    b.side('looks', p('<b>LOOKS</b> has eight color schemes, eight floors, seven pictures and six tunes.'), p('You also choose your <b>host</b> from all eighteen, and the number of <b>balls</b>, from one to five.'), width=150),
    b.item('a041', 'Dr. Sartori', '“You may change GRAVITY. I didn’t approve this. I have tried it eleven times.”', 50, face=True))

b.page('Your first table',
    ol('Go to <b>THE WORKSHOP</b>, take an empty place, and begin with <b>ONLY THE BASICS</b>. There are flippers and a launcher in it already.', 'Go to the second page of the bin, and take a <b>button</b>. Put it in the upper half. Put two more near it, so that they make a triangle.', 'Press ' + ST + ', and choose <b>TRY IT</b>. Isn’t that a lot of fun for three buttons?', 'Now a row of four <b>lamps</b> at the top, and with the <b>wires</b> hang them all on A. In the menu, give wire A something good.', 'Add <b>one</b> friend. Somebody you’d like to meet every ten seconds.', 'Try it again. Move one thing. Try it again. It’s midnight.', 'Give it a <b>name</b> of up to twelve letters, and <b>SAVE</b> it.'),
    row(b.scr('kana1', 142, cap='The frame shows where it will go.'), b.scr('menu', 142, cap='UNDO takes back the last thing.'), gap=16))

b.page('Questions from the back room',
    h2('The flippers don’t do anything!'), p('Does it say TILT? You’ve nudged too hard. Wait for the next ball, and think about what you’ve done.'),
    h2('The flippers are the wrong way round!'), p('That’s Morwenna. It’s over in eight seconds, and it pays triple.'),
    h2('It won’t let me try my table!'), p('It needs a launcher. Without one the ball stays in the bag.'),
    h2('My table is gone!'), p('Did you SAVE it? If you leave without, the game asks first. Trying a table doesn’t save it.'),
    h2('I can’t get a star for my own table.'), p('No. Otherwise you’d build one with a hundred thousand points next to the launcher. Everybody would.'))

b.page('Hints from both teams',
    ul('Don’t flap with both flippers. Use the one the ball is on.', 'Hold the flipper up, let the ball roll to a stop, let go, and hit it when it’s near the <b>tip</b>. That’s how you aim.', 'The later you hit it, the more it goes across.', 'Get TIMES up <b>first</b>. Afterward the same bump pays more.', 'With three balls, watch the lowest one. The others can wait.', 'Nudge early, when the ball is still high. Once it’s between the flippers, be brave.', 'In Snow Depth you have time. Use it.', 'When you build: leave <b>room</b>. The ball needs to go somewhere, and a crowded table is a slow one.', 'And don’t put a magnet over the drain. Or do. It’s your table.'),
    b.item('a005', 'Mika', '“I was cheering! Could you hear me? I was right by your ear!”', 52, face=True))

b.page('My table', p('Draw it here first. One square is one square of the workshop.'),
    '<div style="display:flex;gap:20pt"><svg width="176" height="330" viewBox="0 0 176 352" preserveAspectRatio="none"><rect x="0" y="0" width="176" height="352" fill="#fff"/>' + ''.join(f'<path d="M{i * 11} 0V352" stroke="#c83058" stroke-opacity="{.5 if i % 4 == 0 else .2}" stroke-width=".8"/>' for i in range(17)) + ''.join(f'<path d="M0 {i * 11}H176" stroke="#c83058" stroke-opacity="{.5 if i % 4 == 0 else .2}" stroke-width=".8"/>' for i in range(33)) + '<rect x="1" y="1" width="174" height="350" fill="none" stroke="#c83058" stroke-width="2"/></svg>'
    '<div style="flex:1;font-size:9.5pt;line-height:2.5">Name ______________________<br>Host ______________________<br>Gravity ____ Speed ____<br>Bounce ____ Kick ____<br>Wire A ____________________<br>Wire B ____________________<br>Wire C ____________________<br>Wire D ____________________<br>Best score _________________<br>What went wrong<br>__________________________<br>__________________________</div></div>')
b.page('My best scores', lines(13, ['Table', 'Score', 'Star', 'With whose help'], [110, 90, 40, None], ['Eight Layers', '1,204,500', '★', 'Tamsin, twice']))
b.credits(p('With Kana and friends from <i>Hand-Me-Downs</i> by Kikawara,<br>and Tamsin and friends from <i>Snow Depth at Twinbrook</i><br>by Violet G. Smith'), '1 MB cartridge with eight tables of your own.<br>After Bill Budge’s <i>Pinball Construction Set</i> (1983).<br>Hats off.', picture='a028', width=80)
b.back(b.scr('g0-07', 236, style='margin:0 auto') + '<br>It’s all one to the ball.')
b.done()
