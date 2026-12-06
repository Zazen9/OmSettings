import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

// Appearance: the theme for now; wallpapers, fonts, icons and the rest follow
// (PLAN.md, "Sections").
Item {
    id: page

    // The window's keys reach the page through these two.
    function move(delta) {
        themes.currentIndex = Math.max(0, Math.min(themes.count - 1, themes.currentIndex + delta))
    }
    function activate() {
        if (themes.currentIndex >= 0)
            backend.setTheme(backend.themes[themes.currentIndex])
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 32
        spacing: 12

        Label {
            Layout.fillWidth: true
            text: qsTr("Theme")
            font.pixelSize: 22
            font.bold: true
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("Colors for the desktop, the bar, terminals, the browser and Omarchy's apps.")
            wrapMode: Text.Wrap
            color: theme.colors.dark_foreground || theme.foreground
        }

        ListView {
            id: themes
            objectName: "themes"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            model: backend.themes
            currentIndex: Math.max(0, backend.themes.indexOf(backend.currentTheme))
            ScrollBar.vertical: ScrollBar {}

            delegate: Rectangle {
                id: row
                required property int index
                required property string modelData
                readonly property bool applied: modelData === backend.currentTheme
                width: ListView.view.width
                height: 40
                radius: Math.min(4, theme.radius)
                color: ListView.isCurrentItem ? theme.colors.selection : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: row.modelData
                        elide: Text.ElideRight
                        font.bold: row.applied
                    }
                    Label {
                        visible: row.applied
                        text: qsTr("In use")
                        color: theme.accent
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        themes.currentIndex = row.index
                        backend.setTheme(row.modelData)
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                visible: themes.count === 0
                text: backend.busy ? qsTr("Reading themes…") : qsTr("No themes found")
                color: theme.colors.muted || theme.foreground
            }
        }
    }
}
