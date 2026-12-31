FROM scratch
ARG REVISION
LABEL org.opencontainers.image.source="https://github.com/wzsg/qtwebengine" \
      org.opencontainers.image.revision="$REVISION" \
      org.opencontainers.image.version="6.140.0" \
      org.opencontainers.image.title="Qt WebEngine 6.140.0 with experimental Linux Dawn" \
      org.opencontainers.image.description="Qt 6.12.1 x86_64 overlay for a compatible runtime. Copy /opt/Qt/ into the existing Qt prefix."
COPY Qt/ /opt/Qt/
COPY licenses/ /usr/share/licenses/qtwebengine/
COPY CHROMIUM_VERSION /opt/CHROMIUM_VERSION
