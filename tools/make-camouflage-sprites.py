#!/usr/bin/env python3
"""Fabrique les dessins que prennent les personnages camouflés (EMU129-218), dans client/clips/sprites :
9900 est vide (personnage caché), 9901 à 9907 reprennent des décors du client.

    python3 tools/make-camouflage-sprites.py

Comme les tombes (13.swf, 23.swf…), un dessin tient dans la seule image du fichier, sans animation nommée : le client
l'affiche dans toutes les directions.
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import parse_tags, read_swf, write_swf  # noqa: E402

CLIPS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'client', 'clips')
HIDDEN = 9900
# dessin : (fichier de décors, numéro du décor)
SCENERY = {
    9901: ('o4', 7352),  # Pouflage : poubelle
    9902: ('o1', 406),   # Toflage : tonneau
    9903: ('o5', 1367),  # Tombeflage : tombe
    9904: ('o2', 544),   # Rocheflage : rocher
    9905: ('o10', 4397),  # Tabouflage : tabouret
    9906: ('o3', 1086),  # Souflage : souche
    9907: ('o2', 530),   # Touflage : plante
}
END, SHOW_FRAME, PLACE_OBJECT_2, DEFINE_SPRITE, EXPORT_ASSETS, PLACE_OBJECT_3 = 0, 1, 26, 39, 56, 70
SHAPES = (2, 22, 32, 83)
HAS_CHARACTER = 2


def exported_symbols(tags):
    symbols = {}
    for code, data in tags:
        if code == EXPORT_ASSETS:
            offset = 2
            for _ in range(struct.unpack_from('<H', data)[0]):
                number = struct.unpack_from('<H', data, offset)[0]
                end = data.index(b'\0', offset + 2)
                symbols[data[offset + 2:end].decode('latin-1')] = number
                offset = end + 1
    return symbols


def placed_characters(sprite):
    for code, data in parse_tags(sprite[4:]):
        if code == PLACE_OBJECT_2 and data[0] & HAS_CHARACTER:
            yield struct.unpack_from('<H', data, 3)[0]
        elif code == PLACE_OBJECT_3 and data[0] & HAS_CHARACTER:
            yield struct.unpack_from('<H', data, 4)[0]


def needed_definitions(definitions, number, found):
    """Le symbole précédé de tout ce qu'il pose, dans l'ordre où le lecteur doit les lire."""
    if number in found:
        return found
    code, data = definitions[number]
    if code == DEFINE_SPRITE:
        for placed in placed_characters(data):
            needed_definitions(definitions, placed, found)
    elif code not in SHAPES:
        raise ValueError(f'unsupported symbol {number}: tag {code}')
    found[number] = [code, data]
    return found


def main():
    target = os.path.join(CLIPS, 'sprites')
    model = read_swf(os.path.join(target, '13.swf'))
    header = (model['version'], model['rect'], model['rate'])
    write_swf(os.path.join(target, f'{HIDDEN}.swf'), *header, [[SHOW_FRAME, b''], [END, b'']])
    for sprite, (source, scenery) in SCENERY.items():
        tags = read_swf(os.path.join(CLIPS, 'gfx', f'{source}.swf'))['tags']
        definitions = {struct.unpack_from('<H', data)[0]: (code, data) for code, data in tags
                       if code == DEFINE_SPRITE or code in SHAPES}
        symbol = exported_symbols(tags)[str(scenery)]
        place = bytes([HAS_CHARACTER]) + struct.pack('<HH', 1, symbol)
        write_swf(os.path.join(target, f'{sprite}.swf'), *header,
                  [*needed_definitions(definitions, symbol, {}).values(),
                   [PLACE_OBJECT_2, place], [SHOW_FRAME, b''], [END, b'']])


if __name__ == '__main__':
    main()
