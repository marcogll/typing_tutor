#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
export PATH="$PWD/.blood/bin:$PATH"
blood build -o build/Teclea
mkdir -p build/Teclea.app/Contents/MacOS
cp build/Teclea build/Teclea.app/Contents/MacOS/Teclea
cp packaging/macos/Info.plist build/Teclea.app/Contents/Info.plist
printf 'Created %s\n' "$PWD/build/Teclea.app"
