# ext4

Read and extract ext4 filesystem images (Android partitions). Data are `list[int]` byte values; images are read by range, never loaded whole.

## Contents

- [Quick start](quick-start.md)
- [Manifest format](manifest.md)
- [Writing images](writer.md)

## API (`import ext4`)

| Function | What it does |
| --- | --- |
| `ext4_open(src) -> Ext4Fs` | open a filesystem behind an `Ext4Source`; raises `ValueError` |
| `ext4_open_bytes(data) -> Ext4Fs` | open an image held in memory |
| `ext4_walk(v) -> list[Ext4Entry]` | every path with kind, mode, uid, gid, times, size, link target, SELinux label, xattrs, hard-link info |
| `ext4_lookup(v, path) -> int` | inode number or -1 |
| `ext4_inode(v, ino) -> Inode` | parsed inode |
| `ext4_read_range(v, inode, off, n)` / `ext4_read_inode(v, inode)` / `ext4_read_path(v, path)` | file content |
| `ext4_read_dir(v, inode) -> list[DirEntry]` | directory entries |
| `ext4_readlink(v, inode) -> str` | symlink target |
| `ext4_xattrs(v, inode) -> list[Xattr]` | extended attributes (`security.selinux`, `security.capability`, ...) |
| `ext4_unsafe_name(path)` | true for paths that must not be extracted |

`v.lenient = True` makes `ext4_walk` skip unreadable subtrees and list them in `v.errors` instead of raising (useful for truncated images).

## API (`import ext4.files`, needs `tigr_fs`)

| Function | What it does |
| --- | --- |
| `ext4_file_open(path, base=0) -> Ext4Fs` | open an image file (or a partition at byte `base`) by range reads |
| `ext4_file_list(path)` / `ext4_file_read(path, inner)` | list / read |
| `ext4_file_extract(path, dir)` / `ext4_extract(v, dir)` | extract to `dir\rootfs` plus `dir\ext4.txt` |

## API (`import ext4.check`)

| Function | What it does |
| --- | --- |
| `ext4_check(v, limit=40) -> list[str]` | read-only consistency check (bitmaps, free counts, link counts, shared blocks, layout); empty means consistent |

## API (`import ext4.features`, needs `tigr_fs`)

| Function | What it does |
| --- | --- |
| `ext4_match_features(path, compat, incompat, ro_compat) -> list[int]` | add the original's flags that need no new structures: dir_index, flex_bg, gdt_csum, and encrypt, casefold (UTF-8), verity as on Android userdata |

## API (`import ext4.writer`, pure)

See [Writing images](writer.md): `ext4_plan`, `ext4_write_image`, `ext4_build`, `ext4_regions`, `ext4_parse_manifest`, `Ext4Params`, `DataSource`, `ImageSink`.

## API (`import ext4.like`, needs `tigr_fs`)

| Function | What it does |
| --- | --- |
| `ext4_journal_blocks(superblock) -> int` | journal size of the image with this superblock, 0 when it has none |
| `ext4_match_superblock(path, original)` | copy the original settings and safe feature flags into the image at `path` |

## API (`ext4.files`, writing)

| Function | What it does |
| --- | --- |
| `ext4_file_pack(dir, dst, min_blocks=0, extra_blocks=0, extra_inodes=0, journal_blocks=0, holes=False) -> Ext4Plan` | build the image `dst` from `dir\rootfs` + `dir\ext4.txt` |
| `ext4_file_plan(dir, ...)` | the plan only (to get `ext4_regions` for a sparse image) |
| `FileSink`, `DirData` | the on-disk sink and data source used by the above |

## Folder round trip

File data is copied in large blocks (`ext4.rawcopy`). Names that cannot exist side by side on Windows are written under other names and listed in `names.txt` (`path<TAB>name on disk`); `ext4_disk_names(srcdir)` reads it back.
