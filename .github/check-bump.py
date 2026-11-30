#!/usr/bin/env python3
"""Refuse anything but plain version bumps in the commits BASE..HEAD.

The autobump patches are written by the job that builds upstream code, so they are untrusted.
Each commit may only modify existing package files, and only by replacing lines in place:
  version "<newer>"      sha256 "<64 hex>"
  url "..."              where nothing but one dotted version number changed, to a newer one
"""
import re
import subprocess
import sys

PACKAGE = re.compile(r"(Casks|Formula)/[a-z0-9@._+-]+\.rb")
VERSION = re.compile(r'  version "([0-9][0-9A-Za-z.,_+-]*)"')
SHA256 = re.compile(r'  sha256 "[0-9a-f]{64}"')
URL = re.compile(r'  url "(https://[^" ]*)"(,?)')


def git(*args):
    # decoded by hand: text=True would turn \r into \n and hide such changes from the line checks
    return subprocess.run(["git", *args], check=True, capture_output=True).stdout.decode("utf-8")


def newer(old, new):
    key = lambda v: [int(n) for n in re.findall(r"\d+", v)]
    return key(new) > key(old)


def url_bump_ok(old, new):
    """True if old and new differ in exactly one dotted version number that got newer."""
    start = 0
    while start < min(len(old), len(new)) and old[start] == new[start]:
        start += 1
    end = 0
    while end < min(len(old), len(new)) - start and old[-1 - end] == new[-1 - end]:
        end += 1
    # widen the differing middle to the whole number it sits in
    while start > 0 and old[start - 1] in "0123456789.":
        start -= 1
    while end > 0 and old[len(old) - end] in "0123456789.":
        end -= 1
    # a dot right after the number is a separator (".gem"), not part of it
    old_v, new_v = old[start : len(old) - end], new[start : len(new) - end]
    if old_v.endswith(".") and new_v.endswith("."):
        old_v, new_v = old_v[:-1], new_v[:-1]
    dotted = re.compile(r"\d+(\.\d+)+")
    return bool(dotted.fullmatch(old_v) and dotted.fullmatch(new_v)) and newer(old_v, new_v)


def check_commit(commit):
    problems = []
    parent = f"{commit}^"
    if git("diff", "--summary", parent, commit).strip():
        return ["files were added, removed, renamed or changed mode"]
    for entry in git("diff", "--name-status", parent, commit).splitlines():
        status, _, path = entry.partition("\t")
        if status != "M" or not PACKAGE.fullmatch(path):
            problems.append(f"{entry!r} is not a modified package file")
            continue
        old = git("show", f"{parent}:{path}").split("\n")
        new = git("show", f"{commit}:{path}").split("\n")
        if len(old) != len(new):
            problems.append(f"{path}: lines were added or removed")
            continue
        for a, b in zip(old, new):
            if a == b:
                continue
            va, vb = VERSION.fullmatch(a), VERSION.fullmatch(b)
            ua, ub = URL.fullmatch(a), URL.fullmatch(b)
            if va and vb and newer(va[1], vb[1]):
                continue
            if SHA256.fullmatch(a) and SHA256.fullmatch(b):
                continue
            if ua and ub and ua[2] == ub[2] and url_bump_ok(ua[1], ub[1]):
                continue
            problems.append(f"{path}: {a.strip()!r} -> {b.strip()!r}")
    return problems


def main(base):
    problems = []
    for commit in git("rev-list", "--reverse", f"{base}..HEAD").split():
        if len(git("rev-list", "--parents", "-n1", commit).split()) != 2:
            problems.append(f"{commit[:8]}: not a single-parent commit")
            continue
        problems += [f"{commit[:8]}: {p}" for p in check_commit(commit)]
    for p in problems:
        print(f"::error::not a plain version bump: {p}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
