#!/usr/bin/env python3
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
"""build.py - the vulnerability database (vuln.xml) of the packages of azsupport/ports for
pkg-audit(8): the vuxml of FreeBSD as it is, but for these entries of our packages.

1. Translated: a package whose version format changed (version-map.tsv: a date YYYYMMDD or
   YYYY.MM.DD in its version became YYMMDD by the rule of its row). Servers move from one
   format to the other at different times, so the <package> of such a name gets its ranges
   twice: the original ones bounded to the side of the old format, and the ones translated by
   the rule bounded to the side of the new format. The sides split at one version: 100000 for
   YYYY.MM.DD -> YYMMDD (the old format below it), <prefix>10000000 for YYYYMMDD -> YYMMDD at
   a component after <prefix> (the new format below it).
2. Narrowed or dropped: an entry that flags the published version of one of our packages and
   all of whose CVEs our patches close for that package (cve.tsv: status patched, the patches
   in patches.tsv and in this tree). Its ranges for that package keep only the versions below
   our first build with the patches: our revision is the build stamp YYMMDDHH, and the first
   build is the version of the package in the first snapshot release of each level whose
   package has the commit of the patch (port-history.tsv), the greater of the levels. A
   package none of whose versions in range is below that build is dropped from the entry (the
   entry too when it names nothing else). An entry with one CVE our patches do not close stays
   as it is.

3. Aliased: an entry for a package of FreeBSD that one of ours stands for under another name
   (tools/vuxml/aliases.tsv: mod_phpXY for apache24-phpXY, phpXY for phpXY-fpm and phpXY-cgi,
   virtualbox-ose-72 for virtualbox72...) gets a <package> of ours with the same ranges, then
   checked as above; one for the same ranges (ImageMagick7 and ImageMagick7-nox11, the flavours
   of graphics/ImageMagick7 of FreeBSD, give our imagemagick7 one). The rows of the first regex
   that matches our name all apply (each with its epoch and part: imagemagick67, the entries of
   ImageMagick7 as they are, those of ImageMagick6 for a part of its version). With a part in the
   row (after:<n>: the version of FreeBSD is the part of ours after its first n components) each
   range is given to every prefix of our published versions (the first n components in the
   catalogs) within the versions of that prefix: <lt>6.9.13.63</lt> of ImageMagick6 is
   <ge>7.1.2.37</ge><lt>7.1.2.37.6.9.13.63</lt> for our imagemagick67 7.1.2.37.6.9.13.62. With an epoch in the row (nginx: 4, the mainline, for nginx-devel) the
   ranges are those of our epoch: each bound at it, and the range within it (a range with no
   lower bound from 0,<epoch>, one with no upper bound below 0,<epoch + 1>), so that they judge
   our package alone, not a package of FreeBSD of our name at another epoch.
   Excluded: a name of FreeBSD the row marks with "!", our own name for another line of the
   software (the stable nginx, epoch 3): its ranges judge the package of FreeBSD alone, without
   the versions of our epoch (a range open above it is cut below 0,<epoch>), and none of the
   changes above is made for ours by them.
4. Bundled: an entry for a library bundled in the package azsupport (--bundled, the VERSIONS of
   each published build: tools/vuxml/azsupport-libs.py) gets a <package> azsupport with the
   versions of the builds whose library is in range (each build in the order of its old format,
   then translated as azsupport changed its format), less the builds with our patches of all
   its CVEs (cve.tsv: azsupport:<library>).
5. Flagged: an entry whose bound has a revision of FreeBSD (_N), which our revisions (build
   stamps) are past, and a CVE open for our package (cve.tsv): a range of all our builds of
   that version.
A CVE counts as closed for a narrowing when it is patched (the first build: patches of this
tree by port-history.tsv; patches of the fork by the release of the fork that lists them;
patches of the official ports by the pins of tools/build.sh) or not-affected (reviewed), at
least one patched; the bound is above every build without the patches of any level.

pkg reads the first two bounds of a <range> (libpkg/pkg_audit.c): the ranges are handled as
intervals of the version order of pkg (tools/vuxml/pkgver.py), and every range written has at
most two bounds. Every change is a row of --changes, a line of --report and an XML comment
"aZsupport.com: ..." beside the changed <package>. The output on the screen: counts only (the
report holds what the private db says).

Usage: python3 -I tools/vuxml/build.py (--vuxml DIR | --flat FILE) --db DIR
         --catalog x86-64-v3=packagesite.yaml [--catalog ...] --ports DIR --out vuln.xml
         [--source TEXT] [--snapshots DIR] [--report FILE] [--changes FILE] [--tests FILE]
         [--selftest DIR] [--cmplog FILE] [--original FILE] [--aliases FILE] [--bundled FILE]
  --vuxml     security/vuxml of freebsd-ports: vuln.xml and vuln/<year>.xml (the entities
              resolved as xmllint --noent does)
  --flat      a vuln.xml with the entries in it (that of vuxml.freebsd.org, unpacked)
  --db        version-map.tsv, cve.tsv, patches.tsv, port-history.tsv of azsupport/azsupport
  --catalog   the published catalog of a level (packagesite.yaml)
  --ports     a checkout of azsupport/ports with its history (git)
  --snapshots a directory for the catalogs of snapshot releases (downloaded when missing)
  --tests     the cases for tools/vuxml/check.sh: name, version, the version whose verdict
              in the original file it must have, the vids narrowings take away
  --selftest  a directory: a vuln.xml of synthetic entries of every shape for each package of
              version-map.tsv, the same file as this script makes it, and their cases
  --cmplog    every version comparison made here, for check.sh to compare with pkg version -t
  --original  the vuxml of FreeBSD as one file, unchanged (what check.sh compares against)
  --aliases   tools/vuxml/aliases.tsv
  --bundled   the libraries of the builds of azsupport (tools/vuxml/azsupport-libs.py)
"""
import argparse
import datetime
import fnmatch
import hashlib
import html
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pkgver  # noqa: E402

RELEASES = "https://github.com/azsupport/ports/releases/download/%s/%s"
# the snapshot releases of a level: <release>-<YYMMDDHHMM> of azsupport-fbsd<major>-amd64v<N> since
# 07.12.2026, <release>-<YYYYMMDD>-<HHMM> of azsupport-fbsd<major>-amd64-v<N> (az-... before 25.11.2026)
SNAPSHOT_NEW = re.compile(r"^azsupport-fbsd\d+-amd64(v[234])-(\d{10})$")
SNAPSHOT_OLD = re.compile(r"^(?:az|azsupport)-fbsd\d+-amd64-(v[234])-(\d{8})-(\d{4})$")


def snapshot(tag):
    """(level v3|v2, time YYYYMMDDHHMM) of a snapshot tag, or None."""
    m = SNAPSHOT_NEW.match(tag)
    if m:
        return m.group(1), "20" + m.group(2)
    m = SNAPSHOT_OLD.match(tag)
    if m:
        return m.group(1), m.group(2) + m.group(3)
    return None
VULN = re.compile(r'<vuln\s+vid="([0-9a-fA-F-]+)"\s*>(.*?)</vuln>', re.S)
PACKAGE = re.compile(r"<package>(.*?)</package>", re.S)
NAME = re.compile(r"<name>(.*?)</name>", re.S)
RANGE = re.compile(r"<range>(.*?)</range>", re.S)
BOUND = re.compile(r"<(lt|le|gt|ge|eq)>(.*?)</\1>", re.S)
CVENAME = re.compile(r"<cvename>(.*?)</cvename>", re.S)
TOPIC = re.compile(r"<topic>(.*?)</topic>", re.S)
ENTITY = re.compile(r'<!ENTITY\s+(\S+)\s+SYSTEM\s+"([^"]+)"\s*>')
STAMP_MIN = 10000000  # a revision of ours: the build stamp YYMMDDHH (FreeBSD's are small numbers)

CMPLOG = []


def cmp(a, b):
    r = pkgver.cmp(a, b)
    CMPLOG.append((a, b, r))
    return r


def text(s):
    return html.unescape(re.sub(r"\s+", " ", s)).strip()


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def comment(s):
    s = re.sub(r"-{2,}", "-", s.replace("\n", " ")).strip().rstrip("-")
    return "<!-- %s -->" % s


# ---------------------------------------------------------------- intervals of versions

class Iv:
    """An interval of versions in the order of pkg: lo/hi a version or None (unbounded),
    lo_inc/hi_inc whether the bound is in it."""

    def __init__(self, lo=None, lo_inc=True, hi=None, hi_inc=True):
        self.lo, self.lo_inc, self.hi, self.hi_inc = lo, lo_inc, hi, hi_inc

    @classmethod
    def of(cls, bounds):
        """The interval of the bounds of a <range> as pkg reads them (the first two)."""
        iv = cls()
        for op, v in bounds[:2]:
            if op in ("lt", "le", "eq"):
                iv = iv & cls(hi=v, hi_inc=op != "lt")
            if op in ("gt", "ge", "eq"):
                iv = iv & cls(lo=v, lo_inc=op != "gt")
        return iv

    def __and__(self, o):
        lo, lo_inc = self.lo, self.lo_inc
        if o.lo is not None:
            c = 1 if lo is None else cmp(o.lo, lo)
            if c > 0 or (c == 0 and not o.lo_inc):
                lo, lo_inc = o.lo, o.lo_inc
        hi, hi_inc = self.hi, self.hi_inc
        if o.hi is not None:
            c = -1 if hi is None else cmp(o.hi, hi)
            if c < 0 or (c == 0 and not o.hi_inc):
                hi, hi_inc = o.hi, o.hi_inc
        return Iv(lo, lo_inc, hi, hi_inc)

    def empty(self):
        if self.lo is None or self.hi is None:
            return False
        c = cmp(self.lo, self.hi)
        return c > 0 or (c == 0 and not (self.lo_inc and self.hi_inc))

    def has(self, v):
        if self.lo is not None:
            c = cmp(v, self.lo)
            if c < 0 or (c == 0 and not self.lo_inc):
                return False
        if self.hi is not None:
            c = cmp(v, self.hi)
            if c > 0 or (c == 0 and not self.hi_inc):
                return False
        return True

    def same(self, o):
        def eq(a, b):
            return (a is None) == (b is None) and (a is None or cmp(a, b) == 0)
        return (eq(self.lo, o.lo) and eq(self.hi, o.hi) and (self.lo is None or self.lo_inc == o.lo_inc)
                and (self.hi is None or self.hi_inc == o.hi_inc))

    def bounds(self):
        if self.lo is not None and self.hi is not None and self.lo_inc and self.hi_inc and cmp(self.lo, self.hi) == 0:
            return [("eq", self.lo)]
        out = []
        if self.lo is not None:
            out.append(("ge" if self.lo_inc else "gt", self.lo))
        if self.hi is not None:
            out.append(("le" if self.hi_inc else "lt", self.hi))
        return out

    def xml(self):
        return "<range>%s</range>" % "".join("<%s>%s</%s>" % (op, esc(v), op) for op, v in self.bounds())

    def show(self):
        b = self.bounds()
        return " ".join("%s %s" % x for x in b) if b else "any"


