from booklet import *

b = Booklet('penny-pennant', 'Penny Pennant', 'Lobster', '#c84428', '#f0b038', ink='#182048', size=27, upper=False, pattern='stripes')
A, B, ST, SE = key('A'), key('B'), key('START'), key('SELECT')
def stars(*n): return ''.join(f'<td style="text-align:center">{"●" * v}<span style="opacity:.2">{"●" * (5 - v)}</span></td>' for v in n)
def club(f, name, words, good, people): return b.item(f, name, f'{words}<br><small><b>Good at</b> {good}. <b>Watch out for</b> {people}.</small>', 58, face=True)

b.cover('tt', (0, 0, 160, 124), 'It cost one penny. It was a fair price.')

b.page('Before the first pitch',
    p('Thank you for choosing <b>Penny Pennant</b>. Please read this booklet in the dugout, before the umpire gets cross.'),
    ol('This game is for the Game Boy Color only.', 'Your club is saved after every page of the office. A game is saved at the start of each half inning. If you leave, it goes on from there.', 'Don’t switch off while the lights are going out.', 'There’s one saved club. Starting a new one sends the old one home. The game asks twice.', 'After nine innings, have a rest and something in a bun.'),
    box('You’ll find the rules here, the clubs, and what everything in the office does. How to hit a curve, you’ll have to find out with your own thumb.', 'No secrets here!'), toc=False)
b.contents()

b.page('I bought us a ball club!',
    b.side('pen', p('Penny has bought a ball club. It cost one penny. Now Penny knows why.'), p('The bats are borrowed. The first baseman is the oldest thing in the park. Nobody has heard of any of you, and nobody has paid to get in, either.'), width=172),
    p('But there are seven other clubs in this league, and somebody has to win the pennant. It might as well fly over your hot dog stand.'),
    p('Win games, and people will pay to see you. With their money you train, and hire, and win some more. Or leave all that to Penny, and play a single game between any two clubs, cats and robots included.'),
    b.item('a188', 'Penny', '“Now we train, hire, and win the pennant!”', 52, face=True))

b.page('Baseball, in a minute',
    ul('Two clubs take turns. One bats, and the other is out in the field. When three batters are out, they change places. Both have had a turn: that’s an <b>inning</b>.', 'The pitcher throws, and the batter tries to hit it. <b>Three strikes</b> and you’re out. <b>Four balls</b>, which means four bad throws, and you may walk to first.', 'If you’ve hit it, run: first, second, third, home. Every runner who gets <b>home</b> is a run. The most runs win.', 'You’re out if the ball is caught in the air, if it’s at the base before you when you <b>have</b> to run there, or if somebody touches you with it in between.', 'Over the fence? That’s a <b>home run</b>. Everybody goes home, slowly, and waves.'),
    row(b.scr('g29', 142, cap='The duel: pitcher against batter'), b.scr('r027', 142, cap='The park: everybody against everybody'), gap=14))

b.page('The controls', b.console('Move, choose', 'Swing, pitch, throw', 'Bunt, go back', 'Time out', 'Steal a base', shot='p11'),
    table(['', 'At bat', 'On the mound', 'On the bases', 'In the field'], [[A, 'Swing', 'Pitch', 'All run on', 'Jump, dive, throw'], [B, 'Hold to bunt', '', 'All go back', ''], ['Arrows', 'Move in the box', 'Move, curve', 'Which runner', 'Run, or which base'], [SE, 'Steal', '', '', ''], [ST, 'Pinch hitter', 'New pitcher', '', '']], widths=[54, 78, 78, 78, None], small=True))

b.page('What you see',
    b.screen_parts('p31', [(1, 20, 4, 'l'), (2, 142, 4, 'r'), (3, 20, 127, 'l'), (4, 66, 127, 'b'), (5, 40, 139, 'l'), (6, 132, 139, 'r')], 202),
    b.legend((1, 'Who’s batting,', 'with hits and times at bat today.'), (2, 'Who’s pitching.', ''), (3, 'The score.', 'Visitors on the left. They bat first.'), (4, 'The inning.', 'Arrow up: first half.'), (5, 'Balls, strikes, outs.', 'They fill up with gold.'), (6, 'The bases.', 'Gold means that somebody’s on it.')),
    box('Top left is the batter and top right the pitcher, whichever of them you are. In the park, a small arrow is over the fielder who’s yours.'))

