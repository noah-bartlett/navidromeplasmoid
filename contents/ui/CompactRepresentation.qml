import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var controller
    property bool hovered: false
    readonly property int baseWidth: controller ? controller.panelCompactWidth : Kirigami.Units.gridUnit * 12
    readonly property int baseHeight: controller ? controller.panelCompactHeight : Kirigami.Units.gridUnit * 2
    readonly property bool verticalPanel: controller && controller.verticalPanel
    readonly property int panelWidth: verticalPanel ? baseHeight : baseWidth
    readonly property int panelHeight: verticalPanel ? baseWidth : baseHeight
    readonly property int fixedWidth: Math.max(panelWidth, controls.implicitWidth)
    implicitWidth: fixedWidth
    implicitHeight: panelHeight
    width: fixedWidth
    height: panelHeight
    Layout.minimumWidth: fixedWidth
    Layout.preferredWidth: fixedWidth
    Layout.minimumHeight: panelHeight
    Layout.preferredHeight: panelHeight

    readonly property string displayText: {
        if (!controller || !controller.configValid) {
            return "Configure the widget"
        }
        if (controller.statusText.length > 0 && !controller.currentSong) {
            return controller.statusText
        }
        return controller.compactText
    }

    MarqueeLabel {
        id: marquee
        anchors.fill: parent
        text: root.displayText
        font.pixelSize: Kirigami.Units.gridUnit * 0.9
        autoScroll: !root.hovered
        visible: !root.hovered
    }

    RowLayout {
        id: controls
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing / 4
        visible: root.hovered

        PlasmaComponents3.ToolButton {
            icon.name: "media-skip-backward"
            enabled: controller && controller.configValid
            onClicked: controller.playPrev()
        }

        PlasmaComponents3.ToolButton {
            icon.name: controller && controller.isPlaying ? "media-playback-pause" : "media-playback-start"
            enabled: controller && controller.configValid
            onClicked: controller.togglePlayPause()
        }

        PlasmaComponents3.ToolButton {
            icon.name: "media-skip-forward"
            enabled: controller && controller.configValid
            onClicked: controller.playNext()
        }

        PlasmaComponents3.ToolButton {
            icon.source: controller && controller.currentSongStarred
                ? Qt.resolvedUrl("../icons/heart-filled.svg")
                : Qt.resolvedUrl("../icons/heart-outline.svg")
            icon.color: "transparent"
            enabled: controller && controller.configValid && controller.currentSong
            onClicked: controller.toggleLike()
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        onEntered: root.hovered = true
        onExited: root.hovered = false
    }
}
