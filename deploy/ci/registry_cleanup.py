#!/usr/bin/env python3
"""Delete old image tags of our four images from the ArvanCloud registry, so it doesn't fill up again.

On 2026-12-06 the registry ran out of disk ("no space left on device") after ~265 builds per image: every Release
pushes four new sha-<12> images and nothing was ever deleted. .github/workflows/registry-cleanup.yml runs this after
each successful Release, daily, and by hand (dry run first: it only prints what it would delete).

What stays, per image (api, web, admin, keycloak):
  - every tag deploy/environments/*/values.yaml uses now (staging's sha-…, production's v…);
  - the newest KEEP_SHA sha-… tags (by the date of their commit; rollback/staging goes back through these);
  - the newest KEEP_VERSIONS v… tags (rollback/production and the Rollback workflow's `version`);
  - anything that isn't a sha-… or v… tag.
The registry deletes manifests by digest, and publish.yml tags the very image staging ran as vX.Y.Z (same digest), so
a digest is deleted only when no kept tag points to it. The mirror images (alanfelez/mirror/...) are never touched.
Deleting a manifest frees disk only after the registry's garbage collection runs (ArvanCloud's side).

Usage: registry_cleanup.py [--delete]   (env: REGISTRY_HOST, REGISTRY_USERNAME, REGISTRY_PASSWORD; run from the repo)
"""
from __future__ import annotations

import base64
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

IMAGES = ["api", "web", "admin", "keycloak"]
NAMESPACE = "alanfelez"
KEEP_SHA = 15
KEEP_VERSIONS = 10
SHA_TAG = re.compile(r"^sha-([0-9a-f]{12})$")
VERSION_TAG = re.compile(r"^v(\d+)\.(\d+)\.(\d+)$")
MANIFEST_TYPES = ", ".join([
    "application/vnd.oci.image.index.v1+json",
    "application/vnd.docker.distribution.manifest.list.v2+json",
    "application/vnd.oci.image.manifest.v1+json",
    "application/vnd.docker.distribution.manifest.v2+json",
])


def tags_to_keep(tags: list[str], in_use: set[str], commit_time: dict[str, int]) -> set[str]:
    """The tags that stay. commit_time maps a sha-… tag to its commit's time (missing = unknown commit, oldest)."""
    keep = {t for t in tags if t in in_use or not (SHA_TAG.match(t) or VERSION_TAG.match(t))}
    shas = sorted((t for t in tags if SHA_TAG.match(t)), key=lambda t: commit_time.get(t, 0), reverse=True)
    keep.update(shas[:KEEP_SHA])
    versions = sorted((t for t in tags if VERSION_TAG.match(t)),
                      key=lambda t: tuple(int(x) for x in VERSION_TAG.match(t).groups()), reverse=True)
    keep.update(versions[:KEEP_VERSIONS])
    return keep


def digests_to_delete(digest_of: dict[str, str], keep: set[str]) -> dict[str, list[str]]:
    """digest → the tags it removes, leaving out every digest a kept tag points to."""
    kept = {digest_of[t] for t in keep if t in digest_of}
    out: dict[str, list[str]] = {}
    for tag, digest in sorted(digest_of.items()):
        if tag not in keep and digest not in kept:
            out.setdefault(digest, []).append(tag)
    return out


class Registry:
    def __init__(self, host: str, user: str, password: str):
        self.base = f"https://{host}/v2/"
        self.auth = "Basic " + base64.b64encode(f"{user}:{password}".encode()).decode()

    def _request(self, method: str, path: str, accept: str | None = None):
        req = urllib.request.Request(self.base + path, method=method, headers={"Authorization": self.auth})
        if accept:
            req.add_header("Accept", accept)
        for attempt in range(4):  # the registry in Iran sometimes times out for a moment
            try:
                with urllib.request.urlopen(req, timeout=60) as resp:
                    return resp.status, resp.headers, resp.read()
            except urllib.error.HTTPError as e:
                if e.code < 500 or attempt == 3:
                    return e.code, e.headers, e.read()
            except (urllib.error.URLError, TimeoutError):
                if attempt == 3:
                    raise

    def tags(self, image: str) -> list[str]:
        status, _, body = self._request("GET", f"{NAMESPACE}/{image}/tags/list?n=100000")
        if status != 200:
            raise SystemExit(f"listing {image}: HTTP {status}: {body[:200]!r}")
        return json.loads(body).get("tags") or []

    def digest(self, image: str, tag: str) -> str | None:
        status, headers, _ = self._request("HEAD", f"{NAMESPACE}/{image}/manifests/{tag}", MANIFEST_TYPES)
        return headers.get("Docker-Content-Digest") if status == 200 else None

    def delete(self, image: str, digest: str) -> int:
        status, _, _ = self._request("DELETE", f"{NAMESPACE}/{image}/manifests/{digest}")
        return status


def tags_in_use() -> set[str]:
    used = set()
    for env in os.listdir("deploy/environments"):
        path = f"deploy/environments/{env}/values.yaml"
        if os.path.exists(path):
            used.update(re.findall(r'tag:\s*"?((?:sha-[0-9a-f]{12})|(?:v\d+\.\d+\.\d+))', open(path).read()))
    return used


def commit_times(tags: list[str]) -> dict[str, int]:
    out = {}
    for t in tags:
        m = SHA_TAG.match(t)
        if m:
            r = subprocess.run(["git", "show", "-s", "--format=%ct", m.group(1)], capture_output=True, text=True)
            if r.returncode == 0 and r.stdout.strip():
                out[t] = int(r.stdout.strip())
    return out


def main() -> int:
    delete = "--delete" in sys.argv[1:]
    reg = Registry(os.environ["REGISTRY_HOST"], os.environ["REGISTRY_USERNAME"], os.environ["REGISTRY_PASSWORD"])
    in_use = tags_in_use()
    if not in_use:
        print("::error::found no tags in deploy/environments/*/values.yaml; refusing to delete anything")
        return 1
    print(f"in use: {sorted(in_use)}; mode: {'DELETE' if delete else 'dry run'}")
    failed = 0
    for image in IMAGES:
        tags = reg.tags(image)
        keep = tags_to_keep(tags, in_use, commit_times(tags))
        missing = in_use - set(tags)
        if missing:
            print(f"::warning::{image}: tags in use but not in the registry: {sorted(missing)}")
        digest_of = {}
        for t in tags:
            d = reg.digest(image, t)
            if d:
                digest_of[t] = d
            elif t in keep:
                pass  # a kept tag we can't resolve stays anyway
            else:
                print(f"::warning::{image}:{t}: no digest, skipped")
        # A kept tag whose digest we couldn't read could share a digest with a tag below: be safe and stop.
        if any(t in keep and t not in digest_of for t in tags):
            print(f"::warning::{image}: a kept tag has no digest; nothing deleted for this image")
            continue
        doomed = digests_to_delete(digest_of, keep)
        print(f"{image}: {len(tags)} tags, keeping {len(keep)}, deleting {sum(map(len, doomed.values()))} tags "
              f"({len(doomed)} images)")
        for digest, removed in doomed.items():
            if not delete:
                print(f"  would delete {', '.join(removed)}")
                continue
            status = reg.delete(image, digest)
            if status == 202:
                print(f"  deleted {', '.join(removed)}")
            else:
                failed += 1
                print(f"::warning::{image}: deleting {', '.join(removed)}: HTTP {status}")
                if status in (401, 403, 405):
                    print("::error::the registry refuses deletes (account rights or delete disabled); stopping")
                    return 1
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
