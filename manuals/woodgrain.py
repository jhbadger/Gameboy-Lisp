from booklet import *

b = Booklet('woodgrain', 'Woodgrain', 'Righteous', '#8a4a20', '#f09030', ink='#281810', size=23, upper=False, pattern='wood')
A, B, ST, SE = key('A'), key('B'), key('START'), key('SELECT')
def game(title, cover, after, year, host, face, quote, aim, keys, shots, tab, more, toc=True):
    b.page(title,
        row(b.scr(cover, 178, crop=(0, 0, 160, 105)), '<div>' + b.item(face, host, quote, 46, face=True) + f'<div style="margin-top:7pt;font-size:8.5pt;opacity:.75">After <i>{after}</i> ({year})</div></div>', gap=12, widths=['184pt', None]),
        space(4), p(aim), table(None, keys, widths=[92, None], small=True), *more[:1])
    b.more(row(*[b.scr(n, 184, cap=c) for n, c in shots], gap=14), space(3), table(['What it pays', ''], tab, widths=[230, None], small=True), *more[1:])

b.cover('s0', (0, 0, 160, 104), 'Ten small games and one big wooden front')

b.page('Before you push it in',
    p('Thank you for choosing <b>Woodgrain</b>. Please read this booklet first. In 1977 everybody did, because the pictures on the screen didn’t tell you what they were.'),
    ol('This cartridge is for the Game Boy Color only.', 'It saves your scores, your initials and your crowns after each game. Don’t switch off while the results are coming.', 'A game you’ve begun isn’t saved. You can pause it, though, and the Game Boy is patient.', 'Don’t blow into the cartridge. It never helped. We all did it anyway.', 'Ten games are ten reasons to stay up. Look at a clock between them.'),
    box('You’ll find out here how all ten games work, and what everything in them is worth. Getting good at them was never in any booklet.', 'No secrets here!'), toc=False)
b.contents()

b.page('Behind the freezer',
    b.side('s1', p('Old Pon found a machine behind the freezer. It’s from 1977, and the front is wood. There were ten cartridges with it, and the labels had all fallen off.'), p('So nobody knew what was in them.'), width=176),
    p('Kana, Tamsin and their friends each took one home to find out. Then it got a bit out of hand. By now they’re <b>in</b> them, and every one of them holds the best score in their own game.'),
    p('There’s room for three scores on each cartridge. Theirs are on there already. You know what to do.'),
    b.item('a027', 'Old Pon', '“They don’t make them with wood now.”', 52, face=True))

b.page('The controls', b.console('Move', 'The main thing', 'The other thing', 'Pause', 'How to play', shot='A01'),
    table(None, [['Control Pad', 'Runs, steers, aims. On the shelf, goes to the next cartridge.'], [A, 'Jump, fire, flap, throw, drive. It’s always the one you need.'], [B, 'Only two games use it. From the shelf it takes you to the title.'], [ST, 'Pause, in every game. ' + ST + ' again goes on, and ' + SE + ' gives up.'], [SE, 'On the shelf: hear again how this game works.']], widths=[76, None], small=True),
    p('Every game is for <b>one</b> player. Where the old one wanted two or four people on one sofa, the Game Boy plays the others. It doesn’t eat your crisps.'))

b.page('The shelf and the scores',
    b.side('cov7', p('Left and right go through the ten cartridges. ' + A + ' plays the one you see.'), p('Below the picture are its <b>three best scores</b>. At first they belong to the one who’s in the game, and to two friends.'), width=154),
    b.side('res', p('If you’re among the best, write your initials. Up and down change a letter, ' + A + ' goes to the next.'), p('And if you’re <b>the</b> best, the cartridge gets a <b>crown</b>. Nobody can take it away again, not even you.'), width=154),
    box('Ten games, ten crowns. We aren’t saying what happens then. Bring a clean shirt.'))

