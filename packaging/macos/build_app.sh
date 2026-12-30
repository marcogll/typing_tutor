#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
export PATH="$PWD/.blood/bin:$PATH"
blood build -o build/TypingTutor
mkdir -p "build/Typing Tutor.app/Contents/MacOS"
cp build/TypingTutor "build/Typing Tutor.app/Contents/MacOS/TypingTutor"
cp packaging/macos/Info.plist "build/Typing Tutor.app/Contents/Info.plist"
printf 'Created %s\n' "$PWD/build/Typing Tutor.app"
