#!/usr/bin/env bash
# Apenas coleta leituras num aparelho autorizado e já executando a versão debug.
set -euo pipefail
adb_bin="${ADB:-adb}"
pkg=org.nordheim.mare
"$adb_bin" get-state | grep -qx device || { echo 'Nenhum dispositivo autorizado disponível.' >&2; exit 2; }
"$adb_bin" shell pidof "$pkg" >/dev/null || { echo 'Abra NORDHEIM no aparelho.' >&2; exit 2; }
dir="builds/a36-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$dir"
"$adb_bin" shell getprop ro.product.model > "$dir/modelo.txt"
"$adb_bin" shell getprop ro.build.version.release >> "$dir/modelo.txt"
echo 'Inicie o percurso de 30 minutos nas configurações do jogo.'
start=$SECONDS
while (( SECONDS - start <= 1810 )); do
 stamp=$((SECONDS-start))
 "$adb_bin" shell dumpsys meminfo "$pkg" > "$dir/mem-$stamp.txt"
 "$adb_bin" shell dumpsys cpuinfo | grep -F "$pkg" > "$dir/cpu-$stamp.txt" || true
 "$adb_bin" shell dumpsys thermalservice > "$dir/termico-$stamp.txt" || true
 "$adb_bin" shell dumpsys battery | grep -E 'level:|temperature:|voltage:|Charge counter:|powered:' > "$dir/bateria-$stamp.txt" || true
 sleep 30
done
"$adb_bin" exec-out run-as "$pkg" cat files/benchmark.json > "$dir/benchmark.json"
echo "$dir"