def show_ranges(ivs):
    return "; ".join(iv.show() for iv in ivs) or "none"


# ---------------------------------------------------------------- the vuxml text

def flat_from_dir(d):
    """vuln.xml of security/vuxml with its external entities (vuln/<year>.xml) put in, as
    xmllint --noent makes vuln-flat.xml: the declarations stay in the DOCTYPE."""
    main = open(os.path.join(d, "vuln.xml"), encoding="utf-8").read()
    ents = dict(ENTITY.findall(main))
    if not ents:
        raise SystemExit("build.py: %s/vuln.xml declares no entity: not the vuln.xml of security/vuxml" % d)
    cut = main.index("]>") + 2 if "]>" in main else 0
    body = main[cut:]
    expected = 0
    for name, path in ents.items():
        ref = "&%s;" % name
        if ref not in body:
            raise SystemExit("build.py: the entity %s (%s) is declared but not used" % (name, path))
        part = open(os.path.join(d, path), encoding="utf-8").read()
        expected += len(VULN.findall(part))
        body = body.replace(ref, part.rstrip("\n"), 1)
    left = re.findall(r"&vuln-[^;]*;", body)
    if left:
        raise SystemExit("build.py: entities left: %s" % ", ".join(sorted(set(left))))
    flat = main[:cut] + body
    got = len(VULN.findall(flat))
    if got != expected:
        raise SystemExit("build.py: %d entries in the flat file, %d in the files of the entities" % (got, expected))
    return flat


def parse(flat):
    """[{vid, start, end, topic, cves, packages: [{start, end, raw, names, ranges}]}]"""
    out = []
    for m in VULN.finditer(flat):
        vid, b0 = m.group(1).lower(), m.start(2)
        body = m.group(2)
        e = {"vid": vid, "start": m.start(), "end": m.end(), "packages": []}
        t = TOPIC.search(body)
        e["topic"] = text(t.group(1)) if t else ""
        e["cves"] = sorted({text(x) for x in CVENAME.findall(body)})
        a0 = body.find("<affects>")
        a1 = body.find("</affects>")
        if a0 >= 0 and a1 > a0:
            for pm in PACKAGE.finditer(body, a0, a1):
                inner = pm.group(1)
                e["packages"].append({
                    "start": b0 + pm.start(), "end": b0 + pm.end(), "raw": pm.group(0),
                    "names": [text(x) for x in NAME.findall(inner)],
                    "ranges": [[(op, text(v)) for op, v in BOUND.findall(r)] for r in RANGE.findall(inner)]})
        out.append(e)
    return out


def matches(pattern, name):
    return fnmatch.fnmatchcase(name, pattern)


def affected(e, name, version):
    """The vids pkg reports: a <package> whose name matches and one of whose ranges has the
    version (a range without bounds: every version)."""
    for p in e["packages"]:
        if any(matches(n, name) for n in p["names"]):
            for r in p["ranges"]:
                if Iv.of(r).has(version):
                    return True
    return False


# ---------------------------------------------------------------- the private db

def read_tsv(path):
    rows, head = [], None
    if not os.path.exists(path):
        return None
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line or line.startswith("#"):
            continue
        f = line.split("\t")
        if head is None:
            head = f
            continue
        rows.append(dict(zip(head, f + [""] * (len(head) - len(f)))))
    return rows


def split_version(v):
    """(version, '_revision' or '', ',epoch' or '') of a version as pkg splits it."""
    m = re.match(r"^(.*?)(_[^,_]*)?(,[0-9]*)?$", v)
    return m.group(1), m.group(2) or "", m.group(3) or ""


class Format:
    """A row of version-map.tsv: the rule old -> new and the side of each format."""

    def __init__(self, row):
        self.name, self.origin = row["package"], row["origin"]
        self.old, self.new, self.rule_text = row["old"], row["new"], row["rule"]
        m = re.search(r"s/(.+)/(.*)/\s*$", self.rule_text)
        if not m:
            raise ValueError("no rule s/.../.../ in %r" % self.rule_text)
        self.rx = re.compile(m.group(1))
        self.repl = re.sub(r"\\(\d)", r"\\g<\1>", m.group(2))
        if self.to_new(self.old) != self.new:
            raise ValueError("the rule makes %s of %s, the map says %s" % (self.to_new(self.old), self.old, self.new))
        # the side split: after the common prefix, 8 digits (YYYYMMDD) -> 6 (YYMMDD): the new
        # format below <prefix>10000000; YYYY.MM.DD -> YYMMDD: the new format from 100000 up
        i = 0
        while i < min(len(self.old), len(self.new)) and self.old[i] == self.new[i]:
            i += 1
        i = self.old.rfind(".", 0, i) + 1
        prefix, o_rest, n_rest = self.old[:i], self.old[i:], self.new[i:]
        o_c, n_c = re.split(r"[^0-9]", o_rest)[0], re.split(r"[^0-9]", n_rest)[0]
        if len(o_c) == 8 and len(n_c) == 6:
            self.split, self.new_below = prefix + "10000000", True
        elif len(o_c) == 4 and len(n_c) == 6 and prefix == "":
            self.split, self.new_below = "100000", False
        else:
            raise ValueError("%s -> %s: neither YYYYMMDD -> YYMMDD nor YYYY.MM.DD -> YYMMDD" % (self.old, self.new))
        if self.side(self.old) != "old" or self.side(self.new) != "new":
            raise ValueError("%s and %s are not on the two sides of %s" % (self.old, self.new, self.split))

    def side(self, v):
        below = cmp(v, self.split) < 0
        return "new" if below == self.new_below else "old"

    def old_side(self):
        return Iv(lo=self.split, lo_inc=True) if self.new_below else Iv(hi=self.split, hi_inc=False)

    def new_side(self):
        return Iv(hi=self.split, hi_inc=False) if self.new_below else Iv(lo=self.split, lo_inc=True)

    def consistent(self, v):
        """Whether a bound v that is not in the old format compares the same with the old and
        the new format of every date of 2000-2099 (the 1st and the 28th of each month) whose new
        format is on its side: then it stays as it is among the translated bounds."""
        for y in range(2000, 2100):
            for m in range(1, 13):
                for d in (1, 28):
                    o = old_like(self, "%04d%02d%02d" % (y, m, d))
                    n = self.to_new(o)
                    if n is None or (pkgver.cmp(n, self.split) < 0) != self.new_below:
                        continue
                    if pkgver.cmp(o, v) != pkgver.cmp(n, v):
                        return False
        return True

    def to_new(self, v):
        """The version (or bound) in the new format; None when its version part is not in the
        old format (a version of FreeBSD without the date, such as procmail 3.22_12)."""
        ver, rev, ep = split_version(v)
        for cand in (ver, re.sub(r"^(\d{4})\.(\d{1,2})\.(\d{1,2})", lambda m: "%s.%02d.%02d" % (
                m.group(1), int(m.group(2)), int(m.group(3))), ver)):
            if self.rx.fullmatch(cand):
                return self.rx.sub(self.repl, cand) + rev + ep
        return None

    def to_old(self, v):
        """A version of the new format as the old one it stands for (the same date, the revision
        and epoch kept); a version on the side of the old format as it is."""
        if self.side(v) == "old":
            return v
        ver, rev, ep = split_version(v)
        if self.new_below:
            p = self.split[:-8]
            m = re.match(r"^%s(\d{6})(.*)$" % re.escape(p), ver)
            return (p + "20" + m.group(1) + m.group(2) + rev + ep) if m else v
        m = re.match(r"^(\d{2})(\d{2})(\d{2})(\.\d+)?$", ver)
        return ("20%s.%s.%s%s" % (m.group(1), m.group(2), m.group(3), m.group(4) or "") + rev + ep) if m else v


class Db:
    def __init__(self, d):
        self.dir = d
        self.formats, self.format_errors = {}, []
        for r in read_tsv(os.path.join(d, "version-map.tsv")) or []:
            try:
                f = Format(r)
                self.formats[f.name] = f
            except ValueError as e:
                self.format_errors.append("%s: %s" % (r.get("package", "?"), e))
        self.cve = {}
        for r in read_tsv(os.path.join(d, "cve.tsv")) or []:
            for k in [r["id"]] + [a.strip() for a in r.get("aliases", "").split(";") if a.strip()]:
                self.cve.setdefault(k, []).append(r)
        self.patches = {r["patch"]: r for r in read_tsv(os.path.join(d, "patches.tsv")) or []}
        self.history = {}
        for r in read_tsv(os.path.join(d, "port-history.tsv")) or []:
            self.history[(r["port"], r["commit"])] = r


# ---------------------------------------------------------------- catalogs and snapshots

def read_catalog(path):
    out = {}
    for line in open(path, encoding="utf-8", errors="replace"):
        if line.startswith("{"):
            p = json.loads(line)
            out[p["name"]] = (p["origin"], p["version"])
    return out


class Snapshots:
    def __init__(self, d):
        self.dir, self.cache, self.tags = d, {}, None
        os.makedirs(d, exist_ok=True)

    def catalog(self, tag):
        if tag in self.cache:
            return self.cache[tag]
        sub = os.path.join(self.dir, re.sub(r"[^A-Za-z0-9._-]", "_", tag))
        os.makedirs(sub, exist_ok=True)
        y = os.path.join(sub, "packagesite.yaml")
        if not os.path.exists(y):
            pkg = os.path.join(sub, "packagesite.pkg")
            r = subprocess.run(["curl", "-fsSL", "-m", "120", "-o", pkg, RELEASES % (tag, "packagesite.pkg")],
                               capture_output=True)
            if r.returncode != 0:
                self.cache[tag] = None
                return None
            t = subprocess.run(["tar", "-xOf", pkg, "packagesite.yaml"], capture_output=True)
            if t.returncode != 0:
                self.cache[tag] = None
                return None
            open(y, "wb").write(t.stdout)
        self.cache[tag] = read_catalog(y)
        return self.cache[tag]

    def list(self):
        """The snapshot tags of the releases (GitHub API: gh when there is a token, else curl)."""
        if self.tags is not None:
            return self.tags
        self.tags = []
        for page in range(1, 60):
            url = "repos/azsupport/ports/releases?per_page=10&page=%d" % page
            # gh (its token), else curl without one; no answer: fewer builds known, so a narrowing
            # bound only goes up (more of our builds flagged), never down
            try:
                r = subprocess.run(["gh", "api", url, "--jq", ".[].tag_name"], capture_output=True, text=True)
                names = r.stdout.split() if r.returncode == 0 else None
            except OSError:
                names = None
            if names is None:
                r = subprocess.run(["curl", "-fsS", "-m", "60", "https://api.github.com/" + url], capture_output=True, text=True)
                names = [x["tag_name"] for x in json.loads(r.stdout)] if r.returncode == 0 else None
            if names is None:
                print("build.py: the releases of azsupport/ports not listed (page %d): the snapshots before are all "
                      "known" % page, file=sys.stderr)
                break
            if not names:
                break
            self.tags += [n for n in names if snapshot(n)]
        return self.tags

    def version(self, tag, name):
        """(version of name in the snapshot tag, the snapshot read): when tag is gone (31 are
        kept a level), the oldest kept snapshot of its level after it, which has every commit
        tag had (a later build of the package: a narrowing a little wider than it could be)."""
        cat = self.catalog(tag)
        if cat is not None:
            return (cat[name][1] if name in cat else None), tag
        me = snapshot(tag)
        if not me:
            return None, None
        later = sorted((snapshot(t)[1], t) for t in self.list() if snapshot(t)[0] == me[0] and snapshot(t)[1] > me[1])
        for _, t in later:
            cat = self.catalog(t)
            if cat is not None and name in cat:
                return cat[name][1], t
        return None, None


