#!/usr/bin/env python3
"""Checks each step of the tools on short texts and hand-written tables.

  python3 tools/retro-names/test_units.py
"""
import json
import os
import sys
import tempfile
import unittest
import unittest.mock
from argparse import Namespace

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import add_manual_names
import align_names
import aslex
import diff_classes
import refine_names
import render_sources
from aslex import key_hex, key_of
from test_tools import coded, run


def coded_string(key):
    return '"' + ''.join('\\x%02x' % ord(char) for char in key) + '"'


def rows_of(text):
    return aslex.lines_of(aslex.tokens(text))


class FolderTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = folder.name

    def path(self, *names):
        return os.path.join(self.folder, *names)

    def write(self, text, *names):
        path = self.path(*names)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'w', encoding='utf-8') as handle:
            handle.write(text)
        return path

    def read(self, *names):
        with open(self.path(*names), encoding='utf-8') as handle:
            return handle.read()


class LexerTest(unittest.TestCase):
    def kinds(self, text):
        return [(tok.kind, tok.text) for tok in aslex.raw_tokens(text)]

    def test_kinds(self):
        self.assertEqual([('kw', 'var'), ('id', '_a$1'), ('punct', '='), ('num', '0x1F'), ('punct', '>>>='), ('num', '1.5e-3'),
                          ('punct', '+'), ('num', '.5'), ('punct', ';')], self.kinds('var _a$1 = 0x1F >>>= 1.5e-3 + .5;'))
        self.assertEqual([('str', '"it\\"s"'), ('punct', ','), ('str', "'x'")], self.kinds('"it\\"s", \'x\''))
        self.assertEqual([('pseudo', '§§pop'), ('punct', '('), ('punct', ')'), ('other', 'é')], self.kinds('§§pop()é'))

    def test_coded_names(self):
        toks = list(aslex.raw_tokens('§\\x18\\t\\x0b§ "\\x16" §for§ "\\x16\\x04\\x05\\x06"'))
        self.assertEqual([('obf', '\x18\t\x0b'), ('obfstr', '\x16'), ('id', None), ('str', None)], [(t.kind, t.key) for t in toks])
        self.assertEqual('for', toks[2].text)
        self.assertEqual(["obf:'18090b'", "obfstr:'16'", "id:'for'"], [repr(tok) for tok in toks[:3]])

    def test_every_token_knows_its_line(self):
        toks = list(aslex.raw_tokens('a\n"b"\n\n§\\x01§ "\\x01" §c§\n1'))
        self.assertEqual([0, 1, 3, 3, 3, 4], [tok.line for tok in toks])

    def test_escapes(self):
        self.assertEqual('\n\t\r\f\b\v\0\\"\'§', aslex.unescape('\\n\\t\\r\\f\\b\\v\\0\\\\\\"\\\'\\§'))
        self.assertEqual('\x1fé€q plain', aslex.unescape('\\x1f\\u00e9\\u20ac\\q plain'))

    def test_a_code_is_one_to_three_control_characters(self):
        for text, expected in (('', False), ('\x01', True), ('\x01\x1f\x02', True), ('\x01\x02\x03\x04', False), ('\x01 ', False)):
            self.assertIs(expected, aslex.is_obf_key(text), repr(text))

    def test_ranks(self):
        for key, rank in (('\x15\x01\x01', 0), ('\x15\x01\x1d', 28), ('\x15\x02\x01', 29), ('\x16\x01\x01', 870),
                          ('\x1e\x1e\x1d', 8699), ('\x01\x01', 8700), ('\x02\x01', 8729), ('\x1e\x1d', 9569), ('\x01', 9570),
                          ('\x05', 9574)):
            self.assertEqual(rank, aslex.index_of(key))
            self.assertEqual(key, key_of(rank))

    def test_three_ways_to_write_a_code(self):
        toks = aslex.tokens('a["\\x01"].b;\neval("\\x02")[0]; eval("c") d["e"]')
        self.assertEqual('a . CODE . b ; CODE [ 0 ] ; eval ( "c" ) d [ "e" ]',
                         ' '.join('CODE' if tok.kind == 'obf' else tok.text for tok in toks))
        self.assertEqual([('\x01', 0), ('\x02', 1)], [(tok.key, tok.line) for tok in toks if tok.key])
        self.assertEqual(['punct', 'obf'], [tok.kind for tok in toks[1:3]])
        self.assertEqual((0, '"\\x01"', '"\\x02"'), (toks[1].line, toks[2].text, toks[6].text))

    def test_cut_code_is_left_alone(self):
        for text in ('["\\x01"', '["\\x01")', '("\\x01"]', 'eval("\\x01"', 'eval("\\x01"]', 'eval["\\x01")', 'other("\\x01")'):
            self.assertEqual(['obfstr'], [tok.kind for tok in aslex.tokens(text) if tok.key], text)

    def test_accessors_take_the_name_of_the_compiler(self):
        toks = aslex.tokens('function get size() {} function set size(n) {} function getSize() {}')
        self.assertEqual(['__get__size', '__set__size', 'n', 'getSize'], [tok.text for tok in toks if tok.kind == 'id'])

    def test_lines(self):
        self.assertEqual([['a', 'b'], ['c'], ['d']], [[tok.text for tok in row] for row in rows_of('a b\n\nc\nd')])
        self.assertEqual([], rows_of(''))


