"""Update both Zeile recipes from a single stable GitHub release."""
import hashlib
import json
from pathlib import Path
import re
import subprocess


def one(pattern, text):
    matches = re.findall(pattern, text, re.M)
    if len(matches) != 1:
        raise ValueError(f"Expected one match for {pattern}, found {len(matches)}")
    return matches[0]


def render(meta, manifest, formula, cask):
    version = one(r"^v(\d+\.\d+\.\d+)$", meta["tag_name"])
    if meta["draft"] or meta["prerelease"]:
        raise ValueError("Expected a published stable release")
    assets = {asset["name"]: asset["digest"] for asset in meta["assets"]}
    if assets["SHA256SUMS"] != "sha256:" + hashlib.sha256(manifest).hexdigest():
        raise ValueError("Wrong manifest")
    sums = manifest.decode("ascii")
    build = one(r"^[0-9a-f]{64}  Zeile-" + re.escape(version) + r"-([1-9]\d*)\.zip$", sums)
    old, old_build = one(r'^  version "([0-9.]+),(\d+)"$', cask)
    if tuple(map(int, (version+"."+build).split("."))) < tuple(map(int, (old+"."+old_build).split("."))):
        raise ValueError("Refusing to downgrade the cask")

    def checksum(filename):
        digest = one(r"^([0-9a-f]{64})  " + re.escape(filename) + "$", sums)
        if assets[filename] != "sha256:" + digest:
            raise ValueError(f"Digest mismatch for {filename}")
        return digest

    mac = checksum(f"Zeile-{version}-{build}.zip")
    updated = re.sub(r'^  version ".*"\n  sha256 ".*"$',
                     f'  version "{version},{build}"\n  sha256 "{mac}"', cask, flags=re.M)
    if (version, build) == (old, old_build) and updated != cask:
        raise ValueError("The published app changed without a build bump")
    for target in ["aarch64-apple-darwin", "x86_64-unknown-linux-gnu"]:
        name = f"zeile-v{version}-{target}.tar.gz"
        digest = checksum(name)
        prefix = "https://github.com/niklas-heer/zeile/releases/download/v"
        prev, release, prev_hash = one(
            r'^      url "' + re.escape(prefix) + r'([0-9.]+)/zeile-v([0-9.]+)-' +
            re.escape(target) + r'\.tar\.gz"\n      sha256 "([0-9a-f]{64})"$', formula)
        if prev != release or tuple(map(int, version.split("."))) < tuple(map(int, prev.split("."))):
            raise ValueError("Invalid formula version or downgrade")
        if prev == version and prev_hash != digest:
            raise ValueError("The published CLI changed without a version bump")
        formula = formula.replace(f'{prefix}{prev}/zeile-v{prev}-{target}.tar.gz"\n      sha256 "{prev_hash}"',
                                  f'{prefix}{version}/{name}"\n      sha256 "{digest}"')
    return formula, updated


if __name__ == "__main__":
    repo = "niklas-heer/zeile"
    meta = json.loads(subprocess.check_output(["gh", "api", f"repos/{repo}/releases/latest"]))
    tag = meta["tag_name"]
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise ValueError("Unexpected release tag")
    sums = subprocess.check_output(["gh", "release", "download", tag, "-R", repo, "-p", "SHA256SUMS", "-O", "-"])
    paths = [Path(f"{folder}/zeile.rb") for folder in ("Formula", "Casks")]
    for path, text in zip(paths, render(meta, sums, *(p.read_text() for p in paths))):
        path.write_text(text)
    print(tag)
