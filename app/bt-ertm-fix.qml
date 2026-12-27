// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick 2.6
import Sailfish.Silica 1.0
import io.thp.pyotherside 1.5

// Shows whether the workaround is active. It changes nothing: the system service does the work.
ApplicationWindow {
    id: app
    allowedOrientations: Orientation.All

    readonly property bool de: Qt.locale().name.substring(0, 2) === "de"
    property var info: null
    property string error: ""
    property bool busy: false

    function t(en, german) { return de ? german : en }

    readonly property string headline: {
        if (error !== "") return t("Status unknown", "Status unbekannt")
        if (!info) return t("Checking…", "Prüfe…")
        if (info.fixed) return t("No longer needed", "Nicht mehr nötig")
        if (info.on && info.watcher) return t("Active", "Aktiv")
        if (info.watcher) return t("Waiting", "Wartet")
        return t("Not running", "Läuft nicht")
    }
    readonly property string explanation: {
        if (error !== "") return error
        if (!info) return ""
        if (info.fixed) return t("This kernel already contains the correction. You can uninstall the app.",
                                 "Dieser Kernel enthält die Korrektur bereits. Du kannst die App entfernen.")
        if (info.on && info.watcher) return t("Car radios should keep playing music and calls. You do not need to open this app, it works in the background.",
                                              "Musik und Anrufe sollten im Auto laufen. Du musst die App nicht öffnen, sie arbeitet im Hintergrund.")
        if (info.watcher) return t("The phone book service is not ready yet. Unlock the phone, wait a moment, or switch Bluetooth off and on.",
                                   "Der Telefonbuch-Dienst ist noch nicht bereit. Entsperre das Telefon, warte kurz oder schalte Bluetooth aus und wieder ein.")
        return t("The background service is not running. Restart the phone.",
                 "Der Hintergrunddienst läuft nicht. Starte das Telefon neu.")
    }

    function refresh() {
        if (busy) return
        busy = true
        py.call("status.status", [], function(r) {
            busy = false
            if (r) { error = ""; info = r }
        })
    }

    Python {
        id: py
        property bool ready: false
        Component.onCompleted: {
            addImportPath(Qt.resolvedUrl("."))
            importModule("status", function() { ready = true; app.refresh() })
        }
        onError: { app.busy = false; app.error = traceback }
    }

    Timer {
        interval: 5000
        repeat: true
        running: Qt.application.active && py.ready
        triggeredOnStart: true
        onTriggered: app.refresh()
    }

    cover: Component {
        CoverBackground {
            CoverPlaceholder {
                icon.source: "/usr/share/icons/hicolor/172x172/apps/bt-ertm-fix.png"
                text: app.headline
            }
        }
    }

    initialPage: Component {
        Page {
            allowedOrientations: Orientation.All
            SilicaFlickable {
                anchors.fill: parent
                contentHeight: column.height + Theme.paddingLarge

                Column {
                    id: column
                    width: parent.width
                    spacing: Theme.paddingMedium

                    PageHeader { title: "BT Car Fix" }

                    Label {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * x
                        text: app.headline
                        color: Theme.highlightColor
                        font.pixelSize: Theme.fontSizeExtraLarge
                        wrapMode: Text.Wrap
                    }
                    Label {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * x
                        text: app.explanation
                        wrapMode: Text.Wrap
                    }

                    SectionHeader { text: app.t("Details", "Details") }
                    DetailItem {
                        label: "Kernel"
                        value: app.info ? app.info.kernel : "–"
                    }
                    DetailItem {
                        label: app.t("Workaround", "Umgehung")
                        value: !app.info ? "–" : app.info.on ? app.t("on", "an") : app.t("off", "aus")
                    }
                    DetailItem {
                        label: app.t("Phone book for the car", "Telefonbuch fürs Auto")
                        value: !app.info ? "–" : app.info.phonebook ? app.t("ready", "bereit") : app.t("not ready", "nicht bereit")
                    }

                    SectionHeader { text: app.t("Remove", "Entfernen") }
                    Label {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * x
                        wrapMode: Text.Wrap
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.secondaryColor
                        text: app.t("Press and hold the app icon and tap the cross. This also removes the background service and restores the original setting. Do this once Jolla has fixed the bug in the system.",
                                    "Halte das App-Symbol gedrückt und tippe auf das Kreuz. Damit verschwindet auch der Hintergrunddienst, und die ursprüngliche Einstellung gilt wieder. Mach das, sobald Jolla den Fehler im System behoben hat.")
                    }
                }
                VerticalScrollDecorator {}
            }
        }
    }
}
