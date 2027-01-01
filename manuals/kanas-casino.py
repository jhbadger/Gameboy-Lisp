from booklet import *

b = Booklet('kanas-casino', 'Kana’s Casino', 'Limelight', '#a82040', '#e8b038', ink='#281828', size=22, pattern='checks')
A, B, ST, SE = key('A'), key('B'), key('START'), key('SELECT')
def keeps(t): return f'<div style="background:#a82040;color:#fff;border-radius:4pt;padding:3pt 9pt;font-size:9.5pt;margin-top:5pt"><b>The house keeps</b> &nbsp;{t}</div>'
def face(f, n, w): return b.item(f, n, w, 42, face=True)

b.cover('a222', (0, 0, 160, 112), 'Please lose nicely.')

b.page('Before you come in',
    p('Thank you for choosing <b>Kana’s Casino</b>. Please read this booklet while you still have money.'),
    ol('This game is for the Game Boy Color only.', 'The game saves itself with every bet. So switching off doesn’t bring your money back. We’ve thought of that.', 'There’s one saved guest. NEW GUEST starts writing over it.', 'After an hour, stand up and look out of a window. There aren’t any in here.'),
    box('The yen in this game are made of nothing. You can’t buy any, and you can’t take any home. In a real casino it’s the same sums, but it’s your rent. If it stops being fun, stop.', 'It’s only a game'), toc=False)
b.contents()

b.page('A good cause',
    b.side('w0', p('A university costs a good deal, and a roulette wheel costs only once.'), p('So Kana and her friends have opened a casino in Goro’s old storeroom, to pay for it. They run it at night, after lectures. Some of them are hemming while they deal.'), width=172),
    p('You’re none of them. You’re somebody who has come in from the street with <b>¥10,000</b>, and they’d like it, please.'),
    p('Nothing in here is rigged. Nothing has to be. Over a long evening, the house wins, and this booklet tells you how much. If you walk out with more than you brought, it was luck, and it’ll be talked about for weeks.'),
    b.item('a2', 'Kana', '“That’s the honest version.”', 52, face=True))

b.page('Who are you?',
    b.side('m0', p('At the door there’s a mirror. Choose a line with up and down, and change it with left and right.'), p('Body, skin, haircut, hair color, outfit, and the color of it. Then <b>THAT’S ME!</b>'), width=150),
    b.side('a34', p('Want to be somebody else? <b>Kiki</b> in the cloakroom does that, at any time, and for nothing. You can’t lose at Kiki’s counter.'), width=60), space(4),
    row(b.scr('m1', 138, crop=(0, 0, 160, 144), cap='Biker look, in purple'), b.scr('m3', 138, crop=(0, 0, 160, 144), cap='Sundress, in purple'), gap=14))

b.page('The controls', b.console('Walk, choose', 'Talk, play', 'Back, leave', 'Your evening', 'Chip size', shot='lobby-r'),
    table(['', 'In the rooms', 'At a table', 'At a machine'], [[A, 'Talk, sit down', 'Put a chip down', 'Pull, or hold a card'], [B, 'Go back', 'Take it off, or leave', 'Leave'], [ST, 'How it’s going', 'Spin, roll, deal', 'What it pays, or draw'], [SE, '', 'Another size of chip', 'What it pays'], ['Arrows', 'Walk', 'Move the hand', 'Change the bet']], widths=[52, 92, 118, None], small=True))

b.page('Around the house',
    row(b.scr('kenji-r', 118, cap='<b class="t">The lobby</b><br>Goro has the door. It opens from this side, too.'), b.scr('bj-r', 118, cap='<b class="t">The tables</b><br>Straight ahead. Blue carpet, green felt.'), b.scr('slots-r', 118, cap='<b class="t">The machines</b><br>On the left. Mind the noise.'), gap=9), space(4),
    row(b.scr('hino-r', 118, cap='<b class="t">The Croquette Bar</b><br>On the right. Video poker, and supper.'), b.scr('cho-r', 118, cap='<b class="t">The back room</b><br>Behind a curtain. It’s quiet there.'), b.scr('fund-1', 118, cap='<b class="t">The tuition fund</b><br>A board that says what you’ve paid for.'), gap=9), space(3),
    b.item('a13', 'Kenji, at INFO', '“Ask me before you bet. I can tell you what every game in here costs you. Nobody has ever asked.”', 48, face=True))

