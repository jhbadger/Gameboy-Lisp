from booklet import *

b = Booklet('matching-pair', 'Matching Pair', 'Fredoka', '#e8568c', '#2f7fd0', ink='#2a1c3c', size=20, pattern='dots')

b.cover('a308', (0, 0, 160, 114), 'A tennis story with clothes in it')

b.page('Before you play',
    p('Thank you for choosing <b>Matching Pair</b>. Please read this booklet before you go on court. Then wash your hands, tie your laces, and keep the booklet with your socks, where you will find it again.'),
    ol('The bed is where the game is saved. Lie down before you switch off, or whatever you did since the last time is lost.',
       'Don’t switch the power off while the game is being saved. Wait for the word SAVED.',
       'There is room for one saved game. If you begin a new one, the first night’s sleep takes the place of the old one.',
       'After an hour of play, rest for ten minutes. Ren does, now that somebody has told him to.',
       'Always shake hands afterward, also with the Game Boy.'),
    box('This booklet tells you how the story begins and how to play. It doesn’t tell you how it ends, or who is under the hat.', 'No secrets here!'), toc=False)
b.contents()

b.page('The story',
    b.side('flat', p('It’s Monday, it’s spring, and there is a notice on the avenue in Sakuragaoka.'), p('<b>THE LANTERN CUP.<br>Mixed doubles, on festival night, by the river.</b>'), width=180),
    p('Kana is nineteen and played tennis for one term, when she was fourteen. It was mostly bending down. What she has is an older sister, and from her a pink gym shirt, blue gym shorts, plimsolls one size too large, and a racket with MIKA on the handle.'),
    p('Ren Saeki coaches the tennis club. He is the best player in town, and he has just lost another partner, because he runs for every ball on the court, hers too.'),
    p('To enter the Cup, both of them must be on the club ladder. There are five rungs, and on each of them stands somebody Kana likes.'),
    p('<b>Put on something that goes together, and start climbing!</b>'))

b.more(b.item('a5', 'Ren Saeki', 'He needs somebody who will tell him when to stop.', 58, face=True), b.item('a1', 'Kana', 'That’s you. She has been a wall for six years and would like to be a player.', 58, face=True),
    b.item('a14', 'Mika', 'Kana’s big sister. If you don’t know where to go, ask her. She labels things.', 58, face=True),
    b.item('a20', 'Aya', 'She knows what you have on under it. She has never been seen with a hair out of place.', 58, face=True),
    box('Clothes in this game are not just for looking at. Each piece changes how Kana plays, and pieces that belong together do more than pieces that don’t. That goes for what nobody sees as well.', 'Why “Matching Pair”?'))

b.page('The controls', b.console('Walk, run, aim', 'Talk, topspin', 'No, slice', 'Mirror', '', shot='kenr10'),
    table(['', 'In town', 'On the court'], [
        ['Control Pad', 'Walk. Choose from a list.', 'Run. Once Kana winds up, aim.'],
        [key('A'), 'Talk, look at something, say yes.', 'Topspin. Throw the ball up, and serve.'],
        [key('B'), 'Say no. Leave a shop or the mirror.', 'Slice.'],
        [key('START'), 'The mirror: see and change your clothes.', '']], widths=[76, 150, None]))

b.page('Starting the game',
    b.side('title', p('Switch on the power. When the title appears, choose with the Control Pad, and press ' + key('A') + ' or ' + key('START') + '.'),
        p('<b class="t">CONTINUE</b><br>Go on in the morning after you last saved.'), p('<b class="t">NEW GAME</b><br>Begin again on that Monday, with ¥1,000 and the hand-me-downs.'), width=170),
    b.side('bed', h2('Saving'), p('Stand in front of a bed at home and press ' + key('A') + '. Say YES to Mika’s old quilt. Your clothes, your yen, your level and how far you have come are all kept.'), width=170))

b.page('Around town',
    b.side('campus', p('Walk up to people and press ' + key('A') + '. In shops, talk to them across the counter. A small red arrow means that there is more to read.'), p('When somebody asks you something, choose YES or NO. Asking you for a match is how the story goes on.'), width=165),
    b.side('avenue', p('Doors open when you walk into them. The avenue leads right to the campus, and over the bridge to the river.'), p('People move about as the story goes on, and nearly everybody has something new to say.'), width=160),
    box('Ask Mika at home, or Ren on the campus court. They know who is next.', 'Lost?'))

b.page('Map of Sakuragaoka',
    row(b.scr('a287', 186, cap='<b>The avenue</b>'), b.scr('a288', 186, cap='<b>The campus</b>'), gap=12),
    table(None, [['<b>Home</b>', 'Mika, the beds, the mirror', '<b>2nd</b>', 'Goro’s second-hand clothes'], ['<b>Mart</b>', 'Drinks, and later fried chicken', '<b>Gems</b>', 'Kiki’s things for hair and feet'],
        ['<b>Game</b>', 'The arcade; look for Kenji', '<b>Petal</b>', 'Ms. Kanzaki’s boutique'], ['<b>Cafe</b>', 'Chouchou’s maid café', '<b>Hinode</b>', 'Mrs. Hino’s diner'],
        ['<b>Library</b>', 'Yui, being quiet', '<b>Lab</b>', 'Prof. Kuroda explains spin']], widths=[48, 142, 48, None], small=True), toc='Map of Sakuragaoka')