b.page('What was it, in 1977?', p('Each of the ten is somebody’s thank-you letter to an old game for the Atari 2600. Maybe somebody in your family still has one in the attic.'),
    table(['On this cartridge', 'After', 'Who’s in it', 'To beat'], [[f'<b>{t}</b>', f'<i>{a}</i>', h, s] for t, a, h, s in [('Zipper Jungle', 'Pitfall!', 'Kana', '24,000'), ('Biscuit Tanks', 'Combat', 'Ren', '9,000'), ('Five Floors Up', 'Kung-Fu Master', 'Natsuki', '20,000'), ('Lantern Prix', 'Pole Position', 'Aya', '30,000'), ('Gingerbread War', 'Warlords', 'Tamsin', '9,000'), ('Snowed Under', 'H.E.R.O.', 'Tim', '12,000'), ('Moths!', 'Space Invaders', 'Mika', '4,000'), ('Gull Joust', 'Joust', 'Kerensa', '12,000'), ('Wool Rush', 'Stampede', 'Fergus', '3,000'), ('Button Berserk', 'Berzerk', 'Kenji', '5,000')]], widths=[116, 106, 76, None]),
    p('The rules are close to the old ones. The pictures aren’t. In those days a dragon looked like a duck, and everybody agreed that it was a dragon.'),
    p('All of them but one <b>go on</b> until you run out of lives or time, and get harder on the way. Only the jungle has an end.'))

game('Zipper Jungle', 'cov0', 'Pitfall!', 1982, 'Kana', 'a001', '“Twenty minutes. I packed a sandwich.”',
    'There are <b>32 treasures</b> in a forest of 256 screens. You have three lives and twenty minutes. The forest is a ring: if you walk far enough, you’re home again.',
    [['Left, right', 'Run'], [A, 'Jump, also onto a vine, and off it with a hop'], ['Down', 'Climb down a ladder, or let go of a vine'], ['Up', 'Climb up. Step off with left or right']],
    [('A04', 'Zippers. Stand on one while it’s shut.'), ('A14', 'Golden scissors! And tar before them.')],
    [['Silver thread, golden scissors', '2,000 and 3,000'], ['A thimble with a crown, the golden button', '4,000 and 5,000'], ['All 32: for each second you have left', '5'], ['Hit by a spool, or fallen into the cellar', '100 less. You start with 2,000']],
    (ul('<b>The cellar</b> is a shortcut. One screen down there is three up here. But there are brick walls, and a safety pin with a temper.'), ul('<b>Spools</b> only cost points. Irons, tape measures, water, tar and open zippers cost a life.', 'Some of the tar comes and goes. Wait, and run when it’s shut.', 'The treasure is always on the right. You can walk left, too. Some people swear by it.')))

game('Biscuit Tanks', 'cov1', 'Combat', 1977, 'Ren', 'a008', '“I made a tank from a biscuit tin. Then everybody wanted one.”',
    'You against one friend, in a room full of boxes. Whoever lands <b>five hits</b> first wins the match. After 90 seconds it’s over anyway, and more hits win.',
    [['Left, right', 'Turn'], ['Up, down', 'Drive, back up'], [A, 'Fire. One shot at a time']],
    [('b02', 'You’re the blue one, on the left.'), ('b35', 'A long shot around a corner.')],
    [['A hit in the first match', '100, and 50 more in each later match'], ['A match you’ve won', '500, and 200 for each hit you’re ahead']],
    (p('Losing a match costs one of your three lives. A draw is played again.') + p('Your opponents, in order: <b>Bea, Dale, Mika, Kiki, Yui, Morwenna, Aya</b> and <b>Kenji</b>. Each one thinks faster than the one before. After Kenji they all come back, and they’ve been practicing.'), ul('In some rooms shots <b>bounce</b>. That’s good for hitting somebody behind a box, and for hitting yourself a little later.', 'Drive up to a corner, turn first, and then come out.', 'Nobody can shoot sideways. If you’re beside them, you’re safe.')))

