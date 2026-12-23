pragma ComponentBehavior: Bound

import qs.modules.launcher.services

WindowSwitcherTile {
    required property var list

    function activate(): void {
        Windows.accept(modelData.key);
    }

    horizontal: true
    compact: false
    selected: modelData.key === Windows.selectedKey
    inView: x + width > list.contentX && x < list.contentX + list.width
    width: list.itemWidth
    implicitHeight: list.implicitHeight
}