b.page('On the court',
    b.screen_parts('kenr10', [(1, 14, 5, 'l'), (2, 28, 12, 't'), (3, 134, 5, 'r'), (4, 84, 45, 'r'), (5, 106, 120, 'r')], 226),
    b.legend((1, 'Name and games.', 'Two or three games win the match, depending on whom you play.'), (2, 'Points and star meter.', '15, 30, 40, game, and deuce, as in real tennis. A full meter means that a star shot is ready.'),
             (3, 'The other side.', 'They have a meter too.'), (4, 'The shadow of the ball.', 'Watch it: that is where the ball really is.'), (5, 'Kana.', '')))

b.page('Four shots',
    table(['Press', 'Shot', 'What it does'], [[key('A'), '<b>Topspin</b>', 'Fast. It dips, and leaps up after it bounces.'], [key('B'), '<b>Slice</b>', 'Slow. It floats, and hardly rises at all.'],
        [key('A') + ' then ' + key('B'), '<b>Lob</b>', 'High and deep, over somebody at the net.'], [key('B') + ' then ' + key('A'), '<b>Drop shot</b>', 'Just over the net. Cruel to people who stand far back.']], widths=[78, 76, None]),
    b.side('kenr12', h2('Charge!'), p('Get to where the ball is going, and press early. Kana winds up, and the longer she waits like that, the harder she hits.'), p('While she waits, the Control Pad aims: left, right, deep or short.'), width=160),
    h2('Smash'), p('Is a high ball coming down? Stand under it and press ' + key('A') + '. Kenji says that lobs always come down in the end.'))

b.page('Serves and doubles',
    b.side('dubr22', h2('Serving'), p('Press ' + key('A') + ' to throw the ball up, and ' + key('A') + ' again to hit it. The best moment is when the ball is at the top. Too late, and it goes into the net. Left and right aim, and ' + key('B') + ' hits a slower ball that bends.'), p('Two faults, and the point is gone.'), width=170),
    b.side('dubr24', h2('Doubles with Ren'), p('In the Lantern Cup there are two of you. When you wind up for a ball, that’s Kana shouting <b>MINE!</b>, and Ren stays out of it.'), p('If you don’t, he takes whatever he can reach.'), width=170),
    p('You share one star meter, and the four of you take turns to serve.'))

b.page('Star shots',
    b.side('kenr22', p('Every shot you hit fills the star meter a little. The higher your <b>Heart</b>, the faster it goes.'), p('When it’s full, play a shot with a full charge. You’ll hear when she is ready. Let it fly!'), width=170),
    p('Which star shot it is depends on what Kana wears. A full outfit has its own:'),
    table(['Star shot', 'What it does'], [['<b>Comet</b>', 'Straight, and very fast.'], ['<b>Swerve</b>', 'Bends in the air when it’s too late to change your mind.'], ['<b>Petals</b>', 'Whoever stands in it is dazed for a moment.'], ['<b>Skid</b>', 'Hardly leaves the ground again.']], widths=[90, None]),
    box('Others have star shots as well. When their meter is full, stand well back.'))

b.page('In the mirror',
    b.screen_parts('mirror2', [(1, 20, 4, 'l'), (2, 60, 44, 'l'), (3, 139, 60, 'r'), (4, 30, 108, 'l'), (5, 30, 116, 'b')], 212),
    b.legend((1, 'What you’re choosing.', 'Left and right go through the eight kinds.'), (2, 'What you own.', key('A') + ' puts it on. A heart marks what you wear.'), (3, 'How it looks.', ''),
             (4, 'Your five numbers,', 'with + or - if they would change.'), (5, 'What goes together,', 'if anything does.')))

b.page('Five numbers',
    table(['', 'Number', 'What it’s good for'], [['<b>P</b>', 'Power', 'Harder shots.'], ['<b>S</b>', 'Speed', 'You get to more balls.'], ['<b>C</b>', 'Control', 'Shots go where you aim, and serves go in.'], ['<b>V</b>', 'Spin', 'Topspin leaps more, slices stay lower.'], ['<b>H</b>', 'Heart', 'The star meter fills faster, and isn’t empty at the start.']], widths=[24, 70, None]),
    h2('Growing better'), p('Matches and practice bring experience. At each new level you choose which number goes up.'),
    b.side('dr3', h2('Practice'), p('On the campus, Ren hits long rallies with you, and a second-year has painted marks to aim at. Three misses and it’s over. It pays a little, too.'), width=140),
    box('You can wear eight things: racket, top, bottom, shoes, socks, hair, bra and knickers.'))

