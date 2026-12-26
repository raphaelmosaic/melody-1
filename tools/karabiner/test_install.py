"""Run on macOS with Karabiner installed. Uses an isolated temporary HOME."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

INSTALL = Path(__file__).with_name('Install-Melody.command').resolve()


class MelodyTest(unittest.TestCase):
    def test_install(self):
        with tempfile.TemporaryDirectory() as home:
            config = Path(home) / '.config/karabiner/karabiner.json'
            config.parent.mkdir(parents=True)
            ids = dict(vendor_id=7504, product_id=24926, is_keyboard=True)
            device = dict(identifiers=ids, disable_built_in_keyboard_if_exists=True)
            other = dict(device, identifiers=dict(ids, product_id=42))
            old = dict(description='Existing rule', manipulators=[])
            inactive = dict(name='Other', devices=[device])
            profile = dict(name='Test', selected=True, devices=[device, other],
                           complex_modifications=dict(rules=[old]))
            original = json.dumps(dict(profiles=[profile, inactive]))
            config.write_text(original)
            for _ in range(2):
                subprocess.run([INSTALL], env=dict(os.environ, HOME=home), check=True)
            backup, = config.parent.glob('*.before-melody-*')
            self.assertEqual(backup.read_text(), original)
            active, untouched = json.loads(config.read_text())['profiles']
            self.assertEqual(untouched, inactive)
            self.assertEqual(active['devices'], [dict(identifiers=ids), other])
            new, kept = active['complex_modifications']['rules']
            self.assertEqual(kept, old)
            unlock, lock, escape, keys, media = new['manipulators']
            for action, key, value in [(unlock, 'f23', 0), (lock, 'f24', 1)]:
                self.assertEqual(action['from']['key_code'], key)
                self.assertEqual(action['conditions'], [dict(type='device_if', identifiers=[ids])])
                self.assertEqual(action['to'][0]['set_variable']['value'], value)
            self.assertEqual(escape['to_if_held_down'], unlock['to'])
            for action in (keys, media):
                self.assertIn(dict(type='device_exists_if', identifiers=[ids]), action['conditions'])
                self.assertIn(dict(type='device_if', identifiers=[dict(is_built_in_keyboard=True)]),
                              action['conditions'])
                self.assertIn(dict(type='variable_if', **lock['to'][0]['set_variable']),
                              action['conditions'])


if __name__ == '__main__':
    unittest.main()
