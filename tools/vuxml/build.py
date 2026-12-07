#!/usr/bin/env python3
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
"""build.py - the vulnerability database (vuln.xml) of the packages of azsupport/ports for
pkg-audit(8): the vuxml of FreeBSD as it is, but for two kinds of entries of our packages.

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

pkg reads the first two bounds of a <range> (libpkg/pkg_audit.c): the ranges are handled as
intervals of the version order of pkg (tools/vuxml/pkgver.py), and every range written has at
most two bounds. Every change is a row of --changes, a line of --report and an XML comment
"aZsupport.com: ..." beside the changed <package>. The output on the screen: counts only (the
report holds what the private db says).

Usage: python3 -I tools/vuxml/build.py (--vuxml DIR | --flat FILE) --db DIR
         --catalog x86-64-v3=packagesite.yaml [--catalog ...] --ports DIR --out vuln.xml
         [--source TEXT] [--snapshots DIR] [--report FILE] [--changes FILE] [--tests FILE]
         [--selftest DIR] [--cmplog FILE] [--original FILE]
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
            if os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN"):
                r = subprocess.run(["gh", "api", url, "--jq", ".[].tag_name"], capture_output=True, text=True)
                names = r.stdout.split() if r.returncode == 0 else None
            else:
                r = subprocess.run(["curl", "-fsS", "-m", "60", "https://api.github.com/" + url], capture_output=True, text=True)
                names = [x["tag_name"] for x in json.loads(r.stdout)] if r.returncode == 0 else None
            if names is None:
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
        self.firsts, self.dropped_entries, self.shorts = {}, set(), {}

    # ------------------------------------------------ narrowing

    def first_build(self, name, origin, commit, path):
        """(version, evidence) of our first build of name with commit, or (None, why)."""
        port = "/".join(path.split("/")[:2])
        found, ev = None, []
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
            if found is None or cmp(v, found) > 0:
                found = v
        if found is None:
            return None, "not in a catalog"
        return found, "; ".join(ev)

    def narrowing(self, e, name):
        """None (no change) or (kind, ivs, reason) for the entry e and our package name."""
        info = self.ours[name]
        origin = info["origin"]
        flagged = [lvl for lvl, v in sorted(info["versions"].items()) if affected(e, name, v)]
        if not flagged:
            return None
        where = ", ".join("%s %s" % (lvl, info["versions"][lvl]) for lvl in flagged)
        if not e["cves"]:
            self.kept.append((e, name, where, "the entry names no CVE"))
            return None
        commits, reasons = {}, []
        for c in e["cves"]:
            rows = [r for r in self.db.cve.get(c, []) if r["package"] == origin]
            if not rows:
                self.kept.append((e, name, where, "%s: no row of cve.tsv for %s" % (c, origin)))
                return None
            st = sorted({r["status"] or "(empty)" for r in rows})
            if st != ["patched"]:
                self.kept.append((e, name, where, "%s: %s for %s" % (c, ", ".join(st), origin)))
                return None
            pats = sorted({p.strip() for r in rows for p in r["patch"].split(";") if p.strip()})
            if not pats:
                self.kept.append((e, name, where, "%s: patched, but no patch named" % c))
                return None
            for p in pats:
                if not p.startswith("ports:"):
                    self.kept.append((e, name, where, "%s: %s: the first build is found for the patches of this tree only" % (c, p)))
                    return None
                path = p[len("ports:"):]
                rc, out = git(self.a.ports, "ls-tree", "HEAD", "--", path)
                if rc != 0 or not out:
                    self.kept.append((e, name, where, "%s: %s is not in the tree" % (c, path)))
                    return None
                added = (self.db.patches.get(p, {}).get("added") or "").split()
                if not added:
                    self.kept.append((e, name, where, "%s: %s: no commit in patches.tsv" % (c, p)))
                    return None
                rc, full = git(self.a.ports, "rev-parse", "--verify", "-q", added[0] + "^{commit}")
                if rc != 0 or git(self.a.ports, "merge-base", "--is-ancestor", full, "HEAD")[0] != 0:
                    self.kept.append((e, name, where, "%s: %s: its commit %s is not in the history" % (c, p, added[0])))
                    return None
                commits.setdefault(full, set()).add(path)
            reasons.append("%s (%s)" % (c, ", ".join(p[len("ports:"):] for p in pats)))
        first, ev = None, []
        for full, paths in sorted(commits.items()):
            v, why = self.first_build(name, origin, full, sorted(paths)[0])
            if v is None:
                self.kept.append((e, name, where, "patched (%s), but no first build: %s" % ("; ".join(reasons), why)))
                return None
            ev.append("%s: %s" % (full[:10], why))
            if first is None or cmp(v, first) > 0:
                first = v
        for lvl, v in info["versions"].items():
            if cmp(v, first) < 0:
                self.kept.append((e, name, where, "the published %s %s is older than the first build %s" % (lvl, v, first)))
                return None
        return first, "; ".join(reasons), "; ".join(ev), where

    # ------------------------------------------------ the file

    def run(self, flat, source):
        entries = parse(flat)
        self.entries = entries
        repl = []
        counts = {"translated": 0, "narrowed": 0, "dropped": 0}
        for e in entries:
            new_blocks, touched, dropped_all = [], False, True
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
                    if n in self.db.formats:
                        ivs, problems = translate_block(self.db.formats[n], p["ranges"])
                        before = [Iv.of(r) for r in p["ranges"]]
                        if len(ivs) == len(before) and all(a.same(b) for a, b in zip(ivs, before)):
                            continue
                        f = self.db.formats[n]
                        plan[n] = ("translated", ivs, "the version format of %s changed (%s -> %s): the original ranges on "
                                   "the side of the old format, translated by the rule of version-map.tsv on the side of "
                                   "the new (split at %s)%s" % (n, f.old, f.new, f.split,
                                                                "; PROBLEM: " + "; ".join(problems) if problems else ""),
                                   problems)
                        self.shorts[(e["vid"], n)] = (
                            "translated: our version format of %s changed (%s became %s): the ranges of FreeBSD for the "
                            "old format (%s %s), the same translated for the new" % (
                                n, f.old, f.new, "from" if f.new_below else "below", f.split))
                    elif n in self.ours:
                        nr = self.narrowing({"packages": [p], "cves": e["cves"], "vid": e["vid"], "topic": e["topic"]}, n)
                        if nr is None:
                            continue
                        first, why, ev, where = nr
                        cut = Iv(hi=first, hi_inc=False)
                        ivs = [x for x in (Iv.of(r) & cut for r in p["ranges"]) if not x.empty()]
                        kind = "narrowed" if ivs else "dropped"
                        plan[n] = (kind, ivs, "all CVEs closed by our patches for %s: %s; our first build with them: %s "
                                   "(%s); flagged before: %s" % (self.ours[n]["origin"], why, first, ev, where), [])
                        self.firsts[(e["vid"], n)] = first
                        self.shorts[(e["vid"], n)] = (
                            "%s: closed by our patches: %s; in our builds of %s from %s on, the first with them on "
                            "every level" % (kind, why, n, first))
                if not plan:
                    new_blocks.append(None)
                    dropped_all = False
                    continue
                touched = True
                new_blocks.append(plan)
                if any(k != "dropped" for k, _, _, _ in plan.values()) or set(p["names"]) - set(plan):
                    dropped_all = False
            if not touched:
                continue
            for p, plan in zip(e["packages"], new_blocks):
                if not plan:
                    continue
                for n, (kind, ivs, why, problems) in plan.items():
                    counts[kind] += 1
                    self.changes.append({"vid": e["vid"], "topic": e["topic"], "package": n, "kind": kind,
                                         "first": self.firsts.get((e["vid"], n)),
                                         "before": show_ranges([Iv.of(r) for r in p["ranges"]]),
                                         "after": show_ranges(ivs), "reason": why, "problems": problems})
            if dropped_all:
                self.dropped_entries.add(e["vid"])
                note = comment("aZsupport.com: the entry %s dropped: %s" % (e["vid"], "; ".join(
                    self.shorts.get((c["vid"], c["package"]), c["kind"]) for c in self.changes if c["vid"] == e["vid"])))
                repl.append((e["start"], e["end"], note))
                continue
            for p, plan in zip(e["packages"], new_blocks):
                if plan:
                    repl.append((p["start"], p["end"], self.block_text(flat, p, plan, e["vid"])))
        out = flat
        for s, t, new in sorted(repl, reverse=True):
            out = out[:s] + new + out[t:]
        # our note after the comment of the copyright of vuxml, which stays the first lines
        i = out.find("<!--")
        j = out.find("-->", i) + 3 if i >= 0 else -1
        if i < 0 or j < 3:
            raise SystemExit("build.py: no comment of the copyright in the vuxml")
        head = ("\n<!--\nThe vuxml of FreeBSD (%s) as aZsupport.com (https://azsupport.com) publishes it for the\n"
                "packages of azsupport/ports (https://github.com/azsupport/ports, tools/vuxml/build.py): the entries\n"
                "of FreeBSD as they are, but for %d packages of %d entries changed here, each with a comment\n"
                "\"aZsupport.com: ...\" beside it: translated (a package whose version format changed: both\n"
                "formats judged), narrowed or dropped (a package all of whose CVEs our patches close: the\n"
                "versions from our first build with the patches left out). Built %s.\n-->" % (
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
        raw = p["raw"]
        rest = raw
        for n in plan:
            rest = re.sub(r"[ \t]*<name>\s*%s\s*</name>[ \t]*\n?" % re.escape(esc(n)), "", rest, count=1)
        parts = []
        if NAME.search(rest):
            parts.append(rest)
        for n, (kind, ivs, why, problems) in plan.items():
            short = self.shorts.get((vid, n), kind)
            if kind == "dropped":
                parts.append(comment("aZsupport.com: %s left out of this entry: %s" % (n, short)))
                continue
            lines = ["<package>", sub + comment("aZsupport.com: " + short), sub + "<name>%s</name>" % esc(n)]
            lines += [sub + iv.xml() for iv in ivs]
            lines.append(ind + "</package>")
            parts.append("\n".join(lines))
        return ("\n" + ind).join(parts)


# ---------------------------------------------------------------- cases for check.sh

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
    for e in check:
        for p in e["packages"]:
            for r in p["ranges"]:
                if len(r) > 2:
                    # FreeBSD's own: pkg reads two; ours never have more
                    if any(c["vid"] == e["vid"] for c in b.changes):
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
    # cases
    cases = []
    for name, f in sorted(b.db.formats.items()):
        for v, o in cases_for_format(f, b.entries):
            cases.append((name, v, o, "-", "published", f.split))
    for c in b.changes:
        if c["kind"] in ("narrowed", "dropped"):
            n = c["package"]
            first = c["first"]
            ver, rev, ep = split_version(first)
            prev = "%s_%d%s" % (ver, int(rev[1:]) - 1, ep)
            for v in sorted({first, prev, ver + ep, ver + "_1" + ep} | set(b.ours[n]["versions"].values())):
                gone = c["vid"] if cmp(v, first) >= 0 else "-"
                cases.append((n, v, v, gone, "published", first))
    if a.tests:
        # a version of a package narrowed in several entries: every vid it loses, in one row
        rows = {}
        for name, v, o, gone, fl, sp in cases:
            r = rows.setdefault((fl, name, v), [o, set(), sp])
            if gone != "-":
                r[1].add(gone)
        with open(a.tests, "w", encoding="utf-8") as fh:
            fh.write("# file\tname\tversion\tas\tnarrowed_vids\tsplit\n")
            for (fl, name, v), (o, gone, sp) in rows.items():
                fh.write("%s\t%s\t%s\t%s\t%s\t%s\n" % (fl, name, v, o, ",".join(sorted(gone)) or "-", sp))
    if a.selftest:
        os.makedirs(a.selftest, exist_ok=True)
        i = flat.find("<vuxml")
        j = flat.find(">", i) + 1
        syn = "".join(x for f in b.db.formats.values() for x in synthetic(f))
        orig = flat[:j] + "\n" + syn + "</vuxml>\n"
        open(os.path.join(a.selftest, "original.xml"), "w", encoding="utf-8").write(orig)
        sb = Builder(a)
        sb.ours = {n: v for n, v in sb.ours.items() if n in sb.db.formats}
        sout = sb.run(orig, "synthetic entries for the test of tools/vuxml/build.py")
        open(os.path.join(a.selftest, "vuln.xml"), "w", encoding="utf-8").write(sout)
        sentries = parse(orig)
        with open(os.path.join(a.selftest, "tests.tsv"), "w", encoding="utf-8") as fh:
            fh.write("# file\tname\tversion\tas\tnarrowed_vid\tsplit\n")
            seen = set()
            for name, f in sorted(sb.db.formats.items()):
                for v, o in cases_for_format(f, sentries):
                    if (name, v) not in seen:
                        seen.add((name, v))
                        fh.write("selftest\t%s\t%s\t%s\t-\t%s\n" % (name, v, o, f.split))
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
    print("vuxml: %d entries; changed: %d translated, %d narrowed, %d dropped (%d entries); kept as they are: %d "
          "candidates; stamp escapes: %d; problems: %d" % (
              len(b.entries), b.counts["translated"], b.counts["narrowed"], b.counts["dropped"],
              len({c["vid"] for c in b.changes}), len(b.kept), len(b.escapes), len(problems)))
    for x in b.notes:
        print("note: %s" % x)


def write_report(a, b):
    L = []
    L.append("### vuxml of azsupport: what was changed and why")
    L.append("")
    L.append("- source: %s" % (a.source or "?"))
    L.append("- entries: %d; changed: %d translated, %d narrowed, %d dropped (%d entries)" % (
        len(b.entries), b.counts["translated"], b.counts["narrowed"], b.counts["dropped"], len({c["vid"] for c in b.changes})))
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
