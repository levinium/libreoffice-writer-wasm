#!/bin/bash
# Usage: libreoffice.sh minutes   Exit 0 finished, 75 out of time (run again: ccache keeps what was compiled).
set -euo pipefail; here=$(cd "$(dirname "$0")" && pwd); . "$here/versions.env"; . ~/emsdk/emsdk_env.sh
mkdir -p ~/lo ~/external ~/tarballs; cd ~/tarballs
gpg --batch -q --import "$here/libreoffice-signing-key.asc"
for n in libreoffice libreoffice-dictionaries libreoffice-translations; do
  f=$n-$LO.tar.xz; curl -fsSL --retry 5 -O "$LO_URL/$f" -O "$LO_URL/$f.asc"
  gpg --batch --status-fd 1 --verify "$f.asc" "$f" 2>/dev/null | grep "VALIDSIG $LO_KEY" >/dev/null || { echo "Bad signature: $f"; exit 1; }
  tar -xf "$f" -C ~/lo --strip-components=1; rm "$f"
done
cd ~/lo; export CCACHE_DIR=~/ccache CCACHE_MAXSIZE=5G CCACHE_COMPRESS=1
for p in "$here"/patches/*.patch; do [ ! -e "$p" ] || patch -p1 < "$p"; done
cat > autogen.input <<X
--with-distro=LibreOfficeWASM32
--with-wasm-module=writer
--enable-ccache
--with-external-tar=$HOME/external
--disable-werror
--with-build-platform-configure-options=--disable-werror --enable-ccache
QT5DIR=$HOME/qt-install
X
./autogen.sh
code=0; timeout -k 60 "$1m" make PARALLELISM="$(nproc)" > ~/build.log 2>&1 & pid=$!
while kill -0 $pid 2>/dev/null; do sleep 120; echo "$(date +%T) $(tail -n 1 ~/build.log | cut -c1-140)"; done
wait $pid || code=$?; ccache -s | head -12; df -h /
[ $code != 124 ] || exit 75
[ $code = 0 ] || { grep -nE 'error:|Error [0-9]+|Killed|undefined symbol' ~/build.log | tail -40; tail -n 60 ~/build.log; exit $code; }
out=~/engine; mkdir -p $out; cp workdir/installation/LibreOffice/emscripten/soffice.{js,wasm,data,data.js.metadata} $out/
cp COPYING.MPL $out/LICENSE-LibreOffice.txt 2>/dev/null || cp COPYING* $out/; cp ~/qt5-LICENSE.GPL3 $out/LICENSE-Qt.txt 2>/dev/null || true; cp autogen.input "$here/versions.env" $out/
bash "$here/extras.sh" $out ~/lo/dictionaries/en
cd $out; ls -l; for f in soffice.js soffice.wasm soffice.data; do brotli -q 11 -w 24 --rm "$f" & done; wait; sha256sum * > SHA256.txt; cat SHA256.txt; ls -l
