from booklet import *

b = Booklet('hexpired', 'Hexpired', 'Creepster', '#6a3f9e', '#f0902c', ink='#241c38', size=27, pattern='waves')
def place(pic, name, words, width=172): return b.scr(pic, width, cap=f'<b class="t" style="font-size:10.5pt">{name}</b><br>{words}')
def pair(*l): return row(*(place(*x) for x in l), gap=14)
def verb(name, words): return [f'<b>{name}</b>', words]

b.cover('a067', None, 'An exam. A cat. Fifty-five minutes.')

b.page('Before you touch anything',
    p('Thank you for choosing <b>Hexpired</b>. Please read this booklet before you touch anything, and don’t drink the tea.'),
    ol('This game is for the Game Boy Color only.', 'The game saves itself whenever you enter a place. There’s one saved game.', 'The clock in the corner only moves when you get somewhere. You can think as long as you like. Philomena would be glad if somebody did.', 'Keep this booklet away from cauldrons, candles and hens.', 'If you’ve been turned into something, don’t panic. See page 16.'),
    box('This booklet tells you how everything works, and who lives where. It doesn’t tell you the answers. For those, ask the cat.', 'No secrets here!'), toc=False)
b.contents()

b.page('Dear Miss Botch', b.scr('a068', 262, style='margin:0 auto'), space(4),
    p('Philomena Botch is thirty-four, and still a learner. She has failed the witch’s exam eleven times. Once, she even failed it by post.'),
    p('Tonight there’s a letter from the Bureau of Witchcraft. Her learner’s licence <b>hexpires at midnight</b>. This is her last chance, and it’s five past eleven.'),
    p('She’ll need a paw print, a potion that works, and a gold coin. She has a cauldron, a cat, and a neighbor who has never failed anything.'))

b.page('The controls', b.console('Move the hand', 'Do it', 'The verbs', 'Cat, bag', 'Next thing', shot='k1'),
    p('<b class="t">Arrows.</b> Move the hand. It speeds up if you hold them.'), p('<b class="t">A Button.</b> Do what it says at the top of the panel, and read on.'),
    p('<b class="t">B Button.</b> To the verbs, or back again. Pushing the hand down past the picture does the same.'), p('<b class="t">SELECT.</b> The hand jumps to the next thing worth pointing at. Very handy.'), p('<b class="t">START.</b> Ask the cat, look into the bag, or see your endings.'))

b.page('What you see',
    b.screen_parts('k1', [(1, 99, 44, 'r'), (2, 36, 108, 'l'), (3, 128, 123, 'r'), (4, 30, 139, 'l'), (5, 144, 139, 'r')], 206),
    b.legend((1, 'The hand.', 'Philomena’s. It has had a wash.'), (2, 'What you’ll do,', 'and what you’ll do it to.'), (3, 'The verbs.', 'The arrow is at the one you’ve chosen.'), (4, 'Where you are.', ''), (5, 'The time.', 'Midnight is midnight.')),
    p('Point at something, choose a verb, press ' + key('A') + '. That’s all there is to it. It’s what you point at that gets you into trouble.'))

b.page('Eight verbs',
    b.side('verbs', p('Press ' + key('B') + ', choose with the arrows, and press ' + key('A') + '. After each new place, you’re back at LOOK. It’s the safest one. Nobody has ever been turned into anything by looking.'), width=150),
    table(None, [verb('LOOK', 'Do it to everything. Twice, if something has changed.'), verb('TAKE', 'If it isn’t nailed down, and isn’t a hen.'), verb('OPEN', 'Doors, drawers, letters. It also works on ways out.'), verb('USE', 'First choose something from the bag, then what to use it on.'), verb('TALK', 'To anybody. In this village, that includes the furniture.'), verb('HIT', 'It has never helped yet. Maybe today.'), verb('CAST', 'One of your three spells. You’ll need the book first.'), verb('GO', 'Through doors, along roads, up ladders.')], widths=[62, None]))

b.page('Use this on that',
    row(b.scr('bag', 118, cap='<b>1.</b> Choose USE. Up comes<br>the bag. Take something.'), b.scr('k4', 118, cap='<b>2.</b> Point the hand at<br>what it’s for.'), b.scr('k2', 118, cap='<b>3.</b> Press ' + key('A') + ', read,<br>and be surprised.'), gap=9),
    ul('What you’ve chosen stays chosen, until you choose something else.', 'Every thing in the bag has a line about it. Read it. Some of them are hints, and all of them are true.', 'You can’t lose anything that you’ll still need.', 'If two things don’t go together, Philomena will tell you. She’ll tell you in several ways.'),
    box('<b>No, you can’t get stuck.</b> Whatever you’ve done, thrown away or annoyed, there’s always a way to pass that exam.', 'Can I get stuck?'))

