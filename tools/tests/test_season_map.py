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
                                                                       for spec in os.listdir(SPECS) if spec.endswith('.json')):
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

    def test_a_map_only_tells_what_differs_from_its_model(self):
        room = maps.read_spec(os.path.join(SPECS, 'rooms/tower-room.json'))
        hall = maps.read_spec(os.path.join(SPECS, 'tower-hall.json'))
        self.assertEqual(room['width'], hall['width'])
        self.assertEqual(room['cells']['225'], hall['cells']['225'])
        self.assertEqual({'object1': 1030}, {key: value for key, value in hall['cells']['404'].items() if key == 'object1'})

    def test_ranges_of_cells(self):
        self.assertEqual([10, 11, 12, 20], list(maps.numbers('10-12,20')))

    def test_an_unknown_field_is_refused(self):
        with self.assertRaises(SystemExit):
            maps.change(dict(maps.EMPTY), {'grund': 1})

    def test_an_interactive_object_on_an_obstacle_is_refused(self):
        def built(movement):
            return maps.build_cells({'width': 15, 'height': 17, 'cells': {'237': {'interactive': 1, 'movement': movement}}}, CLIENT)
        self.assertEqual(1, built(1)[237]['movement'])
        with self.assertRaises(SystemExit):
            built(0)


if __name__ == '__main__':
    unittest.main()
