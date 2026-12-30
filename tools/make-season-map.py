# Écrit les cartes d'une saison Temporis à partir de leur description (EMU129-381) : le fichier que charge le client, et la
# ligne que lit le module de la saison côté serveur.
#
#   python3 tools/make-season-map.py tools/season-maps client/data/maps [<serveur>/…/tower_maps.csv]
#
# Une description est un fichier JSON :
# - id, version, x, y, subArea, width, height, background, ambiance, music, outdoor,
#   capabilities : l'en-tête de la carte ;
# - lastId : la même carte jusqu'à ce numéro, une par numéro ;
# - like : une autre description, dont celle-ci ne dit que les différences ;
# - base {file, key} : une carte du jeu à redessiner ; sans elle, on part d'un écran vide ;
# - replace : décors à changer sur toute la carte, ancien numéro -> nouveau ;
# - cells : ce qui change, cellule par cellule ; les champs absents gardent leur valeur ;
# - floor {cells, …} : les mêmes champs pour une série de cellules, « 10-20,31 » ;
# - places [équipe 1, équipe 2] : cellules de placement des combats.
# Les cartes ne sont pas chiffrées : leur nom n'a pas le « X » des cartes du jeu.
import json
import os
import struct
import sys
import urllib.parse

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, write_swf

ALPHABET = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_'
DO_ACTION = 12
HEADER = ('id', 'width', 'height', 'background', 'ambiance', 'music', 'outdoor', 'capabilities')
VARIABLES = ('id', 'width', 'height', 'backgroundNum', 'ambianceId', 'musicId', 'bOutdoor', 'capabilities')
EMPTY = {'active': 0, 'sight': 1, 'movement': 0, 'level': 7, 'slope': 1, 'ground': 0, 'groundRotation': 0, 'groundFlip': 0,
         'object1': 0, 'object1Rotation': 0, 'object1Flip': 0, 'object2': 0, 'object2Flip': 0, 'interactive': 0}


def decode_cell(text):
    c = [ALPHABET.index(character) for character in text]
    return {'active': c[0] >> 5, 'sight': c[0] & 1, 'movement': c[2] >> 3, 'level': c[1] & 15, 'slope': c[4] >> 2,
            'ground': ((c[0] & 24) << 6) + ((c[2] & 7) << 6) + c[3], 'groundRotation': c[1] >> 4, 'groundFlip': c[4] >> 1 & 1,
            'object1': ((c[0] & 4) << 11) + ((c[4] & 1) << 12) + (c[5] << 6) + c[6], 'object1Rotation': c[7] >> 4,
            'object1Flip': c[7] >> 3 & 1, 'object2': ((c[0] & 2) << 12) + ((c[7] & 1) << 12) + (c[8] << 6) + c[9],
            'object2Flip': c[7] >> 2 & 1, 'interactive': c[7] >> 1 & 1}


def encode_cell(cell):
    ground, first, second = cell['ground'], cell['object1'], cell['object2']
    if ground >= 1 << 11 or first >= 1 << 14 or second >= 1 << 14:
        raise SystemExit('drawing number too large: %r' % cell)
    codes = [cell['active'] << 5 | ground >> 6 & 24 | first >> 11 & 4 | second >> 12 & 2 | cell['sight'],
             cell['groundRotation'] << 4 | cell['level'], cell['movement'] << 3 | ground >> 6 & 7, ground & 63,
             cell['slope'] << 2 | cell['groundFlip'] << 1 | first >> 12 & 1, first >> 6 & 63, first & 63,
             cell['object1Rotation'] << 4 | cell['object1Flip'] << 3 | cell['object2Flip'] << 2 | cell['interactive'] << 1
             | second >> 12 & 1, second >> 6 & 63, second & 63]
    return ''.join(ALPHABET[code] for code in codes)


def decode_map(cells):
    return [decode_cell(cells[i:i + 10]) for i in range(0, len(cells), 10)]


def encode_map(cells):
    return ''.join(encode_cell(cell) for cell in cells)


def read_game_map(path, hex_key):
    """Les cellules d'une carte du jeu : un XOR avec la clé, à partir d'un décalage tiré d'elle."""
    script = max((data for code, data in read_swf(path)['tags'] if code == DO_ACTION), key=len)
    digits = max(script.split(b'\0'), key=len)
    encrypted = bytes.fromhex(digits.decode())
    key = urllib.parse.unquote_to_bytes(bytes.fromhex(hex_key))
    shift = sum(byte % 16 for byte in key) % 16 * 2
    plain = bytes(byte ^ key[(i + shift) % len(key)] for i, byte in enumerate(encrypted))
    return urllib.parse.unquote_to_bytes(plain).decode()