b.page('Three spells',
    b.side('spells', p('You’ll find them in your spell book, and your spell book is somewhere in the house, being useful.'), p('Choose <b>CAST</b>, choose a spell, and point.'), width=150),
    box('Makes a light. It’s the only one that you always get right.', 'GLOW'), box('Puts together what’s broken, mostly in the right order. Try it on the furniture before you try it on people.', 'MEND'), box('Turns one thing into another. The book says DON’T, and then it says it again, with your name.', 'CHANGE'),
    p('If a spell has nothing to do, it fizzles. If you’re lucky.'))

b.page('Mr. Pemberton',
    b.side('a006', p('Your familiar. He sleeps, he judges, and he knows everything.'), p('Whenever you don’t know what to do next, press ' + key('START') + ' and choose <b>ASK THE CAT</b>. He’ll tell you the next step, wherever you are.'), width=190, crop=(0, 40, 80, 56)),
    b.side('st1', p('It costs nothing but your pride.'), p('He won’t tell you more than one thing at a time. If you’ve done something in another order, he won’t mind. He’ll only sigh.'), width=150),
    box('“If you must know,” says Mr. Pemberton.', 'He starts like this:'))

b.page('Home', pair(('a001', 'Your kitchen', 'It’s only been on fire twice this week.'), ('a009', 'Your bedroom', 'Three legs, one book, and a mirror.')), space(7),
    pair(('a013', 'The garden', 'Tidy, where nothing grows.'), ('a021', 'The henhouse', 'EGGS ARE A CHOICE.')), toc='Places: home')
b.page('Down the lane', pair(('a029', 'The crossroads', 'You’ve been lost on all four.'), ('a039', 'The meadow', 'The cow has seen you.')), space(7),
    pair(('a040', 'Bramble Wood', 'Darker than it needs to be.'), ('a044', 'Troll Bridge', 'He IS it, more or less.')), toc='Places: down the lane')
b.page('In the village', pair(('a030', 'Little Mumbling', 'Forty people, and one job for a witch.'), ('a031', 'Crumb’s Bakery', 'It smells of bread and forgiveness.')), space(7),
    pair(('a035', 'Vane’s parlour', 'Nothing here has ever been spilled.'), ('a046', 'Tower Gate', 'The door has a face. The face has a mood.')), toc='Places: in the village')

b.page('Who’s who',
    b.side('a068', p('<b class="t">Philomena Botch.</b> She means well. That’s what it says in all her reports.'), width=80, crop=(0, 0, 64, 64)),
    b.side('a035', p('<b class="t">Griselda Vane.</b> Passed at her first try, at the age of nine. She’d like to be the only witch in the village.'), width=80, crop=(66, 0, 60, 60)),
    b.side('a031', p('<b class="t">Mrs. Crumb.</b> Bakes at night. The only one who still says good evening.'), width=80, crop=(84, 10, 50, 50)),
    b.side('a048', p('<b class="t">Mr. Dribble.</b> Clerk, third class. Asleep with his eyes open. It’s in his contract.'), width=80, crop=(54, 20, 60, 60)), toc='Who’s who')
b.more(
    b.side('a021', p('<b class="t">The Duchess.</b> A hen. She doesn’t get up for just anybody.'), width=80, crop=(98, 18, 50, 50)),
    b.side('a013', p('<b class="t">Barnaby.</b> A warlock who got a spell wrong in 1612. He’s been an outhouse ever since, and he does get lonely.'), width=80, crop=(28, 12, 44, 44)),
    b.side('a040', p('<b class="t">Duke Humphrey.</b> So he says.'), width=80, crop=(56, 28, 52, 52)),
    b.side('a052', p('<b class="t">Dame Quillfeather.</b> The Examiner. She has failed queens. She failed her own mother.'), width=80, crop=(50, 0, 62, 62)))

