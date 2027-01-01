from booklet import *

b = Booklet('falling-tide', 'Falling Tide', 'Alfa Slab One', '#2c5a8c', '#e07830', ink='#1c2438', size=18, upper=False, pattern='waves')
ITEMS = 'peas-s berry-s potato-s tomato-s corn-s melon-s sweet-s pumpkin-s kale-s peas berry potato tomato corn melon sweet pumpkin kale egg flour sugar butter feed bait pot jimmy sook peeler soft oyster spot croaker perch flounder bluefish rockfish boot biscuits crabcakes peasoup berrypie chowder tomatopie cornpudding melonice sweetpie pumpkinbread kalebeans softroll fritters cake cobbler'.split()
def icon(name, size=30):
    n = ITEMS.index(name); page, k = divmod(n, 24)
    return b.img('bag' + 'ABC'[page], size, crop=(8 + 24 * (k % 6), 8 + 24 * (k // 6), 16, 16))
def thing(name, title, words, size=30): return f'<div class="row" style="gap:7pt;align-items:center;margin-bottom:4pt;font-size:9.6pt;line-height:1.3"><div style="flex:none">{icon(name, size)}</div><div><b class="t">{title}</b><br>{words}</div></div>'

b.cover('title', (0, 0, 160, 112), 'One year on Smith Island')

b.page('Before you cast off',
    p('Thank you for not buying <b>Falling Tide</b>. On Smith Island we say it backward when we mean it. You’ll get used to it.'),
    ol('The game is saved when you <b>go to bed</b>, and at no other time.', 'The day’s page of the tide book comes up in the morning. By then it’s saved, and you can switch off.', 'There is one saved year. A new one takes its place.', 'If you’ve played for an hour, go outside and look which way the water’s going.', 'Don’t put this booklet in the crate. Captain Marsh will sell it.'),
    box('This booklet tells you what everything is and what it’s good for. It doesn’t tell you how the vote goes. That’s up to you, and about fifty people.', 'No secrets here!'), toc=False)
b.contents()

b.page('The story',
    b.side('boat', p('Tamsin grew up on Smith Island, in the Chesapeake Bay, in a house with a field and a dock. The highest spot on it is about as high as your chest.'), width=164),
    p('Now her mother’s knees don’t like those stairs, and the house is hers. So Tamsin, Tim and their triplets have come over on the mail boat with all their things, for a year. A year is what they said.'),
    p('In the winter the island votes on whether folks stay at all. There are about fifty of them.'),
    b.item('a149', 'Loveday, Tamsin’s mother', '“Here they are! I’m not a bit glad to see you. Look at these ugly children. Come here.”', 46, face=True),
    b.item('a151', 'Elwood, her father', '“Falling tide.”', 46, face=True))

b.page('The family',
    row('<div class="c">' + b.img('a142', 62, style='border-radius:6pt') + '<br><b class="t">Tamsin</b><br>bakes, and is quick with the rod.</div>', '<div class="c">' + b.img('a140', 62, style='border-radius:6pt') + '<br><b class="t">Tim</b><br>measures things. Twice.</div>', gap=16),
    p('Before the first day you choose who goes out to work. The other one minds the house, and now and then you’ll be asked if you want to trade places. The oven is easier on Tamsin, and so are the fish.'),
    b.item('a144', 'Dale', 'He’s six and three quarters. He writes everything down.', 50, face=True), b.item('a146', 'Bea', 'She’s shy, and has talked to six of the nine cats.', 50, face=True), b.item('a148', 'Morwenna', 'She didn’t do it. What? Oh. Then hello.', 50, face=True))

b.page('The controls', b.console('Walk, turn', 'Talk, pick, look', 'Use what’s in hand', 'Bag and books', 'Next thing', shot='fsummer'),
    p('<b class="t">Control Pad.</b> Walk. A tap only turns you round.'), p('<b class="t">A Button.</b> Talk, read, open, pick what is ripe, pull out weeds. It also means yes.'),
    p('<b class="t">B Button.</b> Uses the thing in your hand on whatever is ahead of you.'),
    p('<b class="t">SELECT.</b> The next thing for B: hoe, can, rod, crab pot, and every kind of seed that you have.'))

b.page('The screen',
    b.screen_parts('fsummer', [(1, 28, 131, 'l'), (2, 98, 131, 't'), (3, 157, 131, 'r'), (4, 14, 140, 'b'), (5, 96, 140, 'b'), (6, 150, 140, 'b')], 166),
    b.legend((1, 'Season and day.', 'There are 14 days in each.'), (2, 'Weather, and the time.', ''), (3, 'The tide.', 'Down is falling, up is rising.'), (4, 'In your hand.', 'And how many, if it’s seed.'), (5, 'Pep.', 'Work costs some. Food and sleep give it back.'), (6, 'Money.', 'You begin with $300.')),
    box('The clock runs out of doors, ten minutes in every two and a half seconds. Inside, it stands still. If you’re still out at midnight, somebody carries you home and takes your boots off.'))

b.page('Smith Island',
    '<div class="c" style="position:relative;width:346pt;margin:0 auto">' + b.img('island', 346, crop=(16, 24, 736, 632), style='border-radius:8pt;outline:1.6pt solid #2c5a8c') +
    ''.join(f'<b style="position:absolute;left:{x*.9:.0f}pt;top:{y*.9:.0f}pt;background:#e07830;color:#fff;width:14pt;height:14pt;line-height:14pt;border-radius:7pt;font-size:8.4pt;text-align:center">{n}</b>' for n, x, y in [(1, 243, 7), (2, 145, 60), (3, 121, 107), (4, 243, 118), (5, 130, 165), (6, 243, 165), (7, 138, 223), (8, 208, 292), (9, 345, 60), (10, 342, 195)]) + '</div>',
    '<div style="columns:2;column-gap:12pt;font-size:8.2pt;line-height:1.32;margin-top:5pt">1 <b>Home</b>, and the henhouse &nbsp;2 <b>The field</b><br>3 <b>Loveday and Elwood</b> &nbsp;4 <b>The church</b><br>5 <b>The store</b>, and the board &nbsp;6 <b>The school</b><br>7 <b>The crab house</b> &nbsp;8 <b>The big dock</b><br>9 <b>Home dock</b>, with the float &nbsp;10 <b>The old graves</b></div>')

b.page('The field',
    row(b.scr('fspring', 118, cap='Spring'), b.scr('fsummer', 118, cap='Summer'), b.scr('ffall', 118, cap='Fall'), gap=9),
    ol('<b>Hoe</b> a patch. If there are weeds in it, the hoe takes them, too.', '<b>Plant</b> a seed. ' + key('SELECT') + ' until it says which.', '<b>Water</b> it, every day that it doesn’t rain. A dry day isn’t the end of it, but it doesn’t count as one.', '<b>Pick</b> it with ' + key('A') + ' when it’s ripe.'),
    p('Some plants bear again a few days later, so leave them be. When a season is over, what doesn’t belong in the next one is over, too.'),
    box('The field slopes a little, though you wouldn’t think so. The three rows at the low end are the first to get wet when the Bay comes up the lane.', 'Mind the low end!'))

CROPS = [('peas', 'Peas', 'Spring', '4 days', '$2', '$9'), ('berry', 'Strawberries', 'Spring', '6, then every 3', '$5', '$12'), ('potato', 'Potatoes', 'Spring', '5 days', '$3', '$14'), ('tomato', 'Tomatoes', 'Summer', '6, then every 3', '$5', '$11'), ('corn', 'Sweet corn', 'Summer', '8 days', '$4', '$22'),
         ('melon', 'Melon', 'Summer', '9 days', '$8', '$45'), ('sweet', 'Sweet potatoes', 'Fall', '5 days', '$3', '$15'), ('pumpkin', 'Pumpkin', 'Fall', '9 days', '$8', '$44'), ('kale', 'Kale', 'Fall, winter', '4 days', '$3', '$12')]
b.page('What grows when',
    table(['', '', 'Season', 'Ripe after', 'One seed', 'Sells for'], [[icon(k, 21), '<b>' + n + '</b>', *r] for k, n, *r in CROPS], widths=[28, 92, 72, 84, 48, 50], small=True),
    p('Wick Tyler sells seeds five to a bag, and only those of the season.'))

b.page('High water, low water',
    row(b.scr('t52', 138, cap='<b>Ten to nine, and high.</b> That’s water.'), b.scr('t70', 138, cap='<b>Noon, and low.</b> That’s where the water was.'), gap=14), space(4),
    p('It comes in and it goes out, and it’s about an hour later every day. Your <b>tide book</b> has the times in it, and the arrow at the top of the screen tells you which way it’s going.'),
    ul('For about two hours on either side of low water, you can walk out over the <b>flats</b>.', 'On a <b>falling tide</b> the fish bite sooner, and there are more crabs in a pot.', 'Out on the flats there are oyster beds, and east of the church there is an old graveyard.'),
    box('The tide doesn’t send word. If it catches you out there, somebody will fish you out and stand you on the big dock, dripping.', 'Mind the time!'))

b.page('Crabs',
    b.side('pot', p('Elwood has two pots that he isn’t using. Ask him.'), ol('Take the <b>crab pot</b> in hand.', 'Face the water from a dock or a bank, and press ' + key('B') + '. Bait goes in by itself, if you have any.', 'Look again in the morning, and press ' + key('A') + '.'), width=150),
    row(thing('jimmy', 'Jimmy, $14', 'A he. Blue.') + thing('sook', 'Sook, $8', 'A she. She paints her nails.'), thing('peeler', 'Peeler, $10', 'About to shed. It sulks.') + thing('soft', 'Soft crab, $24', 'Soft all over.'), gap=12),
    box('Put your <b>peelers</b> into the float at the end of the home dock. The next morning they’re soft crabs, and worth more than twice as much.', 'The shedding float.'),
    p('You can have eight pots out.'))

b.page('Fish',
    row(b.scr('cast', 118, crop=(0, 40, 160, 104), cap='<b>1.</b> Face the water,<br>and press ' + key('B') + '.'), b.scr('bite', 118, crop=(0, 40, 160, 104), cap='<b>2.</b> When it jumps and<br>beeps, press ' + key('A') + '.'), b.scr('reel', 118, crop=(0, 40, 160, 104), cap='<b>3.</b> Hold ' + key('A') + ' to reel, and<br>let go before it breaks.'), gap=9),
    p('The left bar is the fish: when it’s full, the fish is yours. The right bar is the line: when <i>that</i> is full, it isn’t. Hold him, let him run, hold him. It’s the same with anybody.'),
    row(thing('spot', 'Spot, $5', 'It has one.') + thing('croaker', 'Croaker, $7', 'It croaks at you.') + thing('perch', 'White perch, $10', 'Sweet in a pan.'), thing('flounder', 'Flounder, $14', 'Both eyes on one side.') + thing('bluefish', 'Bluefish, $16', 'Mind your fingers.') + thing('rockfish', 'Rockfish, $28', 'Seven stripes. Counted.'), gap=12),
    row(thing('oyster', 'Oysters, $9', 'Not from a rod, but off the beds on the flats, in months with an R.'), thing('boot', 'Old boot, $1', 'Size eleven, left. Somebody small wants it.'), gap=12))

b.page('Baking',
    row(b.scr('kitchen', 118, cap='A heart: you have it all.'), b.scr('bakemid', 118, cap='Press ' + key('A') + ' over the full part.'), b.scr('cake', 118, cap='Eight out of eight!'), gap=9),
    p('Stand in front of the stove and press ' + key('A') + '. Every dish has a number of <b>layers</b>. For each of them an arrow runs along a line, and you have to stop it over the full part.'),
    ul('<b>All of them right:</b> you get two.', '<b>At least half:</b> you get one, and it leans a bit.', '<b>Fewer:</b> the gull has it.'),
    p('It takes half an hour, and some pep. When you’ve sold three of the same dish in one day, the next ones go for half. They’ve all already had it.'),
    b.item('a150', 'Loveday', '“Press too soon and you’ll be feeding gulls.”', 48, face=True))

DISHES = [('biscuits', 'Biscuits', 'flour, butter', 15), ('cake', '8-layer cake', 'flour, sugar, butter, eggs', 58), ('crabcakes', 'Crab cakes', 'jimmy, eggs, flour', 42), ('peasoup', 'Pea soup', 'peas, butter', 30), ('berrypie', 'Berry pie', 'strawberries, flour, sugar', 40), ('chowder', 'Chowder', 'rockfish, potatoes, butter', 60), ('tomatopie', 'Tomato pie', 'tomatoes, flour, butter', 36),
          ('cornpudding', 'Corn pudding', 'corn, eggs, sugar', 44), ('melonice', 'Melon ice', 'melon, sugar', 64), ('sweetpie', 'Sweet potato pie', 'sweet potatoes, flour, sugar', 38), ('pumpkinbread', 'Pumpkin bread', 'pumpkin, flour, eggs', 66), ('kalebeans', 'Kale and beans', 'kale, potatoes', 32), ('softroll', 'Soft crab roll', 'soft crab, flour', 50), ('fritters', 'Oyster fritters', 'oysters, flour, eggs', 30)]
b.page('Fourteen dishes',
    table(['', '', 'One each of', 'Sells for'], [[icon(k, 16), '<b>' + n + '</b>', w, '$%d' % c] for k, n, w, c in DISHES], widths=[26, 108, 176, 60], small=True),
    '<div class="c" style="font-size:9pt;margin-top:4pt">There’s a fifteenth. Elwood knows where it grows.</div>')

b.page('Selling',
    b.side('crate', p('<b class="t">The crate</b> stands on the big dock. Whatever you put in goes over with the mail boat, and the money is there in the morning.'), width=116),
    b.side('marsh', p('<b class="t">Captain Marsh</b> is there from 12:30 to 15:30, on all but the bad days. The captain pays at once, and a quarter more for anything baked.'), width=116),
    b.side('order', p('<b class="t">The board</b> by the store says what somebody wants, and for how long. They pay double.'), width=116))

b.page('The store',
    b.side('store', p('Wick Tyler sells seeds and goods at one end of the counter. The larger things are down by the chests. If he hasn’t got it, you don’t need it.'), width=124),
    table(['Larger things', '', ''], [['<b>A hen</b>', '$60', 'Give her a scoop of feed every day, and look in the nest.'], ['<b>Wide hoe</b>', '$150', 'Turns three in a row.'], ['<b>Big can</b>', '$180', 'Waters three in a row.'], ['<b>Bulkhead</b>', '$350', 'Keeps high water off the field.'], ['<b>Golf cart</b>', '$400', 'Goes twice as fast in the lane.'], ['<b>Second oven</b>', '$500', 'Everything you bake makes one more.']], widths=[90, 46, None]),
    p('You can have four hens. One of them is called Gladys. They all are.'))

b.page('Neighbors',
    '<div style="display:grid;grid-template-columns:1fr 1fr;gap:4pt 12pt">' + ''.join([b.item('a154', 'Miss Evans', 'Is ninety-one, and can’t stand you.', 46, face=True), b.item('a156', 'Rev. Tull', 'Preaches about corn.', 46, face=True), b.item('a158', 'Wick Tyler', 'Has the store.', 46, face=True), b.item('a160', 'Nell Tyler', 'His sister. Has the brains.', 46, face=True), b.item('a162', 'Jesse', 'Was the only kid here, for nine years.', 46, face=True), b.item('a164', 'Capt. Marsh', 'Mail, groceries, ministers.', 46, face=True)]) + '</div>',
    ul('Talk to them every day. It does them good.', 'To <b>give</b> somebody something, hold it first: ' + key('START') + ', the bag, and ' + key('A') + '. Then go and talk to them. Once a day is enough.', 'Everybody likes what you’ve grown or baked, and each of them has one favorite. They’ll all but tell you.', 'The more they like you, the ruder they get.', 'When the triplets are fond enough of you, they start to help in the mornings.'))

b.page('The year', table(None, [['<b>Spring 10</b>', 'Blessing of the Fleet', 'Everybody’s down at the dock.'], ['<b>Summer 4</b>', 'Tamsin’s birthday', 'There ought to be a cake.'], ['<b>Summer 11</b>', 'Crab Feast', 'Bring something with crab in it.'], ['<b>Fall 7</b>', 'Homecoming', 'In the church, and there’s singing.'], ['<b>Fall 11</b>', 'The tide is wrong', 'Pick what’s in the low rows.'], ['<b>Fall 12</b>', 'Nor’easter', 'Stay in.'], ['<b>Winter 1</b>', 'First snow', 'Tim has a board for it.'], ['<b>Winter 10</b>', 'Seven Fishes', 'Nobody knows what the fifth one is.'], ['<b>Winter 14</b>', 'The vote', 'In the church. Be there.']], widths=[70, 120, None]),
    row(b.scr('feast', 166, cap='The big dock, in summer'), b.scr('snow', 166, cap='The lane, in winter'), gap=14))

b.page('Eight layers',
    b.side('layers', p('A Smith Island cake has eight layers, and so does a year. You find them under ' + key('START') + '. When one is done, there’s a heart beside it.'), p('How many you have when the vote comes decides how it goes.'), width=148),
    table(None, [['<b>Grow</b>', 'Pick 150 of anything.'], ['<b>Crabs</b>', 'Bring up 120.'], ['<b>Kinds of fish</b>', 'All six. The boot isn’t one.'], ['<b>Kinds baked</b>', 'Ten different dishes.'], ['<b>$100 earned</b>', 'A hundred times over.'], ['<b>Friends</b>', 'Six who are fond of you.'], ['<b>The triplets</b>', 'All three of them.'], ['<b>A peach tree</b>', 'See Elwood.']], widths=[100, None], small=True),
    p('After the vote you can carry on for as many years as you like.'))

b.page('From the back of the tide book',
    ul('Rain waters the field. So look at tomorrow’s weather before you go to bed.', 'Water first, then fish. A tired arm can still hold a rod.', 'If you’re out of pep, eat something: ' + key('SELECT') + ' in the bag. Or go and see Loveday. The kettle’s always hot.', 'The oysters are gone by summer. They come back in fall.', 'Hold something that you’ve baked when you go to see people.', 'Set your pots on the way home, and bake when it’s dark. The clock stands still in the kitchen, except for the oven.', 'If it’s too quiet, count the spoons.'),
    b.item('a152', 'Elwood', '“Hold him, let him run, hold him. Same as anybody. Well, that’s all I know.”', 50, face=True))

b.page('My tide book', lines(14, ['Day', 'High', 'Low', 'Remarks'], [66, 50, 50, 218], ['Summer 5', '13:10', '7:00', 'Fair. Got a bluefish. It got me, too.']))
b.credits(p('Based on <i>Snow Depth at Twinbrook</i><br>by Violet G. Smith'), '256 KB cartridge with one saved game.<br>In the manner of <i>Harvest Moon</i>.<br>Tylerton is a real place, and worth the trip.', picture='a141', width=80)
b.back(b.scr('homedock', 236, crop=(0, 0, 160, 128), style='margin:0 auto') + '<br>We didn’t enjoy having you none.')
b.done()