class AlignTest(FolderTest):
    def test_class_name(self):
        self.assertEqual(['shop', 'Basket'], align_names.class_name(rows_of('import a.b;\nclass shop.Basket extends shop.Bag\n{')))
        self.assertEqual(['Fruit'], align_names.class_name(rows_of('interface Fruit implements Food')))
        self.assertEqual(['shop', ('k', '\x01')], align_names.class_name(rows_of('class shop.' + coded('\x01'))))
        self.assertIsNone(align_names.class_name(rows_of('a.b();')))

    def test_same_line_in_both_clients(self):
        state = align_names.State()
        state.mapping = {'\x01': 'known'}
        state.suspects = {'doubtful'}
        state.readable = {'push', 'doubtful'}
        state.readable_strings = {'shown'}
        retro, = rows_of('%s %s push doubtful _loc3_ %s %s 12 "a b"' % (
            coded('\x01'), coded('\x02'), coded_string('\x01'), coded_string('\x02')))
        self.assertEqual('known I push I L "known" S 12 "a b"', state.canon_retro(retro))
        v129, = rows_of('known other push doubtful _loc12_ "known" "other" "shown" 12 "a b"')
        self.assertEqual('known I push I L "known" S "shown" 12 "a b"', state.canon_v129(v129, {'known'}))

    def votes(self, retro, v129, weight=1):
        state, votes = align_names.State(), align_names.collections.defaultdict(align_names.collections.Counter)
        state.mapping = {'\x05': 'sure'}
        counts = align_names.align(state, rows_of(retro), rows_of(v129), {'sure'}, votes, weight)
        return counts, {key: dict(counter) for key, counter in votes.items()}

    def test_votes(self):
        counts, votes = self.votes('%s = 1;\n%s(%s);\n%s = 2;' % (coded('\x01'), coded('\x05'), coded_string('\x02'), coded('\x01')),
                                   'size = 1;\nsure("name");\nsize = 2;', weight=2)
        self.assertEqual((3, 3, 3), counts)
        self.assertEqual({'\x01': {'size': 4}, '\x02': {'name': 2}}, votes)

    def test_short_block_without_landmark_does_not_vote(self):
        code = coded('\x01')
        self.assertEqual(((0, 1, 1), {}), self.votes(code + ' = _loc1_;', 'size = _loc2_;'))
        self.assertEqual((1, 1, 1), self.votes(code + ' = "a b";', 'size = "a b";')[0])
        three = (code + ' = _loc1_;\n') * 3
        self.assertEqual(((3, 3, 3), {'\x01': {'size': 3}}), self.votes(three, 'size = _loc2_;\n' * 3))

    def test_similarity(self):
        state = align_names.State()
        same, half = rows_of('a = 1;\nb = 2;'), rows_of('a = 1;\nc(3);')
        self.assertEqual(1, align_names.similarity(state, same, same, {'a', 'b', 'c'}))
        state.readable = {'a', 'b', 'c'}
        self.assertEqual(0.5, align_names.similarity(state, same, half, set()))

    def test_load(self):
        self.write('class a.B', 'root', 'a', 'B.as')
        self.write('nothing', 'root', 'a', 'B.txt')
        files = align_names.load(self.path('root'))
        self.assertEqual([os.path.join('a', 'B.as')], list(files))
        self.assertEqual('class', files[os.path.join('a', 'B.as')][0][0].text)

    def align(self, retro, v129, *more, roots=('v129',)):
        for path, text in retro.items():
            self.write(text, 'retro', '__Packages', path)
        for path, text in v129.items():
            self.write(text, path)
        args = [arg for root in roots for arg in ('--v129', self.path(root))]
        self.printed = run(align_names, '--retro', self.path('retro'), *args, '--out', self.path('out'), *more)
        return json.loads(self.read('out', 'names.json'))

    BODY = 'class %s\n{\n   function %s()\n   {\n      trace("%s starts");\n      this.%s = 1;\n      this.%s(2);\n   }\n}\n'

    def test_coded_class_is_found_by_its_content(self):
        """The class name itself is coded: only the lines of the classes tell which one it is."""
        a, b, c, name = (key_of(rank) for rank in (100, 110, 120, 130))
        dot = '["' + coded_string(b)[1:-1] + '"]'
        retro = {'shop/x.as': 'class shop.%s\n{\n   function %s()\n   {\n      trace("basket starts");\n      this%s = 1;\n'
                              '      this.%s(2);\n   }\n}\n' % (coded(name), coded(a), dot, coded(c)),
                 'shop/Lonely.as': 'class shop.Lonely\n{\n}\n'}
        v129 = {'v129/__Packages/shop/Basket.as': self.BODY % ('shop.Basket', 'open', 'basket', 'size', 'weigh'),
                'v129/__Packages/shop/Fruit.as': 'class shop.Fruit\n{\n   var peel = "green";\n}\n'}
        found = self.align(retro, v129)
        self.assertEqual({'shop/x.as': 'shop/Basket.as'}, found['pairs'])
        self.assertEqual({key_hex(name): 'Basket'}, found['mapping'])
        self.assertEqual({key_hex(a): ['open', 1, 1], key_hex(b): ['size', 1, 1], key_hex(c): ['weigh', 1, 1]}, found['weak'])
        self.assertEqual({}, found['seeded'])
        self.assertEqual('shop/Lonely.as\n', self.read('out', 'unpaired.txt'))
        self.assertEqual('shop/x.as\tshop/Basket.as\t9\t9\t9\n', self.read('out', 'pairs.tsv'))
        self.assertEqual('names: 1 confident, 3 weak; classes paired 1 / 2', self.printed.splitlines()[-1])
        self.assertIn('iteration 2: 1 pairs, 1 names (+1)', self.printed)

    def test_same_class_name_in_two_packages(self):
        """The package is coded: the class that looks the most like it wins."""
        package, a = key_of(100), key_of(110)
        retro = {'x/Item.as': 'class %s.Item\n{\n   trace("fruit");\n   this.%s = 1;\n   this.%s = 2;\n}\n' % (
            coded(package), coded(a), coded(a))}
        v129 = {'v129/__Packages/shop/Item.as': 'class shop.Item\n{\n   trace("fruit");\n   this.size = 1;\n   this.size = 2;\n}\n',
                'v129/__Packages/bank/Item.as': 'class bank.Item\n{\n   trace("coin");\n}\n',
                'v129/__Packages/shop/old/Item.as': 'class shop.old.Item\n{\n   trace("fruit");\n}\n'}
        found = self.align(retro, v129)
        self.assertEqual({'x/Item.as': 'shop/Item.as'}, found['pairs'])
        self.assertEqual({key_hex(package): 'shop', key_hex(a): 'size'}, found['mapping'])

    def test_class_that_core_redefines(self):
        """The version of core.swf is kept when it looks more like the Retro."""
        a = key_of(100)
        found = self.align(
            {'shop/A.as': 'class shop.A\n{\n   trace("new");\n   this.%s = 1;\n   this.%s = 2;\n}\n' % (coded(a), coded(a))},
            {'v129/__Packages/shop/A.as': 'class shop.A\n{\n   trace("old");\n}\n',
             'core/__Packages/shop/A.as': 'class shop.A\n{\n   trace("new");\n   this.size = 1;\n   this.size = 2;\n}\n'},
            roots=('v129', 'core'))
        self.assertEqual({key_hex(a): 'size'}, found['mapping'])

    def test_second_round(self):
        """The names of a previous table are kept apart, and a suspect readable name does not count as a landmark."""
        known, new = key_of(100), key_of(110)
        table = self.write('%s\t100\tsize\tgap\n' % key_hex(known), 'table.tsv')
        suspects = self.write('open\n', 'suspects.txt')
        found = self.align(
            {'A.as': 'class A\n{\n   open(1);\n   this.%s = %s;\n   this.%s = 3;\n}\n' % (coded(known), coded(new), coded(new))},
            {'v129/__Packages/A.as': 'class A\n{\n   close(1);\n   this.size = weight;\n   this.weight = 3;\n}\n'},
            '--table', table, '--suspects', suspects)
        self.assertEqual({key_hex(known): 'size'}, found['seeded'])
        self.assertEqual({key_hex(new): 'weight'}, found['mapping'])
        self.assertEqual(['seeded with 1 names', '1 suspect names'], self.printed.splitlines()[:2])
        self.assertEqual('A.as\tA.as\t6\t6\t6\n', self.read('out', 'pairs.tsv'))

    def test_disputed_name_is_not_kept(self):
        a, b = key_of(100), key_of(110)
        lines = [(a, 'size'), (a, 'size'), (a, 'weight'), (b, 'size'), (b, 'size'), (b, 'size')]
        found = self.align(
            {'A.as': 'class A\n{\n' + ''.join('   this.%s = %d;\n' % (coded(key), at) for at, (key, _) in enumerate(lines)) + '}\n'},
            {'v129/__Packages/A.as': 'class A\n{\n' + ''.join('   this.%s = %d;\n' % (name, at)
                                                              for at, (_, name) in enumerate(lines)) + '}\n'})
        self.assertEqual({key_hex(b): 'size'}, found['mapping'])
        # Once `size` is taken, the lines where it stands for the other code no longer match: one vote is left.
        self.assertEqual({key_hex(a): ['weight', 1, 1]}, found['weak'])


