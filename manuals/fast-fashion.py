from booklet import *

b = Booklet('fast-fashion', 'Fast Fashion', 'Racing Sans One', '#d02c58', '#38b0c8', ink='#281428', size=22, pattern='checks')
def bars(n): return '<span style="letter-spacing:1.2pt;color:#d02c58;font-size:9pt">' + '■' * n + '</span><span style="letter-spacing:1.2pt;color:#d8c4cc;font-size:9pt">' + '■' * (5 - n) + '</span>'
def driver(face, name, words, *n):
    return f'<div class="row" style="gap:9pt;margin-bottom:5pt;align-items:center"><div style="flex:none;width:54pt">{b.img(face, 54, cls="face")}</div><div style="width:172pt;line-height:1.3"><b class="t" style="font-size:12pt">{name}</b><br>{words}</div><div style="font-size:8.2pt;line-height:1.36;flex:none;width:112pt">' + '<br>'.join(f'<span style="display:inline-block;width:32pt">{k}</span>{bars(v)}' for k, v in zip(('TOP', 'PULL', 'GRIP', 'HEFT'), n)) + '</div></div>'
def gift(shot, name, words): return b.item(shot, name, words, 36, crop=(0, 128, 16, 16))
def track(n, shot, name, words): return b.scr(shot, 172, crop=(0, 0, 160, 72), cap=f'<b class="t" style="font-size:10pt">{n}. {name}</b><br>{words}')

b.cover('title', (0, 0, 160, 124), 'Twenty karts. Nobody knows why.')

b.page('Before you put your belt on',
    p('Thank you for choosing <b>Fast Fashion</b>. Please read this booklet at a standstill.'),
    ol('The game is saved by itself after every race, and when you close the wardrobe.', 'Don’t switch off while the results are being read out.', 'Your medals, records, buttons and clothes are all in one saved game.', 'After an hour of racing, walk somewhere. It’s remarkable how slow it is.', 'Tuck in your scarf.'),
    box('This booklet shows you every track and everything that hangs in the wardrobe. It doesn’t show you what happens when all the cups are on the windowsill.', 'No secrets here!'), toc=False)
b.contents()

b.page('The street committee',
    b.side('host0', p('The street committee of Sakuragaoka has bought twenty karts. Nobody knows why. Nobody has asked, in case they have to give them back.'), width=164),
    p('So there will be racing: round the campus, along the river, down Lantern Row, up the hill where the washing hangs, and through one or two places where a kart has no business.'),
    p('There are four cups to win. There are also <b>buttons</b> lying about on the road. Whoever picks them up can buy something to wear, and whoever is well dressed drives better. It’s a fact. Ask Aya.'),
    b.item('a44', 'Mika, of the committee', '“Pick up buttons on the way, and spend them on something to wear. It helps. Clothes do.”', 56, face=True))

b.page('The controls', b.console('Steer, gift, brake', 'Go', 'Hop, drift', 'Pause', 'Gift', shot='q1b'),
    p('<b class="t">A Button.</b> Go. Keep it down, and you keep going.'), p('<b class="t">Left, right.</b> Steer. &nbsp; <b class="t">Down.</b> Brake. &nbsp; <b class="t">Up</b> or <b class="t">SELECT.</b> Use your gift.'),
    p('<b class="t">B Button.</b> A little hop. Keep it down in a bend, and you drift (page 9).'), p('<b class="t">START.</b> Pause. Then ' + key('A') + ' goes on, and ' + key('SELECT') + ' gives up the race.'))

b.page('The menu',
    b.side('menu', p('<b class="t">The cups.</b> Four races in a row, against five others. After each there are points.'), p('<b class="t">One race.</b> Any track that you like.'), p('<b class="t">Beat the clock.</b> All alone, against your own best time.'), p('<b class="t">Wardrobe.</b> See page 17.'), width=164),
    b.side('class', p('For a cup or a race you also choose how fast it goes. At <b>a stroll</b> anybody can win. At <b>a jog</b> you’ll have to try. At <b>a dash</b> they’re quicker than you, and you’ll need all your tricks.'), width=164))

