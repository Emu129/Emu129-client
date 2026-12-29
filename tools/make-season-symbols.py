# Crée les symboles vides des fenêtres de saison (EMU129-300, EMU129-308), que leurs classes remplissent en code : le client 1.29 n'a
# pas les dessins de ces fenêtres, et ceux du client Retro n'ont pas été gardés.
#
#   python3 tools/make-season-symbols.py patches/symbols/modules/core.swf/season-windows.swf
#
# Les numéros passent après ceux de retro-windows.swf, posé avant : patches/apply.pl refuse un numéro déjà pris.
import struct
import sys

from retro_swf_tags import write_swf

FIRST_ID = 4000
SYMBOLS = ['UI_SpellsCollection', 'SpellsCollectionItem', 'UI_BannerSpellsCollectionIcon',
           'UI_SeasonProgress', 'UI_BannerSeasonProgressIcon',
           'SeasonGeneral', 'SeasonTower', 'SeasonRules', 'SeasonFloorItem']
EMPTY_SPRITE = struct.pack('<H', 1) + struct.pack('<HH', 1 << 6, 0)    # une image vide, puis la fin
SPRITE, EXPORT, SHOW_FRAME, END = 39, 56, 1, 0


def main():
    ids = range(FIRST_ID, FIRST_ID + len(SYMBOLS))
    names = b''.join(struct.pack('<H', number) + name.encode() + b'\0' for number, name in zip(ids, SYMBOLS))
    tags = [(SPRITE, struct.pack('<H', number) + EMPTY_SPRITE) for number in ids]
    tags += [(EXPORT, struct.pack('<H', len(SYMBOLS)) + names), (SHOW_FRAME, b''), (END, b'')]
    write_swf(sys.argv[1], 8, b'\0', b'\0\x18', tags)


if __name__ == '__main__':
    main()
