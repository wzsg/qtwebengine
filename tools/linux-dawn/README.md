# Experimental Qt WebEngine on Linux with Dawn

This branch starts at Qt WebEngine v6.140.0, Chromium 140.0.7339.264,
and uses the Qt 6.12.1 x86-64 SDK. It retains Skia's existing output path.
Dawn is built only when the experimental CMake feature is enabled. The
runtime setting is also opt-in. Keep a stock image available for comparison.

## Rebuild

On a Linux filesystem with Docker, Bash, tar, xz, curl and Git installed,
create a dedicated workspace. The checkout must be named src.

```sh
mkdir qt-lab && cd qt-lab
git clone --depth=1 -b stocklive-webgpu https://github.com/wzsg/qtwebengine.git src
JOBS=16 ./src/tools/linux-dawn/build.sh
./src/tools/linux-dawn/package.sh qtwebengine-webgpu:6.140.0
```

The scripts use a Debian 12 compiler container with Clang 19. They download
the pinned SDK packages and the Qt source release, verify each SHA-256, then
mount only the extracted Chromium/gn subtree at src/src/3rdparty. Do not
initialize the submodule when using this release archive. The SDK, source
snapshot, incremental Ninja output and installation persist next to src.
Use fewer jobs for constrained systems. Re-run the build script after a
failure to continue with verified downloads and incremental objects.

## Runtime

The resulting image is a file overlay for an existing compatible Qt
installation. For example, in a multi-stage Dockerfile with a PySide6
6.12.1 / WebEngine 6.12.1.140 runtime, copy the contents of /opt/Qt/ into
the PySide6/Qt/ directory, including the helper, resources, locale packs
and native libraries. Copy /usr/share/licenses/qtwebengine/ as well.
Check native library resolution with ldd before starting the application.
Install the appropriate Vulkan ICD and grant access to a render node.

Use QTWEBENGINE_ENABLE_WEBGPU=1 to enable the WebGPU service at startup.
Qt Quick's graphics backend, the Chromium compositor and a web page's
WebGPU usage are separate settings. The runtime may also need
QTWEBENGINE_CHROMIUM_FLAGS=--enable-features=Vulkan on Linux. Test in
an isolated instance before changing a deployed service. Leave Chromium
adapter safety checks intact.

Validate using a secure context. Check the adapter, its fallback status,
device creation and canvas queue submissions. A defined navigator.gpu
or a working Vulkan device alone does not prove website acceleration.
