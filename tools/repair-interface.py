# Remplace des dessins de modules/core.swf par ceux de Dofus Retro 1.50.2, sous forme d'un paquet dont patches/apply.pl met
# chaque dessin à la place de celui de même numéro. Certains sont abîmés dans le client 1.29 : couleurs fausses ou absentes.
#
#   python3 tools/repair-shapes.py <dossier du client Retro> <client/modules/core.swf> <tools/retro-ui/repairs.json> <paquet.swf>
#
# La description donne :
# - shapes : pour chaque SWF du Retro, le numéro de notre dessin et celui du Retro, de mêmes dimensions et sans image ;
# - symbols : le nom exporté d'un symbole entier (dessins et placements, sans script) et son numéro dans loader.swf. Les
#   dessins dont il est fait reçoivent des numéros libres, à partir de FIRST_NEW_NUMBER.
import importlib.util
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from retro_swf_tags import parse_tags, read_swf, tag_bytes, write_swf

spec = importlib.util.spec_from_file_location('transplant_retro_ui', os.path.join(HERE, 'transplant-retro-ui.py'))
transplant = importlib.util.module_from_spec(spec)
spec.loader.exec_module(transplant)

TOLERANCE = 3    # en vingtièmes de pixel
FIRST_NEW_NUMBER = 60000    # loin des numéros de core.swf, des paquets de symboles et des classes ajoutées
SHOW_FRAME, END, SPRITE, PLACE2, PLACE3, REMOVE2 = 1, 0, 39, 26, 70, 28
HAS_CHARACTER, NO_BITMAP = 0x02, 0xFFFF
JPEG, JPEG_TABLES, JPEG2 = 6, 8, 21


def definitions(swf):
    tables = next((data for code, data in swf['tags'] if code == JPEG_TABLES), b'')
    found = {}
    for code, data in swf['tags']:
        if code == JPEG:
            # Cette image partage les tables JPEG de son SWF : elle les reçoit, pour s'en passer dans le paquet.
            code, data = JPEG2, data[:2] + (tables[:-2] + data[4:] if tables else data[2:])
        if code in transplant.SHAPES or code in transplant.BITMAPS or code == SPRITE:
            found[struct.unpack_from('<H', data)[0]] = (code, data)
    return found


def bounds(data):
    bits = transplant.Bits(data, 2)
    size = bits.u(5)
    return [bits.s(size) for _ in range(4)]


def numbered(code, data, number):
    return [code, struct.pack('<H', number) + data[2:]]


def repaired_shape(ours, source, label):
    code, data = source
    if max(abs(a - b) for a, b in zip(bounds(ours[1]), bounds(data))) > TOLERANCE:
        sys.exit(f'{label} does not have the size of ours')
    if transplant.shape_bitmap_refs(code, data):
        sys.exit(f'{label} holds an image')
    return code, data


class SymbolCopier:
    """Copie des symboles du Retro avec tout ce dont ils sont faits, chaque pièce avant ce qui s'en sert."""

    def __init__(self, sources):
        self.sources, self.numbers, self.tags = sources, {}, []

    def copy(self, character, number=None):
        if number is None:
            if character in self.numbers:
                return self.numbers[character]
            number = self.numbers[character] = FIRST_NEW_NUMBER + len(self.numbers)
        if character not in self.sources:
            sys.exit(f'symbol {character} is neither a shape, a sprite nor an image')
        code, data = self.sources[character]
        if code == SPRITE:
            data = data[:4] + b''.join(tag_bytes(*self.inner_tag(character, *tag)) for tag in parse_tags(data[4:]))
        elif code in transplant.SHAPES:
            data = self.shape_with_images(code, data)
        self.tags.append(numbered(code, data, number))
        return number

    def shape_with_images(self, code, data):
        data = bytearray(data)
        for at in transplant.shape_bitmap_refs(code, bytes(data)):
            image = struct.unpack_from('<H', data, at)[0]
            if image != NO_BITMAP:
                struct.pack_into('<H', data, at, self.copy(image))
        return bytes(data)

    def inner_tag(self, sprite, code, data):
        if code in (SHOW_FRAME, END, REMOVE2):
            return code, data
        if code not in (PLACE2, PLACE3):
            sys.exit(f'sprite {sprite}: tag {code} not supported (scripts are not copied)')
        if transplant.parse_place(code, data)['has_actions']:
            sys.exit(f'sprite {sprite}: it places a component')
        if not data[0] & HAS_CHARACTER:
            return code, data
        # Seul le numéro change : la matrice, le nom et les filtres (PlaceObject3) restent.
        at = 4 if code == PLACE3 else 3
        target = self.copy(struct.unpack_from('<H', data, at)[0])
        return code, data[:at] + struct.pack('<H', target) + data[at + 2:]


def main():
    retro_folder, core_path, description, output = sys.argv[1:]
    core = read_swf(core_path)
    ours = definitions(core)
    with open(description, encoding='utf-8') as file:
        spec = json.load(file)
    tags = []
    for name, pairs in spec.get('shapes', {}).items():
        sources = definitions(read_swf(os.path.join(retro_folder, name)))
        for number, character in pairs.items():
            shape = repaired_shape(ours[int(number)], sources[character], f'{name}: shape {character}')
            tags.append(numbered(*shape, int(number)))
    symbols = spec.get('symbols', {})
    if symbols:
        numbers = {name: character for character, name in transplant.exports(core).items()}
        copier = SymbolCopier(definitions(read_swf(os.path.join(retro_folder, 'loader.swf'))))
        # Dans l'ordre de core.swf : une pièce partagée doit précéder tous les symboles qui s'en servent.
        for name, character in sorted(symbols.items(), key=lambda symbol: numbers[symbol[0]]):
            copier.copy(character, numbers[name])
        tags += copier.tags
    write_swf(output, core['version'], core['rect'], core['rate'], tags + [[SHOW_FRAME, b''], [END, b'']])
    print(f'{len(tags)} definitions')


if __name__ == '__main__':
    main()