class RefineTest(FolderTest):
    def test_longest_increasing(self):
        self.assertEqual(set(), refine_names.longest_increasing([]))
        items = [(1, 'b'), (2, 'Z'), (3, 'C'), (4, 'c'), (5, 'a'), (6, 'd')]
        self.assertEqual({0, 2, 3, 5}, refine_names.longest_increasing(items))

    def refine(self, mapping, weak=(), seeded=(), vocabulary='', retro='', table=None):
        """Ranks instead of codes. Returns the lines of the table that is written."""
        def hexed(names):
            return {key_hex(key_of(rank)): name for rank, name in dict(names).items()}
        self.write(json.dumps({'mapping': hexed(mapping), 'seeded': hexed(seeded),
                               'weak': {code: [name, 1, 1] for code, name in hexed(weak).items()}}), 'names', 'names.json')
        self.write(vocabulary, 'v129', '__Packages', 'A.as')
        self.write('not.read', 'v129', '__Packages', 'A.txt')
        self.write(retro, 'retro', '__Packages', 'A.as')
        more = ['--table', self.write(table, 'old.tsv')] if table else []
        self.printed = run(refine_names, '--retro', self.path('retro'), '--v129', self.path('v129'), '--names', self.path('names'),
                           *more).splitlines()
        rows = [line.split('\t') for line in self.read('names', 'table.tsv').splitlines()]
        for code, rank, _, _ in rows:
            self.assertEqual(code, key_hex(key_of(int(rank))))
        return [(int(rank), name, how) for _, rank, name, how in rows]

    def test_name_out_of_order_is_dropped(self):
        self.assertEqual([(10, 'apple', 'vote'), (30, 'Cherry', 'vote')], self.refine({10: 'apple', 20: 'zebra', 30: 'Cherry'}))
        self.assertEqual("confident 3, dropped by order 1: [('150115', 'zebra')]", self.printed[0])

    def test_weak_vote_must_fit(self):
        self.assertEqual(
            [(5, 'aaa', 'weak'), (10, 'apple', 'vote'), (15, 'banana', 'weak'), (30, 'cherry', 'vote'), (40, 'zoo', 'weak')],
            self.refine({10: 'apple', 30: 'cherry'}, weak={5: 'aaa', 10: 'other', 15: 'banana', 20: 'zebra', 25: 'apple', 40: 'zoo',
                                                           50: 'abc'}))
        self.assertIn('weak votes accepted: 3', self.printed)

    def test_gap_is_filled_when_the_count_is_right(self):
        words = 'box car cup dog _loc1_ "eel"'
        self.assertEqual([(10, 'apple', 'vote'), (11, 'box', 'gap'), (12, 'car', 'gap'), (13, 'cherry', 'vote'), (15, 'east', 'vote')],
                         self.refine({10: 'apple', 13: 'cherry', 15: 'east'}, vocabulary=words))
        self.assertIn('gap names: 2', self.printed)

    def test_gap_ignores_the_readable_and_the_used_names(self):
        self.assertEqual([(10, 'apple', 'vote'), (11, 'box', 'gap'), (12, 'cherry', 'vote')],
                         self.refine({10: 'apple', 12: 'cherry'}, vocabulary='apple box car', retro='car'))
        self.assertEqual([(10, 'apple', 'vote'), (13, 'cherry', 'vote')],     # the same name with two cases: order unknown
                         self.refine({10: 'apple', 13: 'cherry'}, vocabulary='box Box'))

    def test_suspects_are_the_readable_names_near_an_unnamed_code(self):
        retro = 'ant box car dog %s %s %s' % (coded(key_of(10)), coded(key_of(20)), coded(key_of(30)))
        self.refine({10: 'apple', 30: 'cherry'}, vocabulary='ant box car dog', retro=retro)
        self.assertEqual('box\ncar\n', self.read('names', 'suspects.txt'))
        self.assertEqual(['suspect names: 2', 'table: 2 names; codes used in the Retro code: 3; of which named: 2'], self.printed[-2:])
        self.refine({10: 'cat'}, vocabulary='ant box car dog', retro='ant box car dog %s' % coded(key_of(5)))
        self.assertEqual('ant\nbox\ncar\n', self.read('names', 'suspects.txt'))
        self.refine({10: 'cat'}, vocabulary='ant box car dog', retro='ant box car dog %s' % coded(key_of(15)))
        self.assertEqual('dog\n', self.read('names', 'suspects.txt'))

    def test_origin_of_a_previous_round_is_kept(self):
        old = '%s\t10\tapple\tgap\n' % key_hex(key_of(10))
        self.assertEqual([(10, 'apple', 'gap'), (20, 'box', 'vote')],
                         self.refine({20: 'box'}, seeded={10: 'apple', 20: 'other'}, table=old))


