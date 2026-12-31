"""Adds English spelling and closer stand-ins for Word's fonts to soffice.data, and leaves out fonts for scripts nobody here writes.
Only repacks the data file, so it needs no compiling.   Usage: python extras.py engine-folder dictionaries-en-folder fonts-folder"""
import fnmatch, json, os, sys
from fontTools.ttLib import TTFont
from fontTools.ttLib.scaleUpem import scale_upem
from fontTools.varLib import instancer

FONTS, SPELL = '/instdir/share/fonts/truetype/', '/instdir/share/registry/'
DROP = ['LinLibertine*', 'LinBiolinum*', 'Amiri*', 'NotoKufi*', 'NotoNaskh*', 'NotoSansArabic*', 'NotoSansLisu*', 'NotoSansLao*', 'NotoSerifLao*', 'NotoSansGeorgian*', 'NotoSerifGeorgian*',
        'NotoSansArmenian*', 'NotoSerifArmenian*', 'ReemKufi*', 'Scheherazade*', 'DejaVuMathTeXGyre*', 'DejaVuSans-ExtraLight*', 'example*.od?']
# file, new family, size for regular and bold so lines break where Word breaks them, height above and below the line (measured, as a share of the text size)
FIT = [('Gelasio', 'Gelasio Fit', 1, 1, .917, .219), ('HankenGrotesk', 'Hanken Fit', .975, 1.013, .939, .282)]
ALIKE = {'Georgia': 'Gelasio Fit', 'Aptos': 'Hanken Fit', 'Aptos Display': 'Hanken Fit', 'Verdana': 'DejaVu Sans', 'Tahoma': 'DejaVu Sans Condensed', 'Segoe UI': 'Noto Sans', 'Segoe UI Symbol': 'DejaVu Sans', 'Segoe UI Emoji': 'DejaVu Sans'}
CONFIG = """<?xml version="1.0"?>
<oor:data xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:oor="http://openoffice.org/2001/registry"><dependency file="main"/><oor:component-data oor:name="Linguistic" oor:package="org.openoffice.Office"><node oor:name="ServiceManager"><node oor:name="Dictionaries"><node oor:name="HunSpellDic_en_US" oor:op="fuse"><prop oor:name="Locations" oor:type="oor:string-list"><value>file://%sen_US.aff file://%sen_US.dic</value></prop><prop oor:name="Format" oor:type="xs:string"><value>DICT_SPELL</value></prop><prop oor:name="Locales" oor:type="oor:string-list"><value>en-US</value></prop></node></node></node></oor:component-data></oor:data>
""" % (SPELL, SPELL)

engine, words, fonts = sys.argv[1:4]
read = lambda *p: open(os.path.join(*p), 'rb').read()
meta = json.loads(read(engine, 'soffice.data.js.metadata')); data = read(engine, 'soffice.data')
files = {f['filename']: data[f['start']:f['end']] for f in meta['files']}
files = {n: b for n, b in files.items() if not any(fnmatch.fnmatch(n.rsplit('/', 1)[1], d) for d in DROP)}

for source, family, regular, bold, up, down in FIT:
    for italic in (0, 1):
        for weight, size in ((400, regular), (700, bold)):
            f = instancer.instantiateVariableFont(TTFont(os.path.join(fonts, source + ('-Italic' if italic else '') + '[wght].ttf')), {'wght': weight})
            em = f['head'].unitsPerEm; scale_upem(f, round(em * size)); f['head'].unitsPerEm = em                       # draws the letters smaller or larger
            h, o = f['hhea'], f['OS/2']; h.ascent = o.usWinAscent = o.sTypoAscender = round(up * em); o.usWinDescent = round(down * em); h.descent = o.sTypoDescender = -o.usWinDescent; h.lineGap = o.sTypoLineGap = 0
            style = ('Bold ' if weight == 700 else '') + ('Italic' if italic else '') or 'Regular'; style = style.strip()
            o.usWeightClass = weight; o.fsSelection = o.fsSelection & ~0x61 | (0x20 if weight == 700 else 0) | (1 if italic else 0) | (0x40 if style == 'Regular' else 0); f['head'].macStyle = (weight == 700) | italic << 1
            for n in (16, 17, 21, 22, 25): f['name'].removeNames(nameID=n)
            for n, t in ((1, family), (2, style), (3, family + ' ' + style), (4, family + ' ' + style), (6, family.replace(' ', '') + '-' + style.replace(' ', ''))): f['name'].setName(t, n, 3, 1, 0x409)
            if 'STAT' in f: del f['STAT']
            out = os.path.join(engine, 'font.tmp'); f.save(out); files[FONTS + family.replace(' ', '') + '-' + style.replace(' ', '') + '.ttf'] = read(out); os.remove(out)

conf = FONTS + 'fc_local.conf'; rules = ''.join(f'<match target="pattern"><test name="family"><string>{a}</string></test><edit name="family" mode="assign" binding="same"><string>{b}</string></edit></match>\n' for a, b in ALIKE.items())
files[conf] = files[conf].replace(b'</fontconfig>', rules.encode() + b'</fontconfig>')
for n in ('en_US.aff', 'en_US.dic'): files[SPELL + n] = read(words, n)
files[SPELL + 'spelling-en.xcd'] = CONFIG.encode()

at, listed, out = 0, [], bytearray()
for n, b in files.items(): listed.append({'filename': n, 'start': at, 'end': at + len(b)}); out += b; at += len(b)
open(os.path.join(engine, 'soffice.data'), 'wb').write(out); open(os.path.join(engine, 'soffice.data.js.metadata'), 'w').write(json.dumps({'files': listed, 'remote_package_size': at}, separators=(',', ':')))
print('data', len(data), '->', at)
