from booklet import *

b = Booklet('hem-and-haw', 'Hem & Haw', 'Luckiest Guy', '#e0457b', '#f0b83c', ink='#33202e', size=22, pattern='dots')
def foe(face, name, words): return b.item(face, name, words, 40)
A, B = key('A'), key('B')
def label(t): return f'<span style="border:1.4pt solid #33202e;background:#fff;padding:1pt 5pt;font-size:8.5pt;letter-spacing:.6pt;white-space:nowrap"><b>{t}</b></span>'
def notes(s): return ' '.join(f'<span style="display:inline-block;width:13pt;height:13pt;border-radius:7pt;background:{"#f0b83c" if c == "A" else "#e0457b"};color:{"#33202e" if c == "A" else "#fff"};text-align:center;font-size:8.5pt;line-height:13pt"><b>{c}</b></span>' for c in s)

b.cover('title', (0, 0, 160, 112), 'Two sisters. One pudding.')

b.page('Before you open the fridge',
    p('Thank you for choosing <b>Hem &amp; Haw</b>. Please read this booklet before you play, or let your sister read it to you.'),
    ol('This game is for the Game Boy Color only. A gray one will tell you so, politely.', 'The game saves itself whenever you go through a door. You can also save under ' + key('START') + '.', 'Don’t switch off while it’s saving.', 'There’s one saved game. NEW GAME starts writing over it.', 'After an hour, stop and eat something. Check first whose it is.'),
    box('This booklet tells you about people, clothes, fights and places. It doesn’t tell you how the story ends, or who ate the pudding.', 'No secrets here!'), toc=False)
b.contents()

b.page('Two in the morning',
    b.side('in0', p('Kana goes to the fridge for Mika’s pudding. There’s no pudding. There’s a label.'), p(label('MINE NOW')), p('And the label maker is gone, too.'), width=170),
    p('Mika bought it from Old Pon for a hundred yen. It’s loaded with <b>Miracle Tape</b>, and whatever it prints is so. Stick <i>teapot</i> on a shoe, and you can pour from it.'),
    p('Somebody was quicker. A shop dummy from the most expensive boutique in Lantern Row has labeled herself ' + label('BARONESS') + ', and she means it. Now everything in town is getting a label. Mops have become knights. Pigeons have become managers.'),
    p('The sisters put their shoes on.'))

b.page('The sisters',
    b.item('a42', 'Kana', 'Nineteen, a student, and short. Hits hard, moves fast, folds well. She’s on the ' + A + ' Button.', 66, face=True),
    b.item('a48', 'Mika', 'The older one. Tougher, luckier, and right about most things. She’s on the ' + B + ' Button.', 66, face=True),
    b.side('p-flat', p('They go everywhere together. One leads, and the other is right behind.'), p('Hold on to this one thing, and you can play the whole game:'), width=150),
    box('<div class="c" style="font-size:12pt">' + A + ' &nbsp;is always Kana. &nbsp; ' + B + ' &nbsp;is always Mika.</div>'))

b.page('The controls', b.console('Walk, choose', 'Kana', 'Mika', 'Clothes, bag', 'Who leads', shot='t-town6'),
    p('<b class="t">A Button.</b> Kana talks, opens things and hops. Later she cuts tape, and folds.'), p('<b class="t">B Button.</b> Mika does the same. Later she throws her tape measure.'),
    p('<b class="t">SELECT.</b> Changes who goes first. When they’re apart, it changes who you are.'), p('<b class="t">START.</b> The sisters, their clothes, the bag, the duo acts, where to go, and saving.'))

b.page('Out and about',
    b.side('p-town', p('<b class="t">Lantern Row</b> is where you live. The shops have a sign over the door. The gates in the west and the south open later.'), width=122),
    b.side('t-store-12', p('<b class="t">Foes</b> walk about in most other places. Run into one, and there’s a fight. <b>Hop onto its head,</b> and you begin with a hit. If it catches you standing about, it begins.'), width=122),
    b.side('p-alley', p('<b class="t">Old Pon</b> has tea. It gives you back all your hearts and yarn, and saves the game. There’s a cup of it before every nasty door.'), width=122))

