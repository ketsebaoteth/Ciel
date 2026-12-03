import QtQuick
import QtQuick.Layouts
import Ciel.Ui 1.0

Item {
    id: root

    parent: root.Window.window ? root.Window.window.contentItem : null
    anchors.fill: parent

    property string position: "bottom"
    property int duration: 2200
    property real margin: 20
    property real maxWidth: 460
    property real topOffset: 56
    property int zIndex: 100001
    property int elideMode: Text.ElideMiddle

    property bool isOpen: false
    property real openProgress: isOpen ? 1.0 : 0.0

    readonly property bool isTop: position.indexOf("top") !== -1
    readonly property bool isLeft: position.indexOf("left") !== -1
    readonly property bool isRight: position.indexOf("right") !== -1

    Behavior on openProgress {
        CielSpring {
            damping: 0.38
            spring: 5.5
            mass: 2.0
            epsilon: 0.001
        }
    }

    Timer {
        id: autoCloseTimer
        interval: root.duration
        onTriggered: root.close()
    }

    property string text: ""
    property string subText: ""

    function show(message, boldPart, customPosition, customDuration) {
        root.text = message !== undefined ? message : "";
        root.subText = boldPart !== undefined ? boldPart : "";
        if (customPosition !== undefined)
            root.position = customPosition;
        autoCloseTimer.interval = customDuration !== undefined ? customDuration : root.duration;
        root.isOpen = true;
        autoCloseTimer.restart();
    }

    function close() {
        autoCloseTimer.stop();
        root.isOpen = false;
    }

    visible: isOpen || openProgress > 0.001
    z: root.zIndex

    Item {
        id: toastCard

        readonly property real availableWidth: root.width - (root.margin * 2)
        readonly property real effectiveMaxWidth: Math.min(availableWidth, root.maxWidth)
        readonly property real contentWidth: prefixText.implicitWidth + (subTextItem.visible ? (6 + subTextItem.implicitWidth) : 0)

        width: Math.max(80, Math.min(effectiveMaxWidth, contentWidth + 28))
        height: Math.max(prefixText.implicitHeight, subTextItem.implicitHeight) + 16

        x: {
            if (root.isLeft)
                return root.margin;
            if (root.isRight)
                return root.width - width - root.margin;
            return (root.width - width) / 2;
        }

        readonly property real targetY: root.isTop ? root.topOffset : (root.height - height - root.margin)
        readonly property real startOffset: root.isTop ? -24 : 24

        // Because openProgress overshoots 1.0, this y calculation naturally overshoots the target
        y: targetY + (1.0 - root.openProgress) * startOffset

        scale: 0.9 + (root.openProgress * 0.2)

        opacity: Math.max(0.0, Math.min(1.0, root.openProgress * 1.5))

        CielSquircle {
            anchors.fill: parent
            color: Theme.surface
            borderWidth: 1
            borderColor: Theme.border
        }

        Row {
            id: contentRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                id: prefixText
                text: root.text
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textSecondary
                elide: root.subText === "" ? root.elideMode : Text.ElideNone
                width: root.subText === "" ? Math.min(implicitWidth, toastCard.effectiveMaxWidth - 28) : implicitWidth
                maximumLineCount: 1
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                id: subTextItem
                visible: root.subText !== ""
                text: root.subText
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: Theme.textPrimary
                elide: root.elideMode
                maximumLineCount: 1
                width: Math.min(implicitWidth, Math.max(40, toastCard.effectiveMaxWidth - 28 - prefixText.width - contentRow.spacing))
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
