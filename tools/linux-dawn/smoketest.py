"""Run the local WebGPU pixel test inside a configured PySide6 environment."""

import sys
from pathlib import Path

from PySide6.QtCore import QTimer, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtQml import QQmlComponent
from PySide6.QtWebEngineQuick import QtWebEngineQuick


def main():
    QtWebEngineQuick.initialize()
    app = QGuiApplication(sys.argv)
    app.setQuitOnLastWindowClosed(False)
    view = QQuickView()
    view.resize(360, 320)
    component = QQmlComponent(view.engine())
    component.setData(b"""
        import QtQuick
        import QtWebEngine
        WebEngineView { anchors.fill: parent }
    """, QUrl())
    web = component.create()
    if web is None:
        print(component.errors(), file=sys.stderr)
        return 2
    web.setParentItem(view.contentItem())
    html = Path(__file__).resolve().with_name("smoke.html")

    def check():
        title = web.property("title")
        if title.startswith("done "):
            print(title, flush=True)
            app.exit(0 if title.startswith("done PASS ") else 1)

    def timeout():
        print("WebGPU test timed out", file=sys.stderr)
        app.exit(2)

    web.titleChanged.connect(check)
    web.setProperty("url", QUrl.fromLocalFile(str(html)))
    view.show()
    QTimer.singleShot(15000, timeout)
    result = app.exec()
    web.setParentItem(None)
    web.deleteLater()
    view.close()
    return result


if __name__ == "__main__":
    sys.exit(main())
