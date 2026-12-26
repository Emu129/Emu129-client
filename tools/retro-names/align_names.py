"""Builds the name table of the Retro client by aligning its classes with the same classes of the 1.29 client.

  python3 -I align_names.py --retro <scripts dir> --v129 <scripts dir> [--v129 ...] --out <dir> [--table table.tsv]
                            [--suspects suspects.txt]

The Retro obfuscator replaced most identifiers by a short code, the same everywhere. Classes that exist in both
clients are aligned line by line (difflib), and every aligned pair (code, 1.29 identifier) is a vote.
A scripts dir is what FFDec exports (it holds `__Packages`). --table and --suspects take the files written by
refine_names.py in a previous round: each round finds a few more names.
"""
import argparse
import collections
import difflib
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aslex import tokens, lines_of, key_hex, unescape

LOC = re.compile(r'^_loc\d+_?$')
IDENT = re.compile(r'^[A-Za-z_$][A-Za-z0-9_$]*$')


def read(path):
    with open(path, encoding='utf-8', errors='replace') as handle:
        return handle.read()


def load(root):
    files = {}
    for folder, _, names in os.walk(root):
        for name in names:
            if name.endswith('.as'):
                path = os.path.join(folder, name)
                files[os.path.relpath(path, root)] = lines_of(tokens(read(path)))
    return files


def class_name(rows):
    """Qualified name of the class as a list of parts: str for a readable part, bytes-like key for a coded one."""
    for row in rows:
        if row and row[0].kind == 'kw' and row[0].text in ('class', 'interface'):
            parts = []
            for tok in row[1:]:
                if tok.kind == 'kw' and tok.text in ('extends', 'implements'):
                    break
                if tok.kind == 'id':
                    parts.append(tok.text)
                elif tok.kind == 'obf':
                    parts.append(('k', tok.key))
            return parts
    return None


class State(object):
    def __init__(self):
        self.mapping = {}       # key -> name (confident)
        self.readable = set()   # identifiers readable in Retro
        self.readable_strings = set()
        self.suspects = set()

    def canon_retro(self, row):
        out = []
        for tok in row:
            if tok.kind == 'obf':
                out.append(self.mapping.get(tok.key, 'I'))
            elif tok.kind == 'obfstr':
                name = self.mapping.get(tok.key)
                out.append('"%s"' % name if name else 'S')
            elif tok.kind == 'id':
                out.append('L' if LOC.match(tok.text) else 'I' if tok.text in self.suspects else tok.text)
            else:
                out.append(tok.text)
        return ' '.join(out)

    def canon_v129(self, row, names):
        out = []
        for tok in row:
            if tok.kind == 'id':
                if LOC.match(tok.text):
                    out.append('L')
                elif tok.text in self.suspects:
                    out.append('I')
                elif tok.text in self.readable or tok.text in names:
                    out.append(tok.text)
                else:
                    out.append('I')
            elif tok.kind == 'str':
                inner = unescape(tok.text[1:-1])
                if IDENT.match(inner) and inner not in self.readable_strings and inner not in names:
                    out.append('S')
                elif IDENT.match(inner) and inner in names:
                    out.append('"%s"' % inner)
                else:
                    out.append(tok.text)
            else:
                out.append(tok.text)
        return ' '.join(out)


def align(state, retro_rows, v129_rows, names, votes, weight=1):
    a = [state.canon_retro(row) for row in retro_rows]
    b = [state.canon_v129(row, names) for row in v129_rows]
    matcher = difflib.SequenceMatcher(None, a, b, autojunk=False)
    matched = 0
    for block in matcher.get_matching_blocks():
        for offset in range(block.size):
            ra, rb = retro_rows[block.a + offset], v129_rows[block.b + offset]
            if len(ra) != len(rb):
                continue
            anchors = sum(1 for tok in ra if tok.kind in ('str', 'num') or (tok.kind == 'id' and not LOC.match(tok.text)))
            if block.size < 3 and anchors == 0:
                continue
            matched += 1
            for ta, tb in zip(ra, rb):
                if ta.kind == 'obf' and tb.kind == 'id' and ta.key not in state.mapping:
                    votes[ta.key][tb.text] += weight
                elif ta.kind == 'obfstr' and tb.kind == 'str' and ta.key not in state.mapping:
                    votes[ta.key][unescape(tb.text[1:-1])] += weight
    return matched, len(a), len(b)


def similarity(state, retro_rows, v129_rows, names):
    a = [state.canon_retro(row) for row in retro_rows]
    b = [state.canon_v129(row, names) for row in v129_rows]
    return difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()


