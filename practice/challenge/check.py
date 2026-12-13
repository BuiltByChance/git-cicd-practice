"""Run in this directory using Python 3.10+."""
import sys
import unittest
if sys.argv[1:] == ["--answer"]:
    import answer as solution
elif sys.argv[1:]:
    raise SystemExit("Usage: python check.py [--answer]")
else:
    import work as solution


from pathlib import Path
import hashlib
import tempfile


class Artifact(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.commit = "ab"*20
        self.manifest = {"commit":self.commit, "files":{}}
        for name, content in {"index.html": b"Book 17\n", "assets/tile.bin": bytes(range(256))*295}.items():
            p = self.root / name
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(content)
            self.manifest["files"][name] = hashlib.sha256(content).hexdigest()

    def passed(self):
        return solution.verify(self.root, self.manifest, self.commit)

    def test_clean(self):
        self.assertTrue(self.passed())

    def test_same_size_different_content(self):
        p = self.root / "index.html"
        p.write_bytes(b"Book 18\n")
        self.assertFalse(self.passed())
        self.assertEqual(p.read_bytes(), b"Book 18\n")

    def test_commit(self):
        self.manifest["commit"] = "cd"*20
        self.assertFalse(self.passed())

    def test_missing(self):
        (self.root/"assets/tile.bin").unlink()
        self.assertFalse(self.passed())

    def test_unlisted(self):
        (self.root/"assets/old.css").write_bytes(b"old")
        self.assertFalse(self.passed())

    def test_empty_manifest(self):
        self.assertFalse(solution.verify(self.root, {}, self.commit))
        self.manifest["files"] = {}
        self.assertFalse(self.passed())


if __name__ == "__main__":
    unittest.main(argv=[sys.argv[0]], verbosity=2)
