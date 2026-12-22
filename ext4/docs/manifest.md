# Manifest `ext4.txt`

Written next to `rootfs` by `ext4_extract`. Text, UTF-8, `\n` line ends.

```
ext4 1
block_size=4096
inode_size=256
blocks=...
inodes=...
label=...
uuid=...
<kind>\t<mode>\t<uid>\t<gid>\t<mtime>\t<size>\t<nlink>\t<rdev_major>\t<rdev_minor>\t<path>\t<target>
x\t<xattr name>\t<hex value>
```

- `kind`: `file`, `dir`, `symlink`, `chr`, `blk`, `fifo`, `sock`, or `hardlink` (then `target` is the first path of that inode).
- `mode` is the decimal permission value (`mode & 07777`); the file type is in `kind`.
- The root is the path `.`. Paths use `/`.
- An `x` line belongs to the entry above it. Values are hex, so binary attributes such as `security.capability` survive. `security.selinux` is the SELinux label (NUL terminated).
- Regular files and directories are real files under `rootfs`; everything else exists only in the manifest.