def main():
    parser = argparse.ArgumentParser(description='Builds names.json from the classes of both clients.')
    parser.add_argument('--retro', required=True)
    parser.add_argument('--v129', required=True, action='append')
    parser.add_argument('--out', required=True)
    parser.add_argument('--table')
    parser.add_argument('--suspects')
    options = parser.parse_args()
    out_dir = options.out
    os.makedirs(out_dir, exist_ok=True)
    retro = load(os.path.join(options.retro, '__Packages'))
    v129 = {}
    for root in options.v129:
        for path, rows in load(os.path.join(root, '__Packages')).items():
            v129.setdefault(path, []).append(rows)   # loader version first, core version after
    state = State()
    if options.table:
        # seed: table.tsv of a previous run (hex code, index, name, origin)
        for line in open(options.table, encoding='utf-8'):
            code, _, name, origin = line.rstrip('\n').split('\t')
            state.mapping[bytes.fromhex(code).decode('latin-1')] = name
        print('seeded with %d names' % len(state.mapping))
    seeded = dict(state.mapping)
    if options.suspects:
        state.suspects = set(open(options.suspects, encoding='utf-8').read().split())
        print('%d suspect names' % len(state.suspects))
    for rows in retro.values():
        for row in rows:
            for tok in row:
                if tok.kind == 'id':
                    state.readable.add(tok.text)
                elif tok.kind == 'str':
                    state.readable_strings.add(unescape(tok.text[1:-1]))

    retro_names = {path: class_name(rows) for path, rows in retro.items()}
    v129_names = {path: path[:-3].split(os.sep) for path in v129}
    by_simple = collections.defaultdict(list)
    for path, parts in v129_names.items():
        by_simple[parts[-1]].append(path)

    pairs = {}    # retro path -> v129 path
    for iteration in range(8):
        names = set(state.mapping.values())
        taken = set(pairs.values())
        # 1. pair the classes
        for path, parts in retro_names.items():
            if path in pairs or not parts:
                continue
            decoded = [part if isinstance(part, str) else state.mapping.get(part[1]) for part in parts]
            if all(decoded):
                candidate = os.sep.join(decoded) + '.as'
                if candidate in v129:
                    pairs[path] = candidate
                    continue
            simple = decoded[-1]
            if simple and len(by_simple.get(simple, ())) >= 1:
                candidates = [c for c in by_simple[simple]]
                # keep the candidates whose known package parts agree
                def agrees(candidate):
                    cparts = v129_names[candidate]
                    if len(cparts) != len(decoded):
                        return False
                    return all(d is None or d == c for d, c in zip(decoded, cparts))
                candidates = [c for c in candidates if agrees(c)]
                if len(candidates) == 1:
                    pairs[path] = candidates[0]
                elif len(candidates) > 1:
                    best = max(candidates, key=lambda c: similarity(state, retro[path], v129[c][0], names))
                    pairs[path] = best
        # 2. coded class names: best free candidate of the same depth and known package parts
        if iteration >= 2:
            free = [c for c in v129 if c not in set(pairs.values())]
            for path, parts in retro_names.items():
                if path in pairs or not parts:
                    continue
                decoded = [part if isinstance(part, str) else state.mapping.get(part[1]) for part in parts]
                candidates = [c for c in free if len(v129_names[c]) == len(decoded)
                              and all(d is None or d == p for d, p in zip(decoded, v129_names[c]))]
                scored = sorted(((similarity(state, retro[path], v129[c][0], names), c) for c in candidates), reverse=True)
                if scored and scored[0][0] >= 0.5 and (len(scored) == 1 or scored[0][0] - scored[1][0] >= 0.15):
                    pairs[path] = scored[0][1]
                    free.remove(scored[0][1])
        # 3. votes
        votes = collections.defaultdict(collections.Counter)
        stats = []
        for path, other in pairs.items():
            best = None
            for rows in v129[other]:
                local = collections.defaultdict(collections.Counter)
                matched, la, lb = align(state, retro[path], rows, names, local)
                if best is None or matched > best[0]:
                    best = (matched, la, lb, local)
            for key, counter in best[3].items():
                votes[key].update(counter)
            stats.append((path, other, best[0], best[1], best[2]))
        # class names give votes too
        for path, other in pairs.items():
            for part, name in zip(retro_names[path], v129_names[other]):
                if not isinstance(part, str) and part[1] not in state.mapping:
                    votes[part[1]][name] += 3
        added = 0
        used = {name: key for key, name in state.mapping.items()}
        proposals = []
        for key, counter in votes.items():
            (name, count), total = counter.most_common(1)[0], sum(counter.values())
            if count >= 2 and count / total >= 0.7:
                proposals.append((count, key, name))
        for count, key, name in sorted(proposals, reverse=True):
            if name in used:
                continue
            state.mapping[key] = name
            used[name] = key
            added += 1
        print('iteration %d: %d pairs, %d names (+%d)' % (iteration, len(pairs), len(state.mapping), added), flush=True)
        if added == 0 and iteration >= 3:
            break

    # weak votes: single vote, never contradicted
    weak = {}
    used = set(state.mapping.values())
    for key, counter in votes.items():
        if key in state.mapping:
            continue
        (name, count), total = counter.most_common(1)[0], sum(counter.values())
        if name not in used and count / total >= 0.5:
            weak[key] = (name, count, total)

    with open(os.path.join(out_dir, 'names.json'), 'w') as handle:
        json.dump({'mapping': {key_hex(k): v for k, v in state.mapping.items() if k not in seeded},
                   'seeded': {key_hex(k): v for k, v in seeded.items()},
                   'weak': {key_hex(k): v for k, v in weak.items()},
                   'pairs': pairs}, handle, indent=1, sort_keys=True)
    with open(os.path.join(out_dir, 'pairs.tsv'), 'w') as handle:
        for path, other, matched, la, lb in sorted(stats):
            handle.write('%s\t%s\t%d\t%d\t%d\n' % (path, other, matched, la, lb))
    unpaired = sorted(path for path in retro if path not in pairs)
    with open(os.path.join(out_dir, 'unpaired.txt'), 'w') as handle:
        handle.write('\n'.join(unpaired) + '\n')
    print('names: %d confident, %d weak; classes paired %d / %d' % (len(state.mapping), len(weak), len(pairs), len(retro)))


if __name__ == '__main__':
    main()
