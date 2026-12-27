# Reprend des symboles graphiques du loader.swf de Dofus Retro 1.50.2 dans un SWF de notre client (modules/core.swf),
# sous forme d'un « paquet de symboles » que patches/apply.pl insère au moment de préparer le client.
#
#   python3 tools/transplant-retro-ui.py <loader.swf Retro> <client/modules/core.swf> <spec.json> <paquet.swf>
#
# Seuls les visuels sont repris (formes, images, disposition des composants) :
# - les composants gapi (Button, List, Window...) placés dans un symbole pointent vers ceux de core.swf, de même nom ;
# - les paramètres des composants (on(construct), brouillés dans le Retro) sont réécrits en clair depuis le fichier
#   de description, qui donne aussi les noms d'instance (certains sont brouillés dans le Retro) ;
# - les champs de texte gardent leur mise en forme, avec la police de core.swf de la même famille ;
# - aucun script du Retro n'est copié : un symbole qui en contiendrait est refusé, sauf ceux de la liste « scriptless »,
#   repris sans leur script.
# Les numéros des symboles du paquet suivent le plus grand numéro de core.swf : apply.pl vérifie qu'ils sont libres.
import json
import struct
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, parse_tags, tag_bytes, write_swf

SHAPES = (2, 22, 32, 83)
FONTS = (48, 75)
EDIT_TEXT = 37
BITMAPS = (6, 20, 21, 35, 36, 90)
DEFINITIONS = SHAPES + BITMAPS + (39, 7, 10, 11, 13, 14, 33, 34, 37, 46, 48, 60, 75, 84, 91)
CONSTRUCT = 0x00040000  # ClipEventConstruct


class Bits:
    def __init__(self, data, pos):
        self.data, self.bit = data, pos * 8

    def u(self, n):
        value = 0
        for _ in range(n):
            value = (value << 1) | ((self.data[self.bit >> 3] >> (7 - (self.bit & 7))) & 1)
            self.bit += 1
        return value

    def s(self, n):
        value = self.u(n)
        return value - (1 << n) if n and value >> (n - 1) else value

    def align(self):
        self.bit = (self.bit + 7) & ~7
        return self.bit >> 3


def skip_rect(data, pos):
    bits = Bits(data, pos)
    n = bits.u(5)
    bits.u(4 * n)
    return bits.align()


def skip_matrix(data, pos):
    bits = Bits(data, pos)
    if bits.u(1):
        bits.u(2 * bits.u(5))
    if bits.u(1):
        bits.u(2 * bits.u(5))
    bits.u(2 * bits.u(5))
    return bits.align()


def skip_cxform(data, pos):
    bits = Bits(data, pos)
    has_add, has_mult, n = bits.u(1), bits.u(1), bits.u(4)
    bits.u(n * 4 * (has_add + has_mult))
    return bits.align()


def fill_styles(data, pos, shape, bitmap_refs):
    count = data[pos]
    pos += 1
    if count == 0xFF:
        count = struct.unpack_from('<H', data, pos)[0]
        pos += 2
    for _ in range(count):
        pos = fill_style(data, pos, shape, bitmap_refs)
    return pos


def fill_style(data, pos, shape, bitmap_refs):
    kind = data[pos]
    pos += 1
    if kind == 0x00:
        return pos + (4 if shape in (32, 83) else 3)
    if kind in (0x10, 0x12, 0x13):
        pos = skip_matrix(data, pos)
        count = data[pos] & 0x0F
        pos += 1 + count * (5 if shape in (32, 83) else 4)
        return pos + (2 if kind == 0x13 else 0)
    if kind in (0x40, 0x41, 0x42, 0x43):
        bitmap_refs.append(pos)
        return skip_matrix(data, pos + 2)
    raise ValueError('unknown fill style %#x' % kind)


def line_styles(data, pos, shape, bitmap_refs):
    count = data[pos]
    pos += 1
    if count == 0xFF:
        count = struct.unpack_from('<H', data, pos)[0]
        pos += 2
    for _ in range(count):
        if shape == 83:
            flags = struct.unpack_from('>H', data, pos + 2)[0]
            pos += 4
            if (flags >> 12) & 3 == 2:
                pos += 2
            pos = fill_style(data, pos, shape, bitmap_refs) if flags & 0x0800 else pos + 4
        else:
            pos += 2 + (4 if shape == 32 else 3)
    return pos


