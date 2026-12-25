# tigr_ext4

ext4 filesystem image reader, extractor and writer in pure Tigr, for Android partitions (system, vendor, odm, product). Images are read by block range, so multi-gigabyte files are fine.

See [the documentation](ext4/docs/README.md).

## Install

```sh
daomai install tigr_ext4
daomai install tigr_fs          # only for ext4.files
daomai install tigr_win32       # needed by tigr_fs on Windows
```

DaoMai 0.2.4 does not install dependencies, hence the extra lines. The in-memory API needs none of them.

## Import

```python
import ext4
from ext4.files import ext4_file_open, ext4_file_extract
```

## Quick start

```python
from ext4 import ext4_walk
from ext4.files import ext4_file_open

v = ext4_file_open("vendor.img")
for e in ext4_walk(v):
    print(e.path + " " + e.selabel)
```

## Capabilities

- Superblock, 32/64-bit and meta_bg group descriptors, 128/256-byte inodes, extent trees (any depth), old block maps, holes, uninitialized extents.
- Linear and htree directories, symlinks (fast, slow, inline), inline data, hard-link detection.
- Extended attributes including `security.selinux` and `security.capability`.
- `ext4_extract`: files to `rootfs`, everything else (symlinks, devices, modes, owners, xattrs) to a manifest; unsafe names are refused.
- `ext4.writer` / `ext4_file_pack`: build an Android-style ext4 image (4096-byte blocks, 256-byte inodes, extents, optional journal) from a folder and the manifest, keeping modes, owners, SELinux labels, capabilities, symlinks, devices and hard links; `ext4_regions` lists the data ranges for a sparse image writer.
- `ext4.like.ext4_match_superblock`: give a rebuilt image the settings and safe feature flags of the image it replaces.
- `ext4.check.ext4_check`: read-only consistency check (bitmaps, counters, link counts).
- Malformed input raises `ValueError`; `lenient` mode lists unreadable subtrees instead.

Runtime: DaoMai/Tigr on Windows x64. Not supported: compressed filesystems, decryption, checksum verification (reading), metadata checksums/htree (writing).

## Origin

The format follows the ext4 Disk Layout from kernel.org. No code from the kernel or e2fsprogs is included. See `ext4/LICENSE-UPSTREAM`.
