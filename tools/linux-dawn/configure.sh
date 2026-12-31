set -eo pipefail
cd /lab
export PATH=/lab/sdk/bin:$PATH
export CMAKE_PREFIX_PATH=/lab/sdk
echo $(which qt-configure-module) $(cmake --version|head -1) node=$(node -v) $(clang --version|head -1)
mkdir -p out
cd out
cmake -S /lab/src -B . -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/lab/install -DFEATURE_webengine_webgpu=ON -DFEATURE_webengine_vulkan=ON -DFEATURE_webengine_rust_build=OFF -DFEATURE_qtwebengine_build=ON -DFEATURE_qtpdf_build=OFF -DQT_BUILD_TESTS=OFF -DQT_BUILD_EXAMPLES=OFF -DQT_GENERATE_SBOM=OFF -DQT_SHOW_EXTRA_IDE_SOURCES=OFF -DCMAKE_CXX_FLAGS="-Wno-deprecated-declarations" -DCMAKE_SHARED_LINKER_FLAGS=-fuse-ld=lld -DCMAKE_EXE_LINKER_FLAGS=-fuse-ld=lld -DQT_FORCE_BUILD_TOOLS=ON
