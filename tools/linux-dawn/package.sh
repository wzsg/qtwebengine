#!/usr/bin/env bash
# Package the ABI-matched overlay only. No application code or credentials.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../../.."
[[ "$here" == "$PWD/src/tools/linux-dawn" ]] || exit 2
rev=$(git -C src rev-parse HEAD)
tag=${1:-qtwebengine-webgpu:6.140.0}
stage=$(mktemp -d "$PWD/.image-XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
qt="$stage/Qt"
mkdir -p "$qt"/{lib,libexec,qml,translations} "$stage/licenses/qtwebengine"
cp -a src/LICENSES/. "$stage/licenses/qtwebengine/"
cp src/CHROMIUM_VERSION "$stage/"
for name in Core Quick QuickDelegatesQml Widgets; do
    file="libQt6WebEngine$name.so.6"
    cp -L "install/lib/$file" "$qt/lib/$file"
done
cp install/libexec/QtWebEngineProcess "$qt/libexec/"
cp -a install/qml/QtWebEngine "$qt/qml/"
cp -a install/translations/qtwebengine_locales "$qt/translations/"
cp -a install/resources "$qt/"
find "$qt" -type f \( -name '*.debug' -o -name '*.a' \) -delete
test -s "$qt/resources/icudtl.dat"
test -s "$qt/translations/qtwebengine_locales/ko.pak"
test -x "$qt/libexec/QtWebEngineProcess"
test -s "$qt/qml/QtWebEngine/libqtwebenginequickplugin.so"
grep -aq QTWEBENGINE_ENABLE_WEBGPU "$qt/lib/libQt6WebEngineCore.so.6"
if [[ -f extract/src/3rdparty/chromium/LICENSE ]]; then
    cp extract/src/3rdparty/chromium/LICENSE "$stage/licenses/chromium.txt"
fi
cp extract/src/3rdparty/chromium/third_party/dawn/LICENSE "$stage/licenses/dawn.txt"
cp "$here/Overlay.Dockerfile" "$stage/Dockerfile"
docker build --build-arg "REVISION=$rev" -t "$tag" "$stage"