b.page('How to put down a chip',
    b.screen_parts('rou-2', [(1, 20, 11, 'l'), (2, 30, 50, 'r'), (3, 26, 60, 'l'), (4, 36, 123, 'l'), (5, 138, 123, 'r'), (6, 100, 138, 'b')], 186),
    b.legend((1, 'Who’s dealing,', 'and what they think of it.'), (2, 'The hand.', 'It goes from place to place.'), (3, 'Your chips.', 'Up to sixteen places.'), (4, 'The bet,', 'and what it pays.'), (5, 'The size of your chip.', '¥100 to ¥10,000.'), (6, 'START', 'when you’re ready.')),
    p('Press ' + A + ' again on the same place for more, and ' + B + ' to take it back. If you press ' + ST + ' with nothing on the table, you get the same bets as last time.'))

b.page('Blackjack, with Kana',
    b.side('bj-1', p('Get nearer to <b>21</b> than Kana, and not over it. Faces are ten. An ace is one or eleven.'), width=160),
    table(None, [['<b>Hit</b>', 'Another card.'], ['<b>Stand</b>', 'No more, thank you.'], ['<b>Double</b>', 'Twice the bet, and one card only. On your first two cards.'], ['<b>Split</b>', 'Make two hands out of a pair. Once.']], widths=[62, None]),
    ul('Six decks, shuffled for every hand. So there’s no use in counting.', 'Kana draws up to sixteen, and stands on every seventeen.', 'A win pays 1 to 1. A blackjack, an ace and a ten on your first two cards, pays 3 to 2. A tie gives you your bet back.'),
    keeps('about half a percent, if you play by the book. Nobody does.'))

b.page('The book',
    p('This is what “by the book” means. It’s short enough to learn. Kana has it on a mug.'),
    table(['You have', 'What to do'], [['8 or less', 'Hit.'], ['9', 'Double if Kana shows 3 to 6. Otherwise hit.'], ['10', 'Double, unless she shows a ten or an ace.'], ['11', 'Double, unless she shows an ace.'], ['12', 'Stand if she shows 4 to 6. Otherwise hit.'], ['13 to 16', 'Stand if she shows 2 to 6. Otherwise hit.'], ['17 and up', 'Stand.'], ['Ace with 2 to 6', 'Hit.'], ['Ace with 7', 'Stand, unless she shows a 9, a ten or an ace.'], ['Ace with 8 or 9', 'Stand, and smile.'], ['Two aces, two eights', 'Split them.'], ['Two tens, two fives', 'Never split them. She just looks at you.']], widths=[120, None]),
    p('Sixteen is a bad hand whatever you do. That isn’t your fault.'), toc=False)

b.page('Roulette, with Aya',
    row(b.scr('rou-1', 176), b.scr('rou-s4', 176), gap=14), space(3),
    table(['Bet', 'Covers', 'Pays', 'Bet', 'Covers', 'Pays'], [['One number', 1, '35 to 1', 'A dozen', 12, '2 to 1'], ['Between two', 2, '17 to 1', 'A long row', 12, '2 to 1'], ['Where four meet', 4, '8 to 1', 'Red, even, 1-18...', 18, '1 to 1']], widths=[84, 42, 56, 92, 42, None], small=True, center=(1, 4)),
    ul('For two or four numbers at once, move the hand in between them.', 'Zero is green. It belongs to nobody, and that’s how Aya buys her silk.', 'The wheel doesn’t remember what came before. It really doesn’t.'),
    keeps('2.7% of every bet. There’s no clever one.'))

b.page('Craps, with Mika',
    b.side('craps-t1', p('Put a chip on the <b>PASS LINE</b>, press ' + ST + ', and two dice fly.'), p('<b>7 or 11:</b> you win at once. <b>2, 3 or 12:</b> you lose. Anything else is now <b>the point</b>.'), p('Then roll on. If the point comes before a 7, you win. If the 7 comes first, you don’t.'), width=172),
    table(['The quieter bets', 'Pays', 'The house keeps'], [['Pass line, don’t pass', '1 to 1', '1.4%'], ['<b>Odds,</b> behind your bet, once there’s a point', 'just what it should', '<b>nothing</b>'], ['Place 6 or 8', '7 to 6', '1.5%'], ['Field: 2, 3, 4, 9, 10, 11 or 12', '1 to 1, or more', '2.8%'], ['Place 5 or 9', '7 to 5', '4.0%'], ['Place 4 or 10', '9 to 5', '6.7%']], widths=[206, 88, None], small=True),
    table(['The ones Mika shouts about', 'Pays', 'The house keeps'], [['Hard 6 or 8 (as a pair)', '9 to 1', '9.1%'], ['Hard 4 or 10, any craps', '7 to 1', '11.1%'], ['Any seven', '4 to 1', '16.7%']], widths=[206, 88, None], small=True))

