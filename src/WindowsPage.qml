import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

// Windows and workspaces: the default layout for now; the scrolling column
// width, focus and window rules follow (PLAN.md, "Sections").
Item {
    id: page

    readonly property var layouts: [
        { id: "dwindle", title: qsTr("Tiling"), detail: qsTr("Windows split the screen between them.") },
        { id: "scrolling", title: qsTr("Scrolling"), detail: qsTr("Windows sit side by side in columns you scroll through.") },
        { id: "floating", title: qsTr("Floating"), detail: qsTr("Windows float freely, like a classic desktop.") }
    ]
    property int highlighted: Math.max(0, layouts.findIndex(layout => layout.id === backend.layout))

    function move(delta) {
        highlighted = Math.max(0, Math.min(layouts.length - 1, highlighted + delta))
    }
    function activate() {
        backend.setLayout(layouts[highlighted].id)
    }

    // A change made elsewhere moves the highlight to what is now in use.
    Connections {
        target: backend
        function onLayoutChanged() {
            page.highlighted = Math.max(0, page.layouts.findIndex(layout => layout.id === backend.layout))
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 32
        spacing: 12

        Label {
            Layout.fillWidth: true
            text: qsTr("Default layout")
            font.pixelSize: 22
            font.bold: true
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("How windows are arranged on workspaces that haven't been given a layout of their own with Super + L.")
            wrapMode: Text.Wrap
            color: theme.colors.dark_foreground || theme.foreground
        }

        Repeater {
            model: page.layouts
            delegate: Rectangle {
                id: option
                required property int index
                required property var modelData
                readonly property bool applied: modelData.id === backend.layout
                objectName: "layout-" + modelData.id
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                radius: Math.min(4, theme.radius)
                color: index === page.highlighted ? theme.colors.selection : "transparent"
                border.color: applied ? theme.accent : "transparent"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 2

                    Item { Layout.fillHeight: true }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        Label {
                            Layout.fillWidth: true
                            text: option.modelData.title
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Label {
                            visible: option.applied
                            text: qsTr("In use")
                            color: theme.accent
                        }
                    }
                    Label {
                        Layout.fillWidth: true
                        text: option.modelData.detail
                        elide: Text.ElideRight
                        color: theme.colors.dark_foreground || theme.foreground
                    }
                    Item { Layout.fillHeight: true }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        page.highlighted = option.index
                        backend.setLayout(option.modelData.id)
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
