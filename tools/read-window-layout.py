"""Dumps the layout of a SWF symbol: what is placed where, with instance names and component parameters.

  python3 -I tools/read-window-layout.py <file.swf> <symbol name or id> [--names table.tsv] [--json]

Obfuscated names (Retro) are decoded with the name table when it is given.
Sizes are those of the first frame, in pixels, after the placement matrix.
"""
import json
import os
import struct
import sys
import zlib

SHAPES = (2, 22, 32, 83)
EVENTS = [
    (0x00000001, 'load'), (0x00000002, 'enterFrame'), (0x00000004, 'unload'), (0x00000008, 'mouseMove'),
    (0x00000010, 'mouseDown'), (0x00000020, 'mouseUp'), (0x00000040, 'keyDown'), (0x00000080, 'keyUp'),
    (0x00000100, 'data'), (0x00000200, 'initialize'), (0x00000400, 'press'), (0x00000800, 'release'),
    (0x00001000, 'releaseOutside'), (0x00002000, 'rollOver'), (0x00004000, 'rollOut'), (0x00008000, 'dragOver'),
    (0x00010000, 'dragOut'), (0x00020000, 'keyPress'), (0x00040000, 'construct'),
]


class Bits(object):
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


def read_rect(data, pos):
    bits = Bits(data, pos)
    n = bits.u(5)
    xmin, xmax, ymin, ymax = bits.s(n), bits.s(n), bits.s(n), bits.s(n)
    return (xmin, ymin, xmax, ymax), bits.align()


def read_matrix(data, pos):
    bits = Bits(data, pos)
    sx = sy = 1.0
    r0 = r1 = 0.0
    if bits.u(1):
        n = bits.u(5)
        sx, sy = bits.s(n) / 65536.0, bits.s(n) / 65536.0
    if bits.u(1):
        n = bits.u(5)
        r0, r1 = bits.s(n) / 65536.0, bits.s(n) / 65536.0
    n = bits.u(5)
    tx, ty = bits.s(n), bits.s(n)
    return (sx, r0, r1, sy, tx, ty), bits.align()


def skip_cxform_alpha(data, pos):
    bits = Bits(data, pos)
    has_add, has_mult, n = bits.u(1), bits.u(1), bits.u(4)
    bits.u(n * 4 * (has_add + has_mult))
    return bits.align()


def read_swf(path):
    raw = open(path, 'rb').read()
    body = zlib.decompress(raw[8:]) if raw[:3] == b'CWS' else raw[8:]
    _, pos = read_rect(body, 0)
    return raw[3], parse_tags(body, pos + 4)


def parse_tags(data, pos=0):
    tags = []
    while pos < len(data):
        header = struct.unpack_from('<H', data, pos)[0]
        pos += 2
        code, length = header >> 6, header & 0x3f
        if length == 0x3f:
            length = struct.unpack_from('<I', data, pos)[0]
            pos += 4
        tags.append((code, data[pos:pos + length]))
        pos += length
        if code == 0:
            break
    return tags


def load_names(path):
    names = {}
    if path:
        for line in open(path, encoding='utf-8'):
            parts = line.rstrip('\n').split('\t')
            if len(parts) >= 3:
                names[parts[0]] = parts[2]
    return names


def decode_name(raw, names):
    """A Retro obfuscated name is 1 to 3 control characters."""
    if 0 < len(raw) <= 3 and all(byte < 0x20 for byte in raw):
        key = ''.join('%02x' % byte for byte in raw)
        return names.get(key, 'u_' + key)
    return raw.decode('utf-8', 'replace')


def truthy(value):
    kind, inner = value
    if kind == 's':
        return len(inner) > 0
    return bool(inner) and inner != 'undefined'


def number(value):
    kind, inner = value
    if kind == 's':
        try:
            return float(inner)
        except ValueError:
            return 0
    if inner in (None, 'undefined') or isinstance(inner, str):
        return 0
    return inner


def int32(value):
    value = int(value) & 0xFFFFFFFF
    return value - (1 << 32) if value & 0x80000000 else value


BINARY = {
    0x0a: lambda a, b: a + b, 0x47: lambda a, b: a + b, 0x0b: lambda a, b: a - b, 0x0c: lambda a, b: a * b,
    0x0d: lambda a, b: a / b if b else 0, 0x0e: lambda a, b: a == b, 0x49: lambda a, b: a == b,
    0x0f: lambda a, b: a < b, 0x48: lambda a, b: a < b, 0x67: lambda a, b: a > b,
    0x60: lambda a, b: int32(a) & int32(b), 0x61: lambda a, b: int32(a) | int32(b),
    0x62: lambda a, b: int32(a) ^ int32(b),
}


