import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var controller

    readonly property string displayText: {
        if (!controller || !controller.configValid) {
            return "Configure the widget"
        }
        if (controller.statusText.length > 0 && !controller.currentSong) {
            return controller.statusText
        }
        return controller.compactText
    }

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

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

        MarqueeLabel {
            Layout.fillWidth: true
            text: root.displayText
            font.pixelSize: Kirigami.Units.gridUnit * 0.9
        }
    }
}
