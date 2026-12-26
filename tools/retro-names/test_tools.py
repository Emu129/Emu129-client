#!/usr/bin/env python3
"""Checks the tools on a made-up client: a few classes written here, then coded the way the Retro client is.

  python3 tools/retro-names/test_tools.py
"""
import os
import re
import struct
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.dirname(HERE)
sys.path[:0] = [HERE, TOOLS]
from aslex import KEYWORDS, index_of, key_hex, key_of
from retro_swf_tags import write_swf

CLASSES = {
    'shop/Basket.as': '''class shop.Basket
{
   var _aFruits;
   var _nWeight;
   function Basket()
   {
      this._aFruits = new Array();
      this._nWeight = 0;
   }
   function addFruit(oFruit)
   {
      this._aFruits.push(oFruit);
      this._nWeight += oFruit.weight * 2;
      trace("fruit added");
      return this._nWeight;
   }
   function clearBasket()
   {
      this._aFruits = new Array();
      this._nWeight = 0;
      trace("basket cleared");
   }
}
''',
    'shop/Fruit.as': '''class shop.Fruit
{
   var _nWeight;
   var _sLabel;
   function Fruit(sLabel, nWeight)
   {
      this._sLabel = sLabel;
      this._nWeight = nWeight;
      trace("fruit made");
   }
   function describe()
   {
      trace("describe " + this._sLabel);
      return this._sLabel + " : " + this._nWeight + " g";
   }
}
''',
}
# Members of the classes above that the new client no longer codes.
READABLE = {'Array', 'trace', 'push', 'Basket', 'Fruit', 'shop', 'weight'}
IDENTIFIER = re.compile(r'"[^"\n]*"|[A-Za-z_$][A-Za-z0-9_$]*')
FIRST_INDEX = 100


def coded(key):
    return '§' + ''.join('\\x%02x' % ord(char) for char in key) + '§'


def write(root, path, text):
    path = os.path.join(root, '__Packages', path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as handle:
        handle.write(text)


def run(tool, *args):
    done = subprocess.run([sys.executable, '-I', os.path.join(HERE, tool), *args], capture_output=True, text=True)
    if done.returncode:
        raise AssertionError('%s failed:\n%s%s' % (tool, done.stdout, done.stderr))
    return done.stdout


class NamesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folder = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.folder.cleanup)
        cls.old, cls.new, cls.out, cls.readable = (os.path.join(cls.folder.name, name)
                                                   for name in ('old', 'new', 'out', 'readable'))
        words = {word for text in CLASSES.values() for word in IDENTIFIER.findall(text) if word[0] != '"'}
        names = sorted(words - KEYWORDS - READABLE, key=str.upper)
        cls.codes = {name: key_of(FIRST_INDEX + rank) for rank, name in enumerate(names)}
        for path, text in CLASSES.items():
            write(cls.old, path, text)
            write(cls.new, path, IDENTIFIER.sub(
                lambda match: coded(cls.codes[match.group()]) if match.group() in cls.codes else match.group(), text))
        clients = ['--retro', cls.new, '--v129', cls.old]
        run('align_names.py', *clients, '--out', cls.out)
        run('refine_names.py', *clients, '--names', cls.out)
        cls.table = os.path.join(cls.out, 'table.tsv')
        run('render_sources.py', cls.table, os.path.join(cls.new, '__Packages'), cls.readable)

    def test_code_and_rank_match(self):
        for index in range(9599):
            self.assertEqual(index, index_of(key_of(index)))

    def test_every_name_is_found(self):
        with open(self.table, encoding='utf-8') as handle:
            found = {name: code for code, _, name, _ in (line.rstrip('\n').split('\t') for line in handle)}
        self.assertEqual({name: key_hex(key) for name, key in self.codes.items()}, found)

    def test_sources_become_readable(self):
        for path, text in CLASSES.items():
            with open(os.path.join(self.readable, path), encoding='utf-8') as handle:
                lines = [line for line in handle.read().split('\n') if not line.startswith('// ')]
            self.assertEqual(text, '\n'.join(lines))

    def test_manual_name_out_of_order_is_refused(self):
        manual, merged = os.path.join(self.out, 'manual.tsv'), os.path.join(self.out, 'merged.tsv')
        code = key_hex(key_of(FIRST_INDEX + len(self.codes)))
        for name, kept in (('_zoneOfSale', True), ('aaa', False)):
            with open(manual, 'w', encoding='utf-8') as handle:
                handle.write('%s\t%s\tmanual\n' % (code, name))
            run('add_manual_names.py', self.table, manual, merged)
            with open(merged, encoding='utf-8') as handle:
                self.assertEqual(kept, ('\t%s\tmanual' % name) in handle.read(), name)

    def test_changed_method_is_shown(self):
        changed = os.path.join(self.folder.name, 'changed', 'shop')
        os.makedirs(changed)
        with open(os.path.join(changed, 'Basket.as'), 'w', encoding='utf-8') as handle:
            handle.write(CLASSES['shop/Basket.as'].replace('weight * 2', 'weight * 3'))
        diff = ['--retro', os.path.dirname(changed), '--v129', self.old]
        self.assertIn('~1 methods (2 lines)', re.sub(r' +', ' ', run('diff_classes.py', *diff, 'summary')))
        self.assertIn('+      this._nWeight += oFruit.weight * 3;',
                      run('diff_classes.py', *diff, 'method', 'shop/Basket.as', 'addFruit'))

    def test_published_table_is_sorted(self):
        rows = []
        with open(os.path.join(HERE, 'table.tsv'), encoding='utf-8') as handle:
            for line in handle:
                code, index, name, _ = line.rstrip('\n').split('\t')
                self.assertEqual(int(index), index_of(bytes.fromhex(code).decode('latin-1')), name)
                rows.append(name.upper())
        self.assertEqual(sorted(rows), rows)