def parse_actions(code, names):
    """Reads `name = value;` sequences. Returns (assignments, is_plain).

    The Retro obfuscator starts each script with always-true tests that jump over garbage bytes:
    the few operations they use are interpreted, so that the garbage is never read."""
    pos, pool, stack, assigns, plain, steps = 0, [], [], [], True, 0
    try:
        while 0 <= pos < len(code) and steps < 2000:
            steps += 1
            op = code[pos]
            pos += 1
            length = 0
            if op >= 0x80:
                length = struct.unpack_from('<H', code, pos)[0]
                pos += 2
            body = code[pos:pos + length]
            pos += length
            if op == 0:
                break
            if op == 0x88:
                count, at = struct.unpack_from('<H', body, 0)[0], 2
                pool = []
                for _ in range(count):
                    end = body.index(b'\0', at)
                    pool.append(body[at:end])
                    at = end + 1
            elif op == 0x96:
                at = 0
                while at < len(body):
                    kind = body[at]
                    at += 1
                    if kind == 0:
                        end = body.index(b'\0', at)
                        stack.append(('s', body[at:end]))
                        at = end + 1
                    elif kind == 1:
                        stack.append(('n', struct.unpack_from('<f', body, at)[0]))
                        at += 4
                    elif kind == 2:
                        stack.append(('n', None))
                    elif kind == 3:
                        stack.append(('n', 'undefined'))
                    elif kind == 4:
                        stack.append(('n', 'register%d' % body[at]))
                        at += 1
                    elif kind == 5:
                        stack.append(('n', bool(body[at])))
                        at += 1
                    elif kind == 6:
                        raw = body[at + 4:at + 8] + body[at:at + 4]
                        stack.append(('n', struct.unpack('<d', raw)[0]))
                        at += 8
                    elif kind == 7:
                        stack.append(('n', struct.unpack_from('<i', body, at)[0]))
                        at += 4
                    elif kind == 8:
                        stack.append(('s', pool[body[at]]))
                        at += 1
                    elif kind == 9:
                        stack.append(('s', pool[struct.unpack_from('<H', body, at)[0]]))
                        at += 2
                    else:
                        return assigns, False
            elif op == 0x4c:
                stack.append(stack[-1])
            elif op == 0x17:
                stack.pop()
            elif op == 0x12:
                stack.append(('n', not truthy(stack.pop())))
            elif op in (0x10, 0x11):
                right, left = truthy(stack.pop()), truthy(stack.pop())
                stack.append(('n', (left and right) if op == 0x10 else (left or right)))
            elif op == 0x32:
                value = stack.pop()
                stack.append(('n', value[1][0] if value[0] == 's' and value[1] else 0))
            elif op == 0x34:
                stack.append(('n', 123456))  # getTimer
            elif op in (0x50, 0x51):
                stack.append(('n', number(stack.pop()) + (1 if op == 0x50 else -1)))
            elif op in BINARY:
                right, left = number(stack.pop()), number(stack.pop())
                stack.append(('n', BINARY[op](left, right)))
            elif op == 0x99:
                pos += struct.unpack_from('<h', body, 0)[0]
            elif op == 0x9d:
                if truthy(stack.pop()):
                    pos += struct.unpack_from('<h', body, 0)[0]
            elif op == 0x1d:
                value, name = stack.pop(), stack.pop()
                shown = value[1]
                if value[0] == 's':
                    shown = decode_name(shown, names)
                if isinstance(shown, float) and shown == int(shown):
                    shown = int(shown)
                assigns.append((decode_name(name[1], names), shown))
            else:
                plain = False
                break
    except (IndexError, ValueError, struct.error):
        plain = False
    return assigns, plain and not stack


def parse_clip_actions(data, pos, version, names):
    events = {}
    pos += 2
    size = 4 if version >= 6 else 2
    pos += size
    while pos < len(data):
        flags = struct.unpack_from('<I' if size == 4 else '<H', data, pos)[0]
        pos += size
        if flags == 0:
            break
        length = struct.unpack_from('<I', data, pos)[0]
        pos += 4
        code = data[pos:pos + length]
        pos += length
        if flags & 0x00020000:
            code = code[1:]
        label = '+'.join(name for bit, name in EVENTS if flags & bit) or hex(flags)
        events[label] = parse_actions(code, names)
    return events


