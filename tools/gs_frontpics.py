#!/usr/bin/env python3
"""Import each Pokemon's other Gold/Silver front sprite as its alternate sprite.

Crystal's front sprite is a (usually retouched) copy of either the Gold or the
Silver sprite. This tool works out which one, then copies the *other* version's
sprite from a pokegold checkout into gfx/pokemon/<name>/front_gold.png or
front_silver.png, and writes data/pokemon/alt_pic_pointers.asm and
gfx/alt_pics.asm to match.

Usage: tools/gs_frontpics.py [path/to/pokegold] [path/to/built/tree]
       (defaults: reference/pokegold, and this tree)

The sprites are packed into the "Alt Pics" sections by their compressed size,
which is read from front_*.2bpp.lz files left by an earlier build in the
built tree. Sprites that have never been built are assumed to be 420 bytes.

The sprites keep Crystal's palette, which is per species. Where Crystal
reversed the two middle colours of a palette, the imported sprite's colour
indexes are reversed too (SWAP_MIDDLE_COLORS).
"""
import os
import sys
import warnings

from PIL import Image

warnings.simplefilter('ignore')

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GOLD = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'reference', 'pokegold')
BUILT = sys.argv[2] if len(sys.argv) > 2 else ROOT

# Room for sprites in each "Alt Pics" section, in bytes. Each section is
# pinned to a bank in layout.link; the last one takes whatever is left.
SECTION_ROOM = [14900, 16100, 15000, 12600, 11300, 8900, 8600, 8500, 8200]

# Species whose Gold and Silver sprites are identical. Crystal only redrew two
# of them from scratch; those two get the Gold/Silver sprite as the alternate.
SHARED_WITH_NEW_CRYSTAL_ART = {'raikou', 'swinub'}

# Crystal reversed the two middle palette colours of these species.
SWAP_MIDDLE_COLORS = {'jynx', 'spearow'}

# Force which version Crystal's sprite stands for: 'gold' or 'silver'.
# The alternate sprite is then taken from the other version.
OVERRIDES = {}


def load(path, first_frame=False):
    im = Image.open(path)
    assert im.mode == 'P', path
    w = im.size[0]
    if first_frame:
        im = im.crop((0, 0, w, w))
    return w, list(im.tobytes()), im.getpalette()[:12]


def pad(w, px, size=64):
    out = [0] * (size * size)
    ox = (size - w) // 2
    oy = size - 4 - w
    for y in range(w):
        out[(y + oy) * size + ox:(y + oy) * size + ox + w] = px[y * w:(y + 1) * w]
    return out


def difference(a, b, size=64, reach=4):
    """Fewest differing pixels over small shifts of one sprite against the other."""
    best = None
    for dy in range(-reach, reach + 1):
        for dx in range(-reach, reach + 1):
            d = 0
            for y in range(max(0, dy), min(size, size + dy)):
                ra = a[y * size:(y + 1) * size]
                rb = b[(y - dy) * size:(y - dy + 1) * size]
                if dx >= 0:
                    d += sum(1 for p, q in zip(ra[dx:], rb[:size - dx]) if p != q)
                else:
                    d += sum(1 for p, q in zip(ra[:size + dx], rb[-dx:]) if p != q)
            if best is None or d < best:
                best = d
    return best


EGG_ROW = object()


def species_order():
    """Front pic labels in species order; None where a species has no entry (Unown),
    EGG_ROW for the Egg, which has an id between two species but is not one."""
    names = []
    lines = []
    for line in open(os.path.join(ROOT, 'data', 'pokemon', 'pic_pointers.asm')):
        line = line.split(';')[0].strip()
        if line.startswith('assert_table_length NUM_POKEMON'):
            break
        if line.startswith('dba_pic') or line.startswith('dbw'):
            lines.append(line)
    for front in lines[0::2]:
        label = front.split()[1] if front.startswith('dba_pic') else ''
        if label.endswith('Frontpic'):
            names.append(label[:-len('Frontpic')])
        elif label == 'EggPic':
            names.append(EGG_ROW)
        else:
            names.append(None)
    return names


def folder_for(label):
    special = {'NidoranF': 'nidoran_f', 'NidoranM': 'nidoran_m', 'FarfetchD': 'farfetch_d',
               'MrMime': 'mr__mime', 'HoOh': 'ho_oh'}
    if label in special:
        return special[label]
    return label.lower()


