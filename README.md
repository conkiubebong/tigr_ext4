# tigr_ext4

ext4 filesystem image reader and extractor in pure Tigr, for Android partitions (system, vendor, odm, product). Images are read by block range, so multi-gigabyte files are fine.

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
- Malformed input raises `ValueError`; `lenient` mode lists unreadable subtrees instead.

Runtime: DaoMai/Tigr on Windows x64. Not supported: compressed filesystems, decryption, checksum verification, writing (planned for 0.2.0).

## Origin

The format follows the ext4 Disk Layout from kernel.org. No code from the kernel or e2fsprogs is included. See `ext4/LICENSE-UPSTREAM`.