class RenderTest(FolderTest):
    def setUp(self):
        super().setUp()
        self.table = self.write(''.join('%s\t%d\t%s\t%s\n' % (key_hex(key_of(rank)), rank, name, origin) for rank, name, origin in (
            (10, 'apple', 'vote'), (20, 'box', 'gap'), (30, 'cherry', 'guess'))) + '1f1f\t-1\toutside\tmanual\n', 'table.tsv')

    def render(self, text):
        return render_sources.render(render_sources.Table(self.table), text)

    def test_the_four_ways_to_write_a_code(self):
        apple = key_of(10)
        string = coded_string(apple)
        self.assertEqual('apple.apple.apple = "apple" + outside',
                         self.render('eval(%s)[%s].%s = %s + §\\x1f\\x1f§' % (string, string, coded(apple), string)))

    def test_text_is_left_alone(self):
        for text in ('"\\n"', '"\\r\\n"', '"\\t\\t"', '"\\x41"', '§\\x41§', '"a\\x15"'):
            self.assertEqual(text, self.render(text))

    def test_tab_alone_is_a_code_outside_a_string(self):
        self.assertIn('u_09', self.render('§\\t§'))

    def test_glossary(self):
        codes = [coded(key_of(rank)) for rank in (30, 20, 25, 5, 40)]
        self.assertEqual([
            '// unknown names:',
            '//   u_150106:  < ? < apple  (-1 unknown in this gap)',
            '//   u_15011a: box < ? < cherry  (9 unknown in this gap)',
            '//   u_15020c: cherry < ? <   (-1 unknown in this gap)',
            '// names inferred from their position only, or guessed: box, cherry',
            'cherry box u_15011a u_150106 u_15020c'], self.render(' '.join(codes)).split('\n'))

    def test_accessors(self):
        self.assertEqual('function get size() function set size(n)', self.render('function __get__size() function __set__size(n)'))

    def test_files(self):
        self.write('é ' + coded(key_of(10)), 'in', '%15%01%0b', 'Some%20Class.as')
        self.write('two', 'in', 'shop', '%15%01%0b.as')
        self.write('three', 'in', 'shop', '%15%01%02.as')
        self.write('no', 'in', 'shop', 'notes.txt')
        self.assertEqual('3 files written to %s\n' % self.path('out'), run(render_sources, self.table, self.path('in'), self.path('out')))
        self.assertEqual('é apple', self.read('out', 'apple', 'Some Class.as'))
        self.assertEqual('two', self.read('out', 'shop', 'apple.as'))
        self.assertEqual('three', self.read('out', 'shop', 'u_150102.as'))
        self.assertEqual({'apple.as', 'u_150102.as'}, set(os.listdir(self.path('out', 'shop'))))