b.page('At bat',
    row(b.scr('p22', 118, cap='<b>1.</b> Watch it come.<br>Move in the box if you like.'), b.scr('p24', 118, cap='<b>2.</b> Press ' + A + ' when it’s<br>nearly over the plate.'), b.scr('p36', 118, cap='<b>3.</b> And run. They do<br>that by themselves.'), gap=9),
    ul('A bit <b>early</b>, and it goes to your own side of the field. A bit <b>late</b>, and it goes to the other.', 'The closer to the <b>middle of the bat</b>, the harder it flies.', 'Hold <b>up</b> while you swing for a fly ball, and <b>down</b> for a grounder. Or neither.', 'If it isn’t going over the plate, leave it alone. Four of those are as good as a hit.', 'Hold ' + B + ' for a <b>bunt</b>: a small, soft one that dies in front of everybody’s feet. But don’t bunt it foul with two strikes. That’s an out.'),
    box('Some batters stand on the other side of the plate. For them, left and right are the other way round, too.', 'Lefties'))

b.page('On the bases',
    b.side('r010', p('They know by themselves when they have to run. You decide about everything else.'), p('<b>' + A + '</b> sends everybody on, and <b>' + B + '</b> calls everybody back. Hold an arrow with it, and only one of them listens: the runner who’s on the way to <b>that</b> base.'), width=172),
    ul('With a fly ball in the air, stay close to your base. If it’s caught, and you’re away, you have to go back first.', 'To <b>steal</b>, press ' + SE + ' before the pitch, or just as it’s thrown. Then pray. The fast ones get there, and the others get a good view.'),
    '<div class="c" style="margin-top:7pt"><svg width="290" height="118" viewBox="-40 0 290 118"><path d="M105 12L153 60L105 108L57 60Z" fill="#fbe7c0" stroke="#c84428" stroke-width="2"/>' + ''.join(f'<rect x="{x - 6}" y="{y - 6}" width="12" height="12" fill="#fff" stroke="#182048" stroke-width="2" transform="rotate(45 {x} {y})"/><text x="{tx}" y="{ty}" font-size="11" font-weight="700" fill="#182048" text-anchor="{an}">{t}</text>' for x, y, tx, ty, an, t in [(105, 12, 118, 13, 'start', 'Second: up'), (153, 60, 165, 64, 'start', 'First: right'), (57, 60, 46, 64, 'end', 'Third: left'), (105, 108, 118, 113, 'start', 'Home: down')]) + '</svg></div>',
    '<div class="c" style="font-size:9pt">The arrows for the bases. They’re the same for your throws.</div>')

b.page('On the mound',
    row(b.scr('p65', 118, cap='<b>1.</b> Choose a spot<br>with left and right.'), b.scr('p67', 118, cap='<b>2.</b> Press ' + A + '.<br>Off it goes.'), b.scr('p68', 118, cap='<b>3.</b> Left or right while it<br>flies, and it curves.'), gap=9),
    table(None, [[A, 'An ordinary one.'], ['Down with ' + A, 'A <b>fast</b> one. Less time for everybody to think.'], ['Up with ' + A, 'A <b>slow</b> one. Lovely after two fast ones.']], widths=[90, None]),
    ul('Aim for the edges of the plate. In the middle is where they want it.', 'Every pitch makes your pitcher a little more <b>tired</b>, and then the ball slows down and goes where it likes. Press ' + ST + ' before a pitch for somebody fresh.', 'Whoever has pitched needs a few days of rest. So you have four of them. The first page of a game tells you how tired each of them is.'))

b.page('In the field',
    b.side('r022', p('The fielder with the arrow is yours, and runs to the ball without being asked. If you use the arrows, you take over.'), p('The black dot is the ball’s shadow. Stand on it.'), width=136),
    b.side('r074', p('<b>' + A + '</b> jumps or dives. It saves a run now and then, and looks splendid always. If you miss, you’re lying down, and the ball isn’t.'), width=136), space(3),
    p('<b class="t">With the ball in hand,</b> hold an arrow for a base and press ' + A + '. Without an arrow, the ball goes to where it’s of most use. That’s usually right.'),
    box('Under OPTIONS you can turn the help off. Then nobody moves until you do.', 'By hand?'))

