import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 1000
    height: 680
    minimumWidth: 720
    minimumHeight: 480
    visible: true
    title: "OmSettings"
    color: theme.background

    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground

    readonly property bool rightToLeft: Qt.application.layoutDirection === Qt.RightToLeft

    // Every section in PLAN.md. `phase` is when it is built (0: not yet
    // scheduled); a section with a page of its own is working now.
    readonly property var sections: [
        { id: "appearance", title: qsTr("Appearance"), phase: 1, summary: qsTr("Theme, wallpaper, fonts, icons, text size, corners, gaps, transparency, animations and night light.") },
        { id: "displays", title: qsTr("Displays"), phase: 1, summary: qsTr("Arrange monitors, and set resolution, refresh rate, scaling, rotation and mirroring.") },
        { id: "windows", title: qsTr("Windows and workspaces"), phase: 1, summary: qsTr("Default layout, scrolling column width, focus behaviour and per-app window rules.") },
        { id: "shortcuts", title: qsTr("Keyboard shortcuts"), phase: 3, summary: qsTr("Every shortcut, searchable, with rebinding, clash warnings and reset to default.") },
        { id: "input", title: qsTr("Input"), phase: 1, summary: qsTr("Keyboard layouts, repeat rate, touchpad gestures, natural scrolling, mouse sensitivity, the keyboard's top row and input methods.") },
        { id: "bar", title: qsTr("Bar, dock and notifications"), phase: 2, summary: qsTr("Bar position, widgets by drag and drop, plugins, dock contents and do-not-disturb.") },
        { id: "connections", title: qsTr("Network, Bluetooth and sound"), phase: 2, summary: qsTr("Opens the shell's own panels, plus per-app volume and default devices.") },
        { id: "power", title: qsTr("Power and battery"), phase: 1, summary: qsTr("Power profile per power source, idle and lock timing, hibernation, lid behaviour and battery health.") },
        { id: "apps", title: qsTr("Apps"), phase: 1, summary: qsTr("Default apps and file types, curated apps to install or remove, web apps and terminal apps.") },
        { id: "language", title: qsTr("Language and region"), phase: 0, summary: qsTr("Display language, and date and number formats.") },
        { id: "privacy", title: qsTr("Privacy and security"), phase: 0, summary: qsTr("Fingerprint, camera, screen-sharing permissions and disk encryption status.") },
        { id: "updates", title: qsTr("Updates and snapshots"), phase: 2, summary: qsTr("Run an update, pick the release channel, and list or restore system snapshots.") },
        { id: "ai", title: qsTr("AI"), phase: 0, summary: qsTr("Agent accounts, local models and dictation.") },
        { id: "automation", title: qsTr("Automation"), phase: 3, summary: qsTr("Hooks that run scripts on system events, such as a theme change.") },
        { id: "about", title: qsTr("About and troubleshooting"), phase: 1, summary: qsTr("Hardware details, a debug report, and resetting any section to its defaults.") }
    ]
    readonly property var section: sections[sectionList.currentIndex] || sections[0]
    // The page on show; each has move(delta) and activate() for the keys.
    readonly property var page: pageLoader.item
    // Which side the arrow keys move in: 0 the sections, 1 the page.
    property int pane: 0

    Shortcut { sequence: "?"; onActivated: help.opened ? help.close() : help.open() }
    Shortcut { sequence: "Q"; onActivated: Qt.quit() }
    Shortcut {
        sequence: "Up"
        onActivated: win.pane === 0 ? sectionList.decrementCurrentIndex() : win.page && win.page.move(-1)
    }
    Shortcut {
        sequence: "Down"
        onActivated: win.pane === 0 ? sectionList.incrementCurrentIndex() : win.page && win.page.move(1)
    }
    Shortcut {
        sequences: ["Return", "Enter", "Space"]
        onActivated: win.pane === 0 ? win.pane = 1 : win.page && win.page.activate()
    }
    Shortcut { sequence: "Tab"; onActivated: win.pane = 1 - win.pane }
    Shortcut {
        sequence: "Escape"
        onActivated: {
            win.pane = 0
            backend.clearError()
        }
    }
    Shortcut { sequence: "F5"; onActivated: backend.refresh() }

    // Right-to-left languages mirror the window; the Translator sets the
    // application's layout direction.
    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: win.rightToLeft
        LayoutMirroring.childrenInherit: true

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                // The sections.
                Rectangle {
                    Layout.preferredWidth: 270
                    Layout.fillHeight: true
                    color: theme.colors.dark_background || theme.background

                    ListView {
                        id: sectionList
                        objectName: "sections"
                        anchors.fill: parent
                        anchors.margins: 8
                        clip: true
                        spacing: 2
                        model: win.sections
                        ScrollBar.vertical: ScrollBar {}

                        delegate: Rectangle {
                            id: entry
                            required property int index
                            required property var modelData
                            readonly property bool current: ListView.isCurrentItem
                            width: ListView.view.width
                            height: 40
                            radius: Math.min(4, theme.radius)
                            color: current ? theme.colors.selection : "transparent"
                            border.color: current && win.pane === 0 ? theme.accent : "transparent"

                            Label {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                verticalAlignment: Text.AlignVCenter
                                text: entry.modelData.title
                                elide: Text.ElideRight
                                // Sections not built yet read quieter.
                                opacity: entry.modelData.id === "appearance" || entry.modelData.id === "windows" ? 1 : 0.6
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    sectionList.currentIndex = entry.index
                                    win.pane = 0
                                }
                            }
                        }
                    }
                }

                // The selected section.
                Loader {
                    id: pageLoader
                    objectName: "page"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceComponent: win.section.id === "appearance" ? appearancePage
                                   : win.section.id === "windows" ? windowsPage
                                   : plannedPage
                }
            }

            // The last change as a command, or what went wrong.
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                color: theme.colors.darker_background || theme.background

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    BusyIndicator {
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        running: backend.busy
                        visible: backend.busy
                    }
                    Label {
                        objectName: "status"
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: backend.error !== "" ? backend.error
                            : backend.lastCommand !== "" ? qsTr("Last change: %1").arg(backend.lastCommand)
                            : qsTr("Press ? for keyboard shortcuts")
                        color: backend.error !== "" ? theme.colors.red || theme.foreground
                                                    : theme.colors.dark_foreground || theme.foreground
                        font.family: backend.error === "" && backend.lastCommand !== "" ? "monospace" : win.font.family
                    }
                }
            }
        }
    }

    Component { id: appearancePage; AppearancePage {} }
    Component { id: windowsPage; WindowsPage {} }
    Component { id: plannedPage; PlannedPage { section: win.section } }

    Popup {
        id: help
        objectName: "help"
        anchors.centerIn: Overlay.overlay
        modal: true
        focus: true
        padding: 24
        background: Rectangle {
            color: theme.background
            border.color: theme.colors.selection
            radius: theme.radius
        }

        ColumnLayout {
            spacing: 8
            // A popup is not an Item and doesn't inherit the window's
            // mirroring, so its content opts in.
            LayoutMirroring.enabled: win.rightToLeft
            LayoutMirroring.childrenInherit: true

            Repeater {
                model: [
                    { keys: "↑ ↓", action: qsTr("Move through the sections, or the choices on a page") },
                    { keys: "Enter", action: qsTr("Open the section, or apply the choice") },
                    { keys: "Tab", action: qsTr("Switch between the sections and the page") },
                    { keys: "Esc", action: qsTr("Back to the sections") },
                    { keys: "F5", action: qsTr("Read the settings again") },
                    { keys: "?", action: qsTr("Show or hide the shortcuts") },
                    { keys: "Q", action: qsTr("Quit") }
                ]
                delegate: RowLayout {
                    required property var modelData
                    spacing: 24

                    Label {
                        Layout.preferredWidth: 64
                        text: modelData.keys
                        color: theme.accent
                        font.bold: true
                    }
                    Label { text: modelData.action }
                }
            }
        }
    }
}
