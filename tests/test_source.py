"""Source regressions; these do not substitute for GDScript engine checks."""
from pathlib import Path
import re
import unittest
ROOT = Path(__file__).resolve().parents[1]

class SourceTests(unittest.TestCase):
    def test_signboard_helper(self):
        scripts = list((ROOT / 'scripts').glob('*.gd'))
        combined = '\n'.join(p.read_text() for p in scripts)
        self.assertNotRegex(combined, r'\bfunc\s+sign\s*\(')
        self.assertNotRegex(combined, r'\bsign\s*\(')
        self.assertEqual(len(re.findall(r'\bfunc\s+add_signboard\s*\(', combined)), 1)
        self.assertEqual(len(re.findall(r'\badd_signboard\s*\(', combined)), 9)

    def test_preloads_and_scene_paths(self):
        for p in [*ROOT.rglob('*.gd'), *ROOT.rglob('*.tscn'), ROOT / 'project.godot']:
            for ref in re.findall(r'"res://([^"\n]+)"', p.read_text()):
                self.assertTrue((ROOT / ref).exists(), f'{p.name}: {ref}')

    def test_no_duplicate_functions(self):
        for p in (ROOT / 'scripts').glob('*.gd'):
            names = re.findall(r'^func\s+(\w+)\s*\(', p.read_text(), re.M)
            self.assertEqual(len(names), len(set(names)), p.name)
