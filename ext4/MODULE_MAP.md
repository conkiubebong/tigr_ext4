# Module map

## Capabilities

| Capability | Public API | Verified target |
| --- | --- | --- |
| Open and parse | `ext4_open`, `ext4_open_bytes`, `Ext4Fs`, `Ext4Source`, `MemSource`, `ext4_summary` | windows-x64 |
| Inodes and content | `ext4_inode`, `ext4_read_range`, `ext4_read_inode`, `ext4_readlink`, `inode_extents`, `inode_kind`, `inode_rdev` | windows-x64 |
| Directories and paths | `ext4_read_dir`, `ext4_lookup`, `ext4_read_path`, `ext4_walk`, `Ext4Entry` | windows-x64 |
| Extended attributes | `ext4_xattrs`, `xattr_find`, `selinux_label`, `Xattr` | windows-x64 |
| Files on disk | `ext4.files`: `FileSource`, `ext4_file_open`, `ext4_file_list`, `ext4_file_read`, `ext4_file_extract`, `ext4_extract` | windows-x64 |

Public import: `ext4`; install with `daomai install tigr_ext4`.
Direct dependencies: none for `ext4`; `ext4.files` needs `tigr_fs` and `tigr_win32`.

## Scope

Reads ext2/3/4 images: 32/64-bit group descriptors, meta_bg, flex_bg, 128/256-byte inodes, extent trees of any depth, the old block map, linear and htree directories, fast and slow symlinks, xattrs in the inode, in an xattr block or in an EA inode, inline data, holes and uninitialized extents. The journal is ignored and checksums are not verified. Not done: compressed filesystems, decrypting encrypted files, writing.

## Source ownership

Written from the format description. No upstream source is copied.

## Upstream references

- ext4 Disk Layout (kernel.org): the format. See `LICENSE-UPSTREAM`.
