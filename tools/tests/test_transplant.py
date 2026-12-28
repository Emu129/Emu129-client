"""tools/transplant-retro-ui.py on a made-up Retro client and a made-up core.swf."""
import json
import os
import struct
import sys
import tempfile
import unittest

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
import swf_builder as swf
from retro_swf_tags import read_swf, write_swf
from tool_runner import load, run

layout = load('read-window-layout')
transplant = load('transplant-retro-ui')
STAGE, RATE = swf.rect(0, 742, 0, 556), b'\0\x18'
EVENTS = swf.clip_events((0x40000, b'\xff'))     # a coded script of the Retro, never copied
CORE_BUTTON, CORE_LOADER, CORE_OTHER_FONT, CORE_FONT, CORE_MAX = 5, 6, 10, 11, 12
BITMAP, SHAPE, FONT, TEXT, BUTTON, LOADER, SCRIPTED, WINDOW = 1, 2, 3, 4, 20, 21, 30, 40


def bitmap_shape(character, bitmap, code=2):
    """A shape filled with a color, then with a bitmap."""
    alpha = b'\xff' if code in (32, 83) else b''
    data = struct.pack('<H', character) + swf.rect(0, 30, 0, 20)
    if code == 83:
        data += swf.rect(0, 30, 0, 20) + b'\0'
    return code, data + b'\x02' + b'\0\1\2\3' + alpha + b'\x41' + struct.pack('<H', bitmap) + swf.matrix(0, 0) + b'\0' + b'\0\0'


class TransplantTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = folder.name

    def path(self, name):
        return os.path.join(self.folder, name)

    def transplant(self, *window, spec=None, more=(), entry=None):
        """Copies a sprite made of the given tags. Returns what was printed and the packet, read again."""
        write_swf(self.path('core.swf'), 9, STAGE, RATE, [
            swf.sprite(CORE_BUTTON, swf.SHOW_FRAME), swf.sprite(CORE_LOADER, swf.SHOW_FRAME),
            swf.font(CORE_OTHER_FONT, 'Verdana'), swf.font(CORE_FONT, 'Verdana', 8), swf.simple_shape(CORE_MAX, 1, 1),
            swf.exports({CORE_BUTTON: 'Button', CORE_LOADER: 'Loader', CORE_OTHER_FONT: 'VerdanaPlain',
                         CORE_FONT: 'VerdanaBold', 12: 'UI_Known'}), swf.END])
        write_swf(self.path('retro.swf'), 10, STAGE, RATE, [
            (36, struct.pack('<H', BITMAP) + b'pixels'), bitmap_shape(SHAPE, BITMAP), swf.font(FONT, 'Verdana'),
            swf.edit_text(TEXT, FONT), swf.sprite(BUTTON, swf.SHOW_FRAME), swf.sprite(LOADER, swf.SHOW_FRAME),
            swf.sprite(SCRIPTED, (12, b'\0'), swf.place(1, SHAPE), swf.SHOW_FRAME), *more,
            swf.sprite(WINDOW, *window, swf.SHOW_FRAME, frames=2),
            swf.exports({BUTTON: 'Button', LOADER: 'GAPILoader', FONT: 'verdanaBOLD', SHAPE: 'Unknown'}), swf.END])
        spec = {'symbols': {'UI_New': {'source': WINDOW, **(entry or {})}}, **(spec or {})}
        with open(self.path('spec.json'), 'w', encoding='utf-8') as handle:
            json.dump(spec, handle)
        printed = run(transplant, *(self.path(name) for name in ('retro.swf', 'core.swf', 'spec.json', 'packet.swf')))
        self.packet = layout.Movie(self.path('packet.swf'), {})
        return printed

    def places(self, name='UI_New'):
        return {place['depth']: place for place in self.packet.places(self.packet.by_name[name])}

    def test_symbol_and_what_it_uses_are_copied_once(self):
        printed = self.transplant(swf.place(1, SHAPE, swf.matrix(3, 4), name='_mcFirst'), swf.place(2, SHAPE))
        self.assertEqual('13 UI_New\n3 tags, ids 13-15\n', printed)
        first, second = self.places().values()
        self.assertEqual(('_mcFirst', 14, 14), (first['name'], first['character'], second['character']))
        self.assertEqual((60, 80), first['matrix'][4:])
        self.assertEqual(2, self.packet.frame_count(13))
        shape = self.packet.definitions[14][1]
        position, = transplant.shape_bitmap_refs(2, shape)
        self.assertEqual(15, struct.unpack_from('<H', shape, position)[0])
        self.assertEqual((36, struct.pack('<H', 15) + b'pixels'), self.packet.definitions[15])

    def test_packet_is_ready_for_core(self):
        self.transplant(swf.place(1, SHAPE))
        packet, core = read_swf(self.path('packet.swf')), read_swf(self.path('core.swf'))
        self.assertEqual([core[key] for key in ('version', 'rect', 'rate')], [packet[key] for key in ('version', 'rect', 'rate')])
        self.assertEqual([36, 2, 39, 56, 1, 0], [code for code, _ in packet['tags']])

    def test_components_of_core_are_used_with_readable_parameters(self):
        self.transplant(
            swf.place(1, BUTTON, color=swf.cxform(), ratio=2, clip_depth=3, name=b'\x16\x01', events=EVENTS),
            swf.place(2, LOADER, name='_ldrIcon', events=EVENTS),
            spec={'components': {'GAPILoader': 'Loader'}},
            entry={'places': {'1': {'name': '_btnClose', 'params': {'label': 'Fermé', 'toggle': True, 'size': -2,
                                                                    'columns': [1, 'two']}},
                              '2': {'params': {}}}})
        button, loader = self.places().values()
        self.assertEqual((CORE_BUTTON, '_btnClose', 2, 3), tuple(button[k] for k in ('character', 'name', 'ratio', 'clip_depth')))
        self.assertTrue(button['cxform'])
        self.assertEqual((CORE_LOADER, '_ldrIcon'), (loader['character'], loader['name']))
        self.assertEqual({'construct': ([], True)}, loader['events'])
        data = self.packet.definitions[self.packet.by_name['UI_New']][1]
        self.assertIn('label\0\0Fermé\0\x1d'.encode(), data)
        self.assertIn(b'toggle\0\x05\x01\x1d', data)
        self.assertIn(b'size\0\x07\xfe\xff\xff\xff\x1d', data)
        # initArray : les éléments à l'envers, puis leur nombre
        self.assertIn(b'columns\0\0two\0\x07\1\0\0\0\x07\2\0\0\0\x42\x1d', data)
        self.assertNotIn(b'\xff\0', data.replace(b'\xfe\xff\xff\xff', b''))

    def test_parameters_are_required(self):
        with self.assertRaisesRegex(SystemExit, 'UI_New: parameters missing for depth 4'):
            self.transplant(swf.place(4, BUTTON, events=EVENTS), entry={'places': {'4': {'name': 'a'}}})

    def test_unsupported_parameter(self):
        with self.assertRaisesRegex(ValueError, 'unsupported parameter value 1.5'):
            self.transplant(swf.place(4, BUTTON, events=EVENTS), entry={'places': {'4': {'params': {'size': 1.5}}}})

    def test_omitted_places(self):
        self.transplant(swf.place(1, SHAPE), swf.place(2, BUTTON, events=EVENTS), swf.place(3, SHAPE, code=swf.PLACE3),
                        (28, struct.pack('<H', 1)), entry={'omit': [2, 3]})
        self.assertEqual({}, self.places())
        self.assertEqual(3, len(self.packet.definitions))

    def test_moved_place(self):
        self.transplant(swf.place(1, SHAPE), swf.place(2, SHAPE), swf.place(2, at=swf.matrix(9, 0), move=True))
        self.assertNotIn('character', self.places()[2])
        self.assertTrue(self.places()[2]['move'])

    def test_placement_3_loses_its_filters(self):
        self.transplant(swf.place(1, SHAPE, swf.matrix(1, 2), name='_mc', code=swf.PLACE3, extra_flags=0x01))
        self.assertNotIn('filters', self.places()[1])
        self.assertEqual('_mc', self.places()[1]['name'])
        with self.assertRaisesRegex(ValueError, 'class name or an image'):
            self.transplant(swf.place(1, SHAPE, code=swf.PLACE3, extra_flags=0x08, after_depth=b'a.B\0'))
        with self.assertRaisesRegex(ValueError, 'PlaceObject1 not supported'):
            self.transplant((4, struct.pack('<HH', SHAPE, 1) + swf.matrix()))

    def test_text_takes_the_font_of_core(self):
        self.transplant(swf.place(1, TEXT), swf.place(2, 50), more=[swf.edit_text(50)])
        fonts = []
        for character in (14, 15):
            data = self.packet.definitions[character][1]
            position = transplant.edit_text_font(data)
            fonts.append(position and struct.unpack_from('<H', data, position)[0])
        self.assertEqual([CORE_FONT, None], fonts)
        with self.assertRaisesRegex(SystemExit, 'font Arial is not in core.swf'):
            self.transplant(swf.place(1, 51), more=[swf.font(50, 'Arial'), swf.edit_text(51, 50)])

    def test_font_of_the_same_size_when_the_name_differs(self):
        self.transplant(swf.place(1, 51), more=[swf.font(50, 'Verdana', 8), swf.edit_text(51, 50)])
        data = self.packet.definitions[14][1]
        self.assertEqual(CORE_FONT, struct.unpack_from('<H', data, transplant.edit_text_font(data))[0])

    def test_scripts_are_refused_unless_left_out(self):
        with self.assertRaisesRegex(SystemExit, r'sprite 30: tag 12 not supported \(scripts are not copied\)'):
            self.transplant(swf.place(1, SCRIPTED))
        self.transplant(swf.place(1, SCRIPTED), spec={'scriptless': [SCRIPTED]})
        self.assertFalse(self.packet.has_scripts(self.places()[1]['character']))

    def test_symbols_that_cannot_be_copied(self):
        with self.assertRaisesRegex(SystemExit, 'symbol 50: tag 11 not supported'):
            self.transplant(swf.place(1, 50), more=[(11, struct.pack('<H', 50) + swf.rect(0, 1, 0, 1))])
        with self.assertRaisesRegex(SystemExit, 'UI_Known already exists in .*core.swf'):
            self.transplant(spec={'symbols': {'UI_Known': {'source': WINDOW}}})

    def test_two_symbols_that_use_each_other(self):
        self.transplant(swf.place(1, SHAPE), swf.place(2, BUTTON), spec={'symbols': {
            'UI_New': {'source': WINDOW}, 'ButtonNew': {'source': BUTTON}}})
        self.assertEqual(self.packet.by_name['ButtonNew'], self.places()[2]['character'])


