"""Tests for verify_image.py: python3 -m unittest discover -s deploy/ci"""
import json
import unittest

import verify_image as vi

INDEX = {"manifests": [{"digest": "sha256:img"}, {"digest": "sha256:att"}]}
IMAGE = {"config": {"digest": "sha256:cfg"}, "layers": [{"digest": "sha256:l1"}, {"digest": "sha256:l2"}]}


class FakeRegistry:
    """Answers like the registry: manifests by tag or digest, blobs present unless listed as missing."""

    def __init__(self, missing=()):
        self.manifests = {"sha-1": INDEX, "sha256:img": IMAGE, "sha256:att": {"config": {"digest": "sha256:c2"}}}
        self.missing = set(missing)

    def _request(self, method, path, accept=None):
        ref = path.rsplit("/", 1)[1]
        if "/manifests/" in path:
            m = self.manifests.get(ref)
            return (200, {}, json.dumps(m).encode()) if m else (404, {}, b"")
        return (404, {}, b"") if ref in self.missing else (200, {}, b"")


class Parse(unittest.TestCase):
    def test_index_and_image(self):
        self.assertEqual(vi.children_of(INDEX), ["sha256:img", "sha256:att"])
        self.assertEqual(vi.children_of(IMAGE), [])
        self.assertEqual(vi.blobs_of(IMAGE), ["sha256:cfg", "sha256:l1", "sha256:l2"])
        self.assertEqual(vi.blobs_of(INDEX), [])


class Check(unittest.TestCase):
    def test_complete_image(self):
        self.assertEqual(vi.check(FakeRegistry(), "api", "sha-1"), [])

    def test_missing_config_blob_is_found(self):  # what happened on 2026-12-07
        problems = vi.check(FakeRegistry(missing={"sha256:cfg"}), "api", "sha-1")
        self.assertEqual(len(problems), 1)
        self.assertIn("sha256:cfg", problems[0])

    def test_missing_tag(self):
        self.assertEqual(vi.check(FakeRegistry(), "api", "sha-2"), ["manifest sha-2: HTTP 404"])


if __name__ == "__main__":
    unittest.main()