b.page('When it goes wrong',
    row(b.scr('w1', 118, cap='<b>1.</b> You do something that<br>you really shouldn’t.'), b.scr('w3', 118, cap='<b>2.</b> The game even asks.<br>You do it anyway.'), b.scr('a056', 118, cap='<b>3.</b> And there you are.<br>You’re something else.'), gap=9),
    p('That’s an <b>ending</b>. You’ll see it happen, you’ll see what becomes of Philomena, and you’ll hear how she likes it. Mostly she likes it better than you’d think.'),
    p('Then choose <b>TRY AGAIN</b>, and you’re back just before the mistake, with everything still in your bag. Nothing is lost but your dignity.'),
    box('There are <b>fourteen</b> endings, and only two of them come with a licence. A thorough player makes all twelve mistakes.', 'It’s worth doing it wrong!'))

b.page('The album',
    b.side('album', p('Every ending that you’ve seen goes into a list. Find it on the title screen, or under ' + key('START') + '.'), p('Choose one, and it plays again, with pictures and all. It’s kept even if you start a new game.'), p('What you haven’t seen says <b>?????</b>.'), width=170),
    row(b.scr('a069', 172, cap='Short, stout, and full of something warm'), b.scr('a071', 172, cap='Doris says that her hat’s too much'), gap=14), space(3),
    p('We’ll show you these two. For the rest you’ll have to be a bit careless.'))

b.page('Questions from Room 1',
    h2('The outhouse is dark, and there are eyes!'), p('Then make a light. You know how, or you will when you’ve read your book.'),
    h2('Where do I find milk?'), p('Where it comes from. Bring something to put it in, without a hole.'),
    h2('The troll won’t let me across!'), p('He’s holding his sign upside down, but he means it. He doesn’t like soft food.'),
    h2('The gargoyle asks who’s there. What do I say?'), p('Everybody says “me”. It never works. Read the walls, wherever you happen to be sitting.'),
    h2('Do I have to hurry?'), p('No. The clock is there for the drama.'))

b.page('Hints that the cat approves of',
    ul('Read the letter first. It’s a shopping list.', 'Look at everything. If something in a picture is a bit too tidy, open it.', 'If somebody is kind to you, talk to them. If Griselda is kind to you, leave.', 'The recipe is in the spell book. So is what NOT to put in.', 'Hens like corn. Toads like moths. Moths like light. Think, Philomena.', 'Spells bounce off mirrors. Try it at home.', 'Never sit down in a waiting room.', 'If it says PRIVATE, there’s a reason. If it says WISH, there’s a reason, too.', 'Press ' + key('SELECT') + ' a few times in every place, so that you don’t miss anything small.'),
    box('“You could have asked me,” says Mr. Pemberton. “I was here the whole time.”'))

b.page('A form', p('<b>Form 13.</b> To be filled in by the applicant, in ink, blood or gravy.'),
    table(None, [[f'<div style="height:21pt;line-height:21pt">{t}</div>', ''] for t in ('Name of witch', 'Age, honestly', 'Name of familiar', 'Is it awake?', 'Times failed', 'Fires this week', 'Things that used to be people', 'What’s in the bag', 'Reason for visit')], widths=[150, None]),
    row('<div style="border:1.4pt dashed #6a3f9e;height:58pt;border-radius:4pt;padding:4pt;font-size:8.5pt">Paw print here</div>', '<div style="border:1.4pt dashed #6a3f9e;height:58pt;border-radius:4pt;padding:4pt;font-size:8.5pt">For office use only. Do not bleed here.</div>', gap=12))

b.page('My mistakes', p('Fourteen boxes for fourteen endings. Draw what you’ve become.'),
    '<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:9pt;margin-top:6pt">' + ''.join(f'<div style="border:1.5pt solid #6a3f9e;border-radius:5pt;height:66pt;background:#fff;padding:3pt;font-size:9pt;color:#f0902c"><b>{i + 1}</b></div>' for i in range(14)) + '</div>')
b.page('My spell book', lines(14, ['What I did', 'What I thought would happen', 'What happened'], [104, 146, 134], ['Hit the door', 'It would open', 'It won, on points']))
b.credits(p('No witches were harmed. Several were changed.'), '1 MB cartridge with one saved game.<br>In the manner of <i>Shadowgate</i>, <i>Uninvited</i><br>and <i>Deja Vu</i>.', picture='a056', width=150, crop=None)
b.back(b.scr('a046', 250, style='margin:0 auto') + '<br>Who goes in?')
b.done()
