# Thin layer for a Debian 12 app that already has PySide6 6.12.1.
ARG BASE=stocklive-render:local
ARG OVERLAY=qtwebengine-webgpu:6.140.0
FROM ${OVERLAY} AS dawn
FROM ${BASE}
ARG QT_ROOT=/app/.venv/lib/python3.11/site-packages/PySide6/Qt
ARG RUNTIME_USER=11001:11001
USER root
RUN apt-get update && apt-get install -y --no-install-recommends libwebpdemux2 mesa-vulkan-drivers && rm -rf /var/lib/apt/lists/*
COPY --from=dawn /opt/Qt/ ${QT_ROOT}/
COPY --from=dawn /usr/share/licenses/qtwebengine/ /usr/share/licenses/qtwebengine/
RUN set -eu; cd "$QT_ROOT"; \
    export LD_LIBRARY_PATH="$QT_ROOT/lib"; \
    ldd -r lib/libQt6WebEngineCore.so.6 > /tmp/ldd-core; \
    if grep -E '(not found|undefined symbol)' /tmp/ldd-core; then exit 1; fi; \
    rm /tmp/ldd-core; \
    python -c "import PySide6.QtWebEngineQuick; from PySide6.QtCore import qVersion,QLibraryInfo as L; from PySide6.QtWebEngineCore import qWebEngineVersion; import os; assert qVersion()=='6.12.1' and qWebEngineVersion()=='6.140.0'; assert os.path.samefile(L.path(L.LibraryPath.PrefixPath), os.getcwd())"
USER ${RUNTIME_USER}
