"""tools/read-window-layout.py on made-up symbols."""
import json
import os
import struct
import sys
import tempfile
import unittest

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
import swf_builder as swf
from retro_swf_tags import write_swf
from tool_runner import load, run

layout = load('read-window-layout')
STAGE, RATE = swf.rect(0, 742, 0, 556), b'\0\x18'
CONSTRUCT, LOAD, KEY_PRESS = 0x40000, 0x1, 0x20000
OBFUSCATED = b'\x16\x04\x0b'


class LayoutTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = folder.name

    def path(self, name):
        return os.path.join(self.folder, name)

    def write(self, *tags, version=8):
        write_swf(self.path('sample.swf'), version, STAGE, RATE, [*tags, swf.END])
        return self.path('sample.swf')

    def rows(self, *tags, symbol='UI_Sample', version=8, names=None):
        args = [self.write(*tags, version=version), symbol, '--json']
        if names:
            with open(self.path('table.tsv'), 'w', encoding='utf-8') as handle:
                handle.write(names)
            args += ['--names', self.path('table.tsv')]
        return json.loads(run(layout, *args))

    def window(self, *places, version=8, names=None, others=()):
        """The rows of a sprite 90 named UI_Sample, with a 100 x 50 px shape as symbol 1."""
        return self.rows(swf.simple_shape(1, 100, 50), *others, swf.sprite(90, *places, swf.SHOW_FRAME),
                         swf.exports({90: 'UI_Sample'}), version=version, names=names)

    def test_places_size_and_name(self):
        row, = self.window(swf.place(7, 1, swf.matrix(30, -20), name='_btnClose'))
        self.assertEqual({'depth': 7, 'character': 1, 'symbol': '', 'kind': 'shape', 'name': '_btnClose', 'x': 30, 'y': -20,
                          'left': 30, 'top': -20, 'w': 100, 'h': 50}, row)

    def test_scale_and_rotation(self):
        scaled, turned = self.window(swf.place(1, 1, swf.matrix(10, 10, scale=(2, 0.5))),
                                     swf.place(2, 1, swf.matrix(60, 0, scale=(0, 0), rotate=(1, -1))))
        self.assertEqual((10, 10, 200, 25), tuple(scaled[key] for key in ('left', 'top', 'w', 'h')))
        self.assertNotIn('skew', scaled)
        self.assertEqual((10, 0, 50, 100), tuple(turned[key] for key in ('left', 'top', 'w', 'h')))
        self.assertEqual([1, -1], turned['skew'])

    def test_only_the_first_frame_counts(self):
        rows = self.window(swf.place(3, 1), swf.place(1, 1), swf.place(2, 1), swf.place(4, 1),
                           (28, struct.pack('<H', 3)), (5, struct.pack('<HH', 1, 4)), swf.SHOW_FRAME, swf.place(9, 1))
        self.assertEqual([1, 2], [row['depth'] for row in rows])

    def test_old_placement_without_flags(self):
        row, = self.window((4, struct.pack('<HH', 1, 12) + swf.matrix(5, 6)))
        self.assertEqual((12, 1, 5, 6), tuple(row[key] for key in ('depth', 'character', 'x', 'y')))

    def test_mask_color_and_ratio(self):
        row, = self.window(swf.place(1, 1, color=swf.cxform(mult=(256, 256, 256, 128)), ratio=3, name='mask', clip_depth=8))
        self.assertEqual((8, True, 'mask'), (row['mask_until'], row['cxform'], row['name']))

    def test_placement_3(self):
        events = swf.clip_events((CONSTRUCT, swf.push('label', 'Ok') + b'\x1d\0'))
        blended, filtered, classed = self.window(
            swf.place(1, 1, name='a', events=events, code=swf.PLACE3, extra_flags=0x06, before_events=b'\x02\x01'),
            swf.place(2, 1, name='b', events=events, code=swf.PLACE3, extra_flags=0x01),
            swf.place(3, 1, name='c', code=swf.PLACE3, extra_flags=0x08, after_depth=b'some.Class\0'))
        self.assertEqual({'label': 'Ok'}, blended['params'])
        self.assertEqual('b', filtered['name'])
        self.assertNotIn('params', filtered)
        self.assertEqual(('c', 1), (classed['name'], classed['character']))

    def test_moved_place_has_no_symbol(self):
        row, = self.window(swf.place(1, at=swf.matrix(1, 1), move=True))
        self.assertEqual((None, ''), (row['character'], row['kind']))
        self.assertNotIn('w', row)

    def test_kinds_and_sizes(self):
        bounds = swf.rect(0, 20, 0, 10)
        button = struct.pack('<HBH', 12, 0, 0) + b'\x01' + struct.pack('<HH', 1, 1) + swf.matrix(10, 0) + swf.cxform() \
            + b'\x01' + struct.pack('<HH', 1, 2) + swf.matrix(0, 5) + swf.cxform() \
            + b'\x08' + struct.pack('<HH', 1, 1) + swf.matrix(500, 0) + swf.cxform() + b'\0'
        nested = swf.sprite(14, swf.place(1, 1), swf.place(2, 1, swf.matrix(50, 0)), swf.place(3, move=True),
                            swf.place(4, 13), (12, b'\0'), swf.SHOW_FRAME, frames=2)
        others = [(11, struct.pack('<H', 10) + bounds), swf.edit_text(11), (34, button), (36, struct.pack('<H', 13)),
                  nested, (46, struct.pack('<H', 15) + bounds), swf.sprite(16, (59, b'\0\0\0'), swf.SHOW_FRAME)]
        rows = self.window(*(swf.place(depth, depth) for depth in range(10, 18)), others=others)
        self.assertEqual(['text', 'edittext', 'button', 'bitmap', 'sprite', 'morph', 'sprite', '?'],
                         [row['kind'] for row in rows])
        self.assertEqual([(20, 10), (40, 10), (110, 55), None, (150, 50), (20, 10), None, None],
                         [(row['w'], row['h']) if 'w' in row else None for row in rows])
        self.assertEqual((2, True), (rows[4]['frames'], rows[4]['scripts']))

    def test_symbol_that_is_not_a_sprite_has_no_place(self):
        self.assertEqual([], self.rows(swf.simple_shape(1, 10, 10), symbol='1'))
        text = run(layout, self.write(swf.simple_shape(1, 10, 10)), '1')
        self.assertEqual('? (1), 1 frame(s)\n', text)

    def test_unknown_symbol_is_refused(self):
        path = self.write(swf.simple_shape(1, 10, 10), swf.exports({7: 'UI_Gone'}))
        for symbol in ('UI_Other', 'UI_Gone', '12'):
            with self.assertRaisesRegex(SystemExit, symbol + ': symbol not found in sample.swf'):
                run(layout, path, symbol)

    def test_uncompressed_file(self):
        shape = swf.simple_shape(1, 10, 10)
        window = swf.sprite(2, swf.place(1, 1), swf.SHOW_FRAME)
        body = STAGE + RATE + struct.pack('<H', 1) + swf.tag(*shape) + swf.tag(*window) + swf.tag(0, b'')
        with open(self.path('plain.swf'), 'wb') as handle:
            handle.write(b'FWS\x08' + struct.pack('<I', len(body) + 8) + body)
        self.assertEqual(10, json.loads(run(layout, self.path('plain.swf'), '2', '--json'))[0]['w'])

    def test_retro_names(self):
        events = swf.clip_events((CONSTRUCT, swf.push(b'\x01', OBFUSCATED) + b'\x1d\0'))
        known, unknown = self.window(swf.place(1, 1, name=OBFUSCATED, events=events), swf.place(2, 1, name=b'\x16\x04'),
                                     names='16040b\t5\t_lblPrice\tvote\n01\t9570\tstyleName\tvote\nshort line\n')
        self.assertEqual(('_lblPrice', '16040b'), (known['name'], known['obfuscated']))
        self.assertEqual({'styleName': '_lblPrice'}, known['params'])
        self.assertEqual(('u_1604', '1604'), (unknown['name'], unknown['obfuscated']))

    def test_events(self):
        row, = self.window(swf.place(1, 1, events=swf.clip_events(
            (LOAD, b'\0'), (KEY_PRESS, b'\x0d\0'), (CONSTRUCT, b'\x07\0'), (0x80000, b'\0'), (0x6, b'\0'))))
        self.assertEqual(['load', 'keyPress', 'construct', '0x80000', 'enterFrame+unload'], row['events'])
        self.assertNotIn('params', row)

    def test_events_before_flash_6(self):
        row, = self.window(swf.place(1, 1, events=swf.clip_events((LOAD, b'\0'), (0x2, b'\0'), wide=False)), version=5)
        self.assertEqual(['load', 'enterFrame'], row['events'])

    def test_printed_window(self):
        events = swf.clip_events((LOAD, b'\0'), (CONSTRUCT, swf.push('enabled', True) + b'\x1d' + swf.push('title', 'Prêt')
                                                 + b'\x1d\0'))
        path = self.write(swf.simple_shape(1, 100, 50), swf.sprite(2, (12, b'\0'), swf.SHOW_FRAME, frames=3),
                          swf.sprite(90, swf.place(1, 1, swf.matrix(30, 20), name=OBFUSCATED, clip_depth=4, events=events),
                                     swf.place(2, 2), swf.SHOW_FRAME), swf.exports({90: 'UI_Sample', 1: 'Panel'}))
        self.assertEqual([
            'UI_Sample (90), 1 frame(s)',
            '   1     1 Panel                      u_16040b                    30.0    20.0   100.0 x 50.0   '
            'obf=16040b mask<=4 events=load title="Prêt"',
            '   2     2 sprite                                                  0.0     0.0                  3 frames scripts',
        ], run(layout, path, 'UI_Sample').splitlines())


