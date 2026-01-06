import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var controller

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing

            Item {
                id: artFrame
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
                Layout.preferredHeight: Kirigami.Units.gridUnit * 6

                Image {
                    id: coverArt
                    anchors.fill: parent
                    source: controller && controller.currentSong && controller.currentSong.coverArt
                        ? controller.coverUrl(controller.currentSong.coverArt)
                        : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: source.length > 0
                }

                Kirigami.Icon {
                    anchors.fill: parent
                    source: "media-optical"
                    visible: !coverArt.visible
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                MarqueeLabel {
                    Layout.fillWidth: true
                    text: controller ? controller.titleText : "Nothing playing"
                    font.pixelSize: Kirigami.Units.gridUnit * 1.1
                }

                MarqueeLabel {
                    Layout.fillWidth: true
                    text: controller ? controller.artistText : ""
                    font.pixelSize: Kirigami.Units.gridUnit * 0.9
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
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

            Item { Layout.fillWidth: true }

            PlasmaComponents3.ToolButton {
                icon.name: controller && controller.currentSong && controller.currentSong.starred
                    ? "rating"
                    : "rating-unrated"
                enabled: controller && controller.configValid && controller.currentSong
                onClicked: controller.toggleLike()
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            text: controller ? controller.statusText : ""
            visible: controller && controller.statusText.length > 0
            wrapMode: Text.Wrap
        }
    }
}
