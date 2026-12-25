# Writing images

`ext4.writer` builds an ext4 image the way Android's make_ext4fs/mke2fs do for a read-only partition: 4096-byte blocks (1024 and 2048 also work), 256-byte inodes with 32 extra bytes, extents (one level of leaf blocks when a file needs more than four), sparse_super, large_file, huge_file, dir_nlink, extra_isize, ext_attr, an optional internal journal, **no resize inode, no checksums**. Each group is `[superblock + descriptors (sparse_super groups)] [block bitmap] [inode bitmap] [inode table] [data]`. Files are laid out one after the other, so free blocks stay zero and are never written.

```python
from ext4 import Ext4Entry
from ext4.writer import Ext4Params, MemData, ext4_build

root = Ext4Entry()
root.path = "."
root.kind = "dir"
root.mode = 493            # permission bits (0755)
f = Ext4Entry()
f.path = "etc/hosts"       # parent directories are created when missing
f.kind = "file"
f.mode = 420
f.size = 9
f.selabel = "u:object_r:system_file:s0"      # stored as security.selinux
data = MemData()
data.add("etc/hosts", [49, 50, 55, 46, 48, 46, 48, 46, 49])
p = Ext4Params()
p.label = "system"
image = ext4_build([root, f], data, p)       # list[int]
```

## Entries

`Ext4Entry` fields used: `path` (`.` is the root), `kind` (`file`, `dir`, `symlink`, `chr`, `blk`, `fifo`, `sock`), `mode` (permission bits), `uid`, `gid`, `mtime`/`atime`/`ctime`, `size` (files; for a directory a minimum size, so `lost+found` can keep its 16 KiB), `target` (symlinks), `rdev_major`/`rdev_minor`, `xattrs` (any of `user.`, `trusted.`, `security.`, `system.` names, e.g. `security.capability` as raw bytes), `selabel`, `link_of` (path of the first hard link; the entry then shares its inode).

## Large images

`ext4_plan(entries, params)` computes the layout; `ext4_write_image(plan, data, sink)` streams it. Implement `DataSource.read(path, off, n)` and `ImageSink.write(off, bytes)` / `finish(total)` for your own storage; `ext4.files` has `DirData` and `FileSink`. `ext4_regions(plan)` returns `[start, length, ...]` byte ranges that hold data, ascending and merged, for a sparse image writer (everything else is zero).

`Ext4Params`: `block_size`, `inode_size`, `label`, `uuid` (16 bytes; derived from the label when empty), `mkfs_time`, `min_blocks` (minimum size, e.g. the partition size), `extra_blocks`, `extra_inodes`, `default_mtime`, `journal_blocks` (0 = no journal; otherwise an empty JBD2 journal of that many blocks in inode 8), `holes` (`dict` of path to the file blocks left unallocated because they are all zero, as a sparse file).

## From a folder

`ext4.files.ext4_file_pack(dir, "system.img")` reads `dir\ext4.txt` and `dir\rootfs` (see [Manifest format](manifest.md)); files in `rootfs` that the manifest does not list are added with mode 0644 (directories 0755).

`ext4_file_pack` and `ext4_file_plan` also take `journal_blocks=0` and `holes=False`; with `holes=True` all-zero blocks of a file are not allocated, which saves room on a partition of fixed size.

## Like the original image

```python
from ext4.like import ext4_journal_blocks, ext4_match_superblock

like = original_bytes[1024:2048]                  # superblock of the image being replaced
ext4_file_pack(dir, "system.img", journal_blocks=ext4_journal_blocks(like))
ext4_match_superblock("system.img", like)
```

`ext4_match_superblock` copies write and check times, mount limits, error behaviour, last mount path, directory hash seed, default mount options, creation time, flags and (same size only) reserved blocks, then the safe feature flags (`ext4.features`).

## Checking

`ext4.check.ext4_check` is a small fsck used by the tests: it recomputes which blocks and inodes are reachable and compares them with the bitmaps, the group and superblock counters and the link counts.