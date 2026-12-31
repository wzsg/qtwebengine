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

### Debian 12 example and hardware test

The example expects an application image with a matching Python environment,
the Qt Quick / Qt WebEngine dependencies, and a working accelerated display.
It restores the non-root UID and GID after installing the overlay. Override
QT_ROOT and RUNTIME_USER at build time if the base uses different paths
or IDs. The image adds libwebpdemux2 and the Mesa Vulkan drivers. This
particular SDK uses an external libwebpdemux.so.2. Check your dependencies
after upgrading the SDK or the base image.

From this directory, after building the overlay or pulling the exact tag
from your registry, run

```sh
docker build --build-arg BASE=stocklive-render:local \
  --build-arg OVERLAY=qtwebengine-webgpu:6.140.0 \
  -t render-dawn:lab - < Runtime.Dockerfile
```

Mount this directory read-only in the test container at /qa. For Intel on
Debian 12 pass --device=/dev/dri/renderD128 and --group-add with the GID
of the host render node. Start the normal GPU display environment, e.g.
Weston with EGL. Set the following variables before starting Python. If
the entrypoint rewrites Chromium flags, append Vulkan after that step.
Merge Vulkan with any existing --enable-features list.

```sh
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json
export QTWEBENGINE_ENABLE_WEBGPU=1
export QTWEBENGINE_CHROMIUM_FLAGS="--disable-background-networking --enable-features=Vulkan"
python /qa/smoketest.py
```

The offline test creates a canvas device, submits a WGSL triangle draw,
copies the texture to a buffer, and checks two pixels. Exit status 0
requires a non-fallback adapter and correct pixels. Exit status 1 means
the API, adapter or pixel test failed. Exit status 2 means startup failed
or timed out. Repeat with QTWEBENGINE_ENABLE_WEBGPU=0 as a negative control.
On Intel HD Graphics 630 with Mesa 22.3.6 we needed both the runtime
switch and Vulkan. A page may still exclude this adapter and draw using
Canvas 2D. Check the actual page before adopting the build.