def parse_place(code, data, version, names):
    place = {}
    if code == 4:
        place['character'], place['depth'] = struct.unpack_from('<HH', data, 0)
        place['matrix'], _ = read_matrix(data, 4)
        return place
    flags = data[0]
    pos = 1
    flags2 = 0
    if code == 70:
        flags2 = data[1]
        pos = 2
    place['depth'] = struct.unpack_from('<H', data, pos)[0]
    pos += 2
    if code == 70 and (flags2 & 0x08 or (flags2 & 0x10 and flags & 0x02)):
        end = data.index(b'\0', pos)
        place['class'] = data[pos:end].decode('latin1')
        pos = end + 1
    place['move'] = bool(flags & 0x01)
    if flags & 0x02:
        place['character'] = struct.unpack_from('<H', data, pos)[0]
        pos += 2
    if flags & 0x04:
        place['matrix'], pos = read_matrix(data, pos)
    if flags & 0x08:
        place['cxform'] = True
        pos = skip_cxform_alpha(data, pos)
    if flags & 0x10:
        place['ratio'] = struct.unpack_from('<H', data, pos)[0]
        pos += 2
    if flags & 0x20:
        end = data.index(b'\0', pos)
        place['name'] = decode_name(data[pos:end], names)
        place['raw_name'] = data[pos:end]
        pos = end + 1
    if flags & 0x40:
        place['clip_depth'] = struct.unpack_from('<H', data, pos)[0]
        pos += 2
    if code == 70:
        if flags2 & 0x01:
            place['filters'] = True
            return place  # filters are not decoded: nothing useful for a layout comes after them
        if flags2 & 0x02:
            pos += 1
        if flags2 & 0x04:
            pos += 1
    if flags & 0x80:
        place['events'] = parse_clip_actions(data, pos, version, names)
    return place


class Movie(object):
    def __init__(self, path, names):
        self.version, self.tags = read_swf(path)
        self.names = names
        self.definitions, self.exports, self.bounds_cache = {}, {}, {}
        for code, data in self.tags:
            if code == 56:
                count, pos = struct.unpack_from('<H', data, 0)[0], 2
                for _ in range(count):
                    character = struct.unpack_from('<H', data, pos)[0]
                    end = data.index(b'\0', pos + 2)
                    self.exports[character] = data[pos + 2:end].decode('latin1')
                    pos = end + 1
            elif code in SHAPES or code in (39, 11, 33, 37, 34, 7, 46, 84, 6, 20, 21, 35, 36, 90):
                self.definitions[struct.unpack_from('<H', data, 0)[0]] = (code, data)
        self.by_name = {name: character for character, name in self.exports.items()}

    def kind(self, character):
        code = self.definitions.get(character, (None,))[0]
        return {39: 'sprite', 11: 'text', 33: 'text', 37: 'edittext', 34: 'button', 7: 'button', 46: 'morph',
                84: 'morph'}.get(code, 'shape' if code in SHAPES else 'bitmap' if code else '?')

    def places(self, character):
        code, data = self.definitions[character]
        if code != 39:
            return []
        result = {}
        frame = 0
        for inner_code, inner in parse_tags(data[4:]):
            if inner_code == 1:
                frame += 1
                if frame >= 1:
                    break
            elif inner_code in (4, 26, 70):
                place = parse_place(inner_code, inner, self.version, self.names)
                result[place['depth']] = place
            elif inner_code in (5, 28):
                depth = struct.unpack_from('<H', inner, 2 if inner_code == 5 else 0)[0]
                result.pop(depth, None)
        return [result[depth] for depth in sorted(result)]

    def frame_count(self, character):
        code, data = self.definitions[character]
        return struct.unpack_from('<H', data, 2)[0] if code == 39 else 1

    def has_scripts(self, character):
        code, data = self.definitions[character]
        return code == 39 and any(c in (12, 59) for c, _ in parse_tags(data[4:]))

    def bounds(self, character, depth=0):
        if character in self.bounds_cache:
            return self.bounds_cache[character]
        code, data = self.definitions.get(character, (None, None))
        result = None
        if code in SHAPES or code in (11, 33, 37, 46, 84):
            result, _ = read_rect(data, 2)
        elif code == 39 and depth < 12:
            for place in self.places(character):
                if 'character' not in place:
                    continue
                inner = self.bounds(place['character'], depth + 1)
                if inner is None:
                    continue
                box = transform(inner, place.get('matrix', (1, 0, 0, 1, 0, 0)))
                result = box if result is None else (min(result[0], box[0]), min(result[1], box[1]),
                                                     max(result[2], box[2]), max(result[3], box[3]))
        elif code == 34:
            pos = 5
            while data[pos] != 0:
                child, _ = struct.unpack_from('<HH', data, pos + 1)
                matrix, after = read_matrix(data, pos + 5)
                after = skip_cxform_alpha(data, after)
                if data[pos] & 0x01:
                    inner = self.bounds(child, depth + 1)
                    if inner is not None:
                        box = transform(inner, matrix)
                        result = box if result is None else (min(result[0], box[0]), min(result[1], box[1]),
                                                             max(result[2], box[2]), max(result[3], box[3]))
                pos = after
        self.bounds_cache[character] = result
        return result