b.page('Your club', p('Choose <b>START A CLUB</b>. Give it a name, a color, and a season of 7, 14 or 28 games. Penny gives you $400 and the key to the office.'),
    b.side('off', table(None, [['<b>Play ball!</b>', 'The next game, and who pitches.'], ['<b>Batting order</b>', 'Who bats when, who plays where.'], ['<b>Training</b>', 'Lessons, for money.'], ['<b>Free agents</b>', 'Better people, for more money.'], ['<b>The table</b>', 'Who’s ahead. It may be you.'], ['<b>How we are doing</b>', 'Everybody’s numbers this season.']], widths=[96, None], small=True), width=160),
    b.item('a140', 'Penny', '“The chair is broken. The other chair is for visitors.”', 50, face=True))

b.page('The cash box',
    b.side('z3', p('After each game you’re paid. The more <b>famous</b> the players are, yours and theirs, the more tickets you sell, and at home it’s a quarter more.'), p('There’s <b>$200</b> for a win, and <b>$25</b> for each of your home runs. Somebody likes those.'), width=172),
    h2('What to do with it'), ul('<b>Lessons</b> cost $12 for each point up to the one you want. From 5 to 6 that’s $72, and from 14 to 15 it’s $180.', '<b>Free agents</b> cost $9 for every point they have, all six numbers together.', 'Nobody asks for wages. This is a game.'),
    h2('What not to do with it'), p('Keep it. The box holds $60,000, and there’s no prize for filling it.'))

b.page('Six numbers', p('Everybody has six, from 1 to 15. They tell you nearly everything.'),
    table(['Batters', '', 'Pitchers', ''], [['<b>Contact</b>', 'Hits the ball at all.', '<b>Speed</b>', 'How fast it is.'], ['<b>Power</b>', 'Hits it far.', '<b>Curve</b>', 'How far it bends.'], ['<b>Running</b>', 'To the base, to the ball.', '<b>Control</b>', 'Goes where it’s meant to.'], ['<b>Field</b>', 'Holds it, throws it.', '<b>Stamina</b>', 'Gets tired later.'], ['<b>Luck</b>', 'Nobody knows.', '<b>Luck</b>', 'Nobody knows.'], ['<b>Fame</b>', 'Sells tickets.', '<b>Fame</b>', 'Sells tickets.']], widths=[58, 126, 58, None], small=True),
    row(b.scr('market', 140, cap='<b class="t">Training.</b> One lesson, one more point. The higher the number, the dearer the lesson.'), b.scr('fa', 140, cap='<b class="t">Free agents.</b> Six at a time, and new ones turn up every day. Somebody of yours has to make room.'), gap=14),
    p('It’s often cheaper to teach somebody than to buy somebody. But Penny won’t say no to a star. Stars sell tickets even when they strike out.'))

b.page('The batting order',
    b.side('order', p('Press ' + A + ' on one of them, and then on another, and they swap places in the order.'), p('With ' + SE + ' they swap what they <b>play</b> in the field instead.'), p('The last two sit on the bench. C, P and F are contact, power and fielding.'), width=172),
    table(['', 'Who you want there'], [['<b>1, 2</b>', 'Contact, and quick legs. They’re there to get on base.'], ['<b>3, 4, 5</b>', 'Power. They’re there to bring the others home.'], ['<b>6 to 9</b>', 'Everybody else, politely.'], ['<b>SS, 2B, CF</b>', 'Your best fielders. That’s where the ball goes.'], ['<b>1B, LF, RF</b>', 'Here it matters less.'], ['<b>DH</b>', 'Only bats. Ideal for somebody who can’t catch a cold.']], widths=[78, None], small=True),
    p('<small>P pitcher, C catcher, 1B 2B 3B the bases, SS shortstop, LF CF RF left, center and right field, DH designated hitter.</small>'))

b.page('The season',
    b.side('table', p('You meet each club once in every seven games. The best <b>two</b> of the table play for the pennant.'), p('The final goes to whoever wins <b>two out of three</b>. Everybody starts it fresh.'), width=172),
    table(['At the end', ''], [['<b>Champions!</b>', '$1,500, and the pennant.'], ['<b>Second in the final</b>', 'Prize money for your place, all the same.'], ['<b>Everybody else</b>', '$100 for each club that’s behind you, and $100 for turning up.']], widths=[130, None]),
    ul('In your first season the others go easy on you. They get a little better each year, so you’d better do the same.', 'Your players keep what they’ve learned, and you keep your money.', 'You can found a dynasty, or a tradition of coming fifth. Both have their friends.'))

