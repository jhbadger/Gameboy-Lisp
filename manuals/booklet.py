"""booklet.py -- what all the instruction booklets share: pages, pictures, the drawing of the console, and printing to PDF.

A booklet is a file named after its game (matching-pair.py and so on) that makes a Booklet, adds pages to it, and calls done().
All measures are in points; a page is 440 by 440.  Pictures are in images/GAME/, at their own size, and are enlarged here without
smoothing.  Needs Python 3 with Pillow, and Chromium (or Chrome); the fonts come from Google Fonts the first time.
"""
import base64, io, os, re, subprocess, sys, tempfile, urllib.request
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = {'Nunito': 'nunito/Nunito%5Bwght%5D.ttf', 'Fredoka': 'fredoka/Fredoka%5Bwdth%2Cwght%5D.ttf', 'Chewy': '../apache/chewy/Chewy-Regular.ttf',
         'Bungee': 'bungee/Bungee-Regular.ttf', 'Cherry Bomb One': 'cherrybombone/CherryBombOne-Regular.ttf', 'Alfa Slab One': 'alfaslabone/AlfaSlabOne-Regular.ttf',
         'Racing Sans One': 'racingsansone/RacingSansOne-Regular.ttf', 'Luckiest Guy': '../apache/luckiestguy/LuckiestGuy-Regular.ttf',
         'Creepster': 'creepster/Creepster-Regular.ttf', 'Limelight': 'limelight/Limelight-Regular.ttf', 'Lobster': 'lobster/Lobster-Regular.ttf',
         'Titan One': 'titanone/TitanOne-Regular.ttf', 'Righteous': 'righteous/Righteous-Regular.ttf'}

def font_file(name):
    folder = os.path.join(HERE, '.fonts'); os.makedirs(folder, exist_ok=True)
    file = os.path.join(folder, name.replace(' ', '') + '.ttf')
    if not os.path.exists(file):
        path = os.path.normpath('ofl/' + FONTS[name])
        with urllib.request.urlopen('https://raw.githubusercontent.com/google/fonts/main/' + path) as r: data = r.read()
        with open(file, 'wb') as f: f.write(data)
    return file

def shade(color, by):
    "COLOR nearer to white (BY above 0) or to black (below 0)."
    c = [int(color[i:i + 2], 16) for i in (1, 3, 5)]; to = 255 if by > 0 else 0
    return '#' + ''.join('%02x' % round(v + (to - v) * abs(by)) for v in c)

# ---- what stands on a page ----------------------------------------------------------------------------------------------------------

def p(text, style=''): return f'<p style="{style}">{text}</p>'
def h2(text): return f'<h2>{text}</h2>'
def box(text, title=None): return '<div class="box">' + (f'<b class="t">{title}</b> ' if title else '') + text + '</div>'
def ul(*items): return '<ul>' + ''.join(f'<li>{i}</li>' for i in items) + '</ul>'
def ol(*items): return '<ol>' + ''.join(f'<li>{i}</li>' for i in items) + '</ol>'
def row(*parts, gap=12, widths=None, align='flex-start'):
    widths = widths or [None] * len(parts)
    return f'<div class="row" style="gap:{gap}pt;align-items:{align}">' + ''.join(f'<div style="{"flex:none;width:%spt" % w if w else "flex:1;min-width:0"}">{x}</div>' for x, w in zip(parts, widths)) + '</div>'
def table(head, rows, widths=None, small=False, center=()):
    cell = lambda t, v, i: f'<{t} style="{"width:%spt;" % widths[i] if widths and widths[i] else ""}{"text-align:center" if i in center else ""}">{v}</{t}>'
    return f'<table class="{"small" if small else ""}">' + ('<tr>' + ''.join(cell('th', h, i) for i, h in enumerate(head)) + '</tr>' if head else '') + \
           ''.join('<tr>' + ''.join(cell('td', c, i) for i, c in enumerate(r)) + '</tr>' for r in rows) + '</table>'
def key(name): return f'<span class="key {"round" if len(name) == 1 else ""}">{name}</span>'
def space(n): return f'<div style="height:{n}pt"></div>'
def grid(cells, columns, gap=8): return f'<div style="display:grid;grid-template-columns:repeat({columns},1fr);gap:{gap}pt">' + ''.join(f'<div>{c}</div>' for c in cells) + '</div>'
def lines(n, heads, widths, first=None):
    "Lines to write on."
    rows = ([first] if first else []) + [[''] * len(heads)] * (n - bool(first))
    return '<table class="memo"><tr>' + ''.join(f'<th style="width:{w}pt">{h}</th>' for h, w in zip(heads, widths)) + '</tr>' + ''.join('<tr>' + ''.join(f'<td>{c}</td>' for c in r) + '</tr>' for r in rows) + '</table>'