class ActionsTest(unittest.TestCase):
    """The small part of the ActionScript bytecode that the component parameters use."""

    def read(self, code):
        return layout.parse_actions(code, {})

    def value(self, *code):
        """The value that a computation gives to `x`."""
        assigns, plain = self.read(swf.push('x') + b''.join(code) + b'\x1d\0')
        self.assertTrue(plain)
        (name, value), = assigns
        self.assertEqual('x', name)
        return value

    def test_constants(self):
        for value in ('text', 12, -3, True, False, 1.5, None):
            self.assertEqual(value, self.value(swf.push(value)))
        self.assertEqual(4, self.value(swf.push(4.0)))
        self.assertEqual(0.5, self.value(b'\x96\x05\0\x01' + struct.pack('<f', 0.5)))
        self.assertEqual('undefined', self.value(b'\x96\x01\0\x03'))
        self.assertEqual('register2', self.value(b'\x96\x02\0\x04\x02'))

    def test_constant_pool(self):
        pool = struct.pack('<H', 2) + b'styleName\0Red\0'
        code = b'\x88' + struct.pack('<H', len(pool)) + pool + b'\x96\x05\0\x08\0\x09\x01\0' + b'\x1d\0'
        self.assertEqual(([('styleName', 'Red')], True), self.read(code))

    def test_operations(self):
        for operation, left, right, result in (
                (0x0a, 5, 3, 8), (0x47, 5, 3, 8), (0x0b, 5, 3, 2), (0x0c, 5, 3, 15), (0x0d, 6, 3, 2), (0x0d, 6, 0, 0),
                (0x0e, 3, 3, True), (0x49, 3, 4, False), (0x0f, 3, 4, True), (0x48, 4, 3, False), (0x67, 4, 3, True),
                (0x60, 6, 3, 2), (0x61, 6, 3, 7), (0x62, 6, 3, 5), (0x60, -1, -2, -2), (0x0a, '5', 'no', 5),
                (0x10, 1, 0, False), (0x11, 1, 0, True), (0x11, '', 'a', True), (0x10, None, 1, False)):
            with self.subTest(operation=hex(operation), left=left, right=right):
                self.assertEqual(result, self.value(swf.push(left, right), bytes([operation])))

    def test_single_value_operations(self):
        self.assertIs(True, self.value(swf.push(0), b'\x12'))
        self.assertEqual(65, self.value(swf.push('A'), b'\x32'))
        self.assertEqual(0, self.value(swf.push(''), b'\x32'))
        self.assertEqual(8, self.value(swf.push(7), b'\x50'))
        self.assertEqual(6, self.value(swf.push(7), b'\x51'))
        self.assertEqual(9, self.value(swf.push(9), b'\x4c\x17'))
        self.assertGreater(self.value(b'\x34'), 0)

    def test_garbage_that_the_retro_jumps_over(self):
        garbage = b'\xff\xff\xff'
        jump = b'\x99' + struct.pack('<Hh', 2, len(garbage))
        self.assertEqual(3, self.value(jump, garbage, swf.push(3)))
        branch = b'\x9d' + struct.pack('<Hh', 2, len(garbage))
        self.assertEqual(3, self.value(swf.push(1), branch, garbage, swf.push(3)))
        self.assertEqual(3, self.value(swf.push(False), branch, swf.push(3)))

    def test_scripts_that_are_not_plain(self):
        self.assertEqual(([], False), self.read(b'\x07\0'))                        # another action
        self.assertEqual(([], False), self.read(b'\x1d\0'))                        # nothing to assign
        self.assertEqual(([], False), self.read(b'\x96\x01\0\x0a\0'))              # unknown constant
        self.assertEqual(([], False), self.read(swf.push(1) + b'\0'))              # a value is left
        self.assertEqual(([], True), self.read(b'\x99' + struct.pack('<Hh', 2, -5)))   # endless loop


if __name__ == '__main__':
    unittest.main()