b.page('On the road',
    b.screen_parts('q3e', [(1, 7, 136, 'l'), (2, 36, 132, 'b'), (3, 82, 132, 'b'), (4, 146, 132, 'r'), (5, 118, 141, 'b'), (6, 80, 62, 'r')], 206),
    b.legend((1, 'Your gift.', 'If there is one.'), (2, 'Your place,', 'and your time below it.'), (3, 'The lap.', 'There are three.'), (4, 'Buttons', 'that you’ve picked up in this race.'), (5, 'Who is where.', 'First on the left. The arrow is you.'), (6, 'The road.', 'It goes on behind the hill. Usually.')),
    box('With every button that you carry you’re a little faster, up to ten of them. Each time something hits you, two are gone.'))

b.page('A good start',
    b.side('start0', p('Three buttons light up over the road, one after the other. When they’re all gone, it’s <b>GO!</b>'), p('Press ' + key('A') + ' together with the <b>third</b> one, and keep it down. That’s a good start, and it feels like coffee.'), p('Much too early, and your wheels spin while everybody else drives off.'), width=180),
    h2('Off the road'), p('Grass, sand and snow are soft, and you’ll only go half as fast.'),
    h2('In a bend'), p('A bend pushes you outward. The faster you go, the harder it pushes. The signs with arrows tell you which way it goes, and they’re always right.'))

b.page('How to drift',
    row(b.scr('drift1', 118, cap='<b>1.</b> Steer into the bend, and<br>hop with ' + key('B') + '. Keep it down.'), b.scr('drift3', 118, cap='<b>2.</b> Hold on and keep steering.<br>Wait for the sparks.'), b.scr('driftgo', 118, cap='<b>3.</b> Let go of ' + key('B') + '.<br>Whoosh!'), gap=9),
    ul('The longer you hold it, the longer the push. A short one is better than nothing.', 'Steering <b>into</b> the bend fills it up twice as fast.', 'It only works at a fair speed. If you’re crawling, B is just a hop.', 'A hop also takes you over a puddle.'),
    b.item('a36', 'Yui', '“That was like the last page of something. I should like to read it again.”', 56, face=True))

b.page('Things on the road',
    row(b.scr('q2b', 184, crop=(0, 16, 160, 112), cap='<b class="t">Gift boxes.</b> Four abreast. Drive through one.'), b.scr('q10b', 184, crop=(0, 16, 160, 112), cap='<b class="t">Buttons.</b> A little speed now, and shopping later.'), gap=14), space(6),
    row(b.scr('q7c', 184, crop=(0, 16, 160, 112), cap='<b class="t">Pads.</b> They throw you forward.'), b.scr('q9f', 184, crop=(0, 16, 160, 112), cap='<b class="t">Puddles,</b> and whatever people have dropped.<br>You’ll spin.'), gap=14))

b.page('Gifts', row(gift('q0a', 'Coffee', 'A push. It works in the grass, too.') + gift('q1a', 'Button', 'A large one. It rolls straight ahead, and spins whoever it meets.') + gift('q2a', 'Needle', 'Finds the one in front of you.') + gift('q3a', 'Sock', 'Stays on the road behind you.'),
        gift('q4a', 'Umbrella', 'Stops the next thing that hits you. It doesn’t stay open forever.') + gift('q5a', 'Wash', 'A hot one. Everybody else shrinks for a while.') + gift('q6a', 'Ribbon', 'For a while you’re faster, and nothing can stop you.') + gift('q7a', 'Swap', 'You and the one in front change places.'), gap=14),
    box('The further back you are, the better the gifts. In first place you mostly get socks. It’s only fair.', 'Who gets what?'), p('You can carry one gift at a time. Whoever keeps a sock for the last bend has understood this game.'))

b.page('The drivers',
    driver('a31', 'Kana', 'Long hair, short straws, good hands.', 3, 3, 4, 2) + driver('a33', 'Kenji', 'Has a chart for everything.', 2, 5, 3, 3) + driver('a35', 'Yui', 'Light as a haiku. Corners like one.', 2, 4, 5, 1) + driver('a37', 'Ren', 'Steady. Smells of soup.', 4, 3, 2, 4) + driver('a39', 'Natsuki', 'One speed, and it’s all of it.', 5, 2, 2, 3))