class ManualNamesTest(FolderTest):
    def merge(self, table, manual):
        def text(rows):
            return ''.join('%s\n' % '\t'.join(str(part) for part in row) for row in rows)
        code = {rank: key_hex(key_of(rank)) for rank in range(100)}
        printed = run(add_manual_names, self.write(text((code[r], r, n, o) for r, n, o in table), 'table.tsv'),
                      self.write(text((code[r], n, o) for r, n, o in manual) + '\n', 'manual.tsv'), self.path('merged.tsv'))
        rows = [line.split('\t') for line in self.read('merged.tsv').splitlines()]
        self.assertEqual([code[int(rank)] for _, rank, _, _ in rows], [row[0] for row in rows])
        return [(int(rank), name, origin) for _, rank, name, origin in rows], printed.splitlines()

    def test_names_are_added_in_order(self):
        rows, printed = self.merge([(10, 'apple', 'vote'), (30, 'cherry', 'vote')],
                                   [(40, 'dog', 'guess'), (20, 'Box', 'manual'), (5, 'ant', 'manual')])
        self.assertEqual([(5, 'ant', 'manual'), (10, 'apple', 'vote'), (20, 'Box', 'manual'), (30, 'cherry', 'vote'),
                          (40, 'dog', 'guess')], rows)
        self.assertEqual(['5 names, 0 refused'], printed)

    def test_old_manual_names_are_forgotten(self):
        rows, _ = self.merge([(10, 'apple', 'vote'), (20, 'box', 'manual'), (25, 'car', 'guess')], [])
        self.assertEqual([(10, 'apple', 'vote')], rows)

    def test_replaced_name(self):
        rows, printed = self.merge([(10, 'apple', 'vote'), (20, 'box', 'gap'), (30, 'cup', 'vote')],
                                   [(20, 'cat', 'manual'), (30, 'cup', 'manual')])
        self.assertEqual([(10, 'apple', 'vote'), (20, 'cat', 'manual'), (30, 'cup', 'manual')], rows)
        self.assertEqual(['replaces 150115 box (gap) by cat', '3 names, 0 refused'], printed)

    def test_refused_names(self):
        rows, printed = self.merge([(10, 'box', 'vote'), (30, 'cup', 'vote')], [(5, 'zoo', 'manual'), (20, 'ant', 'guess'), (40, 'cat', 'manual')])
        self.assertEqual([(10, 'box', 'vote'), (30, 'cup', 'vote')], rows)
        self.assertEqual(["REFUSED 150106 zoo: not between '' and 'box'", "REFUSED 150115 ant: not between 'box' and 'cup'",
                          "REFUSED 15020c cat: not between 'cup' and '\\uffff'", '2 names, 3 refused'], printed)

    def test_code_outside_the_table(self):
        manual = self.write('0101 01'.replace(' ', '') + '\tname\tmanual\n', 'manual.tsv')
        run(add_manual_names, self.write('', 'table.tsv'), manual, self.path('merged.tsv'))
        self.assertEqual('010101\t%d\tname\tmanual\n' % aslex.index_of('\x01\x01\x01'), self.read('merged.tsv'))


