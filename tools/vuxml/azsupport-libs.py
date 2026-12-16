#!/usr/bin/env python3
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
"""azsupport-libs.py - the libraries bundled in each published build of the package azsupport
(the port azsupport/azsupport: libssh2, nghttp2, zstd, libxml2, curl and the rest of its
files/deps.conf, curl-deps.conf and curl.conf), for tools/vuxml/build.py: an entry of vuxml for
such a library flags the azsupport builds whose bundled version is in its range.

The versions come from the build itself: share/doc/azsupport/VERSIONS in the package, one line
a library, "<name> <package of FreeBSD>-<version> <port or bundle> <kinds>": the name and the
version of the port of FreeBSD it was built from (its revision and epoch too), or of the
release it took (take and bundle lines, with the epoch of the port). The builds: the azsupport
of every snapshot release of each level (<release>-<YYMMDDHHMM>, and of the names before
07.12.2026 <release>-<YYYYMMDD>-<HHMM>) and of the releases themselves, each package read once
(by its sha256): the state of the last run (--state) is the reference point, a build in it is
not downloaded again, and the snapshots it read are not read again.

Usage: python3 -I tools/vuxml/azsupport-libs.py --work DIR --out FILE [--state FILE] [--repo OWNER/NAME]
  --state  the file of the last run (missing or empty: from the start)
  --out    the new state: a header of # lines (the snapshots read), then a row a build:
           level, version, sha256 of the package, the release it was read from, the libraries
           ("<name>=<package of FreeBSD>-<version>", space separated)
The GitHub API through gh (GH_TOKEN), the files of the releases through curl. On the screen:
counts and what failed.
"""
import argparse
import json
import os
import re
import subprocess
import sys

RELEASE = re.compile(r"^(?:az|azsupport)-fbsd\d+-amd64(?:-v|v)([234])(?:-(\d{10})|-(\d{8})-(\d{4}))?$")
VERSIONS = "/usr/local/azsupport/share/doc/azsupport/VERSIONS"
LIBLINE = re.compile(r"^(\S+)\s+(\S+-\S+)\s+(\S+)\s+(static|shared|static,shared)\s*$")


def tags(repo):
    out = []
    for page in range(1, 100):
        # a page of drafts (wip-...) has no name left after the filter: the end is an empty page
        r = subprocess.run(["gh", "api", "repos/%s/releases?per_page=10&page=%d" % (repo, page),
                            "--jq", r'.[] | "\(.draft) \(.tag_name)"'], capture_output=True, text=True)
        if r.returncode != 0:
            raise SystemExit("azsupport-libs.py: the releases of %s, page %d: %s" % (repo, page, r.stderr.strip()[:200]))
        lines = r.stdout.split("\n")
        pairs = [x.split(" ", 1) for x in lines if " " in x]
        if not pairs:
            break
        out += [n for d, n in pairs if d == "false" and RELEASE.match(n)]
    return out


def fetch(url, path):
    return subprocess.run(["curl", "-fsSL", "-m", "600", "-o", path, url], capture_output=True).returncode == 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--work", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--state")
    ap.add_argument("--repo", default="azsupport/ports")
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    seen_tags, rows = set(), {}
    if a.state and os.path.exists(a.state):
        for line in open(a.state, encoding="utf-8"):
            line = line.rstrip("\n")
            if line.startswith("# read "):
                seen_tags.update(line[7:].split())
            elif line and not line.startswith("#"):
                f = line.split("\t")
                if len(f) >= 5 and f[0] != "level":
                    rows[(f[0], f[1], f[2])] = f
    all_tags = tags(a.repo)
    # the releases themselves (no time in the name) are read every time: they change
    todo = [t for t in all_tags if t not in seen_tags or not (RELEASE.match(t).group(2) or RELEASE.match(t).group(3))]
    new_builds = failed = 0
    for t in todo:
        lvl = "v" + RELEASE.match(t).group(1)
        d = os.path.join(a.work, t)
        os.makedirs(d, exist_ok=True)
        pkg = os.path.join(d, "packagesite.pkg")
        if not fetch("https://github.com/%s/releases/download/%s/packagesite.pkg" % (a.repo, t), pkg):
            print("azsupport-libs: %s: no packagesite.pkg (skipped)" % t)
            failed += 1
            continue
        y = subprocess.run(["tar", "-xOf", pkg, "packagesite.yaml"], capture_output=True)
        az = None
        for line in y.stdout.decode("utf-8", "replace").splitlines():
            if line.startswith("{") and '"name":"azsupport"' in line:
                p = json.loads(line)
                if p.get("name") == "azsupport":
                    az = p
        seen_tags.add(t)
        if az is None:
            continue
        key = (lvl, az["version"], az.get("sum", ""))
        if key in rows:
            continue
        same = next((r for k, r in rows.items() if k[2] and k[2] == key[2]), None)
        if same is not None:
            rows[key] = [lvl, az["version"], key[2], t, same[4]]
            continue
        f = os.path.join(d, "azsupport.pkg")
        if not fetch("https://github.com/%s/releases/download/%s/%s" % (a.repo, t, az.get("repopath") or
                                                                      "azsupport-%s.pkg" % az["version"]), f):
            print("azsupport-libs: %s: azsupport-%s.pkg not downloaded (skipped)" % (t, az["version"]))
            failed += 1
            continue
        v = subprocess.run(["tar", "-xOf", f, VERSIONS], capture_output=True)
        os.remove(f)
        libs = []
        for line in v.stdout.decode("utf-8", "replace").splitlines():
            m = LIBLINE.match(line)
            if m:
                libs.append("%s=%s" % (m.group(1), m.group(2)))
        if not libs:
            print("azsupport-libs: %s: azsupport-%s.pkg has no VERSIONS with libraries (skipped)" % (t, az["version"]))
            failed += 1
            continue
        rows[key] = [lvl, az["version"], key[2], t, " ".join(libs)]
        new_builds += 1
    with open(a.out, "w", encoding="utf-8") as fh:
        fh.write("# tools/vuxml/azsupport-libs.py: the libraries in each published build of azsupport (VERSIONS)\n")
        fh.write("# read %s\n" % " ".join(sorted(t for t in seen_tags if RELEASE.match(t) and
                                                 (RELEASE.match(t).group(2) or RELEASE.match(t).group(3)))))
        fh.write("level\tversion\tsha256\trelease\tlibraries\n")
        for k in sorted(rows):
            fh.write("\t".join(rows[k]) + "\n")
    print("azsupport-libs: %d builds (%d new), %d releases read now, %d failed" % (len(rows), new_builds, len(todo), failed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
