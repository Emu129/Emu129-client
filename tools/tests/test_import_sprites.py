"""tools/import-retro-sprites.py on a made-up sprite of the Retro."""
import os
import struct
import sys
import tempfile
import unittest

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
from retro_swf_tags import parse_tags, read_swf, tag_bytes, write_swf
from tool_runner import load

sprites = load('import-retro-sprites')
SHOW, PLACE, REMOVE, ACTION, LABEL, SPRITE, END = 1, 26, 28, 12, 43, 39, 0


def timeline(*tags):
    frames = sum(code == SHOW for code, _ in tags)
    return SPRITE, struct.pack('<HH', 7, frames) + b''.join(tag_bytes(*tag) for tag in (*tags, (END, b'')))


class ImportSpritesTest(unittest.TestCase):
    def imported(self, *tags):
        with tempfile.TemporaryDirectory() as folder:
            for name in ('retro/sprites', 'clips/sprites', 'clips/classic/sprites'):
                os.makedirs(os.path.join(folder, name))
            source = os.path.join(folder, 'retro', 'sprites', '1718.swf')
            write_swf(source, 7, b'\0', b'\0\x28', [timeline(*tags), (SHOW, b''), (END, b'')])
            sprites.main(os.path.join(folder, 'retro'), ['1718'], os.path.join(folder, 'clips'))
            with open(source, 'rb') as theirs, open(os.path.join(folder, 'clips/sprites/1718.swf'), 'rb') as ours:
                self.assertEqual(theirs.read(), ours.read())
            data = read_swf(os.path.join(folder, 'clips/classic/sprites/1718.swf'))['tags'][0][1]
        return struct.unpack_from('<H', data, 2)[0], [tuple(tag) for tag in parse_tags(data[4:])]

    def test_three_frames_become_one_that_keeps_all_they_did(self):
        frames, tags = self.imported((PLACE, b'a'), (SHOW, b''), (PLACE, b'b'), (SHOW, b''), (SHOW, b''),
                                     (PLACE, b'c'), (SHOW, b''), (SHOW, b''), (ACTION, b'\x07\0'), (SHOW, b''))
        self.assertEqual(2, frames)
        self.assertEqual([(PLACE, b'a'), (PLACE, b'b'), (SHOW, b''), (PLACE, b'c'), (ACTION, b'\x07\0'), (SHOW, b''),
                          (END, b'')], tags)

    def test_a_named_frame_starts_its_own_group(self):
        frames, tags = self.imported((SHOW, b''), (LABEL, b'cycle\0'), (SHOW, b''), (SHOW, b''), (SHOW, b''))
        self.assertEqual(2, frames)
        self.assertEqual([(SHOW, b''), (LABEL, b'cycle\0'), (SHOW, b''), (END, b'')], tags)

    def test_a_frame_that_stops_ends_its_group(self):
        frames, tags = self.imported((PLACE, b'a'), (ACTION, b'\x96\x02\0\x07\x07\x07\0'), (SHOW, b''),
                                     (REMOVE, b'a'), (SHOW, b''), (SHOW, b''))
        self.assertEqual(2, frames)
        self.assertEqual([(PLACE, b'a'), (ACTION, b'\x96\x02\0\x07\x07\x07\0'), (SHOW, b''), (REMOVE, b'a'), (SHOW, b''),
                          (END, b'')], tags)

    def test_a_script_without_a_stop_does_not_end_its_group(self):
        pushes_seven = b'\x96\x02\0\x07\x07\0'
        frames, tags = self.imported((ACTION, pushes_seven), (SHOW, b''), (REMOVE, b'a'), (SHOW, b''), (SHOW, b''))
        self.assertEqual(1, frames)
        self.assertEqual([(ACTION, pushes_seven), (REMOVE, b'a'), (SHOW, b''), (END, b'')], tags)

    def test_a_single_image_stays(self):
        self.assertEqual((1, [(PLACE, b'a'), (SHOW, b''), (END, b'')]), self.imported((PLACE, b'a'), (SHOW, b'')))


if __name__ == '__main__':
    unittest.main()
