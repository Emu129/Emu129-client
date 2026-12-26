"""Compares the classes of our client (1.29 + patches) with the readable Retro classes, method by method.

  python3 -I diff_classes.py --retro <readable dir> --v129 <scripts dir> [--v129 ...] <command>

  summary                      one line per class, sorted by amount of change
  show <class path>            methods added / removed / changed of one class (dofus/aks/Game.as)
  method <class path> <name>   unified diff of one method

The Retro classes are those written by render_sources.py. Ours are the classes of patches/sources/loader.swf, else
those of the first --v129 dir (loader.swf), with the methods that the next ones (core.swf) redefine when it loads.
"""
import argparse
import difflib
import os
import re

OURS = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                    '../../patches/sources/loader.swf/__Packages'))
METHOD = re.compile(r'^   (?:static )?function (?:(get|set) )?([A-Za-z0-9_$§\\]+)\(')
LOC = re.compile(r'_loc\d+_?')


def read(path):
    with open(path, encoding='utf-8', errors='replace') as handle:
        return handle.read().split('\n')


def split(lines):
    """Members of a class: {'name': [lines]} for methods, plus 'fields' for everything else."""
    methods, fields, current, name = {}, [], None, None
    for line in lines:
        if line.startswith('// '):
            continue
        match = METHOD.match(line)
        if match and current is None:
            name = (match.group(1) + ' ' if match.group(1) else '') + match.group(2)
            current = [line]
            continue
        if current is not None:
            current.append(line)
            if line == '   }':
                methods[name] = current
                current = None
            continue
        fields.append(line)
    return methods, fields


def normal(lines):
    return [LOC.sub('_L_', line.strip()) for line in lines if line.strip()]


def ours_path(options, relative):
    for root in (OURS, os.path.join(options.v129[0], '__Packages')):
        path = os.path.join(root, relative)
        if os.path.isfile(path):
            return path, root == OURS
    return None, False


def retro_classes(root):
    found = []
    for folder, _, names in os.walk(root):
        for name in names:
            if name.endswith('.as'):
                found.append(os.path.relpath(os.path.join(folder, name), root))
    return sorted(found)


def compare(options, relative):
    path, patched = ours_path(options, relative)
    retro_methods, retro_fields = split(read(os.path.join(options.retro, relative)))
    if path is None:
        return {'only_retro': True, 'retro_lines': sum(len(m) for m in retro_methods.values()),
                'methods': len(retro_methods)}
    our_methods, our_fields = split(read(path))
    for root in options.v129[1:]:
        core = os.path.join(root, '__Packages', relative)
        if not patched and os.path.isfile(core):
            our_methods.update(split(read(core))[0])
    added = sorted(set(retro_methods) - set(our_methods))
    removed = sorted(set(our_methods) - set(retro_methods))
    changed = []
    for name in sorted(set(retro_methods) & set(our_methods)):
        a, b = normal(our_methods[name]), normal(retro_methods[name])
        if a != b:
            ratio = difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()
            delta = sum(1 for line in difflib.ndiff(a, b) if line[:1] in '+-')
            changed.append((name, ratio, delta, len(a), len(b)))
    return {'only_retro': False, 'patched': patched, 'added': added, 'removed': removed, 'changed': changed,
            'retro': retro_methods, 'ours': our_methods,
            'added_lines': sum(len(retro_methods[n]) for n in added),
            'changed_lines': sum(c[2] for c in changed)}


def main():
    parser = argparse.ArgumentParser(description='Compares our classes with the readable Retro classes.')
    parser.add_argument('--retro', required=True)
    parser.add_argument('--v129', required=True, action='append')
    parser.add_argument('command', choices=['summary', 'show', 'method'])
    parser.add_argument('class_path', nargs='?')
    parser.add_argument('method_name', nargs='?')
    options = parser.parse_args()
    command = options.command
    if command != 'summary' and not options.class_path or command == 'method' and not options.method_name:
        parser.error('%s: a class path%s is needed' % (command, ' and a method name' if command == 'method' else ''))
    if command == 'summary':
        rows = []
        for relative in retro_classes(options.retro):
            result = compare(options, relative)
            if result['only_retro']:
                rows.append((result['retro_lines'], 'NEW      %-70s %4d methods %5d lines' % (
                    relative, result['methods'], result['retro_lines'])))
                continue
            weight = result['added_lines'] + result['changed_lines']
            if weight == 0 and not result['removed']:
                continue
            rows.append((weight, '%-8s %-70s +%d methods (%d lines)  ~%d methods (%d lines)  -%d methods' % (
                'PATCHED' if result['patched'] else 'CHANGED', relative, len(result['added']), result['added_lines'],
                len(result['changed']), result['changed_lines'], len(result['removed']))))
        for _, text in sorted(rows, reverse=True):
            print(text)
    elif command == 'show':
        result = compare(options, options.class_path)
        if result['only_retro']:
            print('only in Retro')
            return
        print('patched by us: %s' % result['patched'])
        print('added   : ' + ', '.join(result['added']))
        print('removed : ' + ', '.join(result['removed']))
        for name, ratio, delta, la, lb in sorted(result['changed'], key=lambda c: -c[2]):
            print('changed : %-40s similarity %.2f  %d lines differ (%d -> %d)' % (name, ratio, delta, la, lb))
    elif command == 'method':
        result = compare(options, options.class_path)
        name = options.method_name
        a = result['ours'].get(name, [])
        b = result['retro'].get(name, [])
        a2 = [LOC.sub('_L_', line) for line in a]
        b2 = [LOC.sub('_L_', line) for line in b]
        for line in difflib.unified_diff(a2, b2, 'ours', 'retro', lineterm='', n=3):
            print(line)


if __name__ == '__main__':
    main()