def git(ports, *args):
    r = subprocess.run(["git", "-C", ports] + list(args), capture_output=True, text=True)
    return r.returncode, r.stdout.strip()


# ---------------------------------------------------------------- the changes

def translate_block(f, ranges):
    """The ranges of a <package> of a package of version-map.tsv: the original ones on the side
    of the old format, the translated ones on the side of the new; (ranges, problems)."""
    out, problems = [], []
    old_side, new_side = f.old_side(), f.new_side()
    for r in ranges:
        iv = Iv.of(r)
        o = iv & old_side
        nb = []
        for op, v in r[:2]:
            t = f.to_new(v)
            if t is None:
                if f.consistent(v):
                    t = v
                else:
                    problems.append("%s %s: not in the old format, and the two formats compare otherwise with it" % (op, v))
            nb.append((op, t))
        if any(t is None for _, t in nb):
            # a bound the rule cannot translate: every version of the new format flagged
            n = new_side
        else:
            n = Iv.of(nb) & new_side
        n0 = iv & new_side
        if (n.empty() and n0.empty()) or n.same(n0):
            # the translation changes nothing on the side of the new format: the range as it is
            out.append(iv)
            continue
        for x in (o, n):
            if not x.empty():
                out.append(x)
    # without the same interval twice
    uniq = []
    for iv in out:
        if not any(iv.same(u) for u in uniq):
            uniq.append(iv)
    return uniq, problems


