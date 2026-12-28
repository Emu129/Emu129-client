#!/usr/bin/env python3
"""Checks the tools on a made-up client: a few classes written here, then coded the way the Retro client is.

  python3 tools/retro-names/test_tools.py
"""
import contextlib
import io
import os
import re
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import add_manual_names
import align_names
import diff_classes
import refine_names
import render_sources
from aslex import KEYWORDS, index_of, key_hex, key_of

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
    """What the tool prints. It runs in this process: the coverage and the mutation tests see it."""
    output = io.StringIO()
    with mock.patch.object(sys, 'argv', [tool.__name__, *args]), contextlib.redirect_stdout(output):
        tool.main()
    return output.getvalue()


class NamesTest(unittest.TestCase):
    # Made again for each test, so that the mutation tests link each tool to the tests that check it.
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        self.old, self.new, self.out, self.readable = (os.path.join(self.folder.name, name)
                                                       for name in ('old', 'new', 'out', 'readable'))
        words = {word for text in CLASSES.values() for word in IDENTIFIER.findall(text) if word[0] != '"'}
        names = sorted(words - KEYWORDS - READABLE, key=str.upper)
        self.codes = {name: key_of(FIRST_INDEX + rank) for rank, name in enumerate(names)}
        for path, text in CLASSES.items():
            write(self.old, path, text)
            write(self.new, path, IDENTIFIER.sub(
                lambda match: coded(self.codes[match.group()]) if match.group() in self.codes else match.group(), text))
        clients = ['--retro', self.new, '--v129', self.old]
        run(align_names, *clients, '--out', self.out)
        run(refine_names, *clients, '--names', self.out)
        self.table = os.path.join(self.out, 'table.tsv')
        run(render_sources, self.table, os.path.join(self.new, '__Packages'), self.readable)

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
            run(add_manual_names, self.table, manual, merged)
            with open(merged, encoding='utf-8') as handle:
                self.assertEqual(kept, ('\t%s\tmanual' % name) in handle.read(), name)

    def test_changed_method_is_shown(self):
        changed = os.path.join(self.folder.name, 'changed', 'shop')
        os.makedirs(changed)
        with open(os.path.join(changed, 'Basket.as'), 'w', encoding='utf-8') as handle:
            handle.write(CLASSES['shop/Basket.as'].replace('weight * 2', 'weight * 3'))
        diff = ['--retro', os.path.dirname(changed), '--v129', self.old]
        self.assertIn('~1 methods (2 lines)', re.sub(r' +', ' ', run(diff_classes, *diff, 'summary')))
        self.assertIn('+      this._nWeight += oFruit.weight * 3;',
                      run(diff_classes, *diff, 'method', 'shop/Basket.as', 'addFruit'))

    def test_published_table_is_sorted(self):
        rows = []
        with open(os.path.join(HERE, 'table.tsv'), encoding='utf-8') as handle:
            for line in handle:
                code, index, name, _ = line.rstrip('\n').split('\t')
                self.assertEqual(int(index), index_of(bytes.fromhex(code).decode('latin-1')), name)
                rows.append(name.upper())
        self.assertEqual(sorted(rows), rows)


if __name__ == '__main__':
    unittest.main()
