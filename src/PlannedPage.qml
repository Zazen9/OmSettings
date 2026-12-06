import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

// A section that isn't built yet: what it will hold, and when.
Item {
    id: page
    required property var section

    function move(delta) {}
    function activate() {}

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 32
        spacing: 12

        Label {
            Layout.fillWidth: true
            text: page.section.title
            font.pixelSize: 22
            font.bold: true
            elide: Text.ElideRight
        }
        Label {
            Layout.fillWidth: true
            text: page.section.summary
            wrapMode: Text.Wrap
        }
        Label {
            objectName: "plannedPhase"
            Layout.fillWidth: true
            text: page.section.phase > 0 ? qsTr("Coming in phase %1 of the plan.").arg(page.section.phase)
                                         : qsTr("Coming in a later phase of the plan.")
            wrapMode: Text.Wrap
            color: theme.colors.muted || theme.foreground
        }
        Item { Layout.fillHeight: true }
    }
}
