#!/usr/bin/env bash
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.org GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.org
mkdir "$tmp/src"
cp -R modules lib bin README.md init.bash "$tmp/src"
cd "$tmp/src"
unset GIT_DIR GIT_WORK_TREE
git init -qb main
git add .
git commit -qm base
git clone -q . "$tmp/with space"
cd "$tmp/with space"
source ./init.bash
cd "$tmp/src"
unset GIT_DIR GIT_WORK_TREE
echo 'shell_utils_demo() { echo ok; }' >>modules/update.bash
git commit -qam next
cd "$tmp"
[[ $(shell-utils-update --check) == Remote* ]]
[[ ! -e "$tmp/with space/.git/FETCH_HEAD" ]]
shell-utils-update
[[ $(shell_utils_demo) == ok && $PWD == "$tmp" ]]
shell-utils-update
cd "$tmp/with space"
expect_stop(){ if shell-utils-update; then exit 1; fi; }
touch extra
expect_stop
git add extra; git commit -qm local
expect_stop
git switch -qc feature
expect_stop
export HOME="$tmp"
cd "$tmp"
mkcd 'nested dir/child'
[[ $PWD == "$tmp/nested dir/child" ]]
cd "$tmp"
disk-usage . 2 >/dev/null
top-processes memory 2 >/dev/null
python3 - <<'PY'
from zipfile import ZipFile
from pathlib import Path
import tarfile
Path("example").write_text("ok")
with tarfile.open("sample.tgz", "w:gz") as tf:
    tf.add("example")
with ZipFile("sample.zip", "w") as z:
    z.write("example")
with ZipFile("bad.zip", "w") as z:
    z.writestr("../outside", "invalid")
PY
extract sample.zip
extract sample.tgz result
[[ $(cat sample.zip.out/example) == ok && $(cat result/example) == ok ]]
if extract bad.zip || extract sample.zip result; then exit 1; fi
[[ ! -e outside && ! -e bad.zip.out && -f result/example ]]
echo keep > .bashrc
grep -A2 '^if .*shell-utils/init.bash' src/README.md >> .bashrc
cp .bashrc original
shell-utils-uninstall
cmp original .bashrc
shell-utils-uninstall --apply
cmp original .bashrc.bak.*
[[ $(cat .bashrc) == keep ]]
echo PASS