class LayoutTest(unittest.TestCase):
    def test_places_names_and_parameters(self):
        """A window made of a 100 x 50 px shape, placed at (30, 20) under a coded name with one parameter."""
        code = key_of(FIRST_INDEX).encode('latin-1')
        rect = bits('01100' + ''.join(format(value, '012b') for value in (0, 2000, 0, 1000)))
        shape = struct.pack('<H', 1) + rect + b'\0\0\0\0'
        actions = b'\x96' + struct.pack('<H', 11) + b'\0styleName\0' + b'\x96' + struct.pack('<H', 5) + b'\0Red\0' \
            + b'\x1d\0'
        events = struct.pack('<HI', 0, 0x40000) + struct.pack('<II', 0x40000, len(actions)) + actions + bytes(4)
        matrix = bits('0' + '0' + '01011' + format(600, '011b') + format(400, '011b'))
        place = bytes([0x80 | 0x20 | 0x04 | 0x02]) + struct.pack('<HH', 7, 1) + matrix + code + b'\0' + events
        sprite = struct.pack('<HH', 2, 1) + struct.pack('<HI', (26 << 6) | 0x3f, len(place)) + place \
            + struct.pack('<HH', 1 << 6, 0)
        exports = struct.pack('<HH', 1, 2) + b'UI_Sample\0'
        with tempfile.TemporaryDirectory() as folder:
            swf, table = os.path.join(folder, 'sample.swf'), os.path.join(folder, 'table.tsv')
            write_swf(swf, 8, rect, b'\0\x18', [(2, shape), (39, sprite), (56, exports), (0, b'')])
            with open(table, 'w', encoding='utf-8') as handle:
                handle.write('%s\t%d\t_lblPrice\tvote\n' % (code.hex(), FIRST_INDEX))
            text = run(os.path.join(TOOLS, 'read-window-layout.py'), swf, 'UI_Sample', '--names', table)
        for expected in ('UI_Sample (2)', '_lblPrice', '30.0    20.0', '100.0 x 50.0', 'styleName="Red"'):
            self.assertIn(expected, text)


def bits(text):
    text += '0' * (-len(text) % 8)
    return bytes(int(text[at:at + 8], 2) for at in range(0, len(text), 8))


if __name__ == '__main__':
    unittest.main()
