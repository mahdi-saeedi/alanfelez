"""Tests for registry_cleanup.py: python3 -m unittest discover -s deploy/ci"""
import unittest

import registry_cleanup as rc


class TagsToKeep(unittest.TestCase):
    def test_keeps_in_use_newest_shas_and_versions(self):
        shas = [f"sha-{i:012x}" for i in range(30)]
        versions = [f"v0.{i}.0" for i in range(20)]
        times = {t: i for i, t in enumerate(shas)}  # higher = newer
        keep = rc.tags_to_keep(shas + versions + ["latest"], {"sha-000000000002", "v0.3.0"}, times)
        self.assertIn("sha-000000000002", keep)  # in use, though old
        self.assertIn("v0.3.0", keep)
        self.assertIn("latest", keep)  # not ours to judge
        self.assertEqual(sorted(t for t in keep if t.startswith("sha-") and t != "sha-000000000002"),
                         shas[-rc.KEEP_SHA:])
        self.assertIn("v0.19.0", keep)
        self.assertIn("v0.10.0", keep)
        self.assertNotIn("v0.9.0", keep)  # semver order, not text order

    def test_unknown_commit_counts_as_oldest(self):
        shas = [f"sha-{i:012x}" for i in range(rc.KEEP_SHA + 1)]
        times = {t: 100 + i for i, t in enumerate(shas[1:])}
        self.assertNotIn(shas[0], rc.tags_to_keep(shas, set(), times))


class DigestsToDelete(unittest.TestCase):
    def test_never_deletes_a_digest_a_kept_tag_shares(self):
        digest_of = {"sha-aaaaaaaaaaaa": "d1", "v0.1.0": "d1", "sha-bbbbbbbbbbbb": "d2", "sha-cccccccccccc": "d3"}
        out = rc.digests_to_delete(digest_of, keep={"v0.1.0", "sha-cccccccccccc"})
        self.assertEqual(out, {"d2": ["sha-bbbbbbbbbbbb"]})


if __name__ == "__main__":
    unittest.main()