game('Five Floors Up', 'cov2', 'Kung-Fu Master', 1984, 'Natsuki', 'a022', '“Five floors. Good, I need the exercise.”',
    'Ren went up to buy one tie, and the shop dummies won’t let him leave. Fight through all <b>five floors</b> of the department store, and past a manager on each.',
    [[A, 'Punch. Short, and worth more'], [B, 'Kick. Longer'], ['Up, down', 'Jump, duck'], ['Left, right', 'Walk. When they hug you, wriggle fast!']],
    [('C04', 'A hatter. Look out for the hats.'), ('C15', 'The manager’s strength is at the top right.')],
    [['Dummy: punched, kicked', '200, 100'], ['Wind-up bear, hatter', '300, 500'], ['A hat out of the air', '20'], ['A manager', '2,000 for each floor you’re up'], ['Each second left, and your strength', '10, and 20 a bar'], ['Ren', '5,000. He says he’s worth more']],
    (p('Your strength is at the top left, and a floor manager’s at the top right. There’s a clock, too: 150 seconds for each floor.'), ul('The <b>hatter</b> has to be hit twice. Hats fly high or low: duck, or jump.', 'The <b>bears</b> are small. Duck, and hit them from down there.', 'Managers parry. Hit, step back, and hit again when they’ve just swung.', 'You get a life for every 40,000, if you’ve lost one.')))

game('Lantern Prix', 'cov3', 'Pole Position', 1982, 'Aya', 'a011', '“Passing people pays. Hitting them doesn’t. I know, it’s unfair.”',
    'Four courses with four laps each, against the clock. The first lap is for <b>qualifying</b>: the faster it is, the bigger the bonus. Then it’s a race.',
    [[A, 'The pedal. Keep it down'], [B, 'The brake'], ['Up, down', 'High gear, low gear'], ['Left, right', 'Steer']],
    [('D19', 'L and H are the gears. T is your time.'), ('D20', 'Passed! Fifty points, and a wave.')],
    [['Every little bit of road', '10'], ['Somebody passed', '50'], ['Each second left after lap one', '100, up to 30 seconds'], ['Each second left at the flag', '50']],
    (p('There are no lives here. When the clock says zero, that’s it.'),
     ul('Start in the <b>low</b> gear, and go up when it won’t go any faster. If you crash, go back down.', 'Every lap gives you more <b>time</b>, but each time a bit less.', 'In a bend the kart is pushed to the outside. Get to the inside before it starts.', 'The grass is slow, and the lanterns are harder than they look.')))

game('Gingerbread War', 'cov4', 'Warlords', 1981, 'Tamsin', 'a028', '“Four gingerbread houses, one hot currant. Keep it out of yours.”',
    'Your house is at the <b>bottom left</b>, and somebody sits in each of the others. The currant eats bricks. If it gets to the middle of a house, that house is crumbs. The last one standing wins.',
    [['Arrows', 'Walk your baking tray around the house'], ['Hold ' + A, 'Catch the currant'], ['Let go of ' + A, 'Throw it, away from the house']],
    [('e26', 'Two currants by now. It gets busy.'), ('e37', 'One house is crumbs already.')],
    [['A brick of somebody else’s', '20'], ['A house that falls because of you', '500'], ['A house that falls anyway', '200'], ['Last one standing', '1,000, 200 for each round before, and 50 for each brick you’ve kept']],
    (p('Don’t hold it for long. It’s <b>hot</b>, and after less than two seconds it’s off by itself.'), ul('The longer a round takes, the more currants there are, and the faster.', 'A currant that bounces off your tray counts as yours. Then it’s <b>your</b> 500 when it lands.', 'Stay near the corner of your path. From there it’s the same way to both sides.', 'You have three lives: that’s three times crumbs.')))

