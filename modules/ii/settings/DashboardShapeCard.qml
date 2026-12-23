import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

DashboardCard {
    id: root

    property string controlKey: ""
    property string title: ""
    property string icon: "shapes"
    property var tileShape: MaterialShape.Shape.Flower
    property var override: null

    readonly property var control: override ?? SettingsQuickControls.controls[controlKey] ?? null
    readonly property var currentValue: control ? control.get() : null

    readonly property var allOptions: control?.options ?? []
    readonly property real gridSpacing: 6
    readonly property real maxTileSize: 48

    // Fit the shape grid into the card without growing icons beyond the standard size.
    readonly property var gridMetrics: {
        const availableWidth = Math.max(1, width - 28);
        const availableHeight = Math.max(1, flick.height);
        const count = Math.max(1, allOptions.length);
        let best = { columns: 1, size: 0 };
        for (let colCount = 1; colCount <= count; colCount++) {
            const rows = Math.ceil(count / colCount);
            const widthSize = (availableWidth - (colCount - 1) * gridSpacing) / colCount;
            const heightSize = (availableHeight - (rows - 1) * gridSpacing) / rows;
            const size = Math.min(widthSize, heightSize, maxTileSize);
            if (size > best.size + 0.001 || (Math.abs(size - best.size) <= 0.001 && colCount > best.columns))
                best = { columns: colCount, size: size };
        }
        return best;
    }
    readonly property int columns: gridMetrics.columns
    readonly property real tileSize: Math.max(12, Math.min(maxTileSize, gridMetrics.size))
    readonly property real gridWidth: columns * tileSize + (columns - 1) * gridSpacing

    tint: Appearance.colors.colPrimaryContainer

    Component {
        id: tileComponent
        Rectangle {
            id: tile
            required property var modelData

            readonly property bool selected: root.currentValue === modelData

            width: root.tileSize
            height: root.tileSize
            radius: 14
            color: selected ? Appearance.colors.colPrimary : Qt.rgba(1, 1, 1, 0.1)

            Behavior on color {
                ColorAnimation { duration: 150 }
            }

            MaterialShape {
                anchors.centerIn: parent
                implicitSize: 26
                shape: ShapeUtils.getShape(tile.modelData)
                color: tile.selected ? Appearance.colors.colOnPrimary : Appearance.colors.colPrimary
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const value = tile.modelData;
                    Qt.callLater(() => root.control.set(value));
                }
            }
        }
    }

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
                color: Appearance.colors.colPrimary
                colSymbol: Appearance.colors.colOnPrimary
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: Appearance.font.pixelSize.larger
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnPrimaryContainer
                elide: Text.ElideRight
            }
        }

        Flickable {
            id: flick
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: grid.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            TouchpadScrollArea { flickable: flick }

            Flow {
                id: grid
                width: root.gridWidth
                x: Math.max(0, (flick.width - width) / 2)
                spacing: root.gridSpacing

                Repeater {
                    model: root.allOptions
                    delegate: tileComponent
                }
            }
        }
    }
}
