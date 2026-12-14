import hashlib
from pathlib import Path
import runpy
import unittest

render = runpy.run_path("scripts/update-zeile.py")["render"]


class UpdateTests(unittest.TestCase):
    def setUp(self):
        names = ["Zeile-99.0.1-1.zip", "zeile-v99.0.1-aarch64-apple-darwin.tar.gz",
                 "zeile-v99.0.1-x86_64-unknown-linux-gnu.tar.gz"]
        sums = {n: hashlib.sha256(n.encode()).hexdigest() for n in names}
        self.manifest = "".join(f"{h}  {n}\n" for n, h in sums.items()).encode()
        sums["SHA256SUMS"] = hashlib.sha256(self.manifest).hexdigest()
        self.meta = dict(tag_name="v99.0.1", draft=False, prerelease=False,
                         assets=[dict(name=n, digest="sha256:" + h) for n, h in sums.items()])
        self.original = [Path(f"{f}/zeile.rb").read_text() for f in ("Formula", "Casks")]

    def test_both_recipes_and_rerun(self):
        result = render(self.meta, self.manifest, *self.original)
        self.assertIn("zeile-v99.0.1-aarch64", result[0])
        self.assertIn("zeile-v99.0.1-x86_64", result[0])
        self.assertIn('version "99.0.1,1"', result[1])
        self.assertEqual(render(self.meta, self.manifest, *result), result)

    def test_refuses_partial_or_changed_assets(self):
        for asset in self.meta["assets"]:
            before = asset["digest"]
            asset["digest"] = "sha256:" + "a"*64
            with self.assertRaises(ValueError):
                render(self.meta, self.manifest, *self.original)
            asset["digest"] = before

    def test_refuses_unpublished_builds(self):
        for flag in ["draft", "prerelease"]:
            with self.assertRaises(ValueError):
                render(dict(self.meta, **{flag: True}), self.manifest, *self.original)


if __name__ == "__main__":
    unittest.main()