b.page('Baccarat, with Ren',
    b.side('bac-s0', p('Two hands are dealt. You only bet on which one gets nearer to <b>nine</b>: PLAYER, BANKER, or a TIE.'), p('Tens and faces count nothing. Of a sum over nine, only the last digit counts. Seven and eight make five.'), width=172),
    p('Sometimes there’s a third card. The rules for that are long. Ren knows them. You don’t decide anything else, and that’s very restful. All it asks of you is a good jacket.'),
    table(['', 'Pays', 'The house keeps'], [['<b>Banker</b>', '19 to 20', '1.1%'], ['<b>Player</b>', '1 to 1', '1.2%'], ['<b>Tie</b>', '8 to 1', '14.4%']], widths=[120, 110, None]),
    b.item('a39', 'Ms. Kanzaki', '“Bet on the banker. Never on the tie. This applies to clothes as well.”', 50, face=True))

b.page('The wheel, and the cup',
    b.side('wheel-1', p('<b class="t">The money wheel, with Natsuki.</b> Fifty-four places. Bet on what it stops at. Yellow pays 1 to 1, and the lucky cat and the big sun pay 40.'), p('It’s the worst game in the room, but there’s a breeze.'), width=156),
    keeps('11% on yellow, and up to 24% on the others.'), space(5),
    b.side('cho-0', p('<b class="t">Cho-han, with Yui.</b> Two dice under a cup. <b>CHO</b> is even, and <b>HAN</b> is odd. Say which, and Yui lifts it.'), p('It’s four hundred years old, and needs no more rules than that. Ask for it behind the curtain.'), width=156),
    keeps('2.5%, as a twentieth of what you win.'))

def symbols(*l): return ''.join(f'<div style="margin-bottom:3pt">{x}</div>' for x in l)
b.page('One-armed bandits',
    row(b.scr('pie-2', 118, cap='<b class="t">Cherry Pie</b><br>Three pies: 1,000'), b.scr('tan-2', 118, cap='<b class="t">Lucky Tanuki</b><br>Three Old Pons: 800'), b.scr('bars-1', 118, cap='<b class="t">Triple Bar</b><br>Three buttons: 500'), gap=9),
    p('Three reels and one line, the one in the middle. Choose from <b>one to five coins</b> of ¥100 with the arrows, and pull with ' + A + '. What you win is for each coin.'),
    ul('Three of the same pay. What they pay is under ' + ST + '.', 'One cherry gives you your coins back. Two pay a bit more.', 'On Triple Bar, any three bars pay something, even if they don’t match.', 'Every stop is as likely as any other. What you see on the reels is what’s on them.'),
    keeps('9.7% (Triple Bar), 11.1% (Cherry Pie), 14.3% (Lucky Tanuki)'))

b.page('Machines with many lines',
    row(b.scr('salad-3', 118, cap='<b class="t">Fruit Salad</b><br>9 lines'), b.scr('caps-3', 118, cap='<b class="t">Pon’s Capsules</b><br>20 lines'), b.scr('star-4', 118, cap='<b class="t">Starfall Online</b><br>20 lines'), gap=9),
    p('Left and right change how many lines you play, and up and down how much each of them costs. Three or more of a kind pay, <b>from the left</b>, along a line that you’ve bet on.'),
    table(['', 'Wild: can be anything', 'Three or more anywhere', 'Free games'], [['<b>Salad</b>', 'The basket', 'Bowls', '8, at double'], ['<b>Capsules</b>', 'The leaf', 'Hats', '7, at double'], ['<b>Starfall</b>', 'The star', 'Comets', '10, at triple']], widths=[62, 110, 124, None], small=True),
    p('Three <b>capsules</b> on Old Pon’s machine, and you may open one. There’s at least your bet in it, and up to twelve times that.'),
    keeps('9.0% (Capsules), 9.9% (Starfall), 10.2% (Salad)'),
    p('<small>When you win less than you bet, it still plays the tune. Watch the money, not the tune.</small>'))

b.page('Video poker',
    b.side('jacks-2', ol('Choose your bet with up and down, and deal with ' + A + '.', 'Go along your five cards, and hold the good ones with ' + A + '.', 'Press ' + ST + ', and the others are replaced, once.'), p('The list above shows what each hand pays for your bet.'), width=172),
    p('<b class="t">Jacks or Better.</b> A pair of jacks or more gives you your bet back. Hold a pair, even a little one, rather than hope for a straight. Keep no single card beside a pair.'),
    p('<b class="t">Deuces Wild.</b> Every two can be any card. So it takes three of a kind to get your bet back. Never throw away a two.'),
    b.item('a33', 'Chouchou', '“A kicker is baggage, darling.”', 48, face=True),
    keeps('2.7% and 2.4%, if you never make a mistake.'))

