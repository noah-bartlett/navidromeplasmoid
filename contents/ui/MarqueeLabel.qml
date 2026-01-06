import QtQuick
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: root
    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    height: implicitHeight
    property alias text: label.text
    property alias font: label.font
    property alias color: label.color
    property int pauseDuration: 900
    property real speed: 30
    property bool autoScroll: true

    readonly property real scrollDistance: Math.max(0, label.width - width)
    readonly property bool shouldScroll: autoScroll && scrollDistance > 0

    clip: true

    PlasmaComponents3.Label {
        id: label
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: implicitWidth
        height: implicitHeight
        text: ""
        elide: Text.ElideNone
        wrapMode: Text.NoWrap
    }

    SequentialAnimation {
        id: scrollAnim
        loops: Animation.Infinite
        running: root.shouldScroll

        PauseAnimation { duration: root.pauseDuration }
        NumberAnimation {
            target: label
            property: "x"
            from: 0
            to: -root.scrollDistance
            duration: root.scrollDistance > 0 ? (root.scrollDistance / root.speed) * 1000 : 0
            easing.type: Easing.Linear
        }
        PauseAnimation { duration: root.pauseDuration }
        ScriptAction { script: label.x = 0 }
    }

    function resetScroll() {
        label.x = 0
        if (root.shouldScroll) {
            scrollAnim.restart()
        } else {
            scrollAnim.stop()
        }
    }

    onWidthChanged: resetScroll()
    onTextChanged: resetScroll()
    Component.onCompleted: resetScroll()
}