b.page('A fight',
    b.screen_parts('h0', [(1, 30, 60, 'l'), (2, 118, 90, 'b'), (3, 58, 122, 'l'), (4, 10, 139, 'l'), (5, 126, 108, 'r')], 160),
    b.legend((1, 'The sisters.', 'Kana above, Mika below.'), (2, 'Foes.', 'Up to three. They all have a label.'), (3, 'Hearts.', 'If hers are gone, she sits down.'), (4, 'Yarn.', 'For the duo acts.'), (5, 'What she can do.', 'Hop, needle or tape, duo act, bag, run.')),
    p('Whoever is quicker goes first. Choose with the arrows. <b>The sister whose turn it is uses her own button</b> for everything she does.'))

b.page('It’s all in the timing',
    row(b.scr('hp3', 118, cap='<b>1.</b> HOP. She’s on her way<br>down. Wait...'), b.scr('hp5', 118, cap='<b>2.</b> ...press her button just<br>as she lands. Nice!'), b.scr('hp7', 118, cap='<b>3.</b> Then she hops again. Press<br>once more, for more.'), gap=9),
    ul('<b>The needle and the tape measure:</b> she winds up, and then there’s a glint. Press on the glint, and not before.', 'Don’t hop on anything with <b>spikes</b>. Use the needle or the tape.', 'Things that <b>fly</b> can’t be reached with the needle or the tape. Hop.', 'Hop on somebody who’s <b>asleep</b>, and it hurts them more.'),
    box('Too early is as bad as too late. If it never works, Ms. Kanzaki sells spare glasses. With those on, there’s more time.', 'Can’t get it?'))

b.page('It’s their turn',
    b.side('f1-0', p('An <b>exclamation mark</b> shows who’s about to do something. Look at who it’s looking at.'), width=104),
    b.side('f1-3', p('<b class="t">Jump.</b> ' + A + ' for Kana, ' + B + ' for Mika. Jump over what’s thrown at them, and nothing happens.'), width=104),
    b.side('f2-1', p('<b class="t">Land on it.</b> If a foe comes running, jump so that you come down on its head. Then it’s the foe who gets hurt. Not if it has spikes, though.'), width=104),
    ul('Some throw <b>high</b>. Stand still for those. Jumping is just what they want.', 'Some <b>stop short</b>, to make you jump too early. That’s mean, and it works.', 'Some go for <b>both</b> of you. Then you need both buttons.'))

b.page('Duo acts',
    row(b.scr('acts', 118, cap='<b>1.</b> Choose DUO ACT.<br>It costs some yarn.'), b.scr('ln2', 118, cap='<b>2.</b> Notes come along the line:<br>B for Mika, A for Kana.'), b.scr('ln10', 118, cap='<b>3.</b> Press each in the ring.<br>The more, the better.'), gap=9),
    p('You learn them one at a time. Both sisters have to be on their feet.'),
    b.side('duo', p('What you’ve learned so far is under ' + key('START') + ', with what it costs and what it’s good for.'), p('Yarn comes back with barley tea, with a latte, and at Old Pon’s.'), width=130))
b.page('The seven acts',
    table(['', 'Yarn', 'Notes', ''], [['<b>Leg-up</b>', 3, notes('BA'), 'Up you go!'], ['<b>Tacking Stitch</b>', 4, notes('AAAA'), 'Many small stitches.'], ['<b>Mika’s Speech</b>', 5, notes('BBB'), 'They nod off.'], ['<b>Spin Cycle</b>', 6, notes('ABABAB'), 'Hits all of them.'], ['<b>The Big Coat</b>', 7, notes('ABAB'), 'For you: thicker for a while.'], ['<b>Paper Plane</b>', 8, notes('BBAA'), 'Hits all of them.'], ['<b>Relabel</b>', 9, notes('ABABAB'), 'One foe is something else now.']], widths=[96, 34, 108, None], center=(1,)),
    b.item('a51', 'Mika', '“It’s not that I don’t trust you with the A. I just want to hear you say it. A. Good.”', 56, face=True), toc=False)

