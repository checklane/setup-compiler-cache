#!/usr/bin/env bash
# Installs the tools named in TOOLS and points the job's later steps at them.
# Where their results are kept is Checklane's to say: a Checklane runner with
# the tool's cache switched on already has the variable that names it.
set -euo pipefail

SCCACHE_VERSION=v0.23.0
SCCACHE_SHA256_X64=14a7dbbc66390341a5107c442d01e2c79b384d9730eaa5e480c7fbb75133fecb
SCCACHE_SHA256_ARM64=1fbb6f1e11cd2ffff123b448c45d4b436f79f308a7134a9f1bfb3f1138109007

fail() {
    echo "::error::$1"
    exit 1
}

warn_if_off() {
    local tool=$1 variable=$2
    if [ -z "${!variable:-}" ]; then
        echo "::warning::Checklane's $tool cache is not on for this job, so $tool only keeps results until the job ends."
    fi
}

setup_ccache() {
    if ! command -v ccache >/dev/null; then
        local sudo=
        [ "$(id -u)" = 0 ] || sudo=sudo
        $sudo apt-get install -y -q ccache || { $sudo apt-get update -q && $sudo apt-get install -y -q ccache; }
    fi
    # The package's folder of compiler names: first on PATH, gcc, g++, cc and
    # the rest go through ccache with the build's commands unchanged.
    [ -d /usr/lib/ccache ] || fail "ccache has no compiler folder at /usr/lib/ccache"
    echo /usr/lib/ccache >>"$GITHUB_PATH"
    # Checklane names its cache in ccache's machine-wide config, and says so here.
    [ -n "${CCACHE_REMOTE_STORAGE:-}" ] || warn_if_off ccache CHECKLANE_CCACHE
}

setup_sccache() {
    local arch sum
    case "$(uname -m)" in
    x86_64) arch=x86_64 sum=$SCCACHE_SHA256_X64 ;;
    aarch64) arch=aarch64 sum=$SCCACHE_SHA256_ARM64 ;;
    *) fail "sccache is set up on x64 and arm64 only" ;;
    esac
    local name="sccache-$SCCACHE_VERSION-$arch-unknown-linux-musl" folder
    folder=$(mktemp -d "${RUNNER_TEMP:-/tmp}/sccache.XXXXXX")
    curl -fsSL --retry 3 -o "$folder/$name.tar.gz" \
        "https://github.com/mozilla/sccache/releases/download/$SCCACHE_VERSION/$name.tar.gz"
    echo "$sum  $folder/$name.tar.gz" | sha256sum -c - >/dev/null || fail "the sccache download is not the one expected"
    tar -xzf "$folder/$name.tar.gz" -C "$folder" --strip-components=1 "$name/sccache"
    echo "$folder" >>"$GITHUB_PATH"
    {
        echo "RUSTC_WRAPPER=$folder/sccache"
        # sccache can't cache what Cargo builds incrementally.
        echo "CARGO_INCREMENTAL=0"
    } >>"$GITHUB_ENV"
    warn_if_off sccache SCCACHE_WEBDAV_ENDPOINT
}

wanted=$(tr ',' ' ' <<<"${TOOLS:-}" | xargs)
[ -n "$wanted" ] || fail "tools names nothing: use ccache, sccache or both"
# Named first, so a typo fails before anything is installed.
for tool in $wanted; do
    case "$tool" in
    ccache | sccache) ;;
    *) fail "tools: \"$tool\" is not ccache or sccache" ;;
    esac
done
for tool in $wanted; do
    "setup_$tool"
done
