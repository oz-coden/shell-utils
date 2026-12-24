"""Remove only the documented, unmodified loader block."""
import os
import sys
import tempfile
from pathlib import Path

block = b'''if [[ -r "$HOME/.local/share/shell-utils/init.bash" ]]; then
    source "$HOME/.local/share/shell-utils/init.bash"
fi'''
rc = Path.home() / ".bashrc"


def main():
    if sys.argv[1:] not in ([], ["--apply"]):
        sys.exit("Usage: shell-utils-uninstall [--apply]")
    if rc.is_symlink() or not rc.is_file() or rc.stat().st_nlink != 1:
        sys.exit("Expected a regular, unlinked ~/.bashrc. Please edit it manually.")
    data = rc.read_bytes()
    lines = data.splitlines(keepends=True)
    matches = [i for i in range(len(lines))
               if b"".join(lines[i:i+3]).removesuffix(b"\n") == block]
    if len(matches) != 1:
        sys.exit("Expected exactly one standard loader block. No changes made.")
    i = matches[0]
    print(f"{rc}: remove lines {i+1}-{i+3}. Keep the repository.")
    if not sys.argv[1:]:
        print("Preview only. Run shell-utils-uninstall --apply to proceed.")
        return
    with tempfile.NamedTemporaryFile(dir=rc.parent, prefix=".bashrc.bak.", delete=False) as backup:
        backup.write(data)
    print("Backup:", backup.name)
    del lines[i:i+3]
    with tempfile.NamedTemporaryFile(dir=rc.parent, delete=False) as tmp:
        tmp.write(b"".join(lines))
    try:
        if rc.is_symlink() or rc.read_bytes() != data:
            sys.exit("Configuration changed. Aborting.")
        os.chmod(tmp.name, rc.stat().st_mode & 0o777)
        os.replace(tmp.name, rc)
    finally:
        Path(tmp.name).unlink(missing_ok=True)
    print("Open a new Bash session to finish.")


try:
    main()
except OSError as error:
    sys.exit(f"shell-utils-uninstall: {error}")
