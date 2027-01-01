"""tools/color-accessory-frames.py on made-up accessories, then on those of the client."""
import glob
import os
import struct
import sys
import tempfile
import unittest

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
from retro_swf_tags import parse_tags, read_swf, write_swf
from swf_builder import END, SHOW_FRAME, cxform, exports, matrix, place, push, sprite
from tool_runner import TOOLS, load, run

colors = load('color-accessory-frames')
ACCESSORIES = os.path.join(os.path.dirname(TOOLS), 'client', 'clips', 'sprites', 'accessories')
LABEL, ACTION = 43, 12


def ask(part, method, pool=False):
    """GAC.<method>(<part>), with texts in the script or in its constant pool."""
    if not pool:
        return push(part) + b'\x1c' + push(1, 'GAC') + b'\x1c' + push(method) + b'\x52\x17'
    texts = b'\0'.join(text.encode() for text in (part, 'GAC', method)) + b'\0'
    data = struct.pack('<H', 3) + texts
    return (b'\x88' + struct.pack('<H', len(data)) + data + b'\x96\x02\0\x08\0\x1c' + push(1)
            + b'\x96\x02\0\x08\1\x1c\x96\x02\0\x08\2\x52\x17')


def script(*requests):
    return ACTION, b''.join(requests) + b'\0'


class ColorAccessoryFramesTest(unittest.TestCase):
    def colored(self, *tags):
        """Requests of each frame once completed, and how many frames were."""
        result, completed = colors.complete([list(tag) for tag in tags])
        frames, asked = [], {}
        for code, data in result:
            if code == ACTION:
                asked |= colors.requests(data)
            elif code == SHOW_FRAME[0]:
                frames.append(asked)
                asked = {}
        return frames, completed

    def test_a_forgotten_side_asks_for_the_same_colors(self):
        both = {'body': 'applyBodyColor', 'trim': 'applyBottomColor'}
        frames, completed = self.colored(
            place(1, 10, name='body'), place(2, 11, name='trim'),
            script(ask('body', 'applyBodyColor', pool=True), ask('trim', 'applyBottomColor')), SHOW_FRAME,
            place(1, 12, at=matrix(3, 4, scale=(1, 2), rotate=(1, 1)), name='body'),
            place(2, 13, color=cxform(mult=(1, 1, 1, 1)), ratio=5, name='trim'), SHOW_FRAME)
        self.assertEqual(([both, both], 1), (frames, completed))

    def test_only_the_missing_part_is_added(self):
        frames, completed = self.colored(
            place(1, 10, name='body'), place(2, 11, name='trim'),
            script(ask('body', 'applyBodyColor'), ask('trim', 'applyHeadColor')), SHOW_FRAME,
            place(1, 12, name='body'), place(2, 13, name='trim'), script(ask('body', 'applyBodyColor')), SHOW_FRAME)
        self.assertEqual({'body': 'applyBodyColor', 'trim': 'applyHeadColor'}, frames[1])
        self.assertEqual(1, completed)

    def test_the_rest_does_not_change(self):
        tags = [place(1, 10, name='body'), script(ask('body', 'applyBodyColor')), SHOW_FRAME,
                SHOW_FRAME, place(1, 12), SHOW_FRAME, place(1, 12, name='other'), SHOW_FRAME]
        self.assertEqual(([list(tag) for tag in tags], 0), colors.complete([list(tag) for tag in tags]))

    def test_an_ordinary_item_does_not_change(self):
        tags = [place(1, 10, name='body'), script(push('body') + b'\x1c' + push(1, 2, 'GAC') + b'\x1c'
                                                  + push('applyColor') + b'\x52\x17'), SHOW_FRAME,
                place(1, 12, name='body'), SHOW_FRAME]
        self.assertEqual(0, colors.complete([list(tag) for tag in tags])[1])

    def test_a_misspelled_part_is_known(self):
        frames, _ = self.colored(place(1, 10, name='motif'), script(ask('motif', 'applyBottomColor')), SHOW_FRAME,
                                 place(1, 12, name='mptif'), SHOW_FRAME)
        self.assertEqual({'mptif': 'applyBottomColor'}, frames[1])

    def test_an_unknown_value_is_refused(self):
        with self.assertRaises(ValueError):
            colors.requests(push(True) + b'\0')

    def test_a_file_is_completed_once(self):
        tags = [place(1, 10, name='body'), script(ask('body', 'applyBodyColor')), SHOW_FRAME,
                place(1, 12, name='body'), SHOW_FRAME]
        with tempfile.TemporaryDirectory() as folder:
            path = os.path.join(folder, 'a8.swf')
            write_swf(path, 7, b'\0', b'\0\x28', [sprite(20, *tags, frames=2), sprite(21, *tags, frames=2),
                                                   exports({20: '17_277', 21: 'cape'}), SHOW_FRAME, END])
            self.assertEqual('a8.swf: 17_277, 1 images\n', run(colors, path))
            self.assertEqual('', run(colors, path))
            sizes = [len(parse_tags(data[4:])) for code, data in read_swf(path)['tags'] if code == 39]
        self.assertEqual([7, 6], sizes)

    def test_no_side_is_forgotten_in_the_client(self):
        found = 0
        for path in glob.glob(os.path.join(ACCESSORIES, 'a*.swf')):
            tags = read_swf(path)['tags']
            names = colors.accessories(tags)
            for code, data in tags:
                name = names.get(struct.unpack_from('<H', data)[0]) if code == 39 else None
                if name:
                    found += 1
                    self.assertEqual(0, colors.complete(parse_tags(data[4:]))[1], name)
        self.assertGreater(found, 1000)


if __name__ == '__main__':
    unittest.main()
