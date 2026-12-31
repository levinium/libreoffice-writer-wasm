#!/bin/bash
# Ubuntu 24.04: room, spare memory for the final link, and what LibreOffice needs to build.
set -euo pipefail
sudo rm -rf /usr/share/dotnet /usr/local/lib/android /opt/ghc /usr/local/.ghcup /opt/hostedtoolcache/CodeQL /usr/local/share/boost /usr/share/swift || true
if [ "${1:-}" = lo ]; then sudo fallocate -l 12G /spare.swap && sudo chmod 600 /spare.swap && sudo mkswap -q /spare.swap && sudo swapon /spare.swap; fi
export DEBIAN_FRONTEND=noninteractive
sudo sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/ubuntu.sources
sudo apt-get update -q
[ "${1:-}" != lo ] || sudo -E apt-get build-dep -yq libreoffice
sudo -E apt-get install -yq --no-install-recommends ccache meson ninja-build nasm gperf bison flex autoconf automake libtool pkg-config zip unzip xsltproc libxml2-utils gettext brotli
df -h /; free -g