b.page('A matching pair',
    b.side('mbra', p('A top, a skirt, shoes and something for the hair from the same outfit give a bonus of their own, and many bring a star shot.'), p('A bra and knickers that match give a bonus too. And they do one more thing.'), width=170),
    box('Whenever a game can be won or lost with the next point, all five numbers go up by two, and the star meter is at least half full. The screen says <b>YOU MATCH. YOU KNOW.</b>', 'CALM.'),
    b.item('a19', 'Aya explains', '“It’s not for anybody. Even if nobody else can see, you know yourself. You walk about all day, knowing. And then it’s match point, and your knees go, and there it is. You match.”', 58, face=True))

b.page('The shops',
    b.item('a22', 'Goro — 2nd', 'Second-hand rackets and clothes with one owner already. The cheapest, and the largest choice.', 42, face=True), b.item('a24', 'Kiki — Gems', 'Bows, visors, clips and socks. Everything sparkles.', 42, face=True),
    b.item('a27', 'Ms. Kanzaki — Petal', 'Costs too much, and is worth it. You may touch the clothes.', 42, face=True),
    b.side('s0', p('In a shop you see Kana in whatever you look at, and how the numbers would change, before you pay. New things come in as the story goes on.'), width=132),
    b.side('g2', p('<b class="t">Miracle Gacha.</b> It isn’t plugged into anything. For ¥100 you get a sweet, or something that no shop sells.'), width=132, crop=(0, 48, 160, 96)))

b.page('Before a match',
    p('What you eat or drink lasts for one match. You can have only one thing at a time.'),
    b.item('a29', 'Dragon Volt, ¥150', 'From Moe at the mart. Half a star meter at the start.', 48, face=True), b.item('a17', 'Fried chicken, ¥200', 'Natsuki makes it, on some days, also at the mart. Three more Power.', 48, face=True),
    b.item('a25', 'Okonomiyaki, ¥300', 'At Mrs. Hino’s diner. You’ll run on it: three more Speed.', 48, face=True),
    h2('If you lose'), p('Nothing is taken away. Listen to what they tell you, because everybody gives away how to beat them. Then practise, change your clothes, and ask again.'),
    box('People you’ve beaten are glad to play again later, and there’s a little prize money each time.', 'Rematch!'))

b.page('The club ladder',
    b.item('a8', '1. Kenji Ota', 'Rooftop court. He gets everything back, high and slow, and says sorry.', 46, face=True), b.item('a10', '2. Yui', 'Garden court. She doesn’t like hitting it. She likes where it lands.', 46, face=True),
    b.item('a13', '3. Mika', 'Clay court by the river. Did nobody tell you that she was captain at school?', 46, face=True), b.item('a16', '4. Natsuki', 'Grass court. Fast, and in a hurry. Make her stop.', 46, face=True),
    b.item('a21', '5. Aya', 'The runway. She doesn’t lose, babe. There will be people watching.', 46, face=True), b.item(None, 'And above them?', 'Somebody has to be at the top of the ladder. You’ve met him.', 46))

b.page('Hints from your friends',
    ul('Press early, not late. An early slice beats a late smash.', 'After every shot, go back to the middle.', 'Hit the ball to where they are not. Then hit it back to where they were.', 'Somebody who stands far back hates a drop shot. Somebody at the net hates a lob.',
       'White knickers from Goro cost ¥300 and match what you started with. It’s the cheapest calm in town.', 'Talk to Aya on the campus once you’ve beaten Kenji. She has something for you.', 'A whole outfit of cheap clothes can be better than one expensive thing.', 'Money left over? Talk to the machine.'),
    b.item('a26', 'Mrs. Sato', '“Socks and shoes, dear, tops and bottoms: things that belong together know it.”', 50, face=True))

b.page('Questions for Mika', h2('I keep missing the ball.'), p('You’re running after it. Look where it will bounce, go there first, and then press. And buy some shoes.'),
    h2('My shots go out.'), p('More Control helps. So does aiming a little less: if you don’t hold the pad, the ball goes to the middle.'), h2('My star shot won’t come.'), p('The meter must be full, and you must wind up for long enough. Lobs and drop shots can’t be star shots.'),
    h2('What if I never wear the same outfit twice?'), p('Then come and see me. I’ve got labels.'), b.item('a13', 'Mika', '“Have you got a hanky?”', 50, face=True))

b.page('Match book', p('Yui writes everything down. So can you.'), lines(12, ['Against', 'What I wore', 'Score', 'Remarks'], [80, 110, 50, 140], ['Kenji', 'gym things', '2 – 1', 'he said sorry']))

b.credits('<p>With the people of <i>Hand-Me-Downs: A Pick Your Path</i><br>by Kikawara</p>', '256 KB cartridge with one saved game.', picture='a312', width=170, crop=(0, 0, 160, 90))
b.back(b.img('dubr20', 300) + 'You can’t see everything that matches,<br>you know.')
b.done()
