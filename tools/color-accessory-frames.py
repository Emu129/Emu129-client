#!/usr/bin/env python3
"""Fait prendre les couleurs du personnage à toutes les orientations des équipements polykromes du Retro.

    python3 tools/color-accessory-frames.py client/clips/sprites/accessories/a*.swf

Un équipement a une image par orientation. Un script y demande la couleur de chaque partie, « GAC.applyBodyColor(corps) »,
mais le Retro l'a oublié sur certaines images : la cape y garde les couleurs de son dessin. Cet outil y ajoute les demandes
que les autres images font pour les parties de même nom. Un second passage ne change plus rien.
"""
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import parse_tags, read_swf, tag_bytes, write_swf  # noqa: E402

SHOW_FRAME, DO_ACTION, PLACE, SPRITE, EXPORT = 1, 12, 26, 39, 56
CONSTANT_POOL, PUSH, GET_VARIABLE, CALL_METHOD, POP = 0x88, 0x96, 0x1c, 0x52, 0x17
HAS_CHARACTER, HAS_MATRIX, HAS_COLOR, HAS_RATIO, HAS_NAME = 0x02, 0x04, 0x08, 0x10, 0x20
BODY_PART_METHODS = ('applyHeadColor', 'applyBodyColor', 'applyBottomColor')
MISSPELLED = {'mptif': 'motif'}    # une image de la Cape de Mori Arty


def bits_end(data, at, groups):
    """Fin d'une suite de champs de bits, lus par `groups(read)`."""
    position = at * 8

    def read(size):
        nonlocal position
        value = 0
        for _ in range(size):
            value = value << 1 | data[position >> 3] >> (7 - position % 8) & 1
            position += 1
        return value
    groups(read)
    return (position + 7) // 8


def read_matrix(read):
    for optional in (True, True, False):
        if not optional or read(1):
            read(2 * read(5))


def read_color(read):
    pairs, size = read(1) + read(1), read(4)
    read(4 * size * pairs)


def part_name(place):
    """Nom de la partie posée par une balise PlaceObject2, None si elle n'en a pas."""
    flags, at = place[0], 3
    if not flags & HAS_NAME:
        return None
    if flags & HAS_CHARACTER:
        at += 2
    if flags & HAS_MATRIX:
        at = bits_end(place, at, read_matrix)
    if flags & HAS_COLOR:
        at = bits_end(place, at, read_color)
    if flags & HAS_RATIO:
        at += 2
    return place[at:place.index(0, at)].decode('latin1')


def requests(action):
    """Les demandes de couleur d'un script, {partie: méthode}."""
    found, pool, stack, at = {}, [], [], 0
    while at < len(action) and action[at]:
        code, size = action[at], 0
        if code >= 0x80:
            size = struct.unpack_from('<H', action, at + 1)[0]
            at += 2
        data = action[at + 1:at + 1 + size]
        at += 1 + size
        if code == CONSTANT_POOL:
            pool = [text.decode('latin1') for text in data[2:].split(b'\0')[:-1]]
        elif code == PUSH:
            stack += pushed(data, pool)
        elif code == CALL_METHOD and len(stack) >= 4:
            part, _, _, method = stack[-4:]
            if method in BODY_PART_METHODS:
                found[part] = method
            stack = []
    return found


def pushed(data, pool):
    values, at = [], 0
    while at < len(data):
        kind = data[at]
        if kind == 0:
            end = data.index(0, at + 1)
            values.append(data[at + 1:end].decode('latin1'))
            at = end + 1
        elif kind == 7:
            values.append(struct.unpack_from('<i', data, at + 1)[0])
            at += 5
        elif kind == 8:
            values.append(pool[data[at + 1]])
            at += 2
        else:
            raise ValueError(f'unexpected value of type {kind} in a script')
    return values


def script(wanted):
    """GAC.<méthode>(<partie>) pour chaque partie."""
    code = b''
    for part, method in wanted.items():
        code += push_text(part) + bytes([GET_VARIABLE]) + b'\x96\x05\0\x07' + struct.pack('<i', 1)
        code += push_text('GAC') + bytes([GET_VARIABLE]) + push_text(method) + bytes([CALL_METHOD, POP])
    return code + b'\0'


def push_text(text):
    data = b'\0' + text.encode('latin1') + b'\0'
    return bytes([PUSH]) + struct.pack('<H', len(data)) + data


def complete(tags):
    """Ajoute les demandes oubliées aux images d'un équipement. Rend les balises et le nombre d'images complétées."""
    known = {}
    for code, data in tags:
        if code == DO_ACTION:
            known |= requests(data)
    result, asked, placed, completed = [], {}, [], 0
    for code, data in tags:
        if code == DO_ACTION:
            asked |= requests(data)
        elif code == PLACE and part_name(data):
            placed.append(part_name(data))
        elif code == SHOW_FRAME:
            missing = {part: known[MISSPELLED.get(part, part)] for part in placed
                       if part not in asked and MISSPELLED.get(part, part) in known}
            if missing:
                result.append([DO_ACTION, script(missing)])
                completed += 1
            asked, placed = {}, []
        result.append([code, data])
    return result, completed


def accessories(tags):
    """Numéro de symbole de chaque équipement exporté, « type_dessin »."""
    names = {}
    for code, data in tags:
        if code == EXPORT:
            for match in re.finditer(rb'(..)([^\0]*)\0', data[2:], re.DOTALL):
                if re.fullmatch(rb'\d+_\d+', match[2]):
                    names[struct.unpack('<H', match[1])[0]] = match[2].decode()
    return names


def main():
    for path in sys.argv[1:]:
        movie = read_swf(path)
        names, changed = accessories(movie['tags']), False
        for tag in movie['tags']:
            if tag[0] != SPRITE or struct.unpack_from('<H', tag[1])[0] not in names:
                continue
            timeline, completed = complete(parse_tags(tag[1][4:]))
            if completed:
                tag[1] = tag[1][:4] + b''.join(tag_bytes(*one) for one in timeline)
                changed = True
                print(f'{os.path.basename(path)}: {names[struct.unpack_from("<H", tag[1])[0]]}, {completed} images')
        if changed:
            write_swf(path, movie['version'], movie['rect'], movie['rate'], movie['tags'])


if __name__ == '__main__':
    main()
