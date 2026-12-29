# Fabrique les icônes des boutons Zaap (barre du bas) et Banque (inventaire) des VIP (EMU129-375), avec les dessins du
# zaap et de la banque de la carte du monde : clips/maps/hints.swf, symboles 410 et 401, sans leur cadre.
#
#   python3 tools/make-vip-symbols.py client/clips/maps/hints.swf patches/symbols/modules/core.swf/vip-icons.swf
#
# Les numéros passent après ceux de season-windows.swf : patches/apply.pl refuse un numéro déjà pris.
import struct
import sys

from retro_swf_tags import read_swf, write_swf

FIRST_ID = 4100
# Nom, forme dans hints.swf, échelle (négative : la forme y est posée à l'envers) et milieu de la forme
ICONS = [('UI_BannerZaapIcon', 33, 0.37, (24.6, 19.8)), ('UI_InventoryBankIcon', 93, -0.52, (3.95, 15.0))]
SHAPES = (2, 22, 32, 83)
PLACE, HAS_CHARACTER, HAS_MATRIX = 26, 2, 4
SPRITE, EXPORT, SHOW_FRAME, END = 39, 56, 1, 0


def bits(value, size):
    return format(value & ((1 << size) - 1), '0%db' % size)


def matrix(scale, x, y):
    """La matrice d'un placement : la même échelle dans les deux sens, puis le décalage en pixels."""
    size = 18
    fields = '1' + bits(size, 5) + bits(round(scale * 65536), size) * 2 + '0'
    fields += bits(size, 5) + bits(round(x * 20), size) + bits(round(y * 20), size)
    fields += '0' * (-len(fields) % 8)
    return int(fields, 2).to_bytes(len(fields) // 8, 'big')


def centered_sprite(number, shape, scale, middle):
    place = struct.pack('<BHH', HAS_CHARACTER | HAS_MATRIX, 1, shape)
    place += matrix(scale, -middle[0] * scale, -middle[1] * scale)
    return (struct.pack('<HH', number, 1) + struct.pack('<H', PLACE << 6 | len(place)) + place
            + struct.pack('<HH', SHOW_FRAME << 6, END))


def main():
    source, target = sys.argv[1:3]
    drawings = {struct.unpack_from('<H', data)[0]: (code, bytes(data)) for code, data in read_swf(source)['tags']
                if code in SHAPES}
    tags, names = [], b''
    for index, (name, drawing, scale, middle) in enumerate(ICONS):
        shape, sprite = FIRST_ID + 2 * index, FIRST_ID + 2 * index + 1
        code, data = drawings[drawing]
        tags += [(code, struct.pack('<H', shape) + data[2:]), (SPRITE, centered_sprite(sprite, shape, scale, middle))]
        names += struct.pack('<H', sprite) + name.encode() + b'\0'
    tags += [(EXPORT, struct.pack('<H', len(ICONS)) + names), (SHOW_FRAME, b''), (END, b'')]
    write_swf(target, 8, b'\0', b'\0\x18', tags)


if __name__ == '__main__':
    main()
