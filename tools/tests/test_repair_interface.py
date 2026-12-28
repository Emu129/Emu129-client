"""tools/repair-interface.py on a made-up Retro client and a made-up core.swf."""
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

repair = load('repair-interface')
STAGE, RATE = swf.rect(0, 742, 0, 556), b'\0\x18'
RED = b'\0\xff\0\0'
IMAGE = b'\x41' + struct.pack('<H', 9) + swf.matrix()
ENDING = [[1, b''], [0, b'']]


def shape(character, width, height, fill=RED):
    return 2, struct.pack('<H', character) + swf.rect(0, width, 0, height) + b'\1' + fill + b'\0\0\0'


class RepairInterfaceTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = folder.name
        os.mkdir(self.path('modules'))

    def path(self, name):
        return os.path.join(self.folder, name)

    def repair(self, spec, loader, core=()):
        write_swf(self.path('core.swf'), 9, STAGE, RATE, [
            swf.simple_shape(5, 30, 20), swf.simple_shape(3, 10, 10), swf.sprite(6, swf.SHOW_FRAME),
            swf.sprite(7, swf.SHOW_FRAME), swf.exports({6: 'IconDown', 7: 'IconUp'}), swf.END])
        write_swf(self.path('loader.swf'), 10, STAGE, RATE, [*loader, swf.END])
        write_swf(self.path('modules/core.swf'), 10, STAGE, RATE, [*core, swf.END])
        with open(self.path('repairs.json'), 'w', encoding='utf-8') as file:
            json.dump(spec, file)
        printed = run(repair, self.folder, self.path('core.swf'), self.path('repairs.json'), self.path('pack.swf'))
        return printed, read_swf(self.path('pack.swf'))

    def assert_refused(self, message, spec, *loader):
        with self.assertRaisesRegex(SystemExit, message):
            self.repair(spec, loader)

    def test_the_shapes_of_the_retro_take_our_numbers(self):
        book, map_icon = shape(70, 30, 20), shape(80, 10, 10)
        printed, pack = self.repair(
            {'shapes': {'loader.swf': {'5': 70}, 'modules/core.swf': {'3': 80}}}, [book], [map_icon])
        self.assertEqual('2 definitions\n', printed)
        self.assertEqual(9, pack['version'])
        self.assertEqual([[2, b'\5\0' + book[1][2:]], [2, b'\3\0' + map_icon[1][2:]], *ENDING], pack['tags'])

    def test_a_shape_that_does_not_fit_is_refused(self):
        spec = {'shapes': {'loader.swf': {'5': 70}}}
        self.assert_refused('loader.swf: shape 70 does not have the size of ours', spec, shape(70, 31, 20))
        self.assert_refused('loader.swf: shape 70 holds an image', spec, shape(70, 30, 20, IMAGE))

    def test_symbols_come_with_their_pieces_in_the_order_of_core(self):
        code, filtered = swf.place(1, 70, at=swf.matrix(4, 2), name='left_mc', code=swf.PLACE3, extra_flags=1)
        filtered += b'filters'
        moved = swf.place(1, at=swf.matrix(1, 1), move=True)
        removed = 28, b'\1\0'
        loader = [shape(70, 30, 20), swf.sprite(71, (code, filtered), swf.SHOW_FRAME, moved, swf.SHOW_FRAME, removed),
                  swf.sprite(72, swf.place(1, 70), swf.place(2, 71), swf.SHOW_FRAME)]
        _, pack = self.repair({'symbols': {'IconUp': 71, 'IconDown': 72}}, loader)
        first, second = repair.FIRST_NEW_NUMBER, repair.FIRST_NEW_NUMBER + 1
        placed = filtered[:4] + struct.pack('<H', first) + filtered[6:]
        blinking = ((code, placed), swf.SHOW_FRAME, moved, swf.SHOW_FRAME, removed)
        expected = [
            (2, struct.pack('<H', first) + loader[0][1][2:]), swf.sprite(second, *blinking),
            swf.sprite(6, swf.place(1, first), swf.place(2, second), swf.SHOW_FRAME), swf.sprite(7, *blinking)]
        self.assertEqual([*map(list, expected), *ENDING], pack['tags'])

    def test_the_images_of_a_symbol_are_pieces_too(self):
        image = 36, struct.pack('<H', 9) + b'pixels'
        none = b'\x41' + struct.pack('<H', 0xFFFF) + swf.matrix()
        loader = [image, shape(70, 30, 20, IMAGE), shape(71, 30, 20, none),
                  swf.sprite(72, swf.place(1, 70), swf.place(2, 71))]
        _, pack = self.repair({'symbols': {'IconUp': 72}}, loader)
        first = repair.FIRST_NEW_NUMBER
        numbers = {struct.unpack_from('<H', data)[0]: (code, data) for code, data in pack['tags'][:-2]}
        self.assertEqual({first, first + 1, first + 2, 7}, set(numbers))
        self.assertEqual((36, struct.pack('<H', first + 1) + b'pixels'), numbers[first + 1])
        self.assertIn(b'\x41' + struct.pack('<H', first + 1), numbers[first][1])
        self.assertIn(b'\x41\xff\xff', numbers[first + 2][1])
        self.assertEqual(first + 1, struct.unpack_from('<H', pack['tags'][0][1])[0])

    def test_an_image_takes_the_shared_jpeg_tables_with_it(self):
        start, end = b'\xff\xd8', b'\xff\xd9'
        image = 6, struct.pack('<H', 9) + start + b'pixels' + end
        loader = [image, shape(70, 30, 20, IMAGE), swf.sprite(71, swf.place(1, 70))]
        spec = {'symbols': {'IconUp': 71}}
        number = struct.pack('<H', repair.FIRST_NEW_NUMBER + 1)
        _, pack = self.repair(spec, [(8, start + b'tables' + end), *loader])
        self.assertEqual([21, number + start + b'tables' + b'pixels' + end], pack['tags'][0])
        _, pack = self.repair(spec, loader)
        self.assertEqual([21, number + start + b'pixels' + end], pack['tags'][0])

    def test_a_symbol_that_is_not_only_a_drawing_is_refused(self):
        spec = {'symbols': {'IconUp': 71}}
        self.assert_refused('sprite 71: tag 12 not supported', spec, swf.sprite(71, (12, b'\0')))
        self.assert_refused('sprite 71: it places a component', spec, shape(70, 1, 1),
                            swf.sprite(71, swf.place(1, 70, events=swf.clip_events((0x40000, b'\xff')))))
        self.assert_refused('symbol 73 is neither a shape, a sprite nor an image', spec, swf.sprite(71, swf.place(1, 73)))


if __name__ == '__main__':
    unittest.main()