game('Snowed Under', 'cov5', 'H.E.R.O.', 1984, 'Tim', 'a032', '“Somebody follows a rabbit down the old mine EVERY time it snows.”',
    'Fly down the mine, and bring out whoever is lost at the bottom. Each of the <b>20 levels</b> goes deeper than the one before.',
    [['Hold up', 'Fly. Let go, and you sink'], ['Left, right', 'Walk, or drift'], ['Hold ' + A, 'The lamp beam. It chases off animals'], ['Down, on the ground', 'Lay a firecracker. And step BACK']],
    [('f12', 'Lit! Now be somewhere else.'), ('f37', 'You’ve touched a lantern. Lights out.')],
    [['Spider, bat or snake', '50'], ['A wall of rubble', '75'], ['Somebody found', '1,000'], ['What’s left of the battery', '20 for each bit'], ['A firecracker you still have', '50']],
    (p('At the bottom you see your score, the <b>battery</b> from 99 down, and your six <b>firecrackers</b>.'), ul('The beam melts rubble too, but it takes a while, and it drinks the battery.', '<b>Glowing</b> rock burns. A short touch is all right. A nap isn’t.', 'When it’s dark, a firecracker lights the place up for a moment. So does leaving the room.', 'You get a life for every 10,000.')))

game('Moths!', 'cov6', 'Space Invaders', 1980, 'Mika', 'a005', '“Moths! And they’re after Kana’s jumpers!”',
    '<b>Thirty-two moths</b> come down from the lamps, a little lower each time they reach the side. Get them all before they get to the floor.',
    [['Left, right', 'Run'], [A, 'Throw a mothball. One at a time']],
    [('g14', 'Shoot up the middle, and both sides are near.'), ('g27', 'The luna moth, at the very top.')],
    [['The two lower rows', '10 each'], ['The blue row, the orange row', '20 and 30'], ['The luna moth', '50 to 300. She doesn’t say']],
    (p('The four <b>jumpers</b> keep the dust off you. They get holes, from above and from below. Eight, and there’s no more jumper. That’s wool for you.'), ul('The fewer there are, the <b>faster</b> they come. The last one is in a real hurry.', 'If one of them reaches the floor, it’s all over, however many lives you have.', 'You can hit the falling dust.', 'Take a whole column at the side first. Then they have further to go before they turn.', 'At 1,500 you get another life, once.')))

game('Gull Joust', 'cov7', 'Joust', 1982, 'Kerensa', 'a035', '“The gulls here let you ride them if you’ve got chips.”',
    'Gnomes on cormorants are after you. When two riders meet, whoever is <b>higher</b> wins. The other falls off, and leaves an egg.',
    [[A, 'Flap. Again, and again'], ['Left, right', 'Lean that way'], ['Out at the side', 'And in again at the other']],
    [('h33', 'Higher! That one’s yours.'), ('h38', 'Two eggs. Get them before they hatch.')],
    [['A gnome: the first kind, second, third', '500, 750, 1,500'], ['Eggs, one after another', '250, 500, 750, 1,000'], ['An egg caught in the air', '500 more'], ['The pelican', '1,000. Only from above'], ['A wave without falling', '1,000']],
    (p('Your gull is heavy. It takes time to get up, to turn and to stop. Flap early.'), ul('Out of an egg comes a <b>better</b> gnome than the one who was in there.', 'Stay out of the <b>water</b>. There’s a claw.', 'If you take too long, the <b>pelican</b> comes. Get above it, or get away.', 'Wait on a high deck, and let them come to you.', 'You get a life for every 20,000.')))

game('Wool Rush', 'cov8', 'Stampede', 1981, 'Fergus', 'a044', '“The gate’s open and the whole flock’s away! Hup, pony!”',
    'The sheep run in <b>six lanes</b>, and your pony is a bit faster than all of them. Rope them before they’re behind you. <b>Three that get away</b>, and it’s over.',
    [['Up, down', 'One lane up or down'], [A, 'Throw the rope, straight ahead']],
    [('i02', 'The rope reaches about half a screen.'), ('i29', 'Too many. Which one is behind you first?')],
    [['White', '10. Good sheep'], ['Brown', '20. A bit slower'], ['With yellow horns', '50. Changes lanes'], ['Black', '100. Slow, and stops to eat']],
    (p('If you ride right up to one in your own lane, it gets a fright and <b>runs on</b> a bit. That way you can keep a few of them in front of you until you have time.'), ul('While the rope is out, you can’t change lanes. So don’t throw it at nothing.', 'The <b>stones</b> stop you. That’s worse than it sounds.', 'The sheep furthest to the left comes first. Always.', 'Each 1,000 points forgives you one that got away.')))

