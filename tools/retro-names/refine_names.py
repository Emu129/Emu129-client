"""Refines names.json with the order of the codes: the Retro name table is sorted (upper case) and dense.

  python3 -I refine_names.py --retro <scripts dir> --v129 <scripts dir> [--v129 ...] --names <dir of names.json>
                             [--table table.tsv]

- drops the confident names that break the order;
- accepts a weak vote that fits between its confident neighbours;
- fills a gap when the 1.29 identifiers that fit in it are exactly as many as the missing codes.
Writes table.tsv: hex code, index, name, how it was found. --table is the table given to align_names.py: it keeps the
origin of the names found in a previous round.
"""
import argparse
import bisect
import collections
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aslex import tokens, unescape, index_of as index_of_key, key_of

LOC = re.compile(r'^_loc\d+_?$')


def index_of(key):
    return index_of_key(key.decode('latin-1'))


def coll(name):
    return name.upper()


def identifiers(root):
    found = collections.Counter()
    strings = set()
    obf = set()
    base = os.path.join(root, '__Packages')
    for folder, _, names in os.walk(base):
        for name in names:
            if not name.endswith('.as'):
                continue
            with open(os.path.join(folder, name), encoding='utf-8', errors='replace') as handle:
                for tok in tokens(handle.read()):
                    if tok.kind == 'id' and not LOC.match(tok.text):
                        found[tok.text] += 1
                    elif tok.kind == 'str':
                        strings.add(unescape(tok.text[1:-1]))
                    elif tok.kind in ('obf', 'obfstr'):
                        obf.add(tok.key.encode('latin-1'))
    return found, strings, obf


def longest_increasing(items):
    """items: list of (index, name) sorted by index. Keeps the largest subset whose names are increasing."""
    tails, links, tail_pos = [], [None] * len(items), []
    for position, (_, name) in enumerate(items):
        key = coll(name)
        where = bisect.bisect_right(tails, key)
        if where == len(tails):
            tails.append(key)
            tail_pos.append(position)
        else:
            tails[where] = key
            tail_pos[where] = position
        links[position] = tail_pos[where - 1] if where else None
    keep, position = set(), tail_pos[-1] if tail_pos else None
    while position is not None:
        keep.add(position)
        position = links[position]
    return keep


def main():
    parser = argparse.ArgumentParser(description='Writes table.tsv from names.json.')
    parser.add_argument('--retro', required=True)
    parser.add_argument('--v129', required=True, action='append')
    parser.add_argument('--names', required=True)
    parser.add_argument('--table')
    options = parser.parse_args()
    folder = options.names
    data = json.load(open(os.path.join(folder, 'names.json')))
    confident = {bytes.fromhex(k): v for k, v in data['mapping'].items()}
    seeded = {bytes.fromhex(k): v for k, v in data.get('seeded', {}).items()}
    origins = {}
    if options.table:
        for line in open(options.table, encoding='utf-8'):
            code, _, name, origin = line.rstrip('\n').split('\t')
            origins[bytes.fromhex(code)] = origin
    for key, name in seeded.items():
        confident.setdefault(key, name)
    weak = {bytes.fromhex(k): v for k, v in data['weak'].items()}

    items = sorted((index_of(k), v, k) for k, v in confident.items())
    keep = longest_increasing([(i, v) for i, v, _ in items])
    dropped = [items[p] for p in range(len(items)) if p not in keep]
    table = {i: (v, origins.get(k, 'vote')) for p, (i, v, k) in enumerate(items) if p in keep}
    print('confident %d, dropped by order %d: %s' % (len(items), len(dropped), [(k.hex(), v) for _, v, k in dropped][:10]))

    retro_ids, _, retro_keys = identifiers(options.retro)
    vocabulary = collections.Counter()
    for root in options.v129:
        found, _, _ = identifiers(root)
        vocabulary.update(found)
    readable = set(retro_ids)
    used_names = {v for v, _ in table.values()}

    def neighbours(index, known):
        position = bisect.bisect_left(known, index)
        low = known[position - 1] if position else None
        high = known[position] if position < len(known) else None
        return low, high

    # weak votes that fit
    changed = True
    accepted_weak = 0
    while changed:
        changed = False
        known = sorted(table)
        for key, (name, count, total) in sorted(weak.items()):
            index = index_of(key)
            if index in table or name in used_names:
                continue
            low, high = neighbours(index, known)
            if (low is None or coll(table[low][0]) <= coll(name)) and (high is None or coll(name) <= coll(table[high][0])):
                table[index] = (name, 'weak')
                used_names.add(name)
                bisect.insort(known, index)
                accepted_weak += 1
                changed = True
    print('weak votes accepted: %d' % accepted_weak)

    # gap filling with the 1.29 vocabulary
    candidates = sorted((name for name in vocabulary if name not in readable and name not in used_names), key=coll)
    cand_keys = [coll(name) for name in candidates]
    used_indexes = {index_of(k) for k in retro_keys}
    known = sorted(table)
    filled = 0
    for low, high in zip(known, known[1:]):
        missing = high - low - 1
        if missing <= 0:
            continue
        start = bisect.bisect_left(cand_keys, coll(table[low][0]))
        end = bisect.bisect_right(cand_keys, coll(table[high][0]))
        between = candidates[start:end]
        if len(between) == missing and len(set(coll(n) for n in between)) == missing:
            for offset, name in enumerate(between):
                table[low + 1 + offset] = (name, 'gap')
                filled += 1
    print('gap names: %d' % filled)

    # names readable somewhere in Retro that would also fit an unnamed code: the next alignment treats them as unknown
    known = sorted(table)
    unnamed = sorted(index for index in used_indexes if index not in table)
    readable_vocabulary = sorted((name for name in vocabulary if name in readable and name not in used_names), key=coll)
    readable_keys = [coll(name) for name in readable_vocabulary]
    suspects = set()
    for index in unnamed:
        low, high = neighbours(index, known)
        start = bisect.bisect_left(readable_keys, coll(table[low][0])) if low is not None else 0
        end = bisect.bisect_right(readable_keys, coll(table[high][0])) if high is not None else len(readable_keys)
        suspects.update(readable_vocabulary[start:end])
    with open(os.path.join(folder, 'suspects.txt'), 'w') as handle:
        handle.write('\n'.join(sorted(suspects)) + '\n')
    print('suspect names: %d' % len(suspects))

    with open(os.path.join(folder, 'table.tsv'), 'w') as handle:
        for index in sorted(table):
            name, how = table[index]
            key = key_of(index).encode('latin-1')
            handle.write('%s\t%d\t%s\t%s\n' % (key.hex(), index, name, how))
    total_used = len(used_indexes)
    print('table: %d names; codes used in the Retro code: %d; of which named: %d' % (
        len(table), total_used, len(used_indexes & set(table))))


if __name__ == '__main__':
    main()
