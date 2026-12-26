"""Adds the names found by hand (manual.tsv) to a table produced by refine_names.py.

  python3 -I add_manual_names.py <table.tsv> <manual.tsv> <merged table.tsv>

manual.tsv: hex code, name, origin. `manual` is a name read from the context and checked against its alphabetical
bounds; `guess` only fits the bounds and the meaning. A name that breaks the order of the dictionary is refused.
The dictionary is sorted without case, upper-cased (a letter sorts before an underscore).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aslex import index_of


def main():
    rows = {}
    for line in open(sys.argv[1], encoding='utf-8'):
        code, index, name, origin = line.rstrip('\n').split('\t')
        if origin not in ('manual', 'guess'):
            rows[code] = (int(index), name, origin)
    refused = 0
    for line in open(sys.argv[2], encoding='utf-8'):
        if not line.strip():
            continue
        code, name, origin = line.rstrip('\n').split('\t')
        index = index_of(bytes.fromhex(code).decode('latin-1'))
        if code in rows and rows[code][1] != name:
            print('replaces %s %s (%s) by %s' % (code, rows[code][1], rows[code][2], name))
        rows[code] = (index, name, origin)
    ordered = sorted((index, name, origin, code) for code, (index, name, origin) in rows.items() if index >= 0)
    for position, (index, name, origin, code) in enumerate(ordered):
        if origin not in ('manual', 'guess'):
            continue
        low = ordered[position - 1][1] if position else ''
        high = ordered[position + 1][1] if position + 1 < len(ordered) else '\uffff'
        if not low.upper() <= name.upper() <= high.upper():
            print('REFUSED %s %s: not between %r and %r' % (code, name, low, high))
            del rows[code]
            refused += 1
    with open(sys.argv[3], 'w', encoding='utf-8') as out:
        for code, (index, name, origin) in sorted(rows.items(), key=lambda item: (item[1][0] < 0, item[1][0], item[0])):
            out.write('%s\t%d\t%s\t%s\n' % (code, index, name, origin))
    print('%d names, %d refused' % (len(rows), refused))


if __name__ == '__main__':
    main()
