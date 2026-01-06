import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var controller
    readonly property int defaultWidth: controller ? controller.desktopDefaultWidth : Kirigami.Units.gridUnit * 6
    readonly property int defaultHeight: controller ? controller.desktopDefaultHeight : Kirigami.Units.gridUnit * 12
    implicitWidth: controller && !controller.inPanel ? defaultWidth : contentLayout.implicitWidth
    implicitHeight: controller && !controller.inPanel ? defaultHeight : contentLayout.implicitHeight
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight

    ColumnLayout {
        id: contentLayout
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
                    source: controller
                        ? controller.coverUrl(controller.coverArtId(controller.currentSong))
                        : ""
                    asynchronous: true
                    cache: true
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }

                Kirigami.Icon {
                    anchors.fill: parent
                    source: "media-optical"
                    visible: coverArt.status !== Image.Ready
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
                icon.source: controller && controller.currentSongStarred
                    ? Qt.resolvedUrl("../icons/heart-filled.svg")
                    : Qt.resolvedUrl("../icons/heart-outline.svg")
                icon.color: "transparent"
                enabled: controller && controller.configValid && controller.currentSong
                onClicked: controller.toggleLike()
            }
        }

        Item {
            id: statusArea
            readonly property bool hasStatus: statusLabel.visible || transientLabel.visible
            Layout.fillWidth: true
            Layout.preferredHeight: hasStatus
                ? Math.max(statusLabel.implicitHeight, transientLabel.implicitHeight)
                : 0
            visible: hasStatus

            PlasmaComponents3.Label {
                id: statusLabel
                anchors.left: parent.left
                anchors.right: parent.right
                text: controller ? controller.statusText : ""
                visible: controller && controller.statusText.length > 0
                wrapMode: Text.Wrap
            }

            PlasmaComponents3.Label {
                id: transientLabel
                anchors.left: parent.left
                anchors.right: parent.right
                text: controller ? controller.transientStatusText : ""
                opacity: 0
                visible: opacity > 0 || (controller && controller.transientStatusText.length > 0)
                wrapMode: Text.Wrap
                transform: Translate {
                    id: transientShift
                    y: 0
                }

                onTextChanged: {
                    if (text.length === 0) {
                        return
                    }
                    opacity = 1
                    transientShift.y = 0
                    transientAnim.restart()
                }
            }

            SequentialAnimation {
                id: transientAnim
                running: false
                ParallelAnimation {
                    PropertyAnimation {
                        target: transientLabel
                        property: "opacity"
                        from: 1
                        to: 0
                        duration: 900
                        easing.type: Easing.InQuad
                    }
                    PropertyAnimation {
                        target: transientShift
                        property: "y"
                        from: 0
                        to: Kirigami.Units.gridUnit * 0.6
                        duration: 900
                        easing.type: Easing.InQuad
                    }
                }
                ScriptAction {
                    script: if (controller) { controller.transientStatusText = "" }
                }
            }
        }
    }
}
