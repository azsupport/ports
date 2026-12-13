#!/usr/bin/env python3
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
"""pkgver.py - the version comparison of pkg(8), line by line as libpkg/pkg_version.c of
freebsd/pkg does it (split_version, get_component, pkg_version_cmp), for tools/vuxml/build.py.
The same code was checked against that C code (freebsd/pkg 705a303251d0) on 170 074 pairs of
the versions of our catalogs and of vuxml, without a difference; tools/vuxml/check.sh checks
every comparison build.py makes against pkg version -t on FreeBSD.

  <version>[_<revision>][,<epoch>]: the epoch first, then the version, then the revision;
  the version in components [number][letters][number] split at '.', '_' and the other
  separators, a missing component equal to 0 (1.0 = 1.0.0); "pl" lowest of the letters, then
  "alpha", "beta", "pre", "rc" as a, b, p, r, "snap" as s, any other word by its first letter;
  a word right after a number starts a component of its own (10alpha = 10.alpha < 10);
  '*' the lowest component; '+' a block boundary.

Standard library only.
Usage: python3 -I tools/vuxml/pkgver.py A B   (prints <, = or >, as pkg version -t)
"""
import sys

LLONG_MAX = 2 ** 63 - 1
ULONG_MAX = 2 ** 64 - 1
ABASE = 2
# name, value: in the order of stages[] of pkg_version.c
STAGES = (("pl", 0), ("snap", ord("s") - ord("a") + ABASE), ("alpha", ord("a") - ord("a") + ABASE),
          ("beta", ord("b") - ord("a") + ABASE), ("pre", ord("p") - ord("a") + ABASE),
          ("rc", ord("r") - ord("a") + ABASE))


def _digit(c):
    return "0" <= c <= "9"


def _alpha(c):
    return "a" <= c <= "z" or "A" <= c <= "Z"


def _lower(s):
    return "".join(chr(ord(c) + 32) if "A" <= c <= "Z" else c for c in s)


def _strtoul(s, i):
    j = i
    while j < len(s) and s[j] in " \t\n\v\f\r":
        j += 1
    if j < len(s) and s[j] == "+":
        j += 1
    k = j
    while k < len(s) and _digit(s[k]):
        k += 1
    return min(int(s[j:k]), ULONG_MAX) if k > j else 0


def _strtoll(s, i):
    j = i
    while j < len(s) and _digit(s[j]):
        j += 1
    return min(int(s[i:j]), LLONG_MAX), j


def split_version(s):
    """(start, end, epoch, revision) of the version part of s, as split_version() of pkg:
    after the last '-', the revision after the last '_', the epoch after the last ',' (after
    that '_' when there is one)."""
    i = s.rfind("-")
    vs = i + 1 if i >= 0 else 0
    u = s.rfind("_", vs)
    rev = _strtoul(s, u + 1) if u >= 0 else 0
    end = u if u >= 0 else -1
    c = s.rfind(",", u + 1 if u >= 0 else vs)
    epoch = _strtoul(s, c + 1) if c >= 0 else 0
    if c >= 0 and end < 0:
        end = c
    if end < 0:
        end = len(s)
    return vs, end, epoch, rev


def get_component(s, pos):
    """(next position, (n, a, pl)) of the component at pos, as get_component() of pkg."""
    L = len(s)
    hasstage = haspatchlevel = False
    ch = s[pos] if pos < L else ""
    if ch and _digit(ch):
        n, pos = _strtoll(s, pos)
    elif ch == "*":
        n = -2
        pos += 1
        while pos < L and s[pos] != "+":
            pos += 1
    else:
        n = -1
        hasstage = True
    a = 0
    ch = s[pos] if pos < L else ""
    if ch and _alpha(ch):
        c = _lower(ch)
        haspatchlevel = True
        if pos + 1 < L and _alpha(s[pos + 1]):
            for name, value in STAGES:
                ln = len(name)
                if _lower(s[pos:pos + ln]) == name and not (pos + ln < L and _alpha(s[pos + ln])):
                    if hasstage:
                        a = value
                        pos += ln
                    else:
                        a = 0
                        haspatchlevel = False
                    c = ""
                    break
        if c:
            a = ord(c) - ord("a") + ABASE
            pos += 1
            while pos < L and _alpha(s[pos]):
                pos += 1
    if haspatchlevel:
        if pos < L and _digit(s[pos]):
            pl, pos = _strtoll(s, pos)
        else:
            pl = -1
    else:
        pl = 0
    while pos < L and not _digit(s[pos]) and not _alpha(s[pos]) and s[pos] not in "+*":
        pos += 1
    return pos, (n, a, pl)


def cmp(p1, p2):
    """-1, 0 or 1: pkg_version_cmp(p1, p2) (package names or bare versions)."""
    v1, ve1, e1, r1 = split_version(p1)
    v2, ve2, e2, r2 = split_version(p2)
    result = 0
    if e1 != e2:
        result = -1 if e1 < e2 else 1
    if result == 0 and (ve1 - v1 != ve2 - v2 or _lower(p1[v1:ve1]) != _lower(p2[v2:ve2])):
        while result == 0 and (v1 < ve1 or v2 < ve2):
            b1 = b2 = False
            c1 = c2 = (0, 0, 0)
            if v1 < ve1 and p1[v1] != "+":
                v1, c1 = get_component(p1, v1)
            else:
                b1 = True
            if v2 < ve2 and p2[v2] != "+":
                v2, c2 = get_component(p2, v2)
            else:
                b2 = True
            if b1 and b2:
                if v1 < ve1:
                    v1 += 1
                if v2 < ve2:
                    v2 += 1
            elif c1[0] != c2[0]:
                result = -1 if c1[0] < c2[0] else 1
            elif c1[1] != c2[1]:
                result = -1 if c1[1] < c2[1] else 1
            elif c1[2] != c2[2]:
                result = -1 if c1[2] < c2[2] else 1
    if result == 0 and r1 != r2:
        result = -1 if r1 < r2 else 1
    return result


def strip_revision(v):
    """<version>[_<revision>][,<epoch>] -> <version>[,<epoch>] (split as pkg splits it)."""
    vs, end, epoch, _rev = split_version(v)
    return v[:end] + ("," + str(epoch) if epoch else "")


def revision(v):
    return split_version(v)[3]


OPS = {"lt": lambda c: c < 0, "le": lambda c: c <= 0, "gt": lambda c: c > 0, "ge": lambda c: c >= 0,
       "eq": lambda c: c == 0}


def in_range(version, conds):
    """Whether version is in a vuxml range (a list of (op, bound), op lt le gt ge eq), the
    whole version compared (an official package)."""
    return all(OPS[op](cmp(version, b)) for op, b in conds)


def in_range_stamped(version, conds):
    """The same for a package of ours, whose revision is a build stamp (yymmddhh) and not
    the PORTREVISION of FreeBSD: its revision is left out; a bound whose version and epoch
    are those of ours with a revision of its own makes the answer None (unknown: FreeBSD
    fixed it by a revision of its port, a patch ours may or may not have)."""
    ours = strip_revision(version)
    unknown = False
    for op, b in conds:
        if revision(b) and cmp(ours, strip_revision(b)) == 0:
            unknown = True
            continue
        if not OPS[op](cmp(ours, strip_revision(b))):
            return False
    return None if unknown else True


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__.split("\n")[-2].strip())
    print({-1: "<", 0: "=", 1: ">"}[cmp(sys.argv[1], sys.argv[2])])
