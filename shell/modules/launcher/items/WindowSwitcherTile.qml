pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.components.images
import qs.services
import qs.modules.launcher.services

Rectangle {
    id: root

    required property var modelData
    required property bool compact
    required property bool inView
    property bool selected: false
    property bool horizontal: false

    readonly property int inset: compact ? Tokens.padding.extraSmall : Tokens.padding.small

    readonly property real windowAspect: {
        const size = root.modelData?.size;
        if (size && size.length >= 2) {
            const w = size[0];
            const h = size[1];
            if (w > 0 && h > 0)
                return w / h;
        }
        return 16.0 / 9.0;
    }

    readonly property string appIconSource: root.modelData ? WinIcons.sourceForClient(root.modelData) : ""
    readonly property string titlePolicy: GlobalConfig.tabSwitch.titleVisibility
    readonly property bool showTitle: titlePolicy !== "never" && (titlePolicy === "always"
        || selected || (titlePolicy === "layout" && (horizontal || compact || tileHover.hovered)))

    Accessible.role: Accessible.ListItem
    Accessible.name: Windows.labelFor(modelData, false)
    Accessible.selected: selected

    radius: compact ? Tokens.rounding.medium : Tokens.rounding.large
    color: selected ? Qt.alpha(Colours.palette.m3primary, 0.14)
        : Qt.alpha(Colours.palette.m3onSurface, tileHover.hovered ? 0.10 : 0.05)
    border.width: selected ? 2 : 0
    border.color: Colours.palette.m3primary

    Component.onCompleted: {
        if (root.modelData)
            WinIcons.request(root.modelData.class, root.modelData.title, root.modelData.pid ?? 0, root.modelData.address ? String(root.modelData.address) : "");
    }

    WindowSwitcherHover {
        id: tileHover

        entryKey: root.modelData.key
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Windows.accept(root.modelData.key)
    }

    StyledClippingRect {
        id: previewBox

        anchors.fill: parent
        anchors.margins: root.inset
        anchors.bottomMargin: root.inset + (caption.height > 0 ? caption.height + root.inset : 0)
        radius: Tokens.rounding.small

        WindowPreview {
            id: preview

            // A fallback icon must fit beside the controls on short tiles.
            readonly property bool insetActions: !hasStream && actions.visible
            readonly property bool besideActions: insetActions && !root.compact
                && previewBox.height - actions.height < Tokens.padding.large * 2

            anchors.fill: parent
            anchors.topMargin: insetActions && !besideActions ? actions.height : 0
            anchors.rightMargin: besideActions ? actions.width : countBadge.visible ? countBadge.width : 0
            address: root.modelData?.address ?? ""
            active: root.inView && !root.compact && GlobalConfig.tabSwitch.livePreviews
            fallbackScale: root.compact || besideActions ? 0.72 : 0.5
            fallbackIcon: root.appIconSource
            sourceAspect: root.windowAspect
        }
    }

    // Keep the preview still when only the selected title is visible.
    Item {
        id: caption

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.inset
        height: root.titlePolicy === "never" ? 0 : Math.max(label.implicitHeight, root.compact ? 0 : appIcon.implicitHeight)
        visible: root.showTitle

        CachingIconImage {
            id: appIcon

            anchors.left: parent.left
            anchors.leftMargin: Tokens.padding.extraSmall
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: Tokens.padding.medium * 2
            visible: preview.hasStream && root.appIconSource.length > 0
            source: visible ? root.appIconSource : ""
        }

        StyledText {
            id: label

            anchors.fill: parent
            anchors.leftMargin: appIcon.visible ? appIcon.width + Tokens.spacing.small + appIcon.anchors.leftMargin : anchors.rightMargin
            anchors.rightMargin: Tokens.padding.extraSmall
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: appIcon.visible ? Text.AlignLeft : Text.AlignHCenter
            elide: Text.ElideRight
            text: Windows.labelFor(root.modelData, root.compact)
            font: root.horizontal ? Tokens.font.body.medium : Tokens.font.body.small
        }
    }

    Badge {
        id: countBadge

        anchors.top: previewBox.top
        anchors.right: previewBox.right
        visible: root.compact && root.modelData.windowCount > 1
        text: String(root.modelData.windowCount)
    }

    WindowSwitcherActions {
        id: actions

        anchors.top: previewBox.top
        anchors.right: previewBox.right
        availableWidth: previewBox.width
        availableHeight: previewBox.height - (root.compact ? Tokens.padding.large * 2 : Tokens.spacing.extraSmall)
        entry: root.modelData
        hovered: tileHover.hovered
        selected: root.selected
        z: 2
    }
}
