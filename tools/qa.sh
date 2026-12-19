#!/usr/bin/env bash
# Execute na raiz com Godot 4.7.2 em PATH.
set -euo pipefail
mkdir -p builds
GODOT="${GODOT:-godot}"
verify() {
 local report="builds/$1.log"
 shift
 "$GODOT" "$@" 2>&1 | tee "$report"
 if grep -Eq 'SCRIPT ERROR|ERROR:|FALHA:' "$report"; then
   echo 'O Godot registrou um erro' >&2
   exit 1
 fi
}
verify import --headless --import
verify unit --headless -s tests/suite.gd
verify integration --headless --fixed-fps 60 -s tests/game.gd
verify salfrio --headless --fixed-fps 60 -s tests/salfrio.gd
verify boot --headless --quit-after 15
verify touch --headless --quit-after 15 -- --touch