game('Button Berserk', 'cov9', 'Berzerk', 1980, 'Kenji', 'a015', '“The robots that sweep the arcade think I’m dirt!”',
    'Rooms without end, and robots in all of them. Sweep them up before they sweep you, and leave by any door that’s open.',
    [['Arrows', 'Run, in eight directions'], [A, 'Shoot the way you’re looking']],
    [('j31', 'One less. That was the sound of it.'), ('J04', 'Hello! Hello!')],
    [['A robot', '50, however it happened'], ['A whole room', '10 more for each robot it had']],
    (p('<b>The walls are live.</b> Don’t touch them, not even a bit. The robots don’t know that. They walk into the walls, into each other, and into each other’s shots.'), ul('If you stay too long, <b>the button</b> comes in. It smiles, it hops, and it goes through walls. You can’t hurt it. Go.', 'It takes about 18 seconds at first, and a second less in each room.', 'The button sweeps up robots, too. That’s the only nice thing about it.', 'The robots only shoot straight. Stay where they’d have to shoot at an angle. You can, and they can’t.', 'At 5,000 you get another life, once.')))

b.page('Questions from the sofa',
    h2('I got a crown, and then somebody beat me!'), p('You beat yourself. The crown stays.'),
    h2('Which one is the easiest?'), p('Look at the scores to beat. But what’s easy for you is hard for your sister. Try all ten before you decide that you’re bad at this.'),
    h2('How do I stop in the middle?'), p('Press ' + ST + ', then ' + SE + '. Your score still counts.'),
    h2('What was that button for, again?'), p('Press ' + SE + ' on the shelf, and they’ll tell you once more. They love it.'),
    h2('The picture flickers!'), p('That’s blinking. It means that nobody can hurt you for a moment, or that somebody just has.'))

b.page('My ten crowns', p('Draw one for every game where your name’s at the top.'), lines(11, ['Game', 'To beat', 'My best', 'Crown'], [140, 74, 110, None], ['Zipper Jungle', '24,000', '', '']).replace('<td></td><td></td><td></td><td></td>', '{}').replace('<tr>{}</tr>', '{}') .format(*[f'<tr><td><i>{t}</i></td><td><i>{s}</i></td><td></td><td></td></tr>' for t, s in [('Biscuit Tanks', '9,000'), ('Five Floors Up', '20,000'), ('Lantern Prix', '30,000'), ('Gingerbread War', '9,000'), ('Snowed Under', '12,000'), ('Moths!', '4,000'), ('Gull Joust', '12,000'), ('Wool Rush', '3,000'), ('Button Berserk', '5,000'), ('<b>All ten</b>', '')]]))
b.more(h2('House rules'), p('Who’s next, who has to fetch the drinks, and how many goes each. Write it down. It saves arguments.'), lines(13, ['Rule', 'Signed by'], [270, None], ['Whoever loses to the cats feeds the cats', 'everybody']))
b.credits(p('With Kana and friends from <i>Hand-Me-Downs</i> by Kikawara,<br>and Tamsin and friends from <i>Snow Depth at Twinbrook</i><br>by Violet G. Smith'), '1 MB cartridge that remembers thirty scores.<br>With respect to ten games for the Atari 2600, and the people who<br>fitted them into next to nothing.', picture='a027', width=80)
b.back(b.scr('h33', 236, crop=(0, 0, 160, 128), style='margin:0 auto') + '<br>There’s a switch at the back. It just likes the click.')
b.done()