b.page('Labels stick to people, too',
    b.side('a78', p('The Baroness and some of her people don’t only hit you. They <b>label</b> you. It wears off, but not soon enough.'), width=70),
    box('<b>A is B, and B is A.</b> In a fight, Kana hears only Mika’s button, and Mika hears only Kana’s. Breathe.', 'BACKWARDS'),
    box('She’s a chair. Chairs don’t get a turn. It passes.', 'CHAIR'),
    b.side('t-town2', p('<b>Soap</b> takes any label off. Have two with you, always.'), p('In town there are five things that wear the wrong label. A cat, for one. Peel them all, and somebody at the pharmacy will be grateful.'), width=150))

b.page('Together',
    row(b.scr('t-lab-1o', 176, cap='<b class="t">Plates.</b> One of you stands on it, and the gate is open. The other goes on. Change with SELECT.'), b.scr('t-socks-3L', 176, cap='<b class="t">Back together.</b> Find the other plate. With both of you in place, the gate stays open for good.'), gap=14), space(4),
    p('On the way you get four things. Without them you’ll have to leave some places for later.'),
    table(None, [['<b>Sail Needle</b>', A, 'Kana cuts the sticky tape that’s across the way.'], ['<b>Tape Measure</b>', B, 'Mika throws it round a post, and over you go.'], ['<b>The Fold</b>', A, 'Kana folds up flat, and slips through a hole in the wall.'], ['<b>Old Label Maker</b>', '', 'Blank things can be anything. You decide what.']], widths=[100, 30, None]))

b.page('Behind START',
    b.side('sis', p('<b class="t">Sisters.</b> Level, hearts, and four numbers: <b>power</b> to hit, <b>guard</b> to be hit, <b>speed</b> to go first, and <b>flair</b> for lucky hits.'), width=130),
    b.side('clo', p('<b class="t">Clothes.</b> Kana’s first, then Mika’s. The heart shows what she has on. Below, you see what it would do.'), width=130),
    b.side('bag', p('<b class="t">Bag.</b> Press ' + A + ' to give it to Kana, and ' + B + ' to give it to Mika.'), p('<b class="t">Where to</b> reminds you what you were doing. It’s never sarcastic. Hardly ever.'), width=130))

b.page('A new level',
    b.side('a46', p('Every fight teaches you something. When a sister has learned enough, she goes up a <b>level</b>, and gets a little more of everything.'), p('Then there’s the <b>wheel</b>. Choose one thing: hearts, power, guard, speed or flair. The wheel spins, and that’s how much more she gets of it.'), width=80),
    h2('Good advice from Mika'),
    ul('Hearts are never wrong.', 'Kana is quick already. Give her some guard.', 'Mika has more flair than she needs. She’ll tell you otherwise.', 'Don’t run from everything. Whoever runs learns nothing, except how to run.'),
    box('Everybody wakes up again. You’ll be where you last had tea, with a quarter fewer buttons. If it was somebody large, you can try again on the spot.', 'And if you lose?'))

b.page('Food and other help',
    table(['', 'Buttons', ''], [['<b>Onigiri</b>', 4, '15 hearts.'], ['<b>Melon bread</b>', 9, '35 hearts. No melon.'], ['<b>Bento</b>', 18, '70 hearts, and a pickle.'], ['<b>Whole cake</b>', 32, 'All the hearts, for both.'], ['<b>Barley tea</b>', 6, '10 yarn.'], ['<b>Big latte</b>', 15, '30 yarn.'], ['<b>Bandage</b>', 12, 'Gets her back on her feet.'], ['<b>Soap</b>', 5, 'Takes labels off.']], widths=[104, 56, None], center=(1,)),
    p('You pay in buttons. You find them in fights, in capsules, and in places where nobody has swept.'),
    b.side('rdiner', p('Each shop has its own things. The <b>Hinode Diner</b> does food that fills you up. <b>SunnyMart</b> is cheap, and open at three in the morning.'), width=150))