def transform(box, matrix):
    sx, r0, r1, sy, tx, ty = matrix
    xs, ys = [], []
    for x, y in ((box[0], box[1]), (box[2], box[1]), (box[0], box[3]), (box[2], box[3])):
        xs.append(x * sx + y * r1 + tx)
        ys.append(x * r0 + y * sy + ty)
    return (min(xs), min(ys), max(xs), max(ys))


def describe(movie, character):
    rows = []
    for place in movie.places(character):
        child = place.get('character')
        matrix = place.get('matrix', (1, 0, 0, 1, 0, 0))
        row = {'depth': place['depth'], 'character': child, 'symbol': movie.exports.get(child, ''),
               'kind': movie.kind(child) if child is not None else '', 'name': place.get('name', ''),
               'x': round(matrix[4] / 20.0, 2), 'y': round(matrix[5] / 20.0, 2)}
        if place.get('raw_name') is not None and place['name'] != place['raw_name'].decode('utf-8', 'replace'):
            row['obfuscated'] = ''.join('%02x' % byte for byte in place['raw_name'])
        if matrix[1] or matrix[2]:
            row['skew'] = (round(matrix[1], 4), round(matrix[2], 4))
        inner = movie.bounds(child) if child is not None else None
        if inner is not None:
            box = transform(inner, matrix)
            row['w'], row['h'] = round((box[2] - box[0]) / 20.0, 2), round((box[3] - box[1]) / 20.0, 2)
            row['left'], row['top'] = round(box[0] / 20.0, 2), round(box[1] / 20.0, 2)
        if 'clip_depth' in place:
            row['mask_until'] = place['clip_depth']
        if place.get('cxform'):
            row['cxform'] = True
        if child is not None and movie.kind(child) == 'sprite':
            row['frames'] = movie.frame_count(child)
            if movie.has_scripts(child) and not row['symbol']:
                row['scripts'] = True
        for label, (assigns, plain) in place.get('events', {}).items():
            if label == 'construct' and plain:
                row['params'] = dict(assigns)
            else:
                row.setdefault('events', []).append(label)
        rows.append(row)
    return rows


def main():
    args = [arg for arg in sys.argv[1:] if not arg.startswith('--')]
    as_json = '--json' in sys.argv
    table = None
    if '--names' in sys.argv:
        table = sys.argv[sys.argv.index('--names') + 1]
        args.remove(table)
    path, wanted = args[0], args[1]
    movie = Movie(path, load_names(table))
    character = int(wanted) if wanted.isdigit() else movie.by_name.get(wanted)
    if character is None or character not in movie.definitions:
        raise SystemExit('%s: symbol not found in %s' % (wanted, os.path.basename(path)))
    rows = describe(movie, character)
    if as_json:
        json.dump(rows, sys.stdout, indent=1, ensure_ascii=False, sort_keys=True)
        print()
        return
    print('%s (%d), %d frame(s)' % (movie.exports.get(character, '?'), character, movie.frame_count(character)))
    for row in rows:
        size = '%7.1f x %-6.1f' % (row['w'], row['h']) if 'w' in row else ' ' * 16
        extra = []
        if 'obfuscated' in row:
            extra.append('obf=' + row['obfuscated'])
        if 'mask_until' in row:
            extra.append('mask<=%d' % row['mask_until'])
        if row.get('frames', 1) > 1:
            extra.append('%d frames' % row['frames'])
        if row.get('scripts'):
            extra.append('scripts')
        if 'events' in row:
            extra.append('events=' + ','.join(row['events']))
        if 'params' in row:
            extra.append(' '.join('%s=%s' % (key, json.dumps(value, ensure_ascii=False))
                                  for key, value in row['params'].items()
                                  if key not in ('enabled', 'html', 'multiline', 'wordWrap', 'text') or value not in
                                  (True, False, '')))
        print('%4d %5s %-26s %-24s %7.1f %7.1f %s %s' % (
            row['depth'], row['character'], (row['symbol'] or row['kind'])[:26], row['name'][:24],
            row.get('left', row['x']), row.get('top', row['y']), size, ' '.join(extra)))


if __name__ == '__main__':
    main()
