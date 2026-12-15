#!/usr/bin/env bash
# Execute a partir da cópia de trabalho. A opção --art recria arquivos gerados.
set -eu -o pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
blender_bin="${BLENDER:-blender}"
build_dir="${BUILD_DIR:-$PWD/builds}"
mkdir -p "$build_dir"
if [[ " $* " == *" --art "* ]]; then
    python3 tools/surfaces.py
    python3 tools/music.py
    for script in abbey vigils; do
        "$blender_bin" --background --threads 2 --python-exit-code 1 --python "blender/scripts/$script.py"
    done
fi
python3 tools/verify.py
"$godot_bin" --headless --import
if [[ " $* " == *" --pictures "* ]]; then
    W="$build_dir" "$godot_bin" --rendering-method gl_compatibility --resolution 1400x900 --audio-driver Dummy --script tests/catalog.gd
    W="$build_dir" XDG_DATA_HOME="$build_dir/test-data" "$godot_bin" --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 5 --script tests/photography.gd
    W="$build_dir" XDG_DATA_HOME="$build_dir/test-data" "$godot_bin" --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 5 --script tests/photography.gd -- --zones
fi
run_test() {
    local name="$1"
    shift
    XDG_DATA_HOME="$build_dir/test-data" timeout 90 "$godot_bin" --headless "$@" 2>&1 | tee "$build_dir/$name.log"
    if grep -E 'ERROR:|^FAIL |SCRIPT ERROR' "$build_dir/$name.log"; then exit 1; fi
}
run_test campaign -- --qa
grep -q 'RESULT 96 PASS / 0 FAIL' "$build_dir/campaign.log"
run_test journey --fixed-fps 60 --script tests/journey.gd
grep -q 'FAILURES 0' "$build_dir/journey.log"
run_test verdrak --script tests/verdrak_collision.gd
grep -q 'RESULTADO .* 0 falhas' "$build_dir/verdrak.log"
for platform in "$@"; do
    case "$platform" in
        Linux) file=Ashen-Requiem.x86_64 ;;
        Windows) file=Ashen-Requiem.exe ;;
        Android) file=Ashen-Requiem.apk ;;
        --art|--pictures) continue ;;
        *) echo "Plataforma desconhecida $platform" >&2; exit 1 ;;
    esac
    "$godot_bin" --headless --export-release "$platform" "$build_dir/$file"
    if [[ "$platform" == Android ]]; then
        apksigner verify --verbose "$build_dir/$file"
        zipalign -c -P 16 4 "$build_dir/$file"
        unzip -tq "$build_dir/$file"
    fi
    if [[ "$platform" == Linux ]]; then
        XDG_DATA_HOME="$build_dir/test-data" "$build_dir/$file" --headless -- --check-startup
    fi
done