b.page('What it costs', p('For every ¥1,000 that you bet, this is what the house keeps in the long run. Cheapest first.'),
    '<div>' + ''.join(f'<div style="display:flex;align-items:center;font-size:9.5pt;height:17.5pt"><div style="width:158pt">{n}</div><div style="background:#a82040;height:9pt;width:{max(1.5, v * .95):.0f}pt;border-radius:2pt"></div><div style="margin-left:5pt"><b>¥{v}</b></div></div>' for n, v in [('Craps, odds', 0), ('Blackjack, by the book', 5), ('Baccarat, banker', 11), ('Craps, pass line', 14), ('Deuces Wild, by the book', 24), ('Cho-han', 25), ('Roulette, any bet', 27), ('Jacks or Better, by the book', 27), ('Pon’s Capsules', 90), ('Triple Bar', 97), ('Starfall Online', 99), ('Fruit Salad', 102), ('Cherry Pie', 111), ('Lucky Tanuki', 143), ('Baccarat, tie', 144), ('Craps, any seven', 167), ('Money wheel, the cat', 241)]) + '</div>')

b.page('Who’s who',
    '<div style="display:grid;grid-template-columns:1fr 1fr;gap:5pt 12pt">' + ''.join(face(*x) for x in [('a1', 'Kana', 'Deals blackjack. Passed organic chemistry.'), ('a7', 'Mika', 'Shouts at the craps table. Did the labels.'), ('a26', 'Aya', 'Roulette. The waistcoats are hers.'), ('a20', 'Ren', 'Baccarat, and the croquettes.'), ('a23', 'Natsuki', 'The wheel. The right arm is amazing.'), ('a17', 'Yui', 'Cho-han, and the space between.'), ('a30', 'Goro', 'Has the door, and arithmetic.'), ('a36', 'Mrs. Hino', 'Has the bar. You’re too thin.'), ('a42', 'Prof. Kuroda', 'Is here to study the statistics.'), ('a52', 'Old Pon', 'Is usually on the other end of a capsule.')]) + '</div>',
    b.side('hino-1', p('A <b>croquette</b> costs ¥300. It’s the one safe bet in the building.'), width=96))

b.page('Going home',
    b.side('eve', p('Press ' + ST + ' in any room to see how the evening is going: what you came with, what you have now, and your best win.'), width=130),
    p('The door is behind Goro. What you have is kept for your next evening.'),
    ul('If you go home with less than <b>¥1,000</b>, you’ll be back after payday, with ¥10,000 again.', 'If you lose everything, Kana will tell you kindly, and Goro sees you to the bus. The fare’s on them.', 'There are no loans. Kana was asked once, and only looked.'),
    p('The <b>tuition fund</b> is on the wall of the lobby. It shows what your losses have paid for, from Yui’s pens upward. There are ten things on it. Some people find it a comfort.'),
    b.item('a31', 'Goro', '“Go when you’re ahead, if you ever are. I’ll hold it for you.”', 50, face=True))

b.page('Questions at the desk',
    h2('Red came up six times. Isn’t it black now?'), p('No. The wheel doesn’t know.'),
    h2('I double it whenever I lose. That has to work!'), p('It works until it doesn’t, and then it’s all gone at once. He’s over there, by the roulette table. He has half a system.'),
    h2('This machine hasn’t paid for an hour. It’s due!'), p('It can’t remember the last hour. You can. That’s the whole business.'),
    h2('Is there a way to win?'), p('Yes: play seldom, play the cheap games, get lucky, and leave. The last part is the hard one.'),
    h2('Can I work here?'), p('Not with that haircut. See Kiki.'))

b.page('My evenings', lines(14, ['Date', 'Came with', 'Left with', 'What I told them at home'], [62, 68, 68, 186], ['Tuesday', '¥10,000', '¥2,300', 'It was for a good cause.']))
b.credits(p('With the people of <i>Hand-Me-Downs</i> by Kikawara'), '1 MB cartridge with one saved guest.<br>All money in this game is make-believe.', picture='a52', width=80)
b.back(b.scr('bj-2', 236, crop=(0, 0, 160, 128), style='margin:0 auto') + '<br>Thank you for supporting students.')
b.done()