class Booklet:
    def __init__(self, game, title, font, main, accent, pale='', ink='#1c1830', size=17, head='#ffffff', upper=True, pattern='dots'):
        self.game, self.title, self.font, self.main, self.accent, self.ink = game, title, font, main, accent, ink
        self.pale, self.size, self.head, self.upper, self.pattern = pale or shade(main, .87), size, head, upper, pattern
        self.pages, self.toc, self.toc_at, self.cache = [], [], None, {}

    # -- pictures
    def picture(self, name, crop=None):
        "NAME from images/GAME/ as a data address, enlarged four times; CROP is x y w h."
        if (name, crop) not in self.cache:
            im = Image.open(os.path.join(HERE, 'images', self.game, name + '.png')).convert('RGBA')
            if crop: im = im.crop((crop[0], crop[1], crop[0] + crop[2], crop[1] + crop[3]))
            size = im.size; k = 2 if im.width > 320 else 4 if im.width >= 100 else 8
            out = io.BytesIO(); big = im.resize((im.width * k, im.height * k), Image.NEAREST)
            if big.getextrema()[3][0] == 255: big = big.convert('RGB')
            if len(big.getcolors(1 << 24) or range(999)) <= 256 and big.mode == 'RGB': big = big.convert('P', palette=Image.ADAPTIVE, colors=256)
            big.save(out, 'PNG', optimize=True)
            self.cache[name, crop] = ('data:image/png;base64,' + base64.b64encode(out.getvalue()).decode(), size)
        return self.cache[name, crop]
    def img(self, name, width=None, crop=None, style='', cls=''):
        url, (w, h) = self.picture(name, crop); width = width or w
        return f'<img class="{cls}" src="{url}" style="width:{width:g}pt;height:{width * h / w:g}pt;{style}">'
    def scr(self, name, width=160, crop=None, cap=None, style=''):
        "A picture of the screen, with a rim, and words below it."
        return f'<figure style="width:{width}pt;{style}">' + self.img(name, width, crop, cls='scr') + (f'<figcaption>{cap}</figcaption>' if cap else '') + '</figure>'
    def side(self, name, *parts, width=160, crop=None, cap=None, right=False):
        "A picture of the screen, and words beside it."
        shot = self.scr(name, width, crop, cap); text = ''.join(parts)
        return row(text, shot, widths=[None, width]) if right else row(shot, text, widths=[width, None])
    def item(self, picture, name, text, size=40, crop=None, face=False, gap=None):
        art = self.img(picture, size, crop, cls='face' if face else '') if picture else f'<div class="q" style="width:{size}pt;height:{size}pt;font-size:{size * .62}pt;line-height:{size}pt">?</div>'
        return f'<div class="item"{" style=margin-bottom:%spt" % gap if gap is not None else ""}>{art}<div><b class="t">{name}</b>{text}</div></div>'
    def screen_parts(self, name, marks, width=230, crop=None, height=None):
        """A picture of the screen with numbers around it.  MARKS: (number, x, y in the picture, side: l r t b)."""
        _, (w, h) = self.picture(name, crop); k = width / w; high = h * k; left = (380 - width) / 2; top = 24 if any(m[3] == 't' for m in marks) else 4
        bottom = 24 if any(m[3] == 'b' for m in marks) else 4
        s = f'<div style="position:relative;width:380pt;height:{top + high + bottom}pt;margin:0 auto 4pt">' + self.img(name, width, crop, cls='scr', style=f'position:absolute;left:{left}pt;top:{top}pt')
        s += f'<svg style="position:absolute;left:0;top:0;width:380pt;height:{top + high + bottom}pt" viewBox="0 0 380 {top + high + bottom}">'
        for n, x, y, side in marks:
            x, y = left + x * k, top + y * k
            ex, ey = {'l': (left - 26, y), 'r': (left + width + 26, y), 't': (x, 9), 'b': (x, top + high + 15)}[side]
            s += f'<path d="M{x:.1f} {y:.1f}L{ex:.1f} {ey:.1f}" stroke="#fff" stroke-width="3.4"/><path d="M{x:.1f} {y:.1f}L{ex:.1f} {ey:.1f}" stroke="{self.accent}" stroke-width="1.6"/><circle cx="{x:.1f}" cy="{y:.1f}" r="2.6" fill="{self.accent}" stroke="#fff"/>'
            s += f'<circle cx="{ex:.1f}" cy="{ey:.1f}" r="8.5" fill="{self.accent}"/><text x="{ex:.1f}" y="{ey + 3.6:.1f}" text-anchor="middle" font-size="10.5" font-weight="900" fill="#fff">{n}</text>'
        return s + '</svg></div>'
    def legend(self, *parts, columns=2):
        "What the numbers around a picture mean: (number, name, words)."
        return f'<div class="legend" style="columns:{columns}">' + ''.join(f'<p>{self.num(n)}<b class="t">{name}</b> {text}</p>' for n, name, text in parts) + '</div>'
    def num(self, n): return f'<span class="num">{n}</span>'
    def console(self, pad='Control Pad', a='A Button', b='B Button', start='START', select='SELECT', shot=None):
        "The console, with a word for each button."
        c, d = self.main, self.ink
        lines = [('M133 150H112', pad), ('M245 145H268', a), ('M212 165V174H268', b), ('M168 186H112', select), ('M202 189V200H268', start)]
        picture = f'<image href="{self.picture(shot)[0]}" x="147" y="17" width="86" height="77.4" preserveAspectRatio="none"/>' if shot else ''
        def label(x, y, text, end=''): return f'<text x="{x}" y="{y}" {end} font-size="11" font-weight="900">{text}</text>'
        return f'''<svg viewBox="0 0 380 212" style="display:block;width:370pt;height:206.4pt;margin:0 auto 4pt" fill="{d}">
<rect x="124" y="3" width="132" height="206" rx="11" fill="{shade(c, .25)}" stroke="{d}" stroke-width="2"/><path d="M126 118Q190 126 254 118" stroke="{shade(c, -.15)}" stroke-width="1.5" fill="none"/>
<rect x="134" y="10" width="112" height="93" rx="7" fill="#26222e"/><rect x="147" y="17" width="86" height="77.4" fill="{shade(c, .8)}"/>{picture}<circle cx="140.5" cy="46" r="2" fill="#e83838"/>
<path d="M144 133h12v11h11v12h-11v11h-12v-11h-11v-12h11z" fill="#26222e"/><circle cx="212" cy="156" r="9" fill="#26222e"/><circle cx="236" cy="145" r="9" fill="#26222e"/>
<g fill="#fff" font-weight="900" font-size="9" text-anchor="middle"><text x="212" y="159.4">B</text><text x="236" y="148.4">A</text></g>
<g fill="#26222e"><rect x="168" y="183" width="16" height="6" rx="3"/><rect x="194" y="183" width="16" height="6" rx="3"/></g>
<g fill="{shade(c, -.25)}">{''.join(f'<circle cx="{228 + 5 * i}" cy="{190 + 5 * j}" r="1.3"/>' for i in range(5) for j in range(3))}</g>
<g stroke="{self.accent}" stroke-width="1.5" fill="none"><path d="{''.join(l for l, t in lines if t)}"/></g>
{label(108, 154, pad, 'text-anchor="end"')}{label(272, 149, a)}{label(272, 178, b)}{label(108, 190, select, 'text-anchor="end"')}{label(272, 204, start)}</svg>'''

    # -- pages
    def add(self, html, cls='', style=''): self.pages.append((html, cls, style))
    def page(self, title, *parts, toc=None, sub=False):
        "A page with a head.  TOC is its name in the table of contents, or False."
        if toc is not False: self.toc.append((toc or title, len(self.pages) + 1))
        self.add(f'<h1>{title}</h1><div class="body">' + ''.join(parts) + '</div>')
    def more(self, *parts): self.add('<div class="body bare">' + ''.join(parts) + '</div>')
    def cover(self, picture, crop, tag, below=''):
        self.add(f'<div class="cover-art">{self.img(picture, 440, crop)}</div><div class="cover-foot"><div class="ib">INSTRUCTION BOOKLET</div><div class="tag">{tag}</div>{below}</div>', 'cover')
    def contents(self, extra=''): self.toc_at = len(self.pages); self.add(extra)
    def back(self, html): self.add(html, 'cover back')

    def css(self):
        m, a, k = self.main, self.accent, self.ink
        pattern = {'dots': f'radial-gradient({shade(m, .16)} 22%,transparent 23%) 0 0/16pt 16pt,radial-gradient({shade(m, .16)} 22%,transparent 23%) 8pt 8pt/16pt 16pt',
                   'stripes': f'repeating-linear-gradient(45deg,{shade(m, .13)} 0 10pt,transparent 10pt 20pt)', 'checks': f'conic-gradient({shade(m, .13)} 25%,transparent 0 50%,{shade(m, .13)} 0 75%,transparent 0) 0 0/28pt 28pt',
                   'bars': f'repeating-linear-gradient(90deg,{shade(m, .12)} 0 12pt,transparent 12pt 24pt)', 'waves': f'radial-gradient(circle at 50% 100%,transparent 9pt,{shade(m, .2)} 9pt 11pt,transparent 11pt) 0 0/24pt 12pt',
                   'wood': f'repeating-linear-gradient(0deg,{shade(m, .1)} 0 2pt,transparent 2pt 7pt,{shade(m, -.12)} 7pt 8pt,transparent 8pt 17pt)'}[self.pattern]
        fonts = ''.join(f"@font-face{{font-family:'{f}';src:url(file://{font_file(f)});font-weight:{'200 1000' if f == 'Nunito' else '300 700' if f == 'Fredoka' else '400'}}}" for f in ('Nunito', self.font))
        return fonts + f'''@page{{size:440pt 440pt;margin:0}}*{{box-sizing:border-box;margin:0;padding:0}}
body{{font:600 11pt/1.36 Nunito,sans-serif;color:{k};-webkit-print-color-adjust:exact;print-color-adjust:exact}}svg text{{font-family:Nunito}}
.page{{width:440pt;height:440pt;position:relative;overflow:hidden;background:#fff;break-after:page}}
h1{{font:{'600' if self.font == 'Fredoka' else '400'} {self.size}pt/1 '{self.font}';{'text-transform:uppercase;letter-spacing:.04em;' if self.upper else ''}color:{self.head};background:{pattern},{m};height:42pt;padding:0 28pt;display:flex;align-items:center;border-bottom:4pt solid {a}}}
.body{{padding:13pt 28pt 0}}.bare{{padding-top:26pt}}
h2{{font:{'600' if self.font == 'Fredoka' else '400'} {self.size * .8:.1f}pt/1.15 '{self.font}';color:{shade(m, -.12) if m != '#ffffff' else k};margin:9pt 0 3pt}}h2:first-child{{margin-top:0}}
p{{margin-bottom:6.5pt}}b,strong{{font-weight:900}}img{{display:block;image-rendering:pixelated}}ul,ol{{padding-left:15pt;margin-bottom:6pt}}li{{margin-bottom:4pt}}li::marker{{color:{a};font-weight:900}}
.scr{{border-radius:3pt;outline:1.6pt solid {k}}}figure{{margin-bottom:8pt}}figcaption{{font-size:8.8pt;line-height:1.25;text-align:center;margin-top:4.5pt;font-weight:700}}
.row{{display:flex}}.row>div>*:last-child{{margin-bottom:0}}.row{{margin-bottom:9pt}}
.box{{background:{self.pale};border:1.6pt solid {m};border-radius:7pt;padding:7pt 10pt;margin:6pt 0 7pt}}.box p:last-child{{margin:0}}.box ul:last-child{{margin:0}}.t{{color:{shade(m, -.25)}}}
.item{{display:flex;gap:10pt;align-items:center;margin-bottom:7pt;line-height:1.3}}.item>img,.item>.q{{flex:none}}.item b.t{{display:block;font-size:11.4pt}}
.face{{border-radius:5pt;outline:1.6pt solid {k}}}.q{{background:{m};color:#fff;font-weight:900;text-align:center;border-radius:5pt}}
table{{border-collapse:collapse;width:100%;margin-bottom:8pt;font-size:9.6pt;line-height:1.25}}th{{background:{m};color:{self.head};font-weight:900;text-align:left;padding:3pt 6pt}}td{{padding:3pt 6pt;border-bottom:.8pt solid {shade(m, .55)};vertical-align:middle}}tr:nth-child(odd) td{{background:{self.pale}}}
table.small{{font-size:8.4pt;line-height:1.18}}table.small td,table.small th{{padding:2pt 4.5pt}}table.memo td{{height:22pt;background:none!important;border-bottom:1pt solid {k};font:italic 11pt Nunito}}table.memo{{margin-top:4pt}}
.key{{display:inline-block;background:#33303c;color:#fff;font-weight:900;font-size:.8em;line-height:1.35;padding:0 5pt;border-radius:7pt;vertical-align:.08em}}.key.round{{padding:0;width:1.35em;text-align:center;border-radius:50%}}
.num{{display:inline-block;background:{a};color:#fff;font-weight:900;font-size:.82em;line-height:1.45;min-width:1.45em;text-align:center;border-radius:1em;margin-right:3pt}}
.no{{position:absolute;bottom:10pt;width:23pt;height:23pt;line-height:23pt;border-radius:50%;background:{m};color:{self.head};font-weight:900;font-size:9.5pt;text-align:center}}
.toc div{{display:flex;margin-bottom:3.4pt;font-weight:800;font-size:11.4pt}}.toc i{{flex:1;border-bottom:1.6pt dotted {m};margin:0 6pt 4pt}}
.cover{{background:{pattern},{m};color:{self.head};text-align:center}}.cover-art{{border-bottom:6pt solid {a}}}
.cover-foot{{position:absolute;left:0;right:0;bottom:0;top:var(--foot);display:flex;flex-direction:column;align-items:center;justify-content:center}}
.ib{{background:{a};color:#fff;font-weight:1000;font-size:16pt;letter-spacing:.17em;padding:5pt 18pt;border-radius:20pt}}.tag{{font-weight:800;font-size:11pt;margin-top:9pt}}
.legend{{column-gap:16pt;font-size:10.2pt;line-height:1.3}}.legend p{{break-inside:avoid;margin-bottom:5pt}}
.fine{{font-size:8.6pt;line-height:1.35;font-weight:600}}.c{{text-align:center}}.c img,.c figure{{margin-left:auto;margin-right:auto}}
.back{{display:flex;flex-direction:column;align-items:center;justify-content:center;font-weight:800;font-size:13pt;line-height:1.5}}.back img{{outline:3pt solid {a};border-radius:4pt;margin-bottom:16pt}}'''

    def html(self):
        out = []
        for i, (body, cls, style) in enumerate(self.pages):
            if i == self.toc_at:
                body = '<h1>Contents</h1><div class="body"><div class="toc" style="margin-top:4pt;line-height:%s">' % (1.36 if len(self.toc) < 18 else 1.24) + ''.join(f'<div>{t}<i></i>{n}</div>' for t, n in self.toc) + '</div>' + body + '</div>'
            number = '' if 'cover' in cls else f'<div class="no" style="{"right" if i % 2 == 0 else "left"}:22pt">{i + 1}</div>'
            out.append(f'<section class="page {cls}" style="{style}">{body}{number}</section>')
        w, h = re.search(r'width:440pt;height:([\d.]+)pt', self.pages[0][0]).group(0, 1)
        return f'<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>{self.title}: Instruction Booklet</title><style>:root{{--foot:{float(h) + 6}pt}}{self.css()}</style></head><body>' + ''.join(out) + '</body></html>'

    def done(self):
        if len(self.pages) % 4: print(f'{self.game}: {len(self.pages)} pages are not a multiple of four, so it cannot be stapled')
        chrome = os.environ.get('CHROMIUM') or next((c for c in ('/opt/pw-browsers/chromium', '/usr/bin/chromium', '/usr/bin/google-chrome', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome') if os.path.exists(c)), 'chromium')
        with tempfile.TemporaryDirectory() as folder:
            page = os.environ.get('KEEP_HTML') and os.path.join(os.environ['KEEP_HTML'], self.game + '.html') or os.path.join(folder, 'b.html')
            with open(page, 'w', encoding='utf-8') as f: f.write(self.html())
            pdf = os.path.join(HERE, self.game + '.pdf')
            subprocess.run([chrome, '--headless', '--no-sandbox', '--disable-gpu', '--allow-file-access-from-files', '--user-data-dir=' + folder + '/profile', '--no-pdf-header-footer', '--print-to-pdf=' + pdf, 'file://' + page], check=True, stderr=subprocess.DEVNULL, stdout=subprocess.DEVNULL)
        print(f'{pdf}: {len(self.pages)} pages, {os.path.getsize(pdf) // 1024} KB')

    # -- pages that every booklet has
    def credits(self, credit, size, extra='', picture=None, width=48, crop=None):
        self.page('Credits', f'<div class="c" style="padding-top:2pt"><p><b class="t" style="font-size:13pt">{self.title.upper()}</b></p>' + credit +
                  p('<b class="t">Made with</b><br>NeoGenera and its Game Boy Tool Kit', 'margin-top:9pt') + extra +
                  f'<p class="fine" style="margin-top:9pt">{size}<br>For one player. For the Game Boy Color only.<br>Game Boy and Game Boy Color are trademarks of Nintendo.<br>This game and booklet are not made, licensed or endorsed by Nintendo.</p>' +
                  (space(6) + self.img(picture, width, crop) if picture else '') + '</div>', toc=False)