b.more(driver('a41', 'Aya', 'Famous next year. Fast this year.', 4, 2, 4, 2) + driver('a44', 'Mika', 'Everybody’s big sister. No bad days.', 3, 4, 3, 3) + driver('a46', 'Chouchou', 'A butterfly of great weight.', 3, 2, 3, 5) + driver('a47', 'Ms. Kanzaki', 'Never late. Never early. <i>First the Moon Cup.</i>', 5, 1, 4, 3) + driver('a43', 'Old Pon', 'A tanuki. Nobody has said so. <i>First win any cup.</i>', 2, 5, 2, 5),
    p('<b>TOP</b> is the greatest speed, <b>PULL</b> how soon you get there, <b>GRIP</b> how well you hold the road. With a lot of <b>HEFT</b>, it’s the others who are pushed aside.'))

b.page('The four cups',
    grid([track(1, 'q0g', 'Cherry Avenue', 'Mind the freshmen.'), track(2, 'q1c', 'Riverside', 'Natsuki runs here every morning.'), track(3, 'q2f', 'Lantern Row', 'Narrow, sticky, full of admirers.'), track(4, 'q3c', 'Washing Line Hill', 'Brake first, fold later.'),
          track(5, 'q4c', 'Tanuki Alley', 'One of the puddles has no bottom.'), track(6, 'q5c', 'Galaxy Arcade', 'The yellow bit pulls to the left.')], 2, 3), toc='The sixteen tracks')
b.more(grid([track(7, 'q6c', 'After Lectures', 'The library shuts at six.'), track(8, 'q7d', 'The Old Bridge', 'You can’t see the other side.'), track(9, 'q8d', 'The Last Peg', 'Not one straight hem.'), track(10, 'q9d', 'Midnight Row', 'No customers, no excuses.'), track(11, 'q10d', 'Lantern River', 'They put them on the water.'), track(12, 'q11d', 'Two in the Morning', 'Old Pon likes the rain.')], 2, 7))
b.more(p('The <b>Moon Cup</b> opens when you have a medal in each of the other three.'), grid([track(13, 'q12d', 'Snow in April', 'Tires think it’s hilarious.'), track(14, 'q13d', 'High Score', 'Unbeaten since 1998.'), track(15, 'q14c', 'The Next Full Moon', 'Bring a scarf.'), track(16, 'q15d', 'Inside the Capsule', 'Try not to turn anything.')], 2, 7),
    table(['Cup', 'Tracks', 'Cup', 'Tracks'], [['<b>Button</b>', '1 to 4', '<b>Lantern</b>', '9 to 12'], ['<b>Ribbon</b>', '5 to 8', '<b>Moon</b>', '13 to 16']], small=True))

b.page('The wardrobe',
    b.side('ward', p('Press ' + key('A') + ' to buy something, and ' + key('A') + ' to put it on. You wear one thing from the upper part and one from the lower. Whatever you’ve bought is yours for good.'), width=150),
    table(['Outside', 'Buttons', 'What it’s good for'], [['Gym kit', '40', 'Quicker off the mark.'], ['Raincoat', '50', 'Puddles don’t bother it.'], ['Cloud pajamas', '60', 'You land softly: shorter spins.'], ['Party dress', '90', 'Every button counts twice.'], ['Ribbon Maid', '120', 'Coffee is served at every start.'], ['Oak armor', '150', 'Nobody pushes an oak. And it’s a bit faster.'], ['Moonveil gown', '180', 'The magic of a ribbon lasts.']], widths=[110, 52, None], small=True),
    table(['Underneath', 'Buttons', ''], [['Good cotton', '40', 'Sits well, and holds the road better.'], ['Sports set', '60', 'Supportive. Speeds up well.'], ['A matching set', '200', 'Nobody sees it. You know. Everything goes better on the <b>last lap</b>.']], widths=[110, 52, None], small=True))