def shape_bitmap_refs(code, data):
    """Positions (dans les données de la balise) des numéros de bitmap utilisés par une forme."""
    refs = []
    pos = skip_rect(data, 2)
    if code == 83:
        pos = skip_rect(data, pos) + 1
    pos = fill_styles(data, pos, code, refs)
    pos = line_styles(data, pos, code, refs)
    bits = Bits(data, pos)
    fill_bits, line_bits = bits.u(4), bits.u(4)
    while True:
        if bits.u(1):  # bord
            straight = bits.u(1)
            n = bits.u(4) + 2
            if straight:
                if bits.u(1):
                    bits.u(2 * n)
                else:
                    bits.u(1)
                    bits.u(n)
            else:
                bits.u(4 * n)
            continue
        flags = bits.u(5)
        if flags == 0:
            return refs
        if flags & 1:
            bits.u(2 * bits.u(5))
        bits.u(fill_bits * (((flags >> 1) & 1) + ((flags >> 2) & 1)) + line_bits * ((flags >> 3) & 1))
        if flags & 0x10:
            pos = bits.align()
            pos = fill_styles(data, pos, code, refs)
            pos = line_styles(data, pos, code, refs)
            bits = Bits(data, pos)
            fill_bits, line_bits = bits.u(4), bits.u(4)


def exports(swf):
    names = {}
    for code, data in swf['tags']:
        if code == 56:
            count, pos = struct.unpack_from('<H', data, 0)[0], 2
            for _ in range(count):
                character = struct.unpack_from('<H', data, pos)[0]
                end = data.index(b'\0', pos + 2)
                names[character] = data[pos + 2:end].decode('latin1')
                pos = end + 1
    return names


def fonts(swf):
    """Polices intégrées : numéro, nom, nom d'export et taille des données."""
    names, found = exports(swf), []
    for code, data in swf['tags']:
        if code in FONTS:
            character = struct.unpack_from('<H', data, 0)[0]
            family = data[5:5 + data[4]].rstrip(b'\0')
            found.append((character, family, names.get(character, '').lower(), len(data)))
    return found


def edit_text_font(data):
    """Position du numéro de police d'un champ de texte, ou None quand il n'en a pas."""
    pos = skip_rect(data, 2)
    return pos + 2 if data[pos] & 0x01 else None


def place_depth(code, data):
    return struct.unpack_from('<H', data, 2 if code == 70 else 1)[0]


def parse_place(code, data):
    """PlaceObject2 : champs utiles, la matrice et la transformation de couleur restent en octets bruts.

    Un PlaceObject3 est repris comme PlaceObject2 : sans ses filtres, son mode de fusion ni sa mise en cache."""
    if code == 70:
        if data[1] & 0x18:
            raise ValueError('PlaceObject3 with a class name or an image not supported')
        data = data[:1] + data[2:]
    elif code != 26:
        raise ValueError('PlaceObject1 not supported')
    flags = data[0]
    place = {'flags': flags, 'depth': struct.unpack_from('<H', data, 1)[0]}
    pos = 3
    if flags & 0x02:
        place['character'] = struct.unpack_from('<H', data, pos)[0]
        pos += 2
    if flags & 0x04:
        end = skip_matrix(data, pos)
        place['matrix'] = data[pos:end]
        pos = end
    if flags & 0x08:
        end = skip_cxform(data, pos)
        place['cxform'] = data[pos:end]
        pos = end
    if flags & 0x10:
        place['ratio'] = data[pos:pos + 2]
        pos += 2
    if flags & 0x20:
        end = data.index(b'\0', pos)
        place['name'] = data[pos:end].decode('latin1')
        pos = end + 1
    if flags & 0x40:
        place['clip_depth'] = data[pos:pos + 2]
        pos += 2
    place['has_actions'] = bool(flags & 0x80)
    return place


def push_value(value):
    if isinstance(value, bool):
        return b'\x05' + bytes([value])
    if isinstance(value, int):
        return b'\x07' + struct.pack('<i', value)
    if isinstance(value, str):
        return b'\x00' + value.encode('utf-8') + b'\0'
    raise ValueError('unsupported parameter value %r' % (value,))


def push_statement(items, trailer):
    return b'\x96' + struct.pack('<H', len(items)) + items + trailer


def construct_actions(params):
    """on(construct) { nom = valeur; ... } en bytecode AS2 lisible."""
    code = b''
    for name, value in params.items():
        if isinstance(value, list):
            # initArray lit le nombre d'éléments, puis les éléments à partir du premier
            items = push_value(name) + b''.join(push_value(item) for item in reversed(value))
            code += push_statement(items + push_value(len(value)), b'\x42\x1d')
        else:
            code += push_statement(push_value(name) + push_value(value), b'\x1d')
    code += b'\x00'
    return struct.pack('<HI', 0, CONSTRUCT) + struct.pack('<II', CONSTRUCT, len(code)) + code + struct.pack('<I', 0)


