import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import Quickshell.Hyprland

DashboardCard {
    id: root

    property string title: ""
    property string icon: "monitor"
    property var tileShape: MaterialShape.Shape.ClamShell

    readonly property var screenList: Config.options.bar.screenList
    readonly property bool showAll: screenList.length === 0
    readonly property var options: {
        const list = [{ id: "__all__", name: Translation.tr("All"), icon: "tv_displays" }];
        for (const monitor of Hyprland.monitors.values)
            list.push({ id: monitor.name, name: monitor.name, icon: "monitor" });
        return list;
    }

    function isShown(name) {
        return root.showAll || root.screenList.includes(name);
    }

    function toggleMonitor(name) {
        const allNames = Hyprland.monitors.values.map(m => m.name);
        let list = Config.options.bar.screenList.length === 0 ? allNames.slice() : Config.options.bar.screenList.slice();
        if (list.includes(name)) list = list.filter(s => s !== name);
        else list.push(name);
        Config.options.bar.screenList = list.length === allNames.length ? [] : list;
    }

    tint: Appearance.colors.colSecondaryContainer

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            MaterialShapeWrappedMaterialSymbol {
                shape: root.tileShape
                text: root.icon
                iconSize: 24
                fill: 1
                padding: 10
                color: Appearance.colors.colSecondary
                colSymbol: Appearance.colors.colOnSecondary
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: Appearance.font.pixelSize.larger
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnSecondaryContainer
                elide: Text.ElideRight
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            Repeater {
                model: root.options

                delegate: RippleButton {
                    required property var modelData

                    readonly property bool isAll: modelData.id === "__all__"
                    readonly property bool selected: isAll ? root.showAll : root.isShown(modelData.id)

                    implicitHeight: 38
                    horizontalPadding: 14
                    buttonRadius: 19
                    toggled: selected
                    colBackground: Qt.rgba(1, 1, 1, 0.12)
                    colBackgroundHover: Qt.rgba(1, 1, 1, 0.22)
                    colBackgroundToggled: Appearance.colors.colSecondary
                    colBackgroundToggledHover: Appearance.colors.colSecondaryHover
                    colRipple: Qt.rgba(1, 1, 1, 0.3)
                    colRippleToggled: Appearance.colors.colSecondaryActive
                    downAction: () => {
                        if (isAll) Config.options.bar.screenList = [];
                        else root.toggleMonitor(modelData.id);
                    }
                    contentItem: RowLayout {
                        spacing: 6

                        MaterialSymbol {
                            text: modelData.icon
                            iconSize: 18
                            fill: selected ? 1 : 0
                            color: selected ? Appearance.colors.colOnSecondary : Appearance.colors.colOnSecondaryContainer
                        }
                        StyledText {
                            text: modelData.name
                            font.weight: Font.Medium
                            color: selected ? Appearance.colors.colOnSecondary : Appearance.colors.colOnSecondaryContainer
                        }
                    }
                }
            }
        }
    }
}
