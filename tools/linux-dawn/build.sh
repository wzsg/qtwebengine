#!/usr/bin/env bash
# Run with the fork checked out at $LAB/src. The build, SDK and source
# snapshot are siblings of the checkout and are never added to git.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../../.."
[[ "$here" == "$PWD/src/tools/linux-dawn" ]] || { echo 'Checkout must be named src' >&2; exit 2; }
mkdir -p qtarch extract out
fetch() {
    local hash=$1 filename=$2 url=$3
    if [[ ! -s "$filename" ]]; then
        curl --fail --location --silent --show-error --retry 3 --proto '=https' --proto-redir '=https' "$url" -o "$filename.part"
        mv "$filename.part" "$filename"
    fi
    printf '%s  %s\n' "$hash" "$filename" | sha256sum -c -
}
while read -r hash file url; do
    fetch "$hash" "qtarch/$file" "$url"
done < "$here/sdk.lock"
archive=qtwebengine-everywhere-src-6.140.0.tar.xz
fetch 82352854a1d01dfe6abeefaf023554e4722c1d7df48ba3ce0078f6c0a9c7e1a3 "$archive" \
    "https://download.qt.io/official_releases/qtwebengine/6.140/6.140.0/src/$archive"
if [[ ! -f extract/.ready ]]; then
    tar -xJf "$archive" -C extract --strip-components=1 --wildcards '*/src/3rdparty/*'
    touch extract/.ready
fi
tag=stocklive-qt-compiler:6.140
docker build -t "$tag" - < "$here/Builder.Dockerfile"
docker run --rm -v "$PWD:/lab" \
    -v "$PWD/extract/src/3rdparty:/lab/src/src/3rdparty:ro" \
    --shm-size=3g --ulimit nofile=65536:65536 \
    -e NINJAFLAGS="-j${JOBS:-16}" -e CMAKE_BUILD_PARALLEL_LEVEL=12 \
    "$tag" bash -e -c '
        if [[ ! -f /lab/sdk/.ready ]]; then
            bash /lab/src/tools/linux-dawn/prepqt.sh
            touch /lab/sdk/.ready
        fi
        bash /lab/src/tools/linux-dawn/configure.sh
        export PATH=/lab/sdk/bin:$PATH
        cmake --build out -j12
        cmake --install out --prefix /lab/install --strip
    '
