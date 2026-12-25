#!/usr/bin/env python3
# Ajoute à un SWF « d'imports » (clips/objects.swf) l'import d'une bibliothèque de plus.
#   python3 tools/add-library-import.py <SWF modifié sur place> <adresse> <symbole>
# Ex. : client/clips/objects.swf clips/gfx/tactic.swf "[Link_tactic]" (EMU129-127 : mode tactique de Dofus Retro).
# Le symbole est importé puis posé dans le clip [export], comme les autres ; attachMovie trouve alors tous les
# symboles exportés par la bibliothèque. Sans effet si l'import existe déjà.
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, write_swf

PLACE_OBJECT2, DEFINE_SPRITE, IMPORT_ASSETS = 26, 39, 57
SPRITE_HEADER = 4  # numéro du clip, nombre d'images


def main(path, url, symbol):
    swf = read_swf(path)
    tags = swf['tags']
    if any(code == IMPORT_ASSETS and data.startswith(url.encode() + b'\0') for code, data in tags):
        return
    index = next(i for i, (code, _) in enumerate(tags) if code == DEFINE_SPRITE)
    export = tags[index][1]
    # Les imports sont numérotés de 1 au clip [export] et posés à moins de deux profondeurs par import
    number = struct.unpack_from('<H', export)[0] + 1
    place = struct.pack('<BHH', 6, number * 2, number) + b'\0'
    place = struct.pack('<H', PLACE_OBJECT2 << 6 | len(place)) + place
    tags[index] = [DEFINE_SPRITE, export[:SPRITE_HEADER] + place + export[SPRITE_HEADER:]]
    data = url.encode() + b'\0' + struct.pack('<HH', 1, number) + symbol.encode() + b'\0'
    tags.insert(index, [IMPORT_ASSETS, data])
    write_swf(path, swf['version'], swf['rect'], swf['rate'], tags)


if __name__ == '__main__':
    main(*sys.argv[1:])