b.page('Hand-me-downs',
    table(['', 'Buttons', 'Power', 'Guard', 'Speed', 'Flair'], [['<b>Cardigan</b>', 20, '-', 2, '-', 1], ['<b>Raincoat</b>', 30, '-', 3, '-', '-'], ['<b>Gym kit</b>', 45, 2, 1, 3, '-'], ['<b>Ribbon apron</b>', 70, 2, 3, '-', 4], ['<b>Argyle sweater</b>', 90, 3, 5, '-', 1], ['<b>Yukata</b>', 120, 4, 4, 3, 5], ['<b>Cloud pajamas</b>', 150, 3, 8, '-', 2], ['<b>Ballgown</b> <i>(it has pockets)</i>', 220, 7, 7, 2, 9]], widths=[136, 48, 44, 44, 44, 44], center=(1, 2, 3, 4, 5), small=True),
    p('There’s one more, and it isn’t for sale.'),
    box('When Mika has worn something in <b>five fights</b>, it’s worn in. From then on it’s better on Kana than anything new. That’s how it has always been.', 'Let Mika wear it first'),
    box('Both of them in the same outfit? Then every duo act costs one yarn less. They’ll never admit that they like it.', 'A matching set'))

b.page('Pins', p('Each sister can wear one.'),
    table(['', 'Buttons', ''], [['<b>Button</b>', 35, 'Hits harder.'], ['<b>Cat bell</b>', 40, 'Quicker. Also audible.'], ['<b>Thimble</b>', 45, 'Things bounce off.'], ['<b>Clover</b>', 60, 'More lucky hits.'], ['<b>Purse</b>', 70, 'Twice as many buttons after a fight.'], ['<b>Spare glasses</b>', 80, 'More time to press at the right moment.'], ['<b>Safety pin</b>', 85, 'Duo acts cost less.'], ['<b>Heart</b>', 90, 'Some hearts back, every turn.']], widths=[104, 56, None], center=(1,)),
    b.side('ta', p('<b>Goro</b> has the first ones. The better the pin, the further you’ll have to go for it. Good shops are in odd places.'), width=150))

b.page('Where you’ll go',
    row(b.scr('p-store-3', 118, crop=(0, 0, 160, 116), cap='<b class="t">The storeroom</b><br>Behind Goro’s shop, and larger than Goro thinks.'), b.scr('p-campus', 118, crop=(0, 0, 160, 116), cap='<b class="t">The university</b><br>Somebody else is teaching chemistry today.'), b.scr('t-river3', 118, crop=(0, 0, 160, 116), cap='<b class="t">The river</b><br>Closed, by order of an admiral.'), gap=9), space(5),
    row(b.scr('t-socks-11', 118, crop=(0, 0, 160, 116), cap='<b class="t">Kingdom of Odd Socks</b><br>So that’s where they go.'), b.scr('p-socks-4', 118, crop=(0, 0, 160, 116), cap='<b class="t">The crater</b><br>Do not open while running.'), b.scr('t-palace-11', 118, crop=(0, 0, 160, 116), cap='<b class="t">The palace</b><br>It was a boutique this morning.'), gap=9))

b.page('Who’s who',
    '<div style="display:grid;grid-template-columns:1fr 1fr;gap:5pt 12pt">' + ''.join(b.item(f, n, w, 48, face=True) for f, n, w in [('a96', 'Old Pon', 'Sold it to Mika. Is very sorry. Gives no money back.'), ('a66', 'Goro', 'Has the thrift shop, and a storeroom.'), ('a56', 'Yui', 'Writes poems. Has something with numbers on it.'), ('a53', 'Kenji', 'Would like to go to his lecture.'), ('a60', 'Natsuki', 'Runs. Even now.'), ('a63', 'Aya', 'Can fold anything. And anybody.'), ('a73', 'Mrs. Sato', 'Has the pharmacy, and 312 drawers.'), ('a87', 'King Argyle', 'King of all that has no pair.'), ('a83', 'Haberdash', 'A coat stand. Holds things. Holds out.'), ('a81', 'The Baroness', 'Size nothing. Wants everything.')]) + '</div>')

