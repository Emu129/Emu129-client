"""tools/make-vip-symbols.py: the committed symbols are the ones it writes."""
import os
import sys
import tempfile
import unittest

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
from tool_runner import TOOLS, load, run

symbols = load('make-vip-symbols')
SOURCE = os.path.join(os.path.dirname(TOOLS), 'client/clips/maps/hints.swf')
COMMITTED = os.path.join(os.path.dirname(TOOLS), 'patches/symbols/modules/core.swf/vip-icons.swf')


def read(path):
    with open(path, 'rb') as handle:
        return handle.read()


class VipSymbolsTest(unittest.TestCase):
    def test_the_committed_symbols_are_up_to_date(self):
        with tempfile.TemporaryDirectory() as folder:
            output = os.path.join(folder, 'symbols.swf')
            run(symbols, SOURCE, output)
            self.assertEqual(read(COMMITTED), read(output))


if __name__ == '__main__':
    unittest.main()
