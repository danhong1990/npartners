r"""Windows integration checks against isolated local repositories; no GitHub access.

Usage: python scripts/test-git-autopilot.py --scratch C:\path\to\scratch [--scheduler]
--scheduler briefly registers and removes a task targeting only a disposable clone.
Scratch directories are retained for inspection.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET

SCRIPT = Path(__file__).with_name('git-autopilot.ps1').resolve()
ENV = {**os.environ, 'GIT_AUTHOR_NAME': 'Autopilot Test', 'GIT_AUTHOR_EMAIL': 'test@example.invalid',
       'GIT_COMMITTER_NAME': 'Autopilot Test', 'GIT_COMMITTER_EMAIL': 'test@example.invalid'}


def run(*args, cwd=None, check=True):
    result = subprocess.run(args, cwd=cwd, env=ENV, capture_output=True, encoding='utf-8', errors='replace', timeout=90)
    if check and result.returncode:
        raise AssertionError(f'{args[0]} failed ({result.returncode}): {result.stdout}\n{result.stderr}')
    return result


class AutopilotTests(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp(prefix='autopilot-', dir=SCRATCH))
        self.origin = self.root / 'origin.git'
        self.writer = self.root / 'writer'
        self.clone = self.root / 'working copy 한글'
        run('git', 'init', '--bare', '--initial-branch=main', str(self.origin))
        run('git', 'clone', str(self.origin), str(self.writer))
        (self.writer / 'tracked.txt').write_text('base\n', encoding='utf-8')
        (self.writer / 'local.txt').write_text('base\n', encoding='utf-8')
        self.commit(self.writer, 'initial')
        run('git', 'push', 'origin', 'main', cwd=self.writer)
        run('git', 'clone', str(self.origin), str(self.clone))

    def commit(self, path, msg):
        run('git', 'add', '.', cwd=path)
        run('git', 'commit', '-m', msg, cwd=path)

    def autopilot(self, action='tick', extra=(), check=True):
        return run('powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', str(SCRIPT), action,
                   '-Repo', str(self.clone), '-StateRoot', str(self.root / 'state'), '-NoNotify', *extra, check=check)

    def remote_change(self, name='tracked.txt', text='remote\n'):
        (self.writer / name).write_text(text, encoding='utf-8')
        self.commit(self.writer, 'remote change')
        run('git', 'push', 'origin', 'main', cwd=self.writer)

    def origin_head(self):
        return run('git', '--git-dir', str(self.origin), 'rev-parse', 'main').stdout

    def test_local_changes_committed_and_pushed(self):
        (self.clone / 'local.txt').write_text('local edit\n', encoding='utf-8')
        (self.clone / 'untracked.txt').write_text('keep me\n', encoding='utf-8')
        self.remote_change()
        result = json.loads(self.autopilot().stdout)
        self.assertEqual(result['result'], 'success')
        self.assertEqual((self.clone / 'tracked.txt').read_text(), 'remote\n')
        self.assertEqual(run('git','status','--porcelain',cwd=self.clone).stdout.strip(), '')
        self.assertEqual(run('git','rev-parse','HEAD',cwd=self.clone).stdout, self.origin_head())
        origin = ['git', '--git-dir', str(self.origin), 'show']
        self.assertEqual(run(*origin, 'main:local.txt').stdout, 'local edit\n')
        self.assertEqual(run(*origin, 'main:untracked.txt').stdout, 'keep me\n')
        self.assertIn('autopilot:', run(*origin, '-s', '--format=%s', 'main').stdout)

    def test_no_changes_creates_no_commit(self):
        before = self.origin_head()
        self.assertEqual(json.loads(self.autopilot().stdout)['result'], 'success')
        self.assertEqual(before, self.origin_head())

    def test_feature_branch_and_detached_head_skip(self):
        before = run('git','rev-parse','HEAD',cwd=self.clone).stdout
        self.remote_change()
        run('git','switch','-c','feature',cwd=self.clone)
        self.assertEqual(json.loads(self.autopilot().stdout)['result'], 'skipped')
        run('git','checkout','--detach',cwd=self.clone)
        self.assertEqual(json.loads(self.autopilot().stdout)['result'], 'skipped')
        self.assertEqual(before, run('git','rev-parse','HEAD',cwd=self.clone).stdout)

    def test_uncommitted_conflict_blocks_without_push(self):
        (self.clone / 'tracked.txt').write_text('local conflicting edit\n', encoding='utf-8')
        self.remote_change()
        before = self.origin_head()
        result = self.autopilot(check=False)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(json.loads(result.stdout)['result'], 'blocked')
        self.assertTrue(run('git','diff','--name-only','--diff-filter=U',cwd=self.clone).stdout.strip())
        self.assertTrue((self.clone / '.git' / 'rebase-merge').exists())
        self.assertEqual(before, self.origin_head())
        self.assertEqual(json.loads(self.autopilot(check=False).stdout)['result'], 'blocked')

    def test_rebase_conflict_preserves_state(self):
        (self.clone / 'tracked.txt').write_text('local commit\n', encoding='utf-8')
        self.commit(self.clone, 'local change')
        self.remote_change()
        before = self.origin_head()
        result = self.autopilot(check=False)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(json.loads(result.stdout)['result'], 'blocked')
        self.assertTrue((self.clone / '.git' / 'rebase-merge').exists())
        self.assertEqual(before, self.origin_head())

    def test_existing_index_lock_blocks(self):
        (self.clone / '.git' / 'index.lock').write_text('')
        result = self.autopilot(check=False)
        self.assertEqual(result.returncode, 1)
        self.assertIn('index.lock', json.loads(result.stdout)['message'])

    def test_missing_remote_records_failure(self):
        run('git','remote','remove','origin',cwd=self.clone)
        self.assertEqual(json.loads(self.autopilot(check=False).stdout)['result'], 'error')

    def test_task_xml_encodes_hidden_user_scoped_recurrence(self):
        xml = self.autopilot('taskxml', ('-IntervalSeconds','300')).stdout
        root = ET.fromstring(xml)
        ns = {'t':'http://schemas.microsoft.com/windows/2004/02/mit/task'}
        self.assertEqual(root.findtext('.//t:Interval', namespaces=ns), 'PT300S')
        self.assertIsNone(root.find('.//t:Duration', ns))
        self.assertEqual(root.findtext('.//t:LogonType', namespaces=ns), 'InteractiveToken')
        self.assertEqual(root.findtext('.//t:RunLevel', namespaces=ns), 'LeastPrivilege')
        self.assertIn('Hidden', root.findtext('.//t:Arguments', namespaces=ns))
        self.assertIn(str(self.clone), root.findtext('.//t:Arguments', namespaces=ns))

    def test_scheduler_install_status_uninstall(self):
        if not SCHEDULER:
            self.skipTest('Pass --scheduler for temporary scheduler integration check')
        try:
            self.autopilot('install')
            state = json.loads(self.autopilot('status').stdout)
            self.assertTrue(state['installed'])
            self.assertIn(state['interval'], ('PT10M', 'PT600S'))
        finally:
            self.autopilot('uninstall')
        self.assertFalse(json.loads(self.autopilot('status').stdout)['installed'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--scratch', type=Path, required=True)
    parser.add_argument('--scheduler', action='store_true')
    args = parser.parse_args()
    SCRATCH = args.scratch.resolve()
    SCRATCH.mkdir(parents=True, exist_ok=True)
    SCHEDULER = args.scheduler
    unittest.main(argv=['test-git-autopilot'], verbosity=2)
