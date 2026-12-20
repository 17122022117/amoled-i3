#!/usr/bin/env bash
# ./voice/install.sh [model]     default: large-v3-turbo (about 1.6 GB of VRAM)
# Smaller and faster: small.en, base.en, tiny.en
# Run ./install.sh first. Builds voxtype with fixes to live typing.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
. ../scripts/lib.sh
MODEL=${1:-large-v3-turbo}
VERSION=v1.3.2
[ -d "$CONF/quickshell/shaders" ] || die "Run ./install.sh first."
find_i3_config

PACKAGES="cava xdotool xclip libx11 git rust cmake clang shaderc vulkan-headers vulkan-icd-loader spirv-headers alsa-lib pkgconf"
if command -v pacman >/dev/null; then
    missing=$(pacman -T $PACKAGES || true)
    if [ -n "$missing" ] && [ -z "${SKIP_PACKAGES:-}" ]; then
        say "Installing packages"
        # shellcheck disable=SC2086
        sudo pacman -S --needed $missing
    fi
else
    echo "Not Arch: you need these: $PACKAGES"
fi

say "Building voxtype $VERSION (takes a few minutes)"
BUILD=${XDG_CACHE_HOME:-$HOME/.cache}/amoled-i3
mkdir -p "$BUILD"
[ -d "$BUILD/voxtype" ] || git clone -q --depth 1 --branch "$VERSION" https://github.com/peteonrails/voxtype.git "$BUILD/voxtype"
export CARGO_TARGET_DIR="$BUILD/target" CARGO_PROFILE_RELEASE_LTO=thin CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16
PATCH=$PWD/live-typing.patch
(
    cd "$BUILD/voxtype"
    git checkout -q -- .
    git apply "$PATCH"
    # whisper.cpp includes one shader header twice, which newer shaderc rejects
    cargo fetch -q --locked
    sys=$(cargo metadata --format-version 1 --locked --offline | python3 -c '
import json, os, sys
print(next(os.path.dirname(p["manifest_path"]) for p in json.load(sys.stdin)["packages"] if p["name"] == "whisper-rs-sys"))')
    rm -rf "$BUILD/whisper-rs-sys"
    cp -r "$sys" "$BUILD/whisper-rs-sys"
    rte=$BUILD/whisper-rs-sys/whisper.cpp/ggml/src/ggml-vulkan/vulkan-shaders/rte.glsl
    printf '#ifndef RTE_GLSL\n#define RTE_GLSL\n%s\n#endif\n' "$(cat "$rte")" > "$rte.new"
    mv "$rte.new" "$rte"
    sed -i "/^\[patch.crates-io\]/a whisper-rs-sys = { path = \"$BUILD/whisper-rs-sys\" }" Cargo.toml
    cargo build --release --features gpu-vulkan --bin voxtype
)

say "Installing"
systemctl --user stop voxtype 2>/dev/null || true
track "$HOME/.local/bin/voxtype"
install -Dm755 "$CARGO_TARGET_DIR/release/voxtype" "$HOME/.local/bin/voxtype"
put config.toml "$CONF/voxtype/config.toml"
sed -i "s/@MODEL@/$MODEL/" "$CONF/voxtype/config.toml"
put bin "$CONF/voxtype/bin"
put voxtype.service "$CONF/systemd/user/voxtype.service"
if command -v nvidia-smi >/dev/null; then   # don't pick the CPU's built-in graphics
    sed -i '/^ExecStart/i Environment=VOXTYPE_VULKAN_DEVICE=nvidia' "$CONF/systemd/user/voxtype.service"
fi
say "Downloading the $MODEL model"
"$HOME/.local/bin/voxtype" setup --download --model "$MODEL" --quiet --no-post-install

track "$I3"
track "$(dirname "$I3")/amoled-voice.conf"
python3 ../scripts/i3-include.py "$I3" ../config/i3/amoled-voice.conf
i3 -C -c "$I3" || die "i3 doesn't accept the new config. Run ./uninstall.sh to undo."
systemctl --user daemon-reload
[ -z "${DISPLAY:-}" ] || systemctl --user import-environment DISPLAY XAUTHORITY 2>/dev/null || true
systemctl --user restart voxtype
[ -n "${DISPLAY:-}" ] && i3-msg -q reload 2>/dev/null || true
pkill -x quickshell 2>/dev/null || true   # restarts by itself and finds voxtype
say "Done. Tap Mod+x, talk, tap it again. The build files in $BUILD can be deleted."
