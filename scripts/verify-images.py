#!/usr/bin/env python3
"""Verify AX3600 images: factory.ubi + initramfs-factory.ubi (UBI,
magic 'UBI#') and sysupgrade.bin (tar). Structural check only.
Usage: verify-images.py <factory.ubi> <sysupgrade.bin> <initramfs.ubi>
"""
import os, sys, tarfile
MIN_SIZE = 1 * 1024 * 1024
def fail(m):
    print(f"::error::{m}"); return 1
def main(factory, sysupgrade, initramfs):
    status = 0
    for path in (factory, sysupgrade, initramfs):
        if not os.path.isfile(path):
            status = fail(f"IMAGE MISSING: {path}"); continue
        size = os.path.getsize(path); print(f"{path}: {size} bytes")
        if size < MIN_SIZE:
            status = fail(f"IMAGE TOO SMALL (<1 MiB): {path} ({size} bytes)")
    if status: return status
    for path in (factory, initramfs):
        with open(path, "rb") as f: magic = f.read(4)
        if magic != b"UBI#":
            return fail(f"NOT A UBI IMAGE: {path} (magic {magic!r}, expected b'UBI#')")
    if not tarfile.is_tarfile(sysupgrade):
        return fail(f"SYSUPGRADE IS NOT A TAR IMAGE: {sysupgrade}")
    print("=== IMAGES OK (UBI factory/initramfs, tar sysupgrade) ===")
    return 0
if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("usage: verify-images.py <factory.ubi> <sysupgrade.bin> <initramfs.ubi>"); sys.exit(1)
    sys.exit(main(*sys.argv[1:]))
