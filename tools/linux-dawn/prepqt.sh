set -e
cd /lab
mkdir -p sdk/lib
for f in qtarch/*.7z;do
 dest=sdk
 if [[ "$f" = qtarch/icu-* ]];then dest=sdk/lib;fi
 7z x -y -o"$dest" "$f" >7z.log 2>7z.err || {
   grep -q 'Dangerous link via another link' 7z.err || { tail -4 7z.err;exit 1; }
   python - "$dest" <<'PY'
import sys
from pathlib import Path
d=Path(sys.argv[1]).resolve()
for l in Path("7z.err").read_text().splitlines():
 if not l.strip():continue
 assert l.startswith("ERROR: Dangerous link via another link was ignored : "),l
 _,link,target=l.split(" : ")
 p=d/link
 assert p.resolve().is_relative_to(d) and p.stat().st_size==0 and (p.parent/target).resolve().is_relative_to(d) and (p.parent/target).is_file()
 p.unlink();p.symlink_to(target)
PY
 }
done
printf '[Paths]\nPrefix=..\n' >sdk/bin/qt.conf
cp sdk/bin/qt.conf sdk/libexec/qt.conf
sdk/bin/qmake -query QT_INSTALL_PREFIX
