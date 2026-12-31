#!/bin/bash
# Emscripten, then the Qt that LibreOffice's own instructions name, built for the browser.
set -euo pipefail; . "$(dirname "$0")/versions.env"; cd ~
git clone -q https://github.com/emscripten-core/emsdk.git
(cd emsdk && git checkout -q "$EMSDK" && ./emsdk install "$EMSDK" && ./emsdk activate "$EMSDK"); . emsdk/emsdk_env.sh
git clone -q -b "$QT_BRANCH" https://github.com/allotropia/qt5.git
cd qt5; git checkout -q "$QT5_COMMIT"; ./init-repository -f --module-subset=qtbase
git -C qtbase fetch -q https://github.com/allotropia/qtbase.git "$QTBASE_COMMIT"; git -C qtbase checkout -q "$QTBASE_COMMIT"
./configure -opensource -confirm-license -xplatform wasm-emscripten -feature-thread -nomake tests -nomake examples -prefix ~/qt-install QMAKE_CFLAGS+=-sSUPPORT_LONGJMP=wasm QMAKE_CXXFLAGS+=-sSUPPORT_LONGJMP=wasm
make -j"$(nproc)" module-qtbase; make -j"$(nproc)" install
cp LICENSE.GPL3 ~/qt5-LICENSE.GPL3 || cp qtbase/LICENSE.GPL3 ~/qt5-LICENSE.GPL3
rm -rf ~/emsdk/downloads
