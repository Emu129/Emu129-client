"""Writes a readable copy of the decompiled Retro scripts, using table.tsv.

  python3 -I render_sources.py <table.tsv> <scripts dir>/__Packages <out dir>

Unknown codes are written u_<hex>; each file starts with a glossary of the unknown codes it uses, with the nearest
known names before and after (the table is sorted), and the names that were only inferred from their position
(origin `gap`) or guessed by hand (origin `guess`, see add_manual_names.py).
"""
import bisect
import os
import re
import sys
import urllib.parse

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aslex import unescape, is_obf_key, index_of

ESC = r'(?:\\x[0-9a-fA-F]{2}|\\[tnrfbv])'
PATTERNS = [
    (re.compile(r'eval\("(' + ESC + r'{1,3})"\)'), '%s'),
    (re.compile(r'\["(' + ESC + r'{1,3})"\]'), '.%s'),
    (re.compile(r'§(' + ESC + r'{1,3})§'), '%s'),
    (re.compile(r'"(' + ESC + r'{1,3})"'), '"%s"'),
]


ACCESSOR = re.compile(r'\bfunction __(get|set)__([A-Za-z_$][A-Za-z0-9_$]*)\(')


class Table(object):
    def __init__(self, path):
        self.names, self.origin, self.by_index = {}, {}, {}
        for line in open(path, encoding='utf-8'):
            code, index, name, origin = line.rstrip('\n').split('\t')
            key = bytes.fromhex(code).decode('latin-1')
            self.names[key] = name
            self.origin[key] = origin
            if int(index) >= 0:
                self.by_index[int(index)] = name
        self.known = sorted(self.by_index)

    def name(self, key, unknown, guessed):
        found = self.names.get(key)
        if found:
            if self.origin[key] in ('gap', 'guess'):
                guessed.add(found)
            return found
        label = 'u_' + ''.join('%02x' % ord(c) for c in key)
        unknown[label] = key
        return label

    def around(self, key):
        index = index_of(key)
        position = bisect.bisect_left(self.known, index)
        low = self.by_index[self.known[position - 1]] if position else ''
        high = self.by_index[self.known[position]] if position < len(self.known) else ''
        gap = (self.known[position] - self.known[position - 1] - 1) if 0 < position < len(self.known) else -1
        return '%s < ? < %s  (%d unknown in this gap)' % (low, high, gap)


def render(table, text):
    unknown, guessed = {}, set()
    for pattern, shape in PATTERNS:
        def replace(match, shape=shape):
            key = unescape(match.group(1))
            if not is_obf_key(key):
                return match.group(0)
            # "\n", "\r\n", "\t"... written as a plain string are text, never a name.
            if shape == '"%s"' and all(c in '\t\n\r' for c in key):
                return match.group(0)
            return shape % table.name(key, unknown, guessed)
        text = pattern.sub(replace, text)
    text = ACCESSOR.sub(lambda m: 'function %s %s(' % (m.group(1), m.group(2)), text)
    header = []
    if unknown:
        header.append('// unknown names:')
        for label in sorted(unknown):
            header.append('//   %s: %s' % (label, table.around(unknown[label])))
    if guessed:
        header.append('// names inferred from their position only, or guessed: ' + ', '.join(sorted(guessed)))
    return ('\n'.join(header) + '\n' if header else '') + text


def decode_part(table, part):
    raw = urllib.parse.unquote(part, encoding='latin-1')
    stem, ext = (raw[:-3], '.as') if raw.endswith('.as') else (raw, '')
    if is_obf_key(stem):
        dummy_u, dummy_g = {}, set()
        return table.name(stem, dummy_u, dummy_g) + ext
    return raw


def main():
    table = Table(sys.argv[1])
    source, out = sys.argv[2], sys.argv[3]
    count = 0
    for folder, _, names in os.walk(source):
        for name in names:
            if not name.endswith('.as'):
                continue
            path = os.path.join(folder, name)
            relative = os.path.relpath(path, source).split(os.sep)
            target = os.path.join(out, *[decode_part(table, part) for part in relative])
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(path, encoding='utf-8', errors='replace') as handle:
                text = handle.read()
            with open(target, 'w', encoding='utf-8') as handle:
                handle.write(render(table, text))
            count += 1
    print('%d files written to %s' % (count, out))


if __name__ == '__main__':
    main()