def build_place(place, character, name, params):
    flags = place['flags'] & ~0xA0
    body = b''
    if character is not None:
        body += struct.pack('<H', character)
    body += place.get('matrix', b'') + place.get('cxform', b'') + place.get('ratio', b'')
    if name:
        flags |= 0x20
        body += name.encode('latin1') + b'\0'
    body += place.get('clip_depth', b'')
    if params is not None:
        flags |= 0x80
        body += construct_actions(params)
    return [26, bytes([flags]) + struct.pack('<H', place['depth']) + body]


def main():
    retro_path, core_path, spec_path, out_path = sys.argv[1:5]
    retro, core = read_swf(retro_path), read_swf(core_path)
    spec = json.load(open(spec_path, encoding='utf-8'))
    retro_names = exports(retro)
    core_ids = {name: character for character, name in exports(core).items()}
    definitions = {}
    for code, data in retro['tags']:
        if code in DEFINITIONS:
            definitions[struct.unpack_from('<H', data, 0)[0]] = (code, data)
    retro_fonts = {font[0]: font for font in fonts(retro)}
    core_fonts = fonts(core)
    core_max = max(struct.unpack_from('<H', data, 0)[0] for code, data in core['tags'] if code in DEFINITIONS)
    components = spec.get('components', {})
    scriptless = spec.get('scriptless', [])
    symbols = spec['symbols']
    roots = {entry['source']: name for name, entry in symbols.items()}
    settings = {entry['source']: entry for entry in symbols.values()}

    mapping, output, state = {}, [], {'next': core_max + 1}

    def core_component(character):
        name = retro_names.get(character)
        if character in roots or name is None:
            return None
        name = components.get(name, name)
        return core_ids.get(name)

    def core_font(character):
        """Police de core.swf : la même famille, de préférence celle du même nom d'export ou de la même taille."""
        _, family, export_name, size = retro_fonts[character]
        same = [font for font in core_fonts if font[1] == family]
        if not same:
            raise SystemExit('font %s is not in core.swf' % family.decode('latin1'))
        return max(same, key=lambda font: (font[2] == export_name, font[3] == size))[0]

    def copy(character):
        if character in mapping:
            return mapping[character]
        target = core_component(character)
        if target is not None:
            mapping[character] = target
            return target
        code, data = definitions[character]
        new_id = state['next']
        state['next'] += 1
        mapping[character] = new_id
        data = bytearray(data)
        if code in SHAPES:
            for pos in shape_bitmap_refs(code, bytes(data)):
                bitmap = struct.unpack_from('<H', data, pos)[0]
                if bitmap != 0xFFFF:
                    struct.pack_into('<H', data, pos, copy(bitmap))
        elif code == 39:
            entry = settings.get(character, {})
            places, omitted = entry.get('places', {}), entry.get('omit', [])
            inner = []
            for inner_code, inner_data in parse_tags(bytes(data[4:])):
                if inner_code in (26, 70) and place_depth(inner_code, inner_data) in omitted:
                    continue
                if inner_code in (26, 70, 4):
                    place = parse_place(inner_code, inner_data)
                    depth = str(place['depth'])
                    override = places.get(depth, {})
                    if place['has_actions'] and 'params' not in override:
                        raise SystemExit('%s: parameters missing for depth %s' % (roots.get(character, character), depth))
                    target = copy(place['character']) if 'character' in place else None
                    inner.append(build_place(place, target, override.get('name', place.get('name')),
                                             override.get('params')))
                elif inner_code in (0, 1, 28, 43):
                    inner.append([inner_code, inner_data])
                elif inner_code == 12 and character in scriptless:
                    continue
                else:
                    raise SystemExit('sprite %d: tag %d not supported (scripts are not copied)' % (character, inner_code))
            data = data[:4] + b''.join(tag_bytes(c, d) for c, d in inner)
        elif code == EDIT_TEXT:
            pos = edit_text_font(bytes(data))
            if pos is not None:
                struct.pack_into('<H', data, pos, core_font(struct.unpack_from('<H', data, pos)[0]))
        elif code not in BITMAPS:
            raise SystemExit('symbol %d: tag %d not supported' % (character, code))
        struct.pack_into('<H', data, 0, new_id)
        output.append([code, bytes(data)])
        return new_id

    export_entries = []
    for name, entry in symbols.items():
        if name in core_ids:
            raise SystemExit('%s already exists in %s' % (name, core_path))
        export_entries.append((copy(entry['source']), name))
    export = struct.pack('<H', len(export_entries)) + b''.join(
        struct.pack('<H', character) + name.encode('latin1') + b'\0' for character, name in export_entries)
    output.append([56, export])
    output.append([1, b''])
    output.append([0, b''])
    write_swf(out_path, core['version'], core['rect'], core['rate'], output)
    for character, name in export_entries:
        print(character, name)
    print('%d tags, ids %d-%d' % (len(output) - 3, core_max + 1, state['next'] - 1))


if __name__ == '__main__':
    main()