class DiffTest(FolderTest):
    OURS = '''class shop.Till
{
   var _nTotal;
   function add(nPrice)
   {
      var _loc3_ = nPrice;
      this._nTotal += _loc3_;
   }
   function get total()
   {
      return this._nTotal;
   }
   static function close()
   {
      trace("closed");
   }
}
'''
    RETRO = '''// unknown names:
class shop.Till
{
   var _nTotal;
   function add(nPrice)
   {
      var _loc12_ = nPrice;
      this._nTotal += _loc12_ * 2;
      this.refresh();
   }
   function get total()
   {
      return this._nTotal;
   }
   function refresh()
   {
   }
}
'''

    def setUp(self):
        super().setUp()
        self.write(self.RETRO, 'retro', 'shop', 'Till.as')
        self.write(self.OURS, 'v129', '__Packages', 'shop', 'Till.as')

    def diff(self, *args, roots=('v129',)):
        roots = [arg for root in roots for arg in ('--v129', self.path(root))]
        return run(diff_classes, '--retro', self.path('retro'), *roots, *args).splitlines()

    def test_members(self):
        methods, fields = diff_classes.split(self.RETRO.split('\n'))
        self.assertEqual({'add': 6, 'get total': 4, 'refresh': 3}, {name: len(lines) for name, lines in methods.items()})
        self.assertEqual(['class shop.Till', '{', '   var _nTotal;', '}', ''], fields)

    def test_local_names_and_spaces_do_not_count(self):
        self.assertEqual(['a = _L_;', 'b'], diff_classes.normal(['  a = _loc2_;', '', '   ', ' b ']))

    def test_summary(self):
        self.write('class shop.New\n{\n   function open()\n   {\n   }\n}\n', 'retro', 'shop', 'New.as')
        self.write('class Same\n', 'retro', 'Same.as')
        self.write('class Same\n', 'v129', '__Packages', 'Same.as')
        self.write('class Less\n', 'retro', 'Less.as')
        self.write('class Less\n{\n   function gone()\n   {\n   }\n}\n', 'v129', '__Packages', 'Less.as')
        self.write('', 'retro', 'notes.txt')
        self.assertEqual([
            'CHANGED  %-70s +1 methods (3 lines)  ~1 methods (3 lines)  -1 methods' % 'shop/Till.as',
            'NEW      %-70s    1 methods     3 lines' % 'shop/New.as',
            'CHANGED  %-70s +0 methods (0 lines)  ~0 methods (0 lines)  -1 methods' % 'Less.as'], self.diff('summary'))

    def test_show(self):
        self.write('class shop.New\n', 'retro', 'shop', 'New.as')
        self.assertEqual(['patched by us: False', 'added   : refresh', 'removed : close',
                          'changed : %-40s similarity 0.73  3 lines differ (5 -> 6)' % 'add'], self.diff('show', 'shop/Till.as'))
        self.assertEqual(['only in Retro'], self.diff('show', 'shop/New.as'))

    def test_method(self):
        self.assertEqual(['--- ours', '+++ retro', '@@ -1,5 +1,6 @@', '    function add(nPrice)', '    {', '       var _L_ = nPrice;',
                          '-      this._nTotal += _L_;', '+      this._nTotal += _L_ * 2;', '+      this.refresh();', '    }'],
                         self.diff('method', 'shop/Till.as', 'add'))
        self.assertEqual(['--- ours', '+++ retro', '@@ -0,0 +1,3 @@', '+   function refresh()', '+   {', '+   }'],
                         self.diff('method', 'shop/Till.as', 'refresh'))
        self.assertEqual(['-   static function close()', '-   {', '-      trace("closed");', '-   }'],
                         self.diff('method', 'shop/Till.as', 'close')[3:])

    def test_methods_of_core_replace_ours(self):
        self.write('class shop.Till\n{\n   function refresh()\n   {\n   }\n}\n', 'core', '__Packages', 'shop', 'Till.as')
        self.assertIn('added   : ', self.diff('show', 'shop/Till.as', roots=('v129', 'core')))

    def test_our_patched_class_comes_first(self):
        relative = os.path.join('emu129', 'battlefield', 'CreatureMode.as')
        options = Namespace(v129=[self.path('v129')])
        self.write('class shop.Till\n', 'ours', 'shop', 'Till.as')
        with unittest.mock.patch.object(diff_classes, 'OURS', self.path('ours')):
            self.assertEqual((self.path('ours', 'shop', 'Till.as'), True), diff_classes.ours_path(options, 'shop/Till.as'))
            self.assertEqual((None, False), diff_classes.ours_path(options, relative))
            self.write('class shop.Till\n{\n   function refresh()\n   {\n   }\n}\n', 'core', '__Packages', 'shop', 'Till.as')
            shown = self.diff('show', 'shop/Till.as', roots=('v129', 'core'))
            self.assertEqual(['patched by us: True', 'added   : add, get total, refresh', 'removed : '], shown)
            self.assertEqual('PATCHED ', self.diff('summary')[0][:8])

    def test_missing_arguments(self):
        for args, message in ((['show'], 'show: a class path is needed'), (['method', 'a.as'], 'method: a class path and a method name')):
            with unittest.mock.patch('sys.stderr') as errors, self.assertRaises(SystemExit):
                self.diff(*args)
            self.assertIn(message, ''.join(call.args[0] for call in errors.write.call_args_list))


if __name__ == '__main__':
    unittest.main()
