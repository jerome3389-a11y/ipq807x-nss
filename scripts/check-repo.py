#!/usr/bin/env python3
"""Repository consistency check, run as the first build step.

Catches the failure classes that broke this project repeatedly:
  * workflow references a repo file that does not exist on the
    branch being built (check-device-packages.py missing on test);
  * main/test file lists diverge (only upstream-watch.yml may be
    main-only; content may differ only in feeds.conf pin and the
    upstream state file);
  * overlay init.d/uci-defaults scripts not executable in git;
  * shell scripts that do not parse (dash for overlay, bash for diy);
  * JS overlay that does not parse (node --check when available);
  * duplicate config symbols;
  * factory image type mismatch (AX3600 is UbiFit: factory.ubi,
    never factory.bin).
Exits 1 listing every problem found.
"""
import os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
problems = []
def err(m): problems.append(m)

wf_path = ".github/workflows/build-ipq807x.yml"
wf = open(wf_path).read()
# 1. Referenced repo paths exist.
refs = set(re.findall(r"(?:\.\./|\s|\"|')((?:scripts|configs|patches)/[A-Za-z0-9_-]+\.[A-Za-z0-9_.-]+)", wf))
refs.add("feeds.conf")
for ref in sorted(refs):
    ref = ref.rstrip(".,)")
    if "*" in ref or ref.endswith("/."):
        continue
    if not os.path.exists(ref):
        err(f"workflow references missing file: {ref}")
# 2. Image type.
if "squashfs-factory.bin" in wf:
    err("workflow expects squashfs-factory.bin; AX3600 (UbiFit) produces factory.ubi")
if "initramfs-factory.ubi" not in wf:
    err("workflow does not stage initramfs-factory.ubi (first install needs it)")
# 3. Branch parity.
def tree(ref):
    r = subprocess.run(["git", "ls-tree", "-r", "--name-only", ref],
                       capture_output=True, text=True)
    return set(r.stdout.split()) if r.returncode == 0 else None
main, test = tree("origin/main"), tree("origin/test")
if main is None or test is None:
    err("cannot list origin/main or origin/test (fetch both first)")
else:
    only_main = main - test - {".github/workflows/upstream-watch.yml"}
    only_test = test - main
    if only_main: err(f"files only on main: {sorted(only_main)}")
    if only_test: err(f"files only on test: {sorted(only_test)}")
    r = subprocess.run(["git", "diff", "--name-only", "origin/main", "origin/test"],
                       capture_output=True, text=True)
    differ = set(r.stdout.split()) - {"feeds.conf", ".github/upstream-state.json",
                                       ".github/workflows/upstream-watch.yml"}
    if differ: err(f"main/test content differs: {sorted(differ)}")
# 4. Executable bits in git index.
r = subprocess.run(["git", "ls-files", "-s"], capture_output=True, text=True)
for line in r.stdout.splitlines():
    mode, path = line.split()[0], line.split("\t")[1]
    if (path.startswith("files/etc/init.d/") or
        path.startswith("files/etc/uci-defaults/")) and mode != "100755":
        err(f"overlay script not executable in git ({mode}): {path}")
# 5. Shell parse.
for d, shell in [("files/etc/init.d", "dash"), ("files/etc/uci-defaults", "dash")]:
    if os.path.isdir(d):
        for f in sorted(os.listdir(d)):
            p = os.path.join(d, f)
            if os.path.isfile(p) and subprocess.run([shell, "-n", p]).returncode:
                err(f"{shell} -n failed: {p}")
if subprocess.run(["bash", "-n", "scripts/diy.sh"]).returncode:
    err("bash -n failed: scripts/diy.sh")
# 6. JS parse.
for base, _, files in os.walk("files/www"):
    for f in files:
        if f.endswith(".js"):
            p = os.path.join(base, f)
            try:
                if subprocess.run(["node", "--check", p],
                                  capture_output=True).returncode:
                    err(f"node --check failed: {p}")
            except FileNotFoundError:
                pass
# 7. Duplicate config symbols.
for f in os.listdir("configs"):
    seen = {}
    for line in open(os.path.join("configs", f)):
        m = re.match(r"^(CONFIG_[A-Za-z0-9_]+)=", line)
        if m:
            if m.group(1) in seen: err(f"duplicate symbol {m.group(1)} in configs/{f}")
            seen[m.group(1)] = 1
if problems:
    for p in problems: print(f"::error::REPO CHECK: {p}")
    sys.exit(1)
print("repo check OK")
