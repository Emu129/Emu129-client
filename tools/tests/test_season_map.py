"""tools/make-season-map.py: the committed maps are the ones it writes, and cells survive a round trip."""
import os
import sys
import tempfile
import shutil
import unittest

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
from tool_runner import TOOLS, load, run

maps = load('make-season-map')
SPECS = os.path.join(TOOLS, 'season-maps')
CLIENT = os.path.join(os.path.dirname(TOOLS), 'client/data/maps')


def read(path):
    with open(path, 'rb') as handle:
        return handle.read()


class SeasonMapTest(unittest.TestCase):
    def test_the_committed_maps_are_up_to_date(self):
        with tempfile.TemporaryDirectory() as folder:
            for name in os.listdir(CLIENT):
                if name.endswith('X.swf') and '"%s"' % name in ''.join(read(os.path.join(SPECS, spec)).decode()
                                                                       for spec in os.listdir(SPECS)):
                    shutil.copy(os.path.join(CLIENT, name), folder)
            rows = os.path.join(folder, 'rows.csv')
            written = run(maps, SPECS, folder, rows).split()
            for name in written:
                self.assertEqual(read(os.path.join(CLIENT, name)), read(os.path.join(folder, name)), name)
            self.assertEqual(len(written) + 2, len(read(rows).splitlines()))

    def test_a_cell_keeps_every_field(self):
        cell = {**maps.EMPTY, 'active': 1, 'movement': 4, 'level': 9, 'slope': 5, 'ground': 1234, 'groundRotation': 2,
                'object1': 6655, 'object1Rotation': 1, 'object1Flip': 1, 'object2': 9000, 'object2Flip': 1, 'interactive': 1}
        self.assertEqual(cell, maps.decode_cell(maps.encode_cell(cell)))

    def test_ranges_of_cells(self):
        self.assertEqual([10, 11, 12, 20], list(maps.numbers('10-12,20')))

    def test_an_unknown_field_is_refused(self):
        with self.assertRaises(SystemExit):
            maps.change(dict(maps.EMPTY), {'grund': 1})


if __name__ == '__main__':
    unittest.main()
