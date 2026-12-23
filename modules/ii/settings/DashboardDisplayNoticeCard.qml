import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets

DashboardCard {
    id: root

    property string title: ""
    property string icon: "info"
    property var tileShape: MaterialShape.Shape.Cookie9Sided

    tint: Appearance.colors.colTertiaryContainer

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        MaterialShapeWrappedMaterialSymbol {
            Layout.alignment: Qt.AlignTop
            shape: root.tileShape
            text: root.icon
            iconSize: 24
            fill: 1
            padding: 10
            color: Appearance.colors.colTertiary
            colSymbol: Appearance.colors.colOnTertiary
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: Appearance.font.pixelSize.larger
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnTertiaryContainer
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: DisplaysState.monitor?.hdrSupported === false
                    ? Translation.tr("This display's EDID does not report HDR support, so HDR options are disabled here. Open an issue in GitHub if you think this is a mistake.")
                    : Translation.tr("Couldn't confirm this display's HDR capability from its EDID. Options are shown but may not do anything.")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colOnTertiaryContainer
                opacity: 0.8
                wrapMode: Text.WordWrap
                elide: Text.ElideRight
            }
        }
    }
}