class ShapeTest(unittest.TestCase):
    """The bitmaps of a shape are found wherever its styles are."""

    def check(self, code, styles, edges, bitmaps):
        data = struct.pack('<H', 1) + swf.rect(0, 10, 0, 10)
        if code == 83:
            data += swf.rect(0, 10, 0, 10) + b'\0'
        data += styles + edges
        self.assertEqual(bitmaps, [struct.unpack_from('<H', data, at)[0] for at in transplant.shape_bitmap_refs(code, data)])

    @staticmethod
    def bitmap(number, kind=0x40):
        return bytes([kind]) + struct.pack('<H', number) + swf.matrix(1, 2, scale=(2, 2))

    def test_every_fill(self):
        for code in (2, 22, 32, 83):
            color = b'\1\2\3\4' if code in (32, 83) else b'\1\2\3'
            stops = b'\x02' + b'\0' + color + b'\xff' + color
            line = b'\x14\0' + color
            if code == 83:      # plain, with a miter limit, filled with a bitmap
                line = b'\x14\0\0\0' + color + b'\x14\0\x20\0' + b'\3\0' + color + b'\x14\0\x08\0' + self.bitmap(9)
            styles = b'\x06' + b'\0' + color + b'\x10' + swf.matrix(1, 1) + stops + b'\x12' + swf.matrix() + stops \
                + b'\x13' + swf.matrix() + stops + b'\0\1' + self.bitmap(7) + self.bitmap(8, 0x43) \
                + (b'\x03' if code == 83 else b'\x01') + line
            with self.subTest(code=code):
                self.check(code, styles, b'\0\0', [7, 8, 9] if code == 83 else [7, 8])

    def test_long_lists(self):
        fills = b'\xff' + struct.pack('<H', 300) + b'\0\1\2\3' * 299 + self.bitmap(7)
        lines = b'\xff' + struct.pack('<H', 256) + b'\x14\0\1\2\3' * 256
        self.check(22, fills + lines, b'\0\0', [7])

    def test_styles_that_change_along_the_edges(self):
        bits = swf.BitWriter().u(2, 4).u(1, 4)
        bits.u(0, 1).u(0b01111, 5).u(6, 5).s(-20, 6).s(20, 6).u(1, 2).u(2, 2).u(1, 1)      # move, fills and line
        bits.u(1, 1).u(1, 1).u(4, 4).u(1, 1).s(-9, 6).s(9, 6)                              # any straight line
        bits.u(1, 1).u(1, 1).u(4, 4).u(0, 1).u(1, 1).s(12, 6)                              # vertical line
        bits.u(1, 1).u(0, 1).u(1, 4).s(1, 3).s(2, 3).s(-1, 3).s(-2, 3)                     # curve
        bits.u(0, 1).u(0b10000, 5)                                                         # new styles
        after = swf.BitWriter().u(1, 4).u(0, 4).u(0, 1).u(0b00010, 5).u(1, 1).u(0, 6)
        self.check(2, b'\x01' + self.bitmap(7) + b'\x01\x14\0\1\2\3',
                   bits.bytes() + b'\x01' + self.bitmap(8, 0x42) + b'\0' + after.bytes(), [7, 8])

    def test_unknown_fill(self):
        with self.assertRaisesRegex(ValueError, 'unknown fill style 0x55'):
            self.check(2, b'\x01\x55', b'', [])


class SwfTagsTest(unittest.TestCase):
    def test_written_file_is_read_back(self):
        tags = [[9, b'\1\2\3'], [2, b'ab'], [77, bytes(300)], [0, b'']]
        with tempfile.TemporaryDirectory() as folder:
            path = os.path.join(folder, 'a.swf')
            write_swf(path, 7, STAGE, RATE, tags, frames=3)
            self.assertEqual({'version': 7, 'rect': STAGE, 'rate': RATE, 'tags': tags}, read_swf(path))
            with open(path, 'wb') as handle:
                handle.write(b'ZWS\x08')
            with self.assertRaisesRegex(ValueError, 'unsupported'):
                read_swf(path)


if __name__ == '__main__':
    unittest.main()
