# Assemble les dessins des sorts de la saison Parchomancie (EMU129-380) avec ceux de Dofus Retro 1.50.2 : l'icône de chaque sort,
# dans les trois styles d'icônes, et le dessin de sa page de parchomancie.
#
#   python3 tools/make-season-spell-art.py <clips du client Retro> client/clips
#
# Dans le Retro, une page réunit un papier, le dessin du sort et des plis : c'est ce que décrivent clips/items/75/26.swf à 29.swf,
# un par rareté. Il leur manque le papier (667.swf à 670.swf), absent du client : sa couleur vient d'une vidéo d'époque.
import csv
import importlib.util
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from retro_swf_tags import read_swf, write_swf  # noqa: E402

COMPOSER = importlib.util.spec_from_file_location('composer', os.path.join(HERE, 'compose-retro-spell-icons.py'))
composer = importlib.util.module_from_spec(COMPOSER)
COMPOSER.loader.exec_module(composer)

WHITE = 0xFFFFFF
DARK = 0x40024E
# Fond de chaque type de sort en couleur ; en noir et blanc, le Retro donne à tous le même encadrement
TYPES = {'water': 3101320, 'air': 6061357, 'fire': 11545130, 'earth': 7158042, 'neutral': 6972745, 'multi': 5984904,
         'boost': 11175706, 'mastery': 9795407, 'souls': 12987681, 'summon': 7942967, 'heal': 8934013, 'special': 1482860}
FRAMES = {'mastery': DARK, 'souls': DARK}
CLASSIC = (WHITE, 3677252, 6573677)
# Le papier de chaque rareté et le dessin du Retro qui le porte ; celui des épiques n'est sur aucune image connue
PAGES = {'common': (26, 0xEAF3E0), 'rare': (27, 0xE4E4F5), 'epic': (28, 0xF7E8CC), 'legendary': (29, 0xFADFDF)}
PAGE_FIRST_ID = 20400  # le numéro du parchemin : celui du sort plus 400
IMPORT, PLACE, SHAPE, SPRITE = 71, 26, 2, 39
SKIPPED = (0, 1, 9, 56, 69, 77)
GLYPH_OFFSET = 100
CHARACTER, MATRIX, CLIP_DEPTH = 0x02, 0x04, 0x40
PAPER_DEPTH = 2


def rows():
    with open(os.path.join(HERE, 'season-art', 'parchomancy-spells.csv'), encoding='utf-8') as table:
        yield from csv.DictReader((line for line in table if not line.startswith('#')), delimiter=';')


def paper(tags, number, color):
    """Le papier : la forme du masque de la page, dans cette couleur, à la même place."""
    mask = next(data for code, data in tags if code == PLACE and data[0] & CLIP_DEPTH)
    shape = bytearray(next(data for code, data in tags if code == SHAPE))
    rect_end = composer.skip_rect(shape, 2)
    if shape[rect_end:rect_end + 2] != b'\x01\0':
        raise ValueError('the page mask must have one plain color')
    struct.pack_into('<H', shape, 0, number)
    shape[rect_end + 2:rect_end + 5] = color.to_bytes(3, 'big')
    matrix = mask[5:composer.skip_matrix(mask, 5)]
    return bytes(shape), struct.pack('<BHH', CHARACTER | MATRIX, PAPER_DEPTH, number) + matrix


def imported_as(tag):
    """Le numéro que l'import donne au symbole, et le fichier d'où il vient."""
    end = tag.index(b'\0')
    return struct.unpack_from('<H', tag, end + 5)[0], tag[:end].decode()


def glyph(path, number):
    """Les symboles d'un dessin de sort ; celui qui les réunit prend ce numéro."""
    tags, symbol = [], None
    for code, data in read_swf(path)['tags']:
        if code in composer.DEFINE_SHAPES:
            data = struct.pack('<H', struct.unpack_from('<H', data)[0] + GLYPH_OFFSET) + data[2:]
        elif code == SPRITE:
            data = composer.remap_sprite(data, GLYPH_OFFSET)
        elif code == PLACE:
            symbol = composer.place2_info(data)[2] + GLYPH_OFFSET
            continue
        elif code in SKIPPED:
            continue
        else:
            raise ValueError('unexpected tag %d in %s' % (code, path))
        tags.append((code, data))
    return [(code, struct.pack('<H', number) + data[2:] if struct.unpack_from('<H', data)[0] == symbol else data)
            for code, data in tags]


def page(frame_path, glyph_path, color, output):
    frame = read_swf(frame_path)
    tags = []
    for code, data in frame['tags']:
        if code == IMPORT:
            number, source = imported_as(data)
            if 'spells/icons' in source:
                tags += glyph(glyph_path, number)
            else:
                shape, place = paper(frame['tags'], number, color)
                tags += [(SHAPE, shape), (PLACE, place)]
        elif code != PLACE or data[1] != PAPER_DEPTH:
            tags.append((code, data))
    write_swf(output, 8, frame['rect'], frame['rate'], tags)


def main():
    retro, client = sys.argv[1:3]
    icons = os.path.join(retro, 'spells', 'icons')
    for row in rows():
        spell, kind = int(row['spell']), row['type']
        up = os.path.join(icons, 'up', row['up'] + '.swf')
        back = os.path.join(icons, 'back', row['back'] + '.swf')
        color = (TYPES[kind], FRAMES.get(kind, WHITE), WHITE)
        for style, colors in (('', color), ('remastered', color), ('classic', CLASSIC)):
            composer.compose(back, up, colors, os.path.join(client, 'spells', 'icons', style, '%d.swf' % spell))
        if row['rarity']:
            number, tint = PAGES[row['rarity']]
            page(os.path.join(retro, 'items', '75', '%d.swf' % number), up, tint,
                 os.path.join(client, 'items', '75', '%d.swf' % (spell - 20000 + PAGE_FIRST_ID)))


if __name__ == '__main__':
    main()
