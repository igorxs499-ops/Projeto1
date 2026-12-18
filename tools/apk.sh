#!/usr/bin/env bash
set -euo pipefail
: "${ANDROID_HOME:?Configure ANDROID_HOME e as opções de exportação no editor}"
tools="$ANDROID_HOME/build-tools/${BUILD_TOOLS:-36.0.0}"
mkdir -p builds
"${GODOT:-godot}" --headless --export-debug Android
apk=builds/Nordheim-arm64.apk
"$tools/apksigner" verify --verbose "$apk"
"$tools/zipalign" -c -P 16 4 "$apk"
"$tools/aapt2" dump badging "$apk" > builds/manifest.txt
grep -E "^package:|^minSdkVersion:|^targetSdkVersion:|^native-code:" builds/manifest.txt
grep -Fxq "native-code: 'arm64-v8a'" builds/manifest.txt
if grep -q "android.permission.INTERNET" builds/manifest.txt; then
 echo 'Permissão de rede inesperada' >&2
 exit 1
fi
sha256sum "$apk"