def cell_count(width, height):
    return width * height + (width - 1) * (height - 1)


def numbers(text):
    """« 10-12,20 » : 10, 11, 12 et 20."""
    for part in text.split(','):
        first, _, last = part.partition('-')
        yield from range(int(first), int(last or first) + 1)


def read_spec(path):
    """Une description complète : celle dont elle part, puis ses différences, cellule par cellule."""
    with open(path, encoding='utf-8') as file:
        spec = json.load(file)
    if 'like' not in spec:
        return spec
    model = read_spec(os.path.join(os.path.dirname(path), spec['like']))
    cells = {number: dict(fields) for number, fields in model.get('cells', {}).items()}
    for number, fields in spec.get('cells', {}).items():
        cells.setdefault(number, {}).update(fields)
    return {**model, **spec, 'cells': cells}


def build_cells(spec, folder):
    if 'base' in spec:
        cells = decode_map(read_game_map(os.path.join(folder, spec['base']['file']), spec['base']['key']))
    else:
        cells = [dict(EMPTY) for _ in range(cell_count(spec['width'], spec['height']))]
    changed = {int(old): new for old, new in spec.get('replace', {}).items()}
    for cell in cells:
        for layer in ('object1', 'object2'):
            cell[layer] = changed.get(cell[layer], cell[layer])
    for area in spec.get('floor', []):
        for number in numbers(area['cells']):
            change(cells[number], {name: value for name, value in area.items() if name != 'cells'})
    for number, fields in spec.get('cells', {}).items():
        change(cells[int(number)], fields)
    # Le client ne va jamais vers un obstacle : un clic sur l'objet n'enverrait rien au serveur (EMU129-415).
    blocked = [number for number, cell in enumerate(cells) if cell['interactive'] and not cell['movement']]
    if blocked:
        raise SystemExit('interactive objects on obstacles, use movement 1: cells %s' % ', '.join(map(str, blocked)))
    return cells


def change(cell, fields):
    unknown = fields.keys() - EMPTY.keys()
    if unknown:
        raise SystemExit('unknown cell fields: %s' % ', '.join(sorted(unknown)))
    cell.update(fields)


def action(code, data=b''):
    return bytes([code]) + (struct.pack('<H', len(data)) + data if code >= 0x80 else b'')


def script_of(spec, cells):
    """id = …; width = …; … mapData = "…"; comme dans les cartes du jeu."""
    names = b''.join(name.encode() + b'\0' for name in (*VARIABLES, 'mapData', cells))
    script = action(0x88, struct.pack('<H', len(VARIABLES) + 2) + names)
    for index, field in enumerate(HEADER):
        value = b'\x05' + bytes([spec[field]]) if isinstance(spec[field], bool) else b'\x07' + struct.pack('<i', spec[field])
        script += action(0x96, b'\x08' + bytes([index]) + value) + action(0x1d)
    script += action(0x96, b'\x08' + bytes([len(VARIABLES)]) + b'\x08' + bytes([len(VARIABLES) + 1])) + action(0x1d)
    return script + b'\0'


def write_client_map(spec, cells, folder):
    path = os.path.join(folder, '%d_%s.swf' % (spec['id'], spec['version']))
    write_swf(path, 6, bytes.fromhex('300a00a0'), bytes.fromhex('0001'),
              [(9, bytes(3)), (DO_ACTION, script_of(spec, cells)), (1, b''), (0, b'')])
    return path


def server_row(spec, cells):
    first, second = (','.join(map(str, numbers(team))) if team else '' for team in spec.get('places', ['', '']))
    return ';'.join(map(str, (spec['id'], spec['version'], spec['width'], spec['height'], spec['x'], spec['y'],
                              spec['subArea'], spec['capabilities'], first, second, cells)))


def main():
    specs_folder, maps_folder = sys.argv[1:3]
    rows = []
    for name in sorted(name for name in os.listdir(specs_folder) if name.endswith('.json')):
        spec = read_spec(os.path.join(specs_folder, name))
        cells = encode_map(build_cells(spec, maps_folder))
        for number in range(spec['id'], spec.get('lastId', spec['id']) + 1):
            numbered = {**spec, 'id': number}
            print(os.path.basename(write_client_map(numbered, cells, maps_folder)))
            rows.append(server_row(numbered, cells))
    if len(sys.argv) > 3:
        with open(sys.argv[3], 'w', encoding='utf-8') as file:
            file.write('# Cartes de la saison, écrites par tools/make-season-map.py du dépôt Emu129-client : ne pas modifier à la main.\n'
                       'id;version;width;height;x;y;sub_area;capabilities;challengers;defenders;cells\n' + '\n'.join(rows) + '\n')


if __name__ == '__main__':
    main()