b.page('The eight clubs',
    club('a188', 'Your club', 'It isn’t much yet.', 'nothing, equally', 'Penny, with the red ponytail') + club('a189', 'Hemliners', 'Kana’s friends, with the best uniforms.', 'a bit of everything', 'Goro, who hits it over the river') + club('a190', 'Tides', 'Twinbrook’s own. In by the last ferry.', 'fielding, and staying awake', 'Tamsin, in center field') + club('a191', 'Nine Lives', 'Quick, lucky, and asleep by the 7th.', 'running and luck', 'Tiger, who hits hard, for a cat'))
b.more(club('a192', 'The Grans', 'They have seen every pitch there is.', 'contact. And curves', 'Big Bess, and the knitting bag') + club('a193', 'Tin Cans', 'No luck at all, but the arm never tires.', 'power, control and stamina', 'Cannon. It’s in the name') + club('a194', 'Night Shift', 'They only play at night. Guess why.', 'power and curves', 'Vlad, who steals things') + club('a195', 'Old Glories', 'Champions since anyone remembers.', 'all of it', 'all of them'),
    p('For a single game, choose <b>EXHIBITION GAME</b>, two clubs, and a side. You can also choose to watch. It’s very peaceful when the cats play the robots.'))

b.page('Questions from the bleachers',
    h2('We were ten runs behind, and then it was over!'), p('That’s mercy. Once half of the innings are played, a lead of ten ends it.'),
    h2('Nobody batted at the end!'), p('If the home club is ahead before its last turn, it doesn’t need one. Hats in the air!'),
    h2('I have to go to school!'), p('Press ' + ST + ' before a pitch, and choose LEAVE THE GAME. It goes on from the start of that half inning.'),
    h2('Can it be shorter?'), p('Three, six or nine innings. See OPTIONS.'),
    h2('My pinch hitter can’t come back!'), p('No. Once you’re out of a game, you’re out. You’ve got two on the bench, so think about when.'))

b.page('Hints from the third-base coach',
    ul('Don’t swing at the first pitch. Look how fast they are today.', 'Everybody swings too early at a slow one. So do you. So will they.', 'With two out, run on anything. It can’t get worse.', 'First money: lessons in <b>contact</b> for your first five batters. Cheap, and it shows at once.', 'A good shortstop wins more games than a third slugger.', 'Throw to the base in front of the runner, not the one behind.', 'Leave the tired pitcher at home. The Old Glories can smell it.', 'The cats are quick, but not strong. The robots are strong, but have no luck. Play them like that.'),
    b.item('a143', 'Otto', '“I’ve played first base for forty years. It hasn’t moved.”', 54, face=True))

b.page('My scorebook', table(['Against', *'123456789', 'R'], [['<i>Hemliners</i>', 0, 0, 2, 0, 1, 0, '', '', '', 3], ['<i>us</i>', 0, 1, 0, 0, 0, 3, '', '', '', '4!']] + [['<div style="height:12.5pt"></div>'] + [''] * 10 for _ in range(14)], widths=[100] + [25] * 9 + [None], small=True, center=tuple(range(1, 11))))
b.page('My baseball cards', p('The best people who ever played for me. Draw them, and be kind.'),
    '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10pt;margin-top:5pt">' + '<div style="border:1.5pt solid #c84428;border-radius:5pt;height:140pt;background:#fff;padding:5pt;display:flex;flex-direction:column;justify-content:flex-end;font-size:8.5pt;line-height:1.7"><div style="flex:1;border:1pt dashed #f0b038;margin-bottom:4pt"></div>Name<br>Home runs</div>' * 6 + '</div>')
b.credits(p('With Kana and friends from <i>Hand-Me-Downs</i> by Kikawara,<br>and Tamsin and friends from <i>Snow Depth at Twinbrook</i><br>by Violet G. Smith'), '256 KB cartridge with one saved club.<br>In the manner of <i>Baseball Stars</i>.<br>Music: <i>Take Me Out to the Ball Game</i> (1908).', picture='a188', width=80)
b.back(b.scr('g29', 236, crop=(0, 0, 160, 128), style='margin:0 auto') + '<br>There’s always next year.')
b.done()