class Builder:
    def __init__(self, a):
        self.a = a
        self.db = Db(a.db)
        self.cats = {}
        for c in a.catalog:
            lvl, path = c.split("=", 1)
            self.cats[lvl] = read_catalog(path)
        self.ours = {}
        for lvl, cat in self.cats.items():
            for n, (o, v) in cat.items():
                self.ours.setdefault(n, {"origin": o, "versions": {}})["versions"][lvl] = v
        self.snaps = Snapshots(a.snapshots or os.path.join(os.path.dirname(os.path.abspath(a.out)), "snapshots"))
        self.changes, self.kept, self.escapes, self.tests, self.notes = [], [], [], [], []
        self.firsts, self.dropped_entries, self.shorts, self.escape_of = {}, set(), {}, {}
        self._last_escape = []
        self.alias_rules = read_aliases(getattr(a, "aliases", None))
        self.alias_of, self.alias_globs = {}, []
        # our names whose aliased ranges are at an epoch of ours, and our names whose package of
        # FreeBSD of the same name is another line (a "!" name of aliases.tsv); the rows of a name
        # of ours: all those of the first regex that matches it, each with its epoch and part
        self.alias_epoch, self.not_own, self.excluded_short = {}, {}, {}
        # (our name, name of FreeBSD) -> (epoch or None, part or None) of its row
        self.alias_how = {}
        for n in sorted(self.ours):
            hit = None
            for rx, pats, why, epoch, part in self.alias_rules:
                if hit is not None and rx.pattern != hit:
                    continue
                m = rx.match(n)
                if not m:
                    continue
                hit = rx.pattern
                # the why of the row with the groups of our name (emulators/virtualbox\1\2)
                why = m.expand(why)
                if epoch is not None and part is None:
                    self.alias_epoch[n] = epoch
                for pat in pats:
                    pat = m.expand(pat)
                    if pat.startswith("!"):
                        if pat[1:] != n:
                            raise SystemExit("build.py: aliases.tsv: %s for %s: a name with ! is our own name" % (pat, n))
                        self.not_own[n] = why
                        continue
                    if any(c in pat for c in "*?[{\\"):
                        self.alias_globs.append((pat, n, why, epoch, part))
                    else:
                        self.alias_of.setdefault(pat, []).append((n, why, epoch, part))
        self.alias_seen = {}
        # (our name, n of after:<n>) -> the prefixes of its published versions
        self._prefixes = {}
        self.az = load_bundled(getattr(a, "bundled", None))
        self.bundled_by_fbsd = {}
        for b in self.az:
            for lib, (fname, _v) in b["libs"].items():
                self.bundled_by_fbsd.setdefault(fname, set()).add(lib)
        if self.az and "azsupport" in self.db.formats:
            for b in self.az:
                b["old"] = self.db.formats["azsupport"].to_old(b["version"])
        for b in self.az:
            b.setdefault("old", b["version"])
        self.az.sort(key=lambda b: (pkgver_key(b["old"]), b["level"]))

    # ------------------------------------------------ the first build with a patch

    def first_build(self, name, origin, commit, path):
        """(version, evidence) of our first build of name with commit, or (None, why)."""
        port = "/".join(path.split("/")[:2])
        firsts, ev = {}, []
        for lvl in sorted(self.cats):
            if name not in self.cats[lvl]:
                continue
            short = lvl.replace("x86-64-", "")
            row = self.db.history.get((origin, commit))
            via = origin
            if row is None and port != origin:
                row, via = self.db.history.get((port, commit)), port
            if row is None:
                return None, "%s: no row of port-history.tsv for %s at %s" % (lvl, origin, commit[:10])
            tag = (row.get(short) or "").split(" ")[0]
            if not tag:
                return None, "%s: no snapshot of %s with %s yet (port-history.tsv)" % (lvl, via, commit[:10])
            v, used = self.snaps.version(tag, name)
            if v is None:
                return None, "%s: %s not in the snapshot %s nor in a kept later one" % (lvl, name, tag)
            if via != origin:
                # the patch lives in another port (a master): ours counts only when built in the
                # same run (the same stamp) as the package of that port in the snapshot
                mname = next((n for n, (o, _v) in self.cats[lvl].items() if o == port), None)
                mv = self.snaps.version(used, mname)[0] if mname else None
                if mv is None or split_version(mv)[1] != split_version(v)[1]:
                    return None, "%s: %s in %s is not of the build of %s that has %s" % (lvl, name, used, port, commit[:10])
            ev.append("%s %s (%s%s)" % (lvl, v, used, "" if used == tag else ", %s gone" % tag))
            firsts[lvl] = v
        if not firsts:
            return None, "not in a catalog"
        # the bound: above every build without the patch of any level (the builds of the kept
        # snapshots and of the catalogs), the least build with it there
        unpatched, patched = [], []
        for lvl, f in firsts.items():
            for v in self.builds_of(name, lvl):
                (patched if cmp(v, f) >= 0 else unpatched).append(v)
        top = max(unpatched, key=pkgver_key) if unpatched else None
        cands = [v for v in patched if top is None or cmp(v, top) > 0]
        if not cands:
            return None, "no build with %s above the last one without it (%s)" % (commit[:10], top)
        found = min(cands, key=pkgver_key)
        ev.append("the last build without it %s, the first above it %s" % (top or "none known", found))
        return found, "; ".join(ev)

    def builds_of(self, name, lvl):
        """The versions of name published at the level lvl (x86-64-v3): the kept snapshots and the
        catalog."""
        key = (name, lvl)
        if not hasattr(self, "_builds"):
            self._builds = {}
        if key not in self._builds:
            short = lvl.replace("x86-64-", "")
            vs = set()
            if name in self.cats.get(lvl, {}):
                vs.add(self.cats[lvl][name][1])
            for t in self.snaps.list():
                if snapshot(t)[0] == short:
                    cat = self.snaps.catalog(t)
                    if cat and name in cat:
                        vs.add(cat[name][1])
            self._builds[key] = sorted(vs, key=pkgver_key)
        return self._builds[key]

    def fork_backports(self, tag):
        """The patch files of the fork in its release tag (freebsd-X.Y-<date>-<upstream>): the
        "Backport:" lines of the commit of its branch that the release names; None when GitHub
        has not the release or the commit."""
        if not hasattr(self, "_fork_cache"):
            self._fork_cache = {}
        if tag not in self._fork_cache:
            r = subprocess.run(["gh", "api", "repos/azsupport/php-src/releases/tags/%s" % tag, "--jq", ".body"],
                               capture_output=True, text=True)
            m = re.search(r"Branch commit[^\n]*?/commit/([0-9a-f]{40})", r.stdout) if r.returncode == 0 else None
            files = None
            if m:
                c = subprocess.run(["gh", "api", "repos/azsupport/php-src/commits/%s" % m.group(1), "--jq",
                                    ".commit.message"], capture_output=True, text=True)
                if c.returncode == 0:
                    files = set(re.findall(r"^Backport:\s*(\S+)", c.stdout, re.M))
            self._fork_cache[tag] = files
        return self._fork_cache[tag]

    def php_first_build(self, name, branch, patch_file):
        """(version, evidence) of our first build of name (a package of PHP branch X.Y) with the
        patch of the fork patch_file, or (None, why): the first commit of the ports whose
        lang/phpXY takes a release of the fork (DISTNAME php-<v>-fbsd-<date>-<upstream>) whose
        branch commit lists it (Backport:), then the first build of lang/phpXY with that commit
        (port-history.tsv) and ours of the same build. A release GitHub no longer has counts as
        one without it: the first build found is then a later one."""
        port = "lang/php" + branch.replace(".", "")
        rc, log = git(self.a.ports, "log", "--reverse", "--format=%H", "HEAD", "--", port + "/distinfo")
        if rc != 0 or not log:
            return None, "no history of %s/distinfo" % port
        gone = []
        for c in log.split():
            rc, d = git(self.a.ports, "show", "%s:%s/distinfo" % (c, port))
            # the day of the release: YYYYMMDD, YYMMDD since 07.12.2026 (freebsd-5.6-261207-4b327540)
            m = re.search(r"php-[0-9.]+-fbsd-(\d{8}|\d{6})-([0-9a-f]{8})\.tar", d)
            if not m:
                continue
            tag = "freebsd-%s-%s-%s" % (branch, m.group(1), m.group(2))
            files = self.fork_backports(tag)
            if files is None:
                gone.append(tag)
                continue
            if patch_file in files:
                v, why = self.first_build(name, self.ours[name]["origin"], c, port + "/distinfo")
                return (v, "%s lists it, in %s at %s; %s" % (tag, port, c[:10], why)) if v else (None, why)
        return None, "no release of the fork in %s lists %s%s" % (
            port, patch_file, " (not on GitHub any more: %s)" % ", ".join(gone[-3:]) if gone else "")

    def patch_first(self, p, name, origin):
        """(commit-like key, version) or (None, why) for the patch p of patches.tsv."""
        row = self.db.patches.get(p, {})
        added = (row.get("added") or "").split()
        if p.startswith("ports:"):
            path = p[len("ports:"):]
            rc, out = git(self.a.ports, "ls-tree", "HEAD", "--", path)
            if rc != 0 or not out:
                return None, "%s is not in the tree" % path
            full, note = "", ""
            if added:
                rc, full = git(self.a.ports, "rev-parse", "--verify", "-q", added[0] + "^{commit}")
                if rc != 0 or git(self.a.ports, "merge-base", "--is-ancestor", full, "HEAD")[0] != 0:
                    full = ""
            if not full:
                # the commit of patches.tsv is not in the history (rewritten 26.11.2026, or none):
                # the commit that brought the file as it is into the tree
                rc, full = git(self.a.ports, "log", "--diff-filter=A", "-1", "--format=%H", "HEAD", "--", path)
                if rc != 0 or not full:
                    return None, "%s: no commit in the history brings it" % p
                note = " (the commit that added the file; patches.tsv: %s)" % (added[0] if added else "none")
            v, why = self.first_build(name, origin, full, path)
            return (v, "%s%s: %s" % (full[:10], note, why)) if v else (None, why)
        if p.startswith("php-src:"):
            m = re.match(r"^php-src:freebsd/patches/(\d+\.\d+)/([^/]+)$", p)
            if not m:
                return None, "%s: not a patch of a PHP branch of the fork" % p
            v, why = self.php_first_build(name, m.group(1), m.group(2))
            return (v, "%s: %s" % (m.group(2), why)) if v else (None, why)
        if p.startswith("freebsd-ports:"):
            v, why = self.official_first_build(name, p[len("freebsd-ports:"):])
            return (v, "%s: %s" % (p, why)) if v else (None, why)
        return None, "%s: a patch of an unknown kind" % p

    def pins(self):
        """[(commit of the ports, the commit of freebsd-ports pinned there)], oldest first: the
        history of ports_commit= of tools/build.sh."""
        if not hasattr(self, "_pins"):
            rc, log = git(self.a.ports, "log", "--reverse", "--format=commit %H", "-p", "HEAD", "--", "tools/build.sh")
            out, cur = [], None
            for line in log.split("\n"):
                if line.startswith("commit "):
                    cur = line.split()[1]
                m = re.match(r'^\+ports_commit="([0-9a-f]{40})"', line)
                if m and cur:
                    out.append((cur, m.group(1)))
            self._pins = out
        return self._pins

    def official_first_build(self, name, path):
        """(version, evidence) of our first build of name with the file path of the official
        ports (files/ of a port of FreeBSD), or (None, why): when every commit of freebsd-ports
        ever pinned in tools/build.sh has the file, every build of ours has it, and the first is
        the oldest known build of the package (kept snapshots, catalogs; those before them are
        older still and stay flagged)."""
        if not hasattr(self, "_raw"):
            self._raw = {}
        pins = self.pins()
        if not pins:
            return None, "no pin of freebsd-ports in the history of tools/build.sh"
        missing = []
        for _c, pin in pins:
            if (pin, path) not in self._raw:
                r = subprocess.run(["curl", "-fsI", "-m", "60", "-o", "/dev/null", "-w", "%{http_code}",
                                    "https://raw.githubusercontent.com/freebsd/freebsd-ports/%s/%s" % (pin, path)],
                                   capture_output=True, text=True)
                self._raw[(pin, path)] = r.stdout.strip()
            if self._raw[(pin, path)] != "200":
                missing.append("%s (%s)" % (pin[:10], self._raw[(pin, path)] or "no answer"))
        if missing:
            return None, "not at every pin of ours (%s): the first build after its pin is not found yet" % ", ".join(missing)
        known = [v for lvl in sorted(self.cats) for v in self.builds_of(name, lvl)]
        if not known:
            return None, "no known build of %s" % name
        first = min(known, key=pkgver_key)
        return first, "in the official port at all %d pins of ours since %s (ports %s): the oldest known build %s" % (
            len(pins), pins[0][1][:10], pins[0][0][:10], first)

    # ------------------------------------------------ what our db says of an entry

    def keys_of(self, name):
        info = self.ours.get(name)
        keys = {info["origin"]} if info else set()
        m = re.match(r"^(?:apache24-)?php(\d)(\d)(?:-.*)?$", name)
        if m and not re.search(r"-phpmyadmin(\d\d)?$", name):
            keys.add("php:%s.%s" % (m.group(1), m.group(2)))
        return keys

    def cve_status(self, c, keys):
        rows = [r for r in self.db.cve.get(c, []) if r["package"] in keys]
        return rows, sorted({r["status"] or "(empty)" for r in rows})

    def narrowing(self, e, name, ivs, keys=None):
        """None (no change) or (first, why, evidence, where) for the entry e, our package name and
        its ranges ivs (intervals)."""
        info = self.ours[name]
        keys = keys or self.keys_of(name)
        flagged = [lvl for lvl, v in sorted(info["versions"].items()) if any(iv.has(v) for iv in ivs)]
        if not flagged:
            return None
        where = ", ".join("%s %s" % (lvl, info["versions"][lvl]) for lvl in flagged)
        if not e["cves"]:
            self.kept.append((e, name, where, "the entry names no CVE"))
            return None
        pats_all, reasons, na = set(), [], []
        for c in e["cves"]:
            rows, st = self.cve_status(c, keys)
            if not rows:
                self.kept.append((e, name, where, "%s: no row of cve.tsv for %s" % (c, ", ".join(sorted(keys)))))
                return None
            if st == ["not-affected"]:
                # reviewed: our package has not the code of it (cve.tsv, note); no build to wait for
                na.append(c)
                continue
            if st != ["patched"]:
                self.kept.append((e, name, where, "%s: %s for %s" % (c, ", ".join(st), ", ".join(sorted(keys)))))
                return None
            pats = sorted({p.strip() for r in rows for p in r["patch"].split(";") if p.strip()})
            if not pats:
                self.kept.append((e, name, where, "%s: patched, but no patch named" % c))
                return None
            pats_all.update(pats)
            reasons.append("%s (%s)" % (c, ", ".join(re.sub(r"^ports:", "", p) for p in pats)))
        if not pats_all:
            self.kept.append((e, name, where, "every CVE not-affected (%s): no patch, no first build" % ", ".join(na)))
            return None
        if na:
            reasons.append("%s not-affected (cve.tsv)" % ", ".join(na))
        first, ev = None, []
        for p in sorted(pats_all):
            v, why = self.patch_first(p, name, info["origin"])
            if v is None:
                self.kept.append((e, name, where, "patched (%s), but no first build: %s" % ("; ".join(reasons), why)))
                return None
            ev.append(why)
            if first is None or cmp(v, first) > 0:
                first = v
        for lvl, v in info["versions"].items():
            if cmp(v, first) < 0:
                self.kept.append((e, name, where, "the published %s %s is older than the first build %s" % (lvl, v, first)))
                return None
        return first, "; ".join(reasons), "; ".join(ev), where

    def escape_ranges(self, e, name, ranges, keys=None):
        """Our stamped builds past a bound of FreeBSD with a revision (_N) of the same version
        are not flagged by pkg; with a CVE of the entry open for our package: the ranges that
        flag them (all our builds of that version), and the open CVEs."""
        keys = keys or self.keys_of(name)
        opened = [c for c in e["cves"] if "open" in self.cve_status(c, keys)[1]]
        if not opened or name not in self.ours:
            return [], []
        out = []
        for r in ranges:
            for op, v in r[:2]:
                ver, rev, ep = split_version(v)
                if op in ("lt", "le", "eq") and rev and rev[1:].isdigit() and int(rev[1:]) < STAMP_MIN:
                    b = [("ge", "%s_%d%s" % (ver, STAMP_MIN, ep)), ("le", "%s_99999999%s" % (ver, ep))]
                    if b not in out:
                        out.append(b)
        return out, opened

    def prefixes(self, name, k):
        """The first k components of the versions of our package name in the catalogs (its builds
        published now, on each level), for a row of aliases.tsv with after:<k>: sorted, once each."""
        if (name, k) not in self._prefixes:
            out = set()
            for v in self.ours.get(name, {}).get("versions", {}).values():
                comps = split_version(v)[0].split(".")
                if len(comps) > k:
                    out.add(".".join(comps[:k]))
            self._prefixes[(name, k)] = sorted(out, key=pkgver_key)
        return self._prefixes[(name, k)]

    def their_epoch(self, fname):
        """The epoch of the package of FreeBSD fname: the one every bound of its entries has
        (ImageMagick6: 1), else 0 (none, or mixed as those of nginx-devel)."""
        if not hasattr(self, "_their_epoch"):
            eps = {}
            for e in self.entries:
                for p in e["packages"]:
                    for n in p["names"]:
                        for r in p["ranges"]:
                            for _op, v in r:
                                eps.setdefault(n, set()).add(split_version(v)[2])
            self._their_epoch = {n: int(list(x)[0][1:]) if len(x) == 1 and list(x)[0] else 0 for n, x in eps.items()}
        return self._their_epoch.get(fname, 0)

    def their_version(self, name, fname, v):
        """The version of the package of FreeBSD fname that a version v of our name stands for (the
        cases of check.sh): the same; for an alias at an epoch of ours, v at the epoch of theirs; for
        an alias with after:<k>, the part of v after its first k components at the epoch of theirs
        (None: v has no such part, or its first k components are none of the published ones, the
        only ones its ranges are given to)."""
        ep_, pt_ = self.alias_how.get((name, fname), (None, None))
        ver, rev, _ep = split_version(v)
        if pt_ is not None:
            comps = ver.split(".")
            if len(comps) <= pt_ or ".".join(comps[:pt_]) not in self.prefixes(name, pt_):
                return None
            te = self.their_epoch(fname)
            return ".".join(comps[pt_:]) + rev + (",%d" % te if te else "")
        if ep_ is not None:
            return with_epoch(v, self.their_epoch(fname))
        return v

    # ------------------------------------------------ one package of ours in one entry

    def target(self, e, name, ranges, kind0, why0):
        """The ranges of our package name in the entry e from the ranges of FreeBSD (lists of
        bounds): translated (a version format of ours), narrowed or dropped (our patches),
        flagged (a CVE open for us past a bound with a revision). -> (ivs, kinds, reason, short)."""
        kinds = [kind0] if kind0 else []
        reasons = [why0] if why0 else []
        shorts = [why0] if why0 else []
        keys = self.keys_of(name)
        esc_r, opened = self.escape_ranges(e, name, ranges, keys)
        if esc_r:
            kinds.append("flagged")
            reasons.append("%s open for %s in our db, and our builds of %s have a build stamp past the revision of "
                           "FreeBSD" % (", ".join(opened), ", ".join(sorted(keys)),
                                        ", ".join(sorted({b[0][1].split("_")[0] for b in esc_r}))))
            shorts.append("flagged: %s open for us; our builds of the version of the bound (their revision is the "
                          "build stamp) flagged too" % ", ".join(opened))
        self._last_escape = [(r[0][1], r[1][1]) for r in esc_r]
        allr = ranges + esc_r
        if name in self.db.formats:
            f = self.db.formats[name]
            ivs, problems = translate_block(f, allr)
            before = [Iv.of(r) for r in allr]
            if not (len(ivs) == len(before) and all(x.same(y) for x, y in zip(ivs, before))):
                kinds.append("translated")
                reasons.append("the version format of %s changed (%s -> %s): the original ranges on the side of the "
                               "old format, translated by the rule of version-map.tsv on the side of the new (split at "
                               "%s)%s" % (name, f.old, f.new, f.split, "; PROBLEM: " + "; ".join(problems) if problems else ""))
                shorts.append("translated: our version format of %s changed (%s became %s): the ranges of FreeBSD for "
                              "the old format (%s %s), the same translated for the new" % (
                                  name, f.old, f.new, "from" if f.new_below else "below", f.split))
            return ivs, kinds, "; ".join(reasons), "; ".join(shorts), None, problems
        ivs = [Iv.of(r) for r in allr]
        first = None
        if name in self.ours and not esc_r:
            nr = self.narrowing(e, name, ivs, keys)
            if nr is not None:
                first, why, ev, where = nr
                cut = Iv(hi=first, hi_inc=False)
                ivs = [x for x in (iv & cut for iv in ivs) if not x.empty()]
                k = "narrowed" if ivs else "dropped"
                kinds.append(k)
                reasons.append("all CVEs closed by our patches for %s: %s; our first build with them: %s (%s); flagged "
                               "before: %s" % (", ".join(sorted(keys)), why, first, ev, where))
                shorts.append("%s: closed by our patches: %s; in our builds of %s from %s on, the first with them on "
                              "every level" % (k, why, name, first))
        return ivs, kinds, "; ".join(reasons), "; ".join(shorts), first, []

    def excluded(self, name, ranges):
        """The ranges of the package of FreeBSD of our name <name>, another line of the software
        (a "!" name of aliases.tsv), without the versions of our epoch -> (ivs, reason, short); ivs
        None when no range has one of them."""
        ep = self.alias_epoch.get(name, 0)
        w = epoch_window(ep)
        before = [Iv.of(r) for r in ranges]
        out = []
        for iv in before:
            parts = [iv & Iv(lo=w.hi, lo_inc=True)]
            if w.lo is not None:
                parts.insert(0, iv & Iv(hi=w.lo, hi_inc=False))
            out += [x for x in parts if not x.empty()]
        if len(out) == len(before) and all(x.same(y) for x, y in zip(out, before)):
            return None, "", ""
        src = " ".join(sorted(self.alias_seen.get(name, ()))) or "its aliases"
        why = ("%s of FreeBSD is another line than our %s (%s): its ranges without the versions of our epoch %d, "
               "which the entries of %s judge" % (name, name, self.not_own[name], ep, src))
        short = ("excluded: %s of FreeBSD is another line than ours (%s); ours, at the epoch %d, is judged by "
                 "the entries of the package of FreeBSD it stands for" % (name, self.not_own[name], ep))
        return out, why, short

    def bundled(self, e, fname, ranges):
        """The azsupport builds whose bundled library (its package name of FreeBSD fname) is in
        the ranges: intervals of the versions of azsupport (in its old format, then translated),
        less the builds that have our patches of all the CVEs of the entry."""
        libs = sorted(self.bundled_by_fbsd.get(fname, ()))
        ivs_lib = [Iv.of(r) for r in ranges]
        bad = []
        for b in self.az:
            lv = next((b["libs"][x][1] for x in libs if x in b["libs"]), None)
            bad.append(lv is not None and any(iv.has(lv) for iv in ivs_lib))
        if not any(bad):
            return None
        first, why_n = None, ""
        keys = {"azsupport:%s" % x for x in libs}
        if e["cves"] and "azsupport" in self.ours:
            sts = [self.cve_status(c, keys) for c in e["cves"]]
            if all(rows and st in (["patched"], ["not-affected"]) for rows, st in sts) and any(
                    st == ["patched"] for _r, st in sts):
                pats = sorted({p.strip() for rows, _st in sts for r in rows for p in r["patch"].split(";") if p.strip()})
                firsts = [self.patch_first(p, "azsupport", "azsupport/azsupport") for p in pats]
                if pats and all(v for v, _w in firsts):
                    first = max((v for v, _w in firsts), key=pkgver_key)
                    fo = self.db.formats["azsupport"].to_old(first) if "azsupport" in self.db.formats else first
                    bad = [x and cmp(b["old"], fo) < 0 for x, b in zip(bad, self.az)]
                    why_n = "; narrowed by our patches (%s) from the build %s on (%s)" % (
                        ", ".join(re.sub(r"^ports:", "", p) for p in pats), first, "; ".join(w for _v, w in firsts))
                else:
                    why_n = "; patched, but no first build: %s" % "; ".join(w for v, w in firsts if not v)
        if not any(bad):
            return [], "dropped", "the bundled %s: every build with it in range has our patches%s" % (fname, why_n), first
        old_ivs, lo = [], None
        for i, b in enumerate(self.az):
            if bad[i] and lo is None:
                lo = "" if i == 0 else b["old"]
            if not bad[i] and lo is not None:
                old_ivs.append(Iv(lo=lo or None, lo_inc=True, hi=b["old"], hi_inc=False))
                lo = None
        if lo is not None:
            old_ivs.append(Iv(lo=lo or None, lo_inc=True))
        versions = sorted({(b["libs"][x][1]) for b in self.az for x in libs if x in b["libs"]}, key=pkgver_key)
        hit = sorted({b["libs"][x][1] for b, bb in zip(self.az, bad) if bb for x in libs if x in b["libs"]}, key=pkgver_key)
        why = "the bundled library %s of azsupport (%s): %s in range in the builds %s%s" % (
            ", ".join(libs), fname, ", ".join(hit), show_ranges(old_ivs), why_n)
        ranges_az = [iv.bounds() for iv in old_ivs]
        if "azsupport" in self.db.formats:
            ivs, problems = translate_block(self.db.formats["azsupport"], ranges_az)
        else:
            ivs, problems = old_ivs, []
        return ivs, "bundled", why, first

    # ------------------------------------------------ the file

    def run(self, flat, source):
        entries = parse(flat)
        self.entries = entries
        repl = []
        counts = {k: 0 for k in ("translated", "narrowed", "dropped", "aliased", "bundled", "flagged", "excluded")}
        for e in entries:
            named = {n for p in e["packages"] for n in p["names"]}
            new_blocks, extra, touched, dropped_all = [], [], False, True
            # (our name, the <package> of FreeBSD) -> (epoch, part) of the alias that gave it
            how_of = {}
            for p in e["packages"]:
                ours = [n for n in p["names"] if n in self.ours or n in self.db.formats]
                pats = [x for x in p["names"] if any(c in x for c in "*?[{\\")]
                pattern_hits = [n for n in self.ours if pats and n not in p["names"] and any(matches(x, n) for x in pats)]
                for n in pattern_hits:
                    if n in self.db.formats or any(affected({"packages": [p]}, n, v) for v in self.ours[n]["versions"].values()):
                        self.notes.append("%s: %s matches a pattern of the entry (%s): not split, left as it is" % (
                            e["vid"], n, ", ".join(p["names"])))
                plan = {}
                for n in ours:
                    if n in self.not_own:
                        # the package of FreeBSD of our name is another line: its ranges without ours
                        ivs, why, short = self.excluded(n, p["ranges"])
                        if ivs is not None:
                            plan[n] = ("excluded", ivs, why, [], ["excluded"])
                            # apart from those of the alias of the same name in this entry
                            self.excluded_short[(e["vid"], n)] = short
                        continue
                    ivs, kinds, why, short, first, problems = self.target(e, n, p["ranges"], "", "")
                    if not kinds:
                        continue
                    kind = "dropped" if "dropped" in kinds else ("narrowed" if "narrowed" in kinds else kinds[-1])
                    plan[n] = (kind, ivs, why, problems, kinds)
                    self.escape_of[(e["vid"], n)] = self._last_escape
                    self.shorts[(e["vid"], n)] = short
                    if first:
                        self.firsts[(e["vid"], n)] = first
                # the packages of ours named otherwise in FreeBSD, and the libraries in azsupport
                for fname in p["names"]:
                    al = list(self.alias_of.get(fname, [])) + [(a, w, ep_, pt_) for pat, a, w, ep_, pt_ in self.alias_globs
                                                               if matches(pat, fname)]
                    for a, w, ep_, pt_ in al:
                        # also when the entry names ours itself: its ranges and those of the name of
                        # FreeBSD both apply (never fewer)
                        if any(x[0] == a and x[1] is p for x in extra):
                            continue
                        self.alias_seen.setdefault(a, set()).add(fname)
                        # once for the same ranges: two <package> of the entry with the same ranges
                        # (ImageMagick7 and ImageMagick7-nox11 of FreeBSD, the flavours of one port)
                        # would give ours two, and pkg audit lists the entry twice for it
                        # (pkg_audit_add_entry of libpkg/pkg_audit.c adds an issue a <package>)
                        self.alias_how[(a, fname)] = (ep_, pt_)
                        if any(x[0] == a and x[1]["ranges"] == p["ranges"] and how_of.get((a, id(x[1]))) == (ep_, pt_)
                               for x in extra):
                            continue
                        rr, wa = p["ranges"], "%s of FreeBSD stands for our %s (%s)" % (fname, a, w)
                        if pt_ is not None:
                            pres = self.prefixes(a, pt_)
                            rr = after_ranges(rr, pres, ep_ or 0)
                            wa += ", its ranges for the part of our version after its first %d components, in our " \
                                  "builds of %s%s" % (pt_, ", ".join(pres) or "none", ", at our epoch %d" % ep_ if ep_ else "")
                        elif ep_ is not None:
                            rr = epoch_ranges(rr, ep_)
                            wa += ", its ranges at our epoch %d" % ep_
                        if pt_ is not None and not rr:
                            continue
                        ivs, kinds, why, short, first, problems = self.target(e, a, rr, "aliased", wa)
                        # a second <package> of the same name of ours in the entry (another row): the
                        # escapes of both
                        prev = self.escape_of.get((e["vid"], a)) if any(x[0] == a for x in extra) else None
                        self.escape_of[(e["vid"], a)] = self._last_escape if prev is None else \
                            prev + [x for x in self._last_escape if x not in prev]
                        how_of[(a, id(p))] = (ep_, pt_)
                        extra.append((a, p, ivs, kinds, why, short, first, problems))
                    if fname in self.bundled_by_fbsd and "azsupport" not in named and not any(x[0] == "azsupport" for x in extra):
                        bd = self.bundled(e, fname, p["ranges"])
                        if bd is not None:
                            ivs, kind, why, first = bd
                            extra.append(("azsupport", p, ivs, [kind] if kind == "bundled" else ["bundled", kind],
                                          why, "%s: %s" % (kind, why), first, []))
                if not plan:
                    new_blocks.append(None)
                    dropped_all = False
                    continue
                touched = True
                new_blocks.append(plan)
                if any(k != "dropped" for k, _i, _w, _p, _k in plan.values()) or set(p["names"]) - set(plan):
                    dropped_all = False
            if not touched and not extra:
                continue
            for p, plan in zip(e["packages"], new_blocks):
                if not plan:
                    continue
                for n, (kind, ivs, why, problems, kinds) in plan.items():
                    for k in kinds:
                        counts[k] += 1
                    self.changes.append({"vid": e["vid"], "topic": e["topic"], "package": n, "kind": "+".join(kinds),
                                         "ivs": ivs, "first": self.firsts.get((e["vid"], n)),
                                         "escape": [] if kind == "excluded" else self.escape_of.get((e["vid"], n), []),
                                         "bounds": [v for r in p["ranges"] for _op, v in r],
                                         "before": show_ranges([Iv.of(r) for r in p["ranges"]]),
                                         "after": show_ranges(ivs), "reason": why, "problems": problems})
            for a, p, ivs, kinds, why, short, first, problems in extra:
                for k in kinds:
                    counts[k] += 1
                self.shorts[(e["vid"], a)] = short
                if first:
                    self.firsts[(e["vid"], a)] = first
                self.changes.append({"vid": e["vid"], "topic": e["topic"], "package": a, "kind": "+".join(kinds),
                                     "ivs": ivs, "first": first, "from": p["names"], "how": how_of.get((a, id(p))),
                                     "ranges": p["ranges"],
                                     "escape": self.escape_of.get((e["vid"], a), []) if a != "azsupport" else [],
                                     "bounds": [v for r in p["ranges"] for _op, v in r],
                                     "before": "(%s) %s" % (", ".join(p["names"]), show_ranges([Iv.of(r) for r in p["ranges"]])),
                                     "after": show_ranges(ivs), "reason": why, "problems": problems})
            if touched and dropped_all and not extra:
                self.dropped_entries.add(e["vid"])
                note = comment("aZsupport.com: the entry %s dropped: %s" % (e["vid"], "; ".join(
                    self.shorts.get((c["vid"], c["package"]), c["kind"]) for c in self.changes if c["vid"] == e["vid"])))
                repl.append((e["start"], e["end"], note))
                continue
            for p, plan in zip(e["packages"], new_blocks):
                if plan:
                    repl.append((p["start"], p["end"], self.block_text(flat, p, plan, e["vid"])))
            if extra:
                last = e["packages"][-1]
                adds = [self.extra_text(flat, last, a, ivs, e["vid"], short) for a, p, ivs, kinds, why, short, first, pr in extra]
                adds = [x for x in adds if x]
                if adds:
                    repl.append((last["end"], last["end"], "".join(adds)))
        out = flat
        for s_, t, new in sorted(repl, key=lambda x: (x[0], x[1]), reverse=True):
            out = out[:s_] + new + out[t:]
        # our note after the comment of the copyright of vuxml, which stays the first lines
        i = out.find("<!--")
        j = out.find("-->", i) + 3 if i >= 0 else -1
        if i < 0 or j < 3:
            raise SystemExit("build.py: no comment of the copyright in the vuxml")
        head = ("\n<!--\nThe vuxml of FreeBSD (%s) as aZBSD.com (https://azbsd.com), aZsupport.com (https://azsupport.com) publishes it for the\n"
                "packages of azsupport/ports (https://github.com/azsupport/ports, tools/vuxml/build.py): the entries\n"
                "of FreeBSD as they are, but for %d packages of %d entries changed or added here, each with a\n"
                "comment \"aZsupport.com: ...\" beside it: translated (a package whose version format changed: both\n"
                "formats judged), narrowed or dropped (a package all of whose CVEs our patches close: the versions\n"
                "from our first build with the patches left out), aliased (a package of ours named otherwise in\n"
                "FreeBSD), bundled (the builds of azsupport whose bundled library is in range), flagged (a CVE open\n"
                "for us past a bound with the revision of FreeBSD). Built %s.\n-->" % (
                    source.replace("--", "-"), len(self.changes), len({c["vid"] for c in self.changes}),
                    datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")))
        out = out[:j] + head + out[j:]
        self.counts = counts
        return out

    def block_text(self, flat, p, plan, vid):
        """The new text of the <package> p: its other names as they were, then a <package> of
        each of ours that changed (or a comment for one dropped)."""
        ls = flat.rfind("\n", 0, p["start"]) + 1
        ind = re.match(r"[ \t]*", flat[ls:p["start"]]).group(0)
        sub = ind + ("\t" if "\t" in ind else "  ")
        rest = p["raw"]
        for n in plan:
            rest = re.sub(r"[ \t]*<name>\s*%s\s*</name>[ \t]*\n?" % re.escape(esc(n)), "", rest, count=1)
        parts = []
        if NAME.search(rest):
            parts.append(rest)
        for n, (kind, ivs, why, problems, kinds) in plan.items():
            short = self.excluded_short.get((vid, n), kind) if kind == "excluded" else self.shorts.get((vid, n), kind)
            if kind == "dropped":
                parts.append(comment("aZsupport.com: %s left out of this entry: %s" % (n, short)))
                continue
            lines = ["<package>", sub + comment("aZsupport.com: " + short), sub + "<name>%s</name>" % esc(n)]
            lines += [sub + iv.xml() for iv in ivs]
            lines.append(ind + "</package>")
            parts.append("\n".join(lines))
        return ("\n" + ind).join(parts)

    def extra_text(self, flat, last, name, ivs, vid, short=None):
        """A <package> of ours added after the last <package> of the entry (an alias, the
        libraries of azsupport), with its own reason (two of one name in an entry: imagemagick67,
        from ImageMagick7 and from ImageMagick6); nothing when no range is left."""
        ls = flat.rfind("\n", 0, last["start"]) + 1
        ind = re.match(r"[ \t]*", flat[ls:last["start"]]).group(0)
        sub = ind + ("\t" if "\t" in ind else "  ")
        if short is None:
            short = self.shorts.get((vid, name), "")
        if not ivs:
            return "\n" + ind + comment("aZsupport.com: %s: nothing left to flag: %s" % (name, short))
        lines = ["", ind + "<package>", sub + comment("aZsupport.com: " + short), sub + "<name>%s</name>" % esc(name)]
        lines += [sub + iv.xml() for iv in ivs]
        lines.append(ind + "</package>")
        return "\n".join(lines)


def pkgver_key(v):
    """A sort key in the order of pkg (pkgver.cmp)."""
    import functools
    return functools.cmp_to_key(pkgver.cmp)(v)


def with_epoch(v, epoch):
    """The version v at the epoch <epoch> (0: none) in place of its own: 1.31.10 at 4 is 1.31.10,4."""
    ver, rev, _ep = split_version(v)
    return ver + rev + (",%d" % epoch if epoch else "")


def epoch_window(epoch):
    """The versions of the epoch <epoch>: from 0,<epoch> (none below for 0) to below 0,<epoch + 1>."""
    return Iv(lo="0,%d" % epoch if epoch else None, lo_inc=True, hi="0,%d" % (epoch + 1), hi_inc=False)


def epoch_ranges(ranges, epoch):
    """The ranges (lists of bounds) of a package of FreeBSD for ours at <epoch>: the first two bounds
    of each (those pkg reads) at that epoch, within the versions of the epoch."""
    out = []
    for r in ranges:
        iv = Iv.of([(op, with_epoch(v, epoch)) for op, v in r[:2]]) & epoch_window(epoch)
        if not iv.empty():
            out.append(iv.bounds())
    return out


def next_prefix(pre):
    """The least version above every version that has the prefix pre: its last component one
    more (7.1.2.37 -> 7.1.2.38)."""
    m = re.match(r"^(.*?)([0-9]+)$", pre)
    if not m:
        raise SystemExit("build.py: aliases.tsv: the prefix %s does not end in a number" % pre)
    return m.group(1) + str(int(m.group(2)) + 1)


def after_ranges(ranges, prefixes, epoch):
    """The ranges (lists of bounds) of a package of FreeBSD whose version is the part of ours after
    a prefix (after:<n> of aliases.tsv), for each prefix of ours: each bound X, its epoch left out,
    as <prefix>.X at our epoch, within the versions of that prefix (from it to below
    next_prefix): <lt>6.9.13.63,1</lt> is <ge>7.1.2.37</ge><lt>7.1.2.37.6.9.13.63</lt>."""
    out = []
    ep = ",%d" % epoch if epoch else ""
    for pre in prefixes:
        win = Iv(lo=pre + ep, lo_inc=True, hi=next_prefix(pre) + ep, hi_inc=False)
        for r in ranges:
            bs = []
            for op, v in r[:2]:
                ver, rev, _e = split_version(v)
                bs.append((op, "%s.%s%s%s" % (pre, ver, rev, ep)))
            iv = Iv.of(bs) & win
            if not iv.empty() and iv.bounds() not in out:
                out.append(iv.bounds())
    return out


def read_aliases(path):
    """[(regex of our names, [patterns of FreeBSD names with \\1..., "!<our name>" for another line
    of FreeBSD of our name], why, epoch or None, part or None)] of tools/vuxml/aliases.tsv; part: n
    of after:<n>, the components of our version before the version of FreeBSD."""
    out = []
    if not path or not os.path.exists(path):
        return out
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line or line.startswith("#"):
            continue
        f = line.split("\t")
        if len(f) >= 2:
            ep = f[3].strip() if len(f) > 3 else ""
            if ep and not ep.isdigit():
                raise SystemExit("build.py: aliases.tsv: the epoch %r of %s is not a number" % (ep, f[0]))
            pt = f[4].strip() if len(f) > 4 else ""
            m = re.match(r"^after:([1-9][0-9]*)$", pt)
            if pt and not m:
                raise SystemExit("build.py: aliases.tsv: the part %r of %s is not after:<n>" % (pt, f[0]))
            out.append((re.compile(f[0]), f[1].split(), f[2] if len(f) > 2 else "", int(ep) if ep else None,
                        int(m.group(1)) if m else None))
    return out


def load_bundled(path):
    """The builds of azsupport and their libraries (tools/vuxml/azsupport-libs.py):
    [{level, version, release, libs: {name: (package of FreeBSD, version)}}]."""
    out = []
    if not path or not os.path.exists(path):
        return out
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line or line.startswith("#") or line.startswith("level\t"):
            continue
        f = line.split("\t")
        if len(f) < 5:
            continue
        libs = {}
        for x in f[4].split():
            n, _, pv = x.partition("=")
            m = re.match(r"^(.+)-([^-]+)$", pv)
            if m:
                libs[n] = (m.group(1), m.group(2))
        out.append({"level": f[0], "version": f[1], "sha256": f[2], "release": f[3], "libs": libs})
    return out


def date_shift(ymd, days):
    d = datetime.date(int(ymd[:4]), int(ymd[4:6]), int(ymd[6:8])) + datetime.timedelta(days=days)
    return d.strftime("%Y%m%d")


def old_like(f, ymd, hotfix=""):
    """A version in the old format of f with the date ymd (YYYYMMDD)."""
    ver = f.old
    if re.search(r"\d{4}\.\d{2}\.\d{2}", ver):
        return re.sub(r"\d{4}\.\d{2}\.\d{2}(\.\d+)?", "%s.%s.%s%s" % (ymd[:4], ymd[4:6], ymd[6:8], hotfix), ver)
    return re.sub(r"\d{8}", ymd, ver)


def date_of(f, v):
    ver = split_version(v)[0]
    m = re.search(r"(\d{4})\.(\d{1,2})\.(\d{1,2})", ver)
    if m:
        return "%s%02d%02d" % (m.group(1), int(m.group(2)), int(m.group(3)))
    m = re.search(r"(?<!\d)(\d{8})(?!\d)", ver)
    return m.group(1) if m else None


STAMP = "26120800"


def cases_for_format(f, entries):
    """Versions of the package f in both formats around every date bound of its entries and
    around its own version: (version, equivalent old-format version)."""
    dates, plain = {date_of(f, f.old)}, set()
    for e in entries:
        for p in e["packages"]:
            if any(matches(n, f.name) for n in p["names"]):
                for r in p["ranges"]:
                    for _op, v in r:
                        d = date_of(f, v)
                        if d:
                            dates.add(d)
                        else:
                            # a bound of FreeBSD's kind (procmail 3.22_10): it and its version
                            plain.update({v, split_version(v)[0] + split_version(v)[2]})
    out = [(v, v) for v in sorted(plain)]
    for d in sorted(x for x in dates if x):
        for k in (-1, 0, 1):
            o = old_like(f, date_shift(d, k))
            for v in (o, o + "_" + STAMP, o + "_1"):
                out.append((v, v))
                n = f.to_new(v)
                if n:
                    out.append((n, v))
    return out


def synthetic(f):
    """Entries of every shape of range for f, its date bounds a year before and at its own
    date, and a bound of FreeBSD's kind without the date: (vuxml text, entries)."""
    d1 = date_of(f, f.old)
    d0 = date_shift(d1, -365)
    a, b = old_like(f, d0), old_like(f, d1)
    shapes = [("lt", [("lt", b)]), ("le", [("le", b)]), ("gt", [("gt", a)]), ("ge", [("ge", a)]),
              ("eq", [("eq", b)]), ("ge+lt", [("ge", a), ("lt", b)]), ("gt+le", [("gt", a), ("le", b)]),
              ("rev", [("lt", b + "_5")]), ("any", [])]
    vulns = []
    for i, (label, bounds) in enumerate(shapes):
        vid = "00000000-0000-0000-%04d-%s" % (i, hashlib.md5(f.name.encode()).hexdigest()[:12])
        rng = "<range>%s</range>" % "".join("<%s>%s</%s>" % (op, v, op) for op, v in bounds)
        vulns.append('  <vuln vid="%s">\n    <topic>%s -- test %s</topic>\n    <affects>\n      <package>\n'
                     '\t<name>%s</name>\n\t%s\n      </package>\n    </affects>\n    <description><body xmlns='
                     '"http://www.w3.org/1999/xhtml"><p>test</p></body></description>\n    <references>'
                     '<url>https://azsupport.com</url></references>\n    <dates><discovery>2026-12-07</discovery>'
                     '<entry>2026-12-07</entry></dates>\n  </vuln>\n' % (vid, f.name, label, f.name, rng))
    return vulns


def bundled_vids(changes, name, v):
    return {c["vid"] for c in changes if c["package"] == name and "bundled" in c["kind"] and
            any(iv.has(v) for iv in c.get("ivs", []))}


# phpMyAdmin 4.9 of ours: php56-phpmyadmin49 (php56-phpmyadmin until 07.12.2026)
PMA49 = ("php56-phpmyadmin49", "php56-phpmyadmin")


def synthetic_more(b):
    """Synthetic entries for the libraries bundled in azsupport (one of a library whose version
    changed among the known builds, one that every build has in range, one that none has) and for
    an alias with a bound past a revision of FreeBSD and a CVE open for us (php56-phpmyadmin49)."""
    out = []
    vers = {}
    for bb in b.az:
        for lib, (fname, v) in bb["libs"].items():
            vers.setdefault(fname, set()).add(v)
    changed = sorted((f for f, vs in vers.items() if len(vs) > 1))
    shapes = []
    if changed:
        f = changed[0]
        shapes.append((f, [("lt", max(vers[f], key=pkgver_key))], ""))
    if "libxml2" in vers:
        shapes.append(("libxml2", [("lt", "2.99")], ""))
    if "curl" in vers:
        shapes.append(("curl", [("lt", "8.0")], ""))
    pma = next((n for n in PMA49 if n in b.ours), None)
    if pma:
        v = split_version(b.ours[pma]["versions"].get("x86-64-v3") or
                          next(iter(b.ours[pma]["versions"].values())))
        # the rows of cve.tsv name its origin, databases/phpmyadmin until 07.12.2026
        origins = {b.ours[pma]["origin"], "databases/php56-phpmyadmin49", "databases/phpmyadmin"}
        open_cve = next((c for c, rows in b.db.cve.items() if any(r["package"] in origins and
                                                                    r["status"] == "open" for r in rows)), "")
        if open_cve:
            shapes.append(("phpMyAdmin", [("lt", v[0] + "_5" + v[2])], open_cve))
    for i, (name, bounds, cve) in enumerate(shapes):
        vid = "00000000-0000-0000-%04d-%s" % (100 + i, hashlib.md5(name.encode()).hexdigest()[:12])
        rng = "<range>%s</range>" % "".join("<%s>%s</%s>" % (op, v, op) for op, v in bounds)
        refs = "<cvename>%s</cvename>" % cve if cve else "<url>https://azsupport.com</url>"
        out.append('  <vuln vid="%s">\n    <topic>%s -- test</topic>\n    <affects>\n      <package>\n'
                   '\t<name>%s</name>\n\t%s\n      </package>\n    </affects>\n    <description><body xmlns='
                   '"http://www.w3.org/1999/xhtml"><p>test</p></body></description>\n    <references>%s</references>\n'
                   '    <dates><discovery>2026-12-07</discovery><entry>2026-12-07</entry></dates>\n  </vuln>\n' % (
                       vid, name, name, rng, refs))
    return "".join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--vuxml")
    ap.add_argument("--flat")
    ap.add_argument("--source", default="")
    ap.add_argument("--db", required=True)
    ap.add_argument("--catalog", action="append", default=[])
    ap.add_argument("--ports", required=True)
    ap.add_argument("--snapshots")
    ap.add_argument("--out", required=True)
    ap.add_argument("--report")
    ap.add_argument("--changes")
    ap.add_argument("--tests")
    ap.add_argument("--selftest")
    ap.add_argument("--cmplog")
    ap.add_argument("--original")
    ap.add_argument("--aliases")
    ap.add_argument("--bundled")
    a = ap.parse_args()
    if bool(a.vuxml) == bool(a.flat):
        sys.exit("build.py: one of --vuxml and --flat")
    flat = flat_from_dir(a.vuxml) if a.vuxml else open(a.flat, encoding="utf-8").read()
    b = Builder(a)
    if b.db.format_errors:
        for x in b.db.format_errors:
            print("build.py: version-map.tsv: %s" % x, file=sys.stderr)
        sys.exit(1)
    if a.original:
        with open(a.original, "w", encoding="utf-8") as fh:
            fh.write(flat)
    out = b.run(flat, a.source)
    with open(a.out, "w", encoding="utf-8") as fh:
        fh.write(out)
    check = parse(out)
    if len(check) != len(b.entries) - len(b.dropped_entries):
        sys.exit("build.py: %d entries in the output, %d expected" % (len(check), len(b.entries) - len(b.dropped_entries)))
    ourchg = {(c["vid"], c["package"]) for c in b.changes}
    for e in check:
        for p in e["packages"]:
            for r in p["ranges"]:
                # FreeBSD's own may have more (pkg reads two); ours never
                if len(r) > 2 and any((e["vid"], n) in ourchg for n in p["names"]):
                    sys.exit("build.py: a range of %s with %d bounds" % (e["vid"], len(r)))
    # escapes: our revision (the build stamp) past a bound with a revision of FreeBSD on our version
    for e in b.entries:
        for p in e["packages"]:
            pats = [x for x in p["names"] if any(c in x for c in "*?[{\\")]
            for n in [x for x in p["names"] if x in b.ours] + [x for x in b.ours if pats and any(matches(y, x) for y in pats)]:
                for lvl, v in sorted(b.ours[n]["versions"].items()):
                    ver, rev, ep = split_version(v)
                    if not rev or int(rev[1:] or 0) < STAMP_MIN:
                        continue
                    for r in p["ranges"]:
                        for op, bv in r[:2]:
                            bver, brev, bep = split_version(bv)
                            if brev and op in ("lt", "le") and cmp(ver + ep, bver + bep) == 0 and not affected(e, n, v):
                                st = []
                                for c in e["cves"]:
                                    rows = [x for x in b.db.cve.get(c, []) if x["package"] == b.ours[n]["origin"]]
                                    st.append("%s %s" % (c, "/".join(sorted({x["status"] or "?" for x in rows})) or "no row"))
                                b.escapes.append((e["vid"], n, lvl, v, "%s %s" % (op, bv), ", ".join(st) or "no CVE"))
    # cases: (file, name, version, the versions of the original file whose vids it must have,
    # the vids our narrowings take from it, the split or the first build, the vids it gains)
    fmt = b.db.formats.get("azsupport")

    def az_old(v):
        return fmt.to_old(v) if fmt else v

    def gone_added(name, v):
        gone, added = set(), set()
        for c in b.changes:
            if c["package"] != name:
                continue
            if c.get("first") and ("narrowed" in c["kind"] or "dropped" in c["kind"]):
                if name == "azsupport":
                    if cmp(az_old(v), az_old(c["first"])) >= 0:
                        gone.add(c["vid"])
                elif cmp(v, c["first"]) >= 0:
                    gone.add(c["vid"])
            for lo, hi in c.get("escape", []):
                if cmp(v, lo) >= 0 and cmp(v, hi) <= 0:
                    added.add(c["vid"])
            # an alias at an epoch of ours whose entry gives the package of FreeBSD bounds at another
            # epoch than its own (addc71b8: nginx-devel at ,3, its versions at none): our ranges are
            # its bounds at our epoch and judge our versions by them; FreeBSD's never judge its own
            # by them the same way: the difference is ours (gained, or taken away)
            how = c.get("how")
            if how and how[0] is not None and how[1] is None and c.get("ranges"):
                src = [x for x in c.get("from", []) if (name, x) in b.alias_how]
                if src:
                    te = b.their_epoch(src[0])
                    if any(split_version(x)[2] != (",%d" % te if te else "") for x in c.get("bounds", [])):
                        tv = b.their_version(name, src[0], v)
                        mine = any(iv.has(v) for iv in c["ivs"])
                        theirs_ = tv is not None and any(Iv.of(r).has(tv) for r in c["ranges"])
                        if mine and not theirs_:
                            added.add(c["vid"])
                        elif theirs_ and not mine:
                            gone.add(c["vid"])
        return gone, added

    def sources(name):
        return sorted(b.alias_seen.get(name, ()))

    cases = []
    for name, f in sorted(b.db.formats.items()):
        for v, o in cases_for_format(f, b.entries):
            g, ad = gone_added(name, v)
            # a made-up version of azsupport: the vids of our blocks of its libraries that have it
            # (their own cases are the real builds against the original, below)
            ad |= bundled_vids(b.changes, name, v)
            cases.append(("published", name, v, ["%s-%s" % (name, o)] + ["%s-%s" % (x, o) for x in sources(name)],
                          g, f.split, ad))
    for c in b.changes:
        n = c["package"]
        if n == "azsupport" and "bundled" in c["kind"]:
            continue
        vs = set(b.ours.get(n, {}).get("versions", {}).values())
        if c.get("first"):
            ver, rev, ep = split_version(c["first"])
            vs |= {c["first"], "%s_%d%s" % (ver, int(rev[1:]) - 1, ep), ver + ep, ver + "_1" + ep}
        for lo, hi in c.get("escape", []):
            ver, rev, ep = split_version(lo)
            vs |= {"%s_26120800%s" % (ver, ep), "%s_1%s" % (ver, ep)}
        # the version of the names of FreeBSD a version of ours stands for (Builder.their_version):
        # the version of ours of a bound of an aliased range stands for the bound at the epoch of
        # the package of FreeBSD (as it is, but where FreeBSD gave a bound another epoch: nginx-devel
        # 1.27.1,3 of addc71b8 is 1.27.1 there)
        if "aliased" in c["kind"]:
            ep_, pt_ = c.get("how") or (None, None)
            for v in c.get("bounds", []):
                if v == "0":
                    continue
                if pt_ is not None:
                    ver, rev, _e = split_version(v)
                    vs |= {"%s.%s%s%s" % (pre, ver, rev, ",%d" % ep_ if ep_ else "") for pre in b.prefixes(n, pt_)}
                elif ep_ is not None:
                    vs.add(with_epoch(v, ep_))
                else:
                    vs.add(v)
        # a version of the new format of version-map.tsv (a package published since the change of
        # its format) stands for the old one in the original, whose entries know only that format
        nf = b.db.formats.get(n)
        for v in sorted(vs):
            g, ad = gone_added(n, v)
            ov = nf.to_old(v) if nf else v
            # a name of ours whose package of FreeBSD is another line is not judged by its entries
            items = [] if n in b.not_own else ["%s-%s" % (n, ov)]
            for x in sources(n):
                tv = b.their_version(n, x, v)
                if tv is not None:
                    items.append("%s-%s" % (x, nf.to_old(tv) if nf else tv))
            cases.append(("published", n, v, items, g, c.get("first") or "-", ad))
    for bb in b.az:
        for v in sorted({bb["version"]} | ({fmt.to_new(bb["version"])} if fmt and fmt.to_new(bb["version"]) else set())):
            g, ad = gone_added("azsupport", v)
            items = ["azsupport-%s" % az_old(bb["version"])] + ["%s-%s" % pv for pv in bb["libs"].values()]
            cases.append(("published", "azsupport", v, items, g, fmt.split if fmt else "-", ad))
    if a.tests:
        rows = {}
        for fl, name, v, items, g, sp, ad in cases:
            r = rows.setdefault((fl, name, v), [items, set(), sp, set()])
            r[1] |= g
            r[3] |= ad
        with open(a.tests, "w", encoding="utf-8") as fh:
            fh.write("# file\tname\tversion\tas\tnarrowed_vids\tsplit\tadded_vids\n")
            for (fl, name, v), (items, g, sp, ad) in rows.items():
                fh.write("%s\t%s\t%s\t%s\t%s\t%s\t%s\n" % (fl, name, v, " ".join(items), ",".join(sorted(g)) or "-",
                                                         sp, ",".join(sorted(ad)) or "-"))
    if a.selftest:
        os.makedirs(a.selftest, exist_ok=True)
        i = flat.find("<vuxml")
        j = flat.find(">", i) + 1
        syn = "".join(x for f in b.db.formats.values() for x in synthetic(f)) + synthetic_more(b)
        orig = flat[:j] + "\n" + syn + "</vuxml>\n"
        open(os.path.join(a.selftest, "original.xml"), "w", encoding="utf-8").write(orig)
        sb = Builder(a)
        sb.ours = {n: v for n, v in sb.ours.items() if n in sb.db.formats or n in PMA49 + ("azsupport",)}
        sout = sb.run(orig, "synthetic entries for the test of tools/vuxml/build.py")
        open(os.path.join(a.selftest, "vuln.xml"), "w", encoding="utf-8").write(sout)
        sentries = parse(orig)
        with open(os.path.join(a.selftest, "tests.tsv"), "w", encoding="utf-8") as fh:
            fh.write("# file\tname\tversion\tas\tnarrowed_vids\tsplit\tadded_vids\n")
            seen = set()
            for name, f in sorted(sb.db.formats.items()):
                for v, o in cases_for_format(f, sentries):
                    if (name, v) not in seen:
                        seen.add((name, v))
                        ad = ",".join(sorted(bundled_vids(sb.changes, name, v))) or "-"
                        fh.write("selftest\t%s\t%s\t%s-%s\t-\t%s\t%s\n" % (name, v, name, o, f.split, ad))
            # the builds of azsupport (both formats) against the synthetic entries of their libraries,
            # and the alias flagged past a revision
            sfmt = sb.db.formats.get("azsupport")
            for bb in sb.az:
                for v in sorted({bb["version"]} | ({sfmt.to_new(bb["version"])} if sfmt and sfmt.to_new(bb["version"]) else set())):
                    items = ["azsupport-%s" % (sfmt.to_old(bb["version"]) if sfmt else bb["version"])] + \
                        ["%s-%s" % pv for pv in bb["libs"].values()]
                    fh.write("selftest\tazsupport\t%s\t%s\t-\t%s\t-\n" % (v, " ".join(items), sfmt.split if sfmt else "-"))
            for c in sb.changes:
                for lo, hi in c.get("escape", []):
                    ver, rev, ep = split_version(lo)
                    for v in ("%s_26120800%s" % (ver, ep), "%s_4%s" % (ver, ep)):
                        items = ["%s-%s" % (c["package"], v)] + ["%s-%s" % (x, v) for x in sorted(sb.alias_seen.get(c["package"], ()))]
                        add = c["vid"] if cmp(v, lo) >= 0 and cmp(v, hi) <= 0 else "-"
                        fh.write("selftest\t%s\t%s\t%s\t-\t-\t%s\n" % (c["package"], v, " ".join(items), add))
        with open(os.path.join(a.selftest, "changes.tsv"), "w", encoding="utf-8") as fh:
            for c in sb.changes:
                fh.write("%s\t%s\t%s\t%s\t%s\n" % (c["vid"], c["package"], c["kind"], c["before"], c["after"]))
    if a.changes:
        with open(a.changes, "w", encoding="utf-8") as fh:
            fh.write("# vid\tpackage\tkind\tbefore\tafter\treason\n")
            for c in b.changes:
                fh.write("%s\t%s\t%s\t%s\t%s\t%s\n" % (c["vid"], c["package"], c["kind"], c["before"], c["after"], c["reason"]))
    if a.cmplog:
        with open(a.cmplog, "w", encoding="utf-8") as fh:
            for x, y, r in sorted(set(CMPLOG)):
                fh.write("%s\t%s\t%s\n" % (x, y, {-1: "<", 0: "=", 1: ">"}[r]))
    if a.report:
        write_report(a, b)
    problems = [c for c in b.changes if c["problems"]]
    print("vuxml: %d entries; changed: %d translated, %d narrowed, %d dropped, %d aliased, %d bundled, %d flagged, "
          "%d excluded (%d entries); kept as they are: %d candidates; stamp escapes: %d; problems: %d" % (
              len(b.entries), b.counts["translated"], b.counts["narrowed"], b.counts["dropped"], b.counts["aliased"],
              b.counts["bundled"], b.counts["flagged"], b.counts["excluded"], len({c["vid"] for c in b.changes}),
              len(b.kept), len(b.escapes), len(problems)))
    for x in b.notes:
        print("note: %s" % x)


def write_report(a, b):
    L = []
    L.append("### vuxml of azsupport: what was changed and why")
    L.append("")
    L.append("- source: %s" % (a.source or "?"))
    L.append("- entries: %d; changed: %d translated, %d narrowed, %d dropped, %d aliased, %d bundled, %d flagged, %d excluded (%d entries)" % (
        len(b.entries), b.counts["translated"], b.counts["narrowed"], b.counts["dropped"], b.counts["aliased"],
        b.counts["bundled"], b.counts["flagged"], b.counts["excluded"], len({c["vid"] for c in b.changes})))
    def rows_of(k, names):
        by = {}
        for x in sorted(names):
            by.setdefault(b.alias_how.get((k, x), (None, None)), []).append(x)
        out = []
        for (ep_, pt_), xs in sorted(by.items(), key=lambda t: (t[0][1] is not None, t[0][1] or 0, t[0][0] or 0)):
            how = (["after the first %d components of ours" % pt_] if pt_ is not None else []) + \
                  (["at the epoch %d" % ep_] if ep_ is not None else [])
            out.append(" ".join(xs) + (" (%s)" % ", ".join(how) if how else ""))
        return "; ".join(out)
    L.append("- aliases: %s" % (", ".join("%s <- %s" % (k, rows_of(k, v)) for k, v in sorted(b.alias_seen.items())) or "none"))
    L.append("- names of FreeBSD of another line than ours: %s" % (", ".join(sorted(b.not_own)) or "none"))
    L.append("- azsupport builds known (azsupport-libs.tsv): %d" % len(b.az))
    L.append("- version-map.tsv: %s" % ", ".join("%s %s -> %s (split %s, new %s)" % (
        f.name, f.old, f.new, f.split, "below" if f.new_below else "from it up") for f in b.db.formats.values()))
    L.append("")
    L.append("#### Changes")
    L.append("")
    L.append("| vid | package | kind | before | after | reason |")
    L.append("|---|---|---|---|---|---|")
    for c in b.changes:
        L.append("| %s | %s | %s | %s | %s | %s |" % (c["vid"], c["package"], c["kind"], c["before"], c["after"],
                                                     c["reason"].replace("|", "/")))
    L.append("")
    L.append("#### Entries that flag a published package and stay as they are")
    L.append("")
    if b.kept:
        for e, n, where, why in b.kept:
            L.append("- %s %s (%s): %s — %s" % (e["vid"], n, where, e["topic"][:80], why))
    else:
        L.append("- none")
    L.append("")
    L.append("#### Our build stamp past a revision bound of FreeBSD (pkg does not flag; for review)")
    L.append("")
    if b.escapes:
        for vid, n, lvl, v, bound, st in b.escapes:
            L.append("- %s %s %s %s: %s; CVEs: %s" % (vid, n, lvl, v, bound, st))
    else:
        L.append("- none")
    if b.notes:
        L.append("")
        L.append("#### Notes")
        L.append("")
        L += ["- " + x for x in b.notes]
    with open(a.report, "w", encoding="utf-8") as fh:
        fh.write("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