FOES = [('a97', 'Brollybat', 'An umbrella. Flies.'), ('a100', 'Middle Pigeon', 'Has a memo for you.'), ('a103', 'Cone Wizard', 'Mind the point.'), ('a106', 'Mop Squire', 'Wants to be a knight.'), ('a109', 'Teaphant', 'Never forgets to pour.'), ('a112', 'Hat Trick', 'Stops short.'), ('a115', 'Staplodile', 'Three at a time.'), ('a118', 'Flutterbook', 'Light reading. Flies.'),
        ('a121', 'Smart Flask', 'Knows it’s smart.'), ('a124', 'Chalk Outlaw', 'Draws first.'), ('a127', 'U-Duck', 'Throws fish.'), ('a130', 'Unidentifrisbee', 'Flies, throws high.'), ('a133', 'Hoss-tile', 'Aims at both of you.'), ('a136', 'Bouncer Goose', 'You’re not on the list.'), ('a139', 'Sole Spirit', 'One of a pair. Flies.'), ('a142', 'Pegranha', 'Spiky. Bites.'),
        ('a145', 'Soap Express', 'Doesn’t stop here.'), ('a148', 'Lint Ram', 'Soft. Not gentle.'), ('a151', 'Hangry', 'Hasn’t had lunch. Flies.'), ('a154', 'Pincushioner', 'Don’t hop on it.'), ('a157', 'Snapbag', 'Full of coins.'), ('a160', 'High Heeler', 'Barks orders.'), ('a163', 'Iron Bull', 'Hot, and has a point.'), (None, 'And the big ones', 'They introduce themselves.')]
b.page('Things with a label on', '<div style="display:grid;grid-template-columns:1fr 1fr;gap:2pt 12pt">' + ''.join(foe(*f) for f in FOES[:12]) + '</div>', toc='Things with a label on')
b.more('<div style="display:grid;grid-template-columns:1fr 1fr;gap:2pt 12pt">' + ''.join(foe(*f) for f in FOES[12:]) + '</div>')

b.page('Questions from the sofa',
    h2('How do I hop while I walk?'), p('Press the button while you’re walking. Standing in front of something, the same button talks or opens.'),
    h2('A sister is missing!'), p('You’ve left her on the other side of a gate, on a plate. Press ' + key('SELECT') + ' to be her.'),
    h2('It says I can’t save!'), p('Not while they’re apart. Bring them together first.'),
    h2('I press the right button and the wrong one jumps!'), p('Look for the label that says BACKWARDS. Then look for the soap.'),
    h2('Can I run from anything?'), p('From most things, most of the time. Not from anybody who’s introduced themselves.'),
    h2('Is Mika always this right?'), p('Yes.'))

b.page('Hints from behind the sofa',
    ul('Look at the <b>first letter</b> of whose turn it is. Most mistakes are the other sister’s button.', 'Hop on foes before they see you. It’s a free hit on every one of them.', 'Use your yarn. Tea is cheap, and Old Pon’s is free.', 'If there are three of them, use what hits them all.', 'A big one does the same few things again and again. Lose once, and you’ll know them.', 'If one sister is down, a bandage first. Alone you’ve got no duo acts.', 'Talk to people twice. Look into fridges, mirrors and drains.', 'Can’t cross a gap, or fit through a hole? Come back later, with more things.'),
    b.item('a50', 'Mika', '“I’m not telling you what to do. I’m telling you what I’d do, and then you do it.”', 56, face=True))

b.page('My labels', p('Write something on them, cut them out, and stick them on things. We take no responsibility.'),
    '<div style="display:grid;grid-template-columns:1fr 1fr;gap:9pt 14pt;margin-top:8pt">' + ''.join(f'<div style="border:1.6pt dashed #e0457b;border-radius:3pt;height:34pt;background:#fff;text-align:center;line-height:34pt;font-size:13pt;letter-spacing:1pt"><b>{t}</b></div>' for t in ('MINE', 'NOT A CHAIR', 'MIKA’S', 'KANA’S', '', '', '', '', '', '', '', '')) + '</div>', toc=False)
b.credits(p('With Kana and Mika from <i>Hand-Me-Downs</i><br>by Kikawara'), '2 MB cartridge with one saved game.<br>In the manner of <i>Mario &amp; Luigi: Superstar Saga</i>.', picture='a96', width=80)
b.back(b.scr('h0', 236, crop=(0, 0, 160, 104), style='margin:0 auto') + '<br>Ask your sister before you eat it.')
b.done()
