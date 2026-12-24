"""Extract regular files and directories only. Never merge with existing data."""
import shutil
import stat
import sys
import tarfile
import zipfile
from pathlib import Path


def unpack(src, dest):
    zipped = zipfile.is_zipfile(src)
    archive = zipfile.ZipFile(src) if zipped else tarfile.open(src, "r:*")
    with archive:
        dest.mkdir(mode=0o700)
        try:
            for item in archive.infolist() if zipped else archive:
                name = item.filename if zipped else item.name
                path = Path(name)
                if path.is_absolute() or ".." in path.parts or "\\" in name:
                    raise ValueError(f"unsafe path: {name!r}")
                if zipped:
                    kind = stat.S_IFMT(item.external_attr >> 16)
                    if kind not in (0, stat.S_IFDIR, stat.S_IFREG):
                        raise ValueError(f"unsupported entry: {name!r}")
                    directory = item.is_dir()
                else:
                    if not (item.isdir() or item.isfile()):
                        raise ValueError(f"unsupported entry: {name!r}")
                    directory = item.isdir()
                target = dest / path
                if directory:
                    target.mkdir(parents=True, exist_ok=True)
                    continue
                target.parent.mkdir(parents=True, exist_ok=True)
                stream = archive.open(item) if zipped else archive.extractfile(item)
                with stream, target.open("xb") as output:
                    shutil.copyfileobj(stream, output)
        except BaseException:
            shutil.rmtree(dest, ignore_errors=True)
            raise


if len(sys.argv) not in (2, 3):
    sys.exit("Usage: extract ARCHIVE [DIRECTORY]")
src = Path(sys.argv[1])
dest = Path(sys.argv[2]) if len(sys.argv) == 3 else Path(src.name + ".out")
try:
    if not src.is_file():
        raise ValueError("expected a regular archive file")
    unpack(src, dest)
except tarfile.ReadError:
    sys.exit("extract: unsupported or damaged archive (expected ZIP or tar)")
except Exception as error:
    sys.exit(f"extract: {error}")
print(dest)