b.page('Points, medals, buttons',
    table(['Place', '1st', '2nd', '3rd', '4th', '5th', '6th'], [['Points in a cup', 9, 6, 4, 3, 2, 1], ['Buttons on top', 20, 12, 8, 4, 2, '-']], widths=[104, 46, 46, 46, 46, 46, 46], center=(1, 2, 3, 4, 5, 6)), space(3),
    p('Points are counted over four races. The first three get a medal, and more buttons: <b>50</b> for gold, <b>30</b> for silver, <b>15</b> for bronze. Everything you pick up on the way is yours as well, as long as you finish.'),
    p('Each speed has its own medals. A real champion has twelve gold ones.'),
    b.side('dr6', p('Whoever knows a track best always turns up for it, and has something to say before and after. You’ll like it better if you’ve won.'), width=130),
    box('Third is a medal. A medal is a brooch with ambition.', 'Mika says:'))

b.page('Questions from the back row',
    h2('Where is Old Pon?'), p('He only joins in when you’ve won gold in one of the first three cups. Any speed will do. Ms. Kanzaki waits for a medal in the Moon Cup.'),
    h2('I was first, and now I’m not!'), p('That was the swap. Somebody else has your place now, and you have theirs. It’s nothing personal. It was a little personal.'),
    h2('Why am I so small?'), p('Somebody has run a hot wash. It comes out again after a few seconds.'),
    h2('What’s this flying round the bend?'), p('A needle. An open umbrella stops it, and so does a ribbon. Nothing else does.'),
    h2('I’ve got nothing on my records page!'), p('Only races against the clock count for that. There are no gifts from others there: every box has coffee in it.'))

b.page('Hints from the pit lane',
    ul('Drift on every long bend. On the short ones, just steer.', 'Don’t shoot at once. A needle is worth most on the last straight.', 'Keep a sock behind you if somebody close by has a needle.', 'At a dash you can’t win on speed. Use pads, coffee and a good start.', 'A light driver should stay away from Chouchou.', 'Buy the party dress early, and it pays for the others.', 'In the rain, wear a raincoat. People forget that.', 'There’s no shame in a stroll. Medals from a stroll open the Moon Cup, too.'),
    b.item('a42', 'Aya', '“It’s the shoes, babe. It’s always the shoes.”', 56, face=True))

b.page('My best times', p('From BEAT THE CLOCK. Write in pencil.'), '<div style="display:flex;gap:12pt">' + ''.join(table(['Track', 'Time', 'Who'], [[f'<div style="height:13pt;white-space:nowrap">{t}</div>', '', ''] for t in part], widths=[90, 44, None], small=True) for part in (['Cherry Avenue', 'Riverside', 'Lantern Row', 'Washing Line Hill', 'Tanuki Alley', 'Galaxy Arcade', 'After Lectures', 'The Old Bridge'], ['The Last Peg', 'Midnight Row', 'Lantern River', 'Two in the Morn.', 'Snow in April', 'High Score', 'Next Full Moon', 'The Capsule'])) + '</div>')
b.page('The windowsill', p('Where the cups go. Color them in: gold, silver or bronze.'),
    table(['', 'A stroll', 'A jog', 'A dash'], [[f'<b>{c} Cup</b>'] + ['<svg width="44" height="58" viewBox="0 0 44 58" style="margin:3pt 0"><path d="M10 5H34V20Q34 34 22 34Q10 34 10 20ZM10 10H3Q3 24 12 25M34 10H41Q41 24 32 25M22 34V44M13 52H31V44H13Z" fill="#fff" stroke="#d02c58" stroke-width="2"/></svg>'] * 3 for c in ('Button', 'Ribbon', 'Lantern', 'Moon')], widths=[100, 94, 94, 94], center=(1, 2, 3)))

b.credits(p('With the people of <i>Hand-Me-Downs</i> by Kikawara'), '256 KB cartridge with one saved game.<br>In the manner of <i>Mario Kart</i>.', picture='a43', width=80)
b.back(b.scr('q14h', 236, crop=(0, 0, 160, 128), style='margin:0 auto') + '<br>Last one there does the washing.')
b.done()
