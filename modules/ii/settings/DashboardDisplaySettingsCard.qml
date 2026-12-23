import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

DashboardCard {
    id: root

    property string title: ""
    property string icon: "tune"
    property var tileShape: MaterialShape.Shape.Pentagon

    readonly property var monitor: DisplaysState.monitor
    readonly property int index: DisplaysState.selectedIndex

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

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.title
                    font.pixelSize: Appearance.font.pixelSize.larger
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnSecondaryContainer
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Per-monitor settings")
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnSecondaryContainer
                    opacity: 0.75
                }
            }
        }

        StyledFlickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: controlsColumn.implicitHeight
            clip: true

            ColumnLayout {
                id: controlsColumn
                width: parent.width
                spacing: 10

                GroupedList {
                    bgcolor: Appearance.colors.colSecondaryContainerHover

                    ConfigSwitch {
                        buttonIcon: "tv_off"
                        text: Translation.tr("Enabled")
                        enabled: DisplaysState.monitorCount > 1
                        checked: !(root.monitor?.disabled ?? false)
                        onCheckedChanged: {
                            if (checked === !(root.monitor?.disabled ?? false)) return
                            DisplaysState.updateMonitor(root.index, { disabled: !checked })
                            DisplaysState.applyAndSave(root.index)
                        }
                    }

                    ConfigComboBox {
                        Layout.fillWidth: true
                        buttonIcon: "aspect_ratio"
                        text: Translation.tr("Resolution & Refresh Rate")
                        textRole: "display"
                        model: (root.monitor?.availableModes ?? [])
                            .map(mode => ({ display: mode, value: mode }))
                        currentValue: root.monitor?.currentMode ?? ""
                        onSelected: newValue => {
                            const mode = newValue
                            const parts = mode.match(/(\d+)x(\d+)@([\d.]+)Hz/)
                            DisplaysState.updateMonitor(root.index, {
                                currentMode: mode,
                                width: parseInt(parts[1]),
                                height: parseInt(parts[2]),
                                refreshRate: parseFloat(parts[3])
                            })
                            DisplaysState.applyAndSave(root.index)
                        }
                    }

                    ConfigSelectionArray {
                        text: Translation.tr("Orientation")
                        icon: "mobile_rotate"
                        currentValue: root.monitor?.transform ?? 0
                        onSelected: newValue => {
                            DisplaysState.updateMonitor(root.index, { transform: newValue })
                            DisplaysState.applyAndSave(root.index)
                        }
                        options: [
                            { displayName: Translation.tr("Normal"), icon: "screen_rotation_alt", value: 0 },
                            { displayName: "90°",                    icon: "rotate_90_degrees_cw",  value: 1 },
                            { displayName: "180°",                   icon: "screen_rotation",       value: 2 },
                            { displayName: "270°",                   icon: "rotate_90_degrees_ccw", value: 3 }
                        ]
                    }

                    ConfigSpinBox {
                        icon: "zoom_in"
                        text: Translation.tr("Scale")
                        value: Math.round((root.monitor?.scale ?? 1.0) * 100)
                        from: 50; to: 300; stepSize: 25
                        onValueChanged: {
                            const newVal = value / 100.0
                            if (newVal === (root.monitor?.scale ?? 1.0)) return
                            DisplaysState.updateMonitor(root.index, { scale: newVal })
                            DisplaysState.applyAndSave(root.index)
                        }
                    }

                    ConfigSpinBox {
                        icon: "swap_horiz"
                        text: Translation.tr("Position X")
                        value: root.monitor?.x ?? 0
                        from: 0; to: 7680; stepSize: 1
                        onValueChanged: {
                            if (value === (root.monitor?.x ?? 0)) return
                            DisplaysState.updateMonitor(root.index, { x: value })
                            DisplaysState.applyAndSave(root.index)
                        }
                    }

                    ConfigSpinBox {
                        icon: "swap_vert"
                        text: Translation.tr("Position Y")
                        value: root.monitor?.y ?? 0
                        from: 0; to: 4320; stepSize: 1
                        onValueChanged: {
                            if (value === (root.monitor?.y ?? 0)) return
                            DisplaysState.updateMonitor(root.index, { y: value })
                            DisplaysState.applyAndSave(root.index)
                        }
                    }
                }
            }
        }
    }
}
