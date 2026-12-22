# Quick start

```python
from ext4 import ext4_walk, ext4_read_path
from ext4.files import ext4_file_open, ext4_file_extract

v = ext4_file_open("system.img")        # a raw image; use tigr_sparse_img first for sparse ones
for e in ext4_walk(v):
    print(e.kind + " " + str(e.mode) + " " + str(e.uid) + ":" + str(e.gid) + " " + e.path + " " + e.selabel)

build_prop = ext4_read_path(v, "system/build.prop")
ext4_file_extract("system.img", "out")   # out\rootfs and out\ext4.txt
```

In memory: `ext4_open_bytes(data)`. A partition inside a larger file: `ext4_file_open(path, base)`.
