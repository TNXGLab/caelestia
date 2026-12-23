pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import "items"
import "services"

ListView {
    id: root

    required property real availableWidth
    required property real availableHeight

    readonly property int columns: 1
    readonly property real captionHeight: GlobalConfig.tabSwitch.titleVisibility === "never" ? 0
        : Math.max(Math.ceil(titleMetrics.height), Tokens.padding.medium * 2) + Tokens.padding.small
    readonly property real inset: Tokens.padding.small * 2
    readonly property real previewWidth: Math.max(1, Math.floor(Math.min(availableWidth - inset,
        (availableHeight - inset - captionHeight) * 16 / 9,
        Tokens.sizes.launcher.windowSwitcherWidth * Math.max(50, Math.min(150, GlobalConfig.tabSwitch.previewScale)) / 100)))
    readonly property int itemWidth: previewWidth + inset
    readonly property int itemsOnScreen: Math.max(1, Math.floor((availableWidth + spacing) / (itemWidth + spacing)))

    function incrementCurrentIndex(): void { Windows.cycle(1); }
    function decrementCurrentIndex(): void { Windows.cycle(-1); }

    spacing: Tokens.spacing.medium
    implicitWidth: Math.max(0, Math.min(itemsOnScreen, count) * (itemWidth + spacing) - spacing)
    implicitHeight: Math.ceil(previewWidth * 9 / 16 + inset + captionHeight)

    clip: true
    orientation: ListView.Horizontal
    snapMode: ListView.SnapToItem
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationEnabled: false
    highlightMoveDuration: 0
    highlightMoveVelocity: -1

    // Keep the page still while Tab moves within it. Centering a strict
    // highlight range would scroll past the first and last cards.
    function revealSelection(): void {
        if (currentIndex >= 0 && !moving)
            positionViewAtIndex(currentIndex, ListView.Contain);
    }

    onCurrentIndexChanged: Qt.callLater(root.revealSelection)
    onWidthChanged: Qt.callLater(root.revealSelection)
    onCountChanged: Qt.callLater(root.revealSelection)

    // A pointer drag no longer changes currentIndex through a strict range.
    onMovementEnded: {
        const index = indexAt(contentX + width / 2 - spacing, height / 2);
        if (index >= 0)
            Windows.select(Windows.rows[index].key);
    }

    model: ScriptModel {
        objectProp: "key"
        values: Windows.rows
    }

    delegate: WindowSwitcherItem {
        list: root
    }

    FontMetrics {
        id: titleMetrics

        font: root.Tokens.font.body.medium
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: wheel => {
            const delta = wheel.angleDelta.x || wheel.angleDelta.y || wheel.pixelDelta.x || wheel.pixelDelta.y;
            if (delta !== 0) {
                Windows.cycle(delta < 0 ? 1 : -1);
                wheel.accepted = true;
            }
        }
    }
}
