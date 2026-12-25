# Module map

## Capabilities

| Capability | Public API | Verified target |
| --- | --- | --- |
| Open and parse | `ext4_open`, `ext4_open_bytes`, `Ext4Fs`, `Ext4Source`, `MemSource`, `ext4_summary` | windows-x64 |
| Inodes and content | `ext4_inode`, `ext4_read_range`, `ext4_read_inode`, `ext4_readlink`, `inode_extents`, `inode_kind`, `inode_rdev` | windows-x64 |
| Directories and paths | `ext4_read_dir`, `ext4_lookup`, `ext4_read_path`, `ext4_walk`, `Ext4Entry` | windows-x64 |
| Extended attributes | `ext4_xattrs`, `xattr_find`, `selinux_label`, `Xattr` | windows-x64 |
| Files on disk | `ext4.files`: `FileSource`, `ext4_file_open`, `ext4_file_list`, `ext4_file_read`, `ext4_file_extract`, `ext4_extract` | windows-x64 |
| Build images | `ext4.writer`: `ext4_plan`, `ext4_write_image`, `ext4_build`, `ext4_regions`, `ext4_parse_manifest`, `Ext4Params`, `DataSource`, `ImageSink`; `ext4.files`: `ext4_file_pack`, `ext4_file_plan` | windows-x64 |
| Original feature flags | `ext4.features`: `ext4_match_features`, `ext4_desc_checksum` (adds dir_index, flex_bg, gdt_csum and the userdata flags encrypt, casefold with its encoding, verity to a written image; quota and project are not faked) | windows-x64 |
| Match the original superblock | `ext4.like`: `ext4_journal_blocks`, `ext4_match_superblock` | windows-x64 |
| Consistency check | `ext4.check`: `ext4_check` | windows-x64 |

Public import: `ext4`; install with `daomai install tigr_ext4`.
Direct dependencies: none for `ext4`, `ext4.writer` and `ext4.check`; `ext4.files`, `ext4.features` and `ext4.like` need `tigr_fs` and `tigr_win32`.

## Scope

Reads ext2/3/4 images: 32/64-bit group descriptors, meta_bg, flex_bg, 128/256-byte inodes, extent trees of any depth, the old block map, linear and htree directories, fast and slow symlinks, xattrs in the inode, in an xattr block or in an EA inode, inline data, holes and uninitialized extents. The journal is ignored and checksums are not verified. Writes images with an optional empty internal journal and without resize inode or metadata checksums. Not done: compressed filesystems, decrypting encrypted files, htree directories and 64-bit group descriptors when writing, extent trees deeper than one level.

## Source ownership

Written from the format description. No upstream source is copied.

## Upstream references

- ext4 Disk Layout (kernel.org): the format. See `LICENSE-UPSTREAM`.
