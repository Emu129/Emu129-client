#!/usr/bin/env python3
"""Fabrique les dessins que prennent les personnages camouflés (EMU129-218), dans client/clips/sprites :
9900 est vide (personnage caché), 9901 à 9907 reprennent des décors du client. 9910 à 9913 sont les quatre coffres de la Tour
des Défis (EMU129-385) : le coffre du client, aux couleurs de la vidéo de la saison.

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
CHEST = ('o4', 7350)
CHEST_WOOD = ((0x99, 0x66, 0x00), (0x83, 0x52, 0x01), (0x6d, 0x44, 0x01))
# dessin : les mêmes bois, du plus clair au plus foncé
CHESTS = {
    9910: ((0x2a, 0x96, 0x32), (0x20, 0x78, 0x28), (0x18, 0x5c, 0x20)),  # vert
    9911: ((0xe6, 0xa0, 0x14), (0xc8, 0x82, 0x0e), (0xaa, 0x6a, 0x0a)),  # jaune
    9912: ((0x1e, 0x46, 0xb4), (0x18, 0x36, 0x90), (0x12, 0x28, 0x6e)),  # bleu
    9913: ((0xb4, 0x1c, 0x1c), (0x90, 0x14, 0x14), (0x6e, 0x0e, 0x0e)),  # rouge
}
END, SHOW_FRAME, PLACE_OBJECT_2, DEFINE_SPRITE, EXPORT_ASSETS, PLACE_OBJECT_3 = 0, 1, 26, 39, 56, 70
SHAPES = (2, 22, 32, 83, 46, 84)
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


def painted(definition, colors):
    """La forme dont les bois prennent ces couleurs : ses remplissages commencent sur un octet entier."""
    code, data = definition
    if code in SHAPES:
        for wood, color in zip(CHEST_WOOD, colors):
            data = data.replace(bytes(wood), bytes(color))
    return [code, data]


def main():
    target = os.path.join(CLIPS, 'sprites')
    model = read_swf(os.path.join(target, '13.swf'))
    header = (model['version'], model['rect'], model['rate'])
    write_swf(os.path.join(target, f'{HIDDEN}.swf'), *header, [[SHOW_FRAME, b''], [END, b'']])
    drawings = [(sprite, scenery, ()) for sprite, scenery in SCENERY.items()]
    drawings += [(sprite, CHEST, colors) for sprite, colors in CHESTS.items()]
    for sprite, (source, scenery), colors in drawings:
        tags = read_swf(os.path.join(CLIPS, 'gfx', f'{source}.swf'))['tags']
        definitions = {struct.unpack_from('<H', data)[0]: (code, data) for code, data in tags
                       if code == DEFINE_SPRITE or code in SHAPES}
        symbol = exported_symbols(tags)[str(scenery)]
        place = bytes([HAS_CHARACTER]) + struct.pack('<HH', 1, symbol)
        needed = needed_definitions(definitions, symbol, {}).values()
        write_swf(os.path.join(target, f'{sprite}.swf'), *header,
                  [*(painted(definition, colors) for definition in needed),
                   [PLACE_OBJECT_2, place], [SHOW_FRAME, b''], [END, b'']])


if __name__ == '__main__':
    main()