def main():
    labels = species_order()
    rows = []
    report = []
    for label in labels:
        if label is None or label is EGG_ROW:
            rows.append((label, None, None))
            continue
        name = folder_for(label)
        crystal = os.path.join(ROOT, 'gfx', 'pokemon', name, 'front.png')
        gs_dir = os.path.join(GOLD, 'gfx', 'pokemon', name)
        for old in ('front_gold.png', 'front_silver.png'):
            path = os.path.join(ROOT, 'gfx', 'pokemon', name, old)
            if os.path.exists(path):
                os.remove(path)
        if not os.path.exists(crystal) or not os.path.isdir(gs_dir):
            rows.append((label, name, None))
            continue
        cw, cp, cpal = load(crystal, True)
        if os.path.exists(os.path.join(gs_dir, 'front.png')):
            if name not in SHARED_WITH_NEW_CRYSTAL_ART:
                rows.append((label, name, None))
                report.append((name, 'shared', None, None))
                continue
            crystal_is, alt, src = 'gold', 'silver', os.path.join(gs_dir, 'front.png')
            report.append((name, 'shared, redrawn in Crystal', None, None))
        else:
            gw, gp, _ = load(os.path.join(gs_dir, 'front_gold.png'))
            sw, sp, _ = load(os.path.join(gs_dir, 'front_silver.png'))
            c = pad(cw, cp)
            dg = 0 if (cw, cp) == (gw, gp) else difference(c, pad(gw, gp))
            ds = 0 if (cw, cp) == (sw, sp) else difference(c, pad(sw, sp))
            crystal_is = OVERRIDES.get(name, 'gold' if dg <= ds else 'silver')
            alt = 'silver' if crystal_is == 'gold' else 'gold'
            src = os.path.join(gs_dir, 'front_%s.png' % alt)
            ink = sum(1 for x in cp if x) or 1
            report.append((name, crystal_is, round(100 * dg / ink), round(100 * ds / ink)))
        w, px, _ = load(src)
        if name in SWAP_MIDDLE_COLORS:
            px = [{1: 2, 2: 1}.get(p, p) for p in px]
        out = Image.frombytes('P', (w, w), bytes(px))
        out.putpalette(cpal)
        out.save(os.path.join(ROOT, 'gfx', 'pokemon', name, 'front_%s.png' % alt), bits=2)
        rows.append((label, name, alt))

    with open(os.path.join(ROOT, 'data', 'pokemon', 'alt_pic_pointers.asm'), 'w') as f:
        f.write('; Each species\' other front sprite, taken from Gold or Silver.\n')
        f.write('; Crystal\'s own sprite stands for one version; this table holds the other.\n')
        f.write('; Generated by tools/gs_frontpics.py. Pics are defined in gfx/alt_pics.asm.\n\n')
        f.write('; Each entry: the version whose DVs show this sprite, its dimensions,\n')
        f.write('; then its bank and address. All zero if the species has no other sprite.\n\n')
        f.write('AltPicPointers::\n; entries correspond to species constants\n')
        f.write('\ttable_width ALT_PIC_ENTRY_LENGTH, AltPicPointers\n')
        for label, name, alt in rows:
            if alt is None:
                f.write('\tdb 0, 0, 0, 0, 0 ; %s\n' % ('Egg' if label is EGG_ROW else label or 'Unown'))
            else:
                f.write('\tdb PIC_VARIANT_%s\n' % alt.upper())
                f.write('\tINCBIN "gfx/pokemon/%s/front_%s.dimensions"\n' % (name, alt))
                f.write('\tdba %sAltFrontpic\n' % label)
        f.write('\tassert_table_length NUM_POKEMON\n')

    with open(os.path.join(ROOT, 'gfx', 'alt_pics.asm'), 'w') as f:
        f.write('; Alternate front sprites. Generated by tools/gs_frontpics.py.\n')
        f.write('; See data/pokemon/alt_pic_pointers.asm.\n')
        section = 0
        used = None
        for label, name, alt in rows:
            if not alt:
                continue
            built = os.path.join(BUILT, 'gfx', 'pokemon', name, 'front_%s.2bpp.lz' % alt)
            size = os.path.getsize(built) if os.path.exists(built) else 420
            if used is not None and used + size > SECTION_ROOM[section] and section + 1 < len(SECTION_ROOM):
                section += 1
                used = None
            if used is None:
                f.write('\n\nSECTION "Alt Pics %d", ROMX\n\n' % (section + 1))
                used = 0
            used += size
            f.write('%sAltFrontpic: INCBIN "gfx/pokemon/%s/front_%s.2bpp.lz"\n' % (label, name, alt))

    for r in report:
        print('\t'.join(str(x) for x in r))


if __name__ == '__main__':
    main()
