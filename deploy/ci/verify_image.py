#!/usr/bin/env python3
"""Check that an image we just pushed can really be pulled: its manifest and every blob it names are in the registry.

On 2026-12-07 the registry's garbage collection ran while Release was pushing. Release reported success, but the
config blob of api:sha-f6e62fd96622 was gone, so staging's migration job couldn't pull it and the deploy stalled for
hours. Release runs this after each push, before it bumps staging, so a broken image fails the Release instead.

Walks the tag's manifest (an index → each child manifest, including the provenance/SBOM ones) and asks the registry
for every config and layer blob (HEAD, nothing is downloaded).

Usage: verify_image.py <image> <tag>   (env: REGISTRY_HOST, REGISTRY_USERNAME, REGISTRY_PASSWORD)
"""
from __future__ import annotations

import json
import os
import sys

from registry_cleanup import MANIFEST_TYPES, NAMESPACE, Registry


def children_of(manifest: dict) -> list[str]:
    """The child manifest digests of an index (empty for a single-image manifest)."""
    return [m["digest"] for m in manifest.get("manifests") or []]


def blobs_of(manifest: dict) -> list[str]:
    """The config and layer digests a single-image manifest needs."""
    out = [manifest["config"]["digest"]] if manifest.get("config") else []
    return out + [layer["digest"] for layer in manifest.get("layers") or []]


def check(reg: Registry, image: str, ref: str) -> list[str]:
    """Problems found under image:ref (empty = it can be pulled)."""
    status, _, body = reg._request("GET", f"{NAMESPACE}/{image}/manifests/{ref}", MANIFEST_TYPES)
    if status != 200:
        return [f"manifest {ref}: HTTP {status}"]
    manifest = json.loads(body)
    problems = []
    for child in children_of(manifest):
        problems += check(reg, image, child)
    for blob in blobs_of(manifest):
        status, _, _ = reg._request("HEAD", f"{NAMESPACE}/{image}/blobs/{blob}")
        if status != 200:
            problems.append(f"blob {blob} (in {ref}): HTTP {status}")
    return problems


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    image, tag = sys.argv[1:]
    reg = Registry(os.environ["REGISTRY_HOST"], os.environ["REGISTRY_USERNAME"], os.environ["REGISTRY_PASSWORD"])
    problems = check(reg, image, tag)
    if problems:
        for p in problems:
            print(f"::error::{image}:{tag}: {p}")
        print(f"::error::{image}:{tag} is incomplete in the registry and can't be pulled. Was the registry's garbage "
              "collection running? Restart the registry pod, then run Release again (OPERATIONS.md R8).")
        return 1
    print(f"{image}:{tag}: manifest and all blobs are in the registry")
    return 0


if __name__ == "__main__":
    sys.exit(main())
