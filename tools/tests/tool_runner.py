"""Loads and runs a tool of tools/ in this process, so that its lines count in the coverage."""
import contextlib
import importlib.util
import io
import os
import sys
from unittest import mock

TOOLS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load(name):
    """A tool as a module: their file names hold dashes, which `import` refuses."""
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), os.path.join(TOOLS, name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def run(module, *args):
    """What the tool prints. It stops with SystemExit when it refuses its input."""
    output = io.StringIO()
    with mock.patch.object(sys, 'argv', [module.__file__, *map(str, args)]), contextlib.redirect_stdout(output):
        module.main()
    return output.getvalue()
