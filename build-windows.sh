#!/bin/sh
# Builds build/windows/freevpn.exe (needs Go and git).
set -e
cd "$(dirname "$0")"
mkdir -p build/windows/web
cp main.go go.mod icon.ico build/windows/
cp index.html app.js manifest.json icon-180.png icon-192.png icon-512.png build/windows/web/
cd build/windows
[ -d /tmp/rsrc ] || git clone -q --depth 1 --branch v0.10.2 https://github.com/akavel/rsrc /tmp/rsrc
(cd /tmp/rsrc && go build -o rsrc-bin .)
/tmp/rsrc/rsrc-bin -ico icon.ico -arch amd64 -o rsrc_windows_amd64.syso
GOOS=windows GOARCH=amd64 go build -trimpath -ldflags "-s -w" -o freevpn.exe .
