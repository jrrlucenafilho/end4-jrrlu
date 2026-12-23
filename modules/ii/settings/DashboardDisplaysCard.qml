import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

DashboardCard {
    id: root

    property string title: ""
    property string icon: "monitor"
    property var tileShape: MaterialShape.Shape.ClamShell

    tint: Appearance.colors.colPrimaryContainer

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            MaterialShapeWrappedMaterialSymbol {
                shape: root.tileShape
                text: root.icon
                iconSize: 24
                fill: 1
                padding: 10
                color: Appearance.colors.colPrimary
                colSymbol: Appearance.colors.colOnPrimary
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.title
                    font.pixelSize: Appearance.font.pixelSize.larger
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnPrimaryContainer
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    text: `${DisplaysState.monitor?.name ?? ""} · ${DisplaysState.monitor?.description ?? ""}`
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnPrimaryContainer
                    opacity: 0.75
                    elide: Text.ElideRight
                }
            }
        }

        MonitorCanvas {
            id: monitorCanvas
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 200
            monitorConfig: DisplaysState
            selectedIndex: DisplaysState.selectedIndex
            onSelectedIndexChanged: DisplaysState.selectMonitor(selectedIndex)
        }

        Connections {
            target: DisplaysState
            function onSelectedIndexChanged() {
                if (monitorCanvas.selectedIndex !== DisplaysState.selectedIndex)
                    monitorCanvas.selectedIndex = DisplaysState.selectedIndex;
            }
        }
    }
}
