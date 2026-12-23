import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.models.hyprland
import qs.modules.common.widgets

DashboardCard {
    id: root

    property string title: ""
    property string icon: "monitor"
    property var tileShape: MaterialShape.Shape.ClamShell

    readonly property var monitor: monitorConfig.monitors[monitorCanvas.selectedIndex] ?? ({})

    tint: Appearance.colors.colLayer1

    MonitorConfigOption { id: monitorConfig }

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

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.title
                    font.pixelSize: Appearance.font.pixelSize.larger
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer1
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: (root.monitor?.name ?? "") !== ""
                    text: `${root.monitor?.name ?? ""} · ${root.monitor?.description ?? ""}`
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    elide: Text.ElideRight
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            ColumnLayout {
                Layout.preferredWidth: Math.max(280, root.width * 0.4)
                Layout.fillHeight: true
                spacing: 10

                MonitorCanvas {
                    id: monitorCanvas
                    Layout.fillWidth: true
                    Layout.preferredHeight: 260
                    monitorConfig: monitorConfig
                }
            }

            StyledFlickable {
                id: controlsFlick
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: controlsColumn.implicitHeight
                clip: true

                ColumnLayout {
                    id: controlsColumn
                    width: controlsFlick.width
                    spacing: 10

                    StyledText {
                        Layout.leftMargin: 4
                        text: Translation.tr("Display")
                        font.pixelSize: Appearance.font.pixelSize.small
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colSubtext
                    }

                    GroupedList {
                        bgcolor: Appearance.colors.colLayer2

                        ConfigSwitch {
                            buttonIcon: "tv_off"
                            text: Translation.tr("Enabled")
                            enabled: monitorConfig.monitors.length > 1
                            checked: !(root.monitor?.disabled ?? false)
                            onCheckedChanged: {
                                if (checked === !(root.monitor?.disabled ?? false)) return
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { disabled: !checked })
                                monitorConfig.applyAndSave(monitorCanvas.selectedIndex)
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
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, {
                                    currentMode: mode,
                                    width: parseInt(parts[1]),
                                    height: parseInt(parts[2]),
                                    refreshRate: parseFloat(parts[3])
                                })
                                monitorConfig.applyAndSave(monitorCanvas.selectedIndex)
                            }
                        }

                        ConfigSelectionArray {
                            text: Translation.tr("Orientation")
                            icon: "mobile_rotate"
                            currentValue: root.monitor?.transform ?? 0
                            onSelected: newValue => {
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { transform: newValue })
                                monitorConfig.applyAndSave(monitorCanvas.selectedIndex)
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
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { scale: newVal })
                                monitorConfig.applyAndSave(monitorCanvas.selectedIndex)
                            }
                        }

                        ConfigSpinBox {
                            icon: "swap_horiz"
                            text: Translation.tr("Position X")
                            value: root.monitor?.x ?? 0
                            from: 0; to: 7680; stepSize: 1
                            onValueChanged: {
                                if (value === (root.monitor?.x ?? 0)) return
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { x: value })
                                monitorConfig.applyAndSave(monitorCanvas.selectedIndex)
                            }
                        }

                        ConfigSpinBox {
                            icon: "swap_vert"
                            text: Translation.tr("Position Y")
                            value: root.monitor?.y ?? 0
                            from: 0; to: 4320; stepSize: 1
                            onValueChanged: {
                                if (value === (root.monitor?.y ?? 0)) return
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { y: value })
                                monitorConfig.applyAndSave(monitorCanvas.selectedIndex)
                            }
                        }
                    }

                    StyledText {
                        Layout.leftMargin: 4
                        Layout.topMargin: 6
                        text: Translation.tr("HDR & Color Management")
                        font.pixelSize: Appearance.font.pixelSize.small
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colSubtext
                    }

                    NoticeBox {
                        Layout.fillWidth: true
                        visible: root.monitor?.hdrSupported === null
                        text: Translation.tr("Couldn't confirm this display's HDR capability from its EDID. Options are shown but may not do anything.")
                    }

                    NoticeBox {
                        Layout.fillWidth: true
                        visible: root.monitor?.hdrSupported === false
                        text: Translation.tr("This display's EDID does not report HDR support, so HDR options are disabled here. Open an issue in GitHub if you think this is a mistake.")
                    }

                    GroupedList {
                        bgcolor: Appearance.colors.colLayer2

                        ConfigSelectionArray {
                            text: Translation.tr("Bit depth")
                            icon: "gradient"
                            currentValue: root.monitor?.bitdepth ?? (root.monitor?.maxBpc ?? 8)
                            onSelected: newValue => {
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { bitdepth: newValue })
                                monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                            }
                            options: (() => {
                                const maxBpc = root.monitor?.maxBpc ?? 8
                                return [
                                    { displayName: "8-bit",  icon: "filter_8", value: 8  },
                                    { displayName: "10-bit", icon: "palette",  value: 10 },
                                    { displayName: "12-bit", icon: "hdr_on",   value: 12 }
                                ].filter(o => o.value <= maxBpc)
                            })()
                        }

                        ConfigComboBox {
                            Layout.fillWidth: true
                            buttonIcon: "palette"
                            text: Translation.tr("Color management")
                            enabled: root.monitor?.hdrSupported !== false
                            model: [
                                { displayName: Translation.tr("Auto"),       icon: "auto_awesome", value: "auto"    },
                                { displayName: "sRGB",                       icon: "light_mode",    value: "srgb"    },
                                { displayName: Translation.tr("Wide (P3)"),  icon: "wb_iridescent", value: "wide"    },
                                { displayName: "HDR",                        icon: "hdr_on",        value: "hdr"     },
                                { displayName: Translation.tr("HDR (EDID)"), icon: "hdr_auto",      value: "hdredid" }
                            ]
                            currentValue: root.monitor?.cm ?? "auto"
                            onSelected: newValue => {
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { cm: newValue })
                                monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            ConfigSpinBox {
                                Layout.fillWidth: true
                                enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                                icon: "brightness_6"
                                text: Translation.tr("SDR brightness")
                                value: Math.round((root.monitor?.sdrBrightness ?? 1.0) * 100)
                                from: 10; to: 300; stepSize: 5
                                onValueChanged: {
                                    const newVal = value / 100.0
                                    if (newVal === (root.monitor?.sdrBrightness ?? 1.0)) return
                                    monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { sdrBrightness: newVal })
                                    monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                                }
                            }

                            ConfigSpinBox {
                                Layout.fillWidth: true
                                enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                                icon: "contrast"
                                text: Translation.tr("SDR saturation")
                                value: Math.round((root.monitor?.sdrSaturation ?? 1.0) * 100)
                                from: 10; to: 200; stepSize: 5
                                onValueChanged: {
                                    const newVal = value / 100.0
                                    if (newVal === (root.monitor?.sdrSaturation ?? 1.0)) return
                                    monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { sdrSaturation: newVal })
                                    monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            ConfigSpinBox {
                                Layout.fillWidth: true
                                icon: "wb_twilight"
                                text: Translation.tr("SDR min (nits)")
                                value: root.monitor?.sdrMinLuminance ?? 0
                                from: 0; to: 100; stepSize: 1
                                enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                                onValueChanged: {
                                    if (value === (root.monitor?.sdrMinLuminance ?? 0)) return
                                    monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { sdrMinLuminance: value })
                                    monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                                }
                            }

                            ConfigSpinBox {
                                Layout.fillWidth: true
                                icon: "wb_sunny"
                                text: Translation.tr("SDR max (nits)")
                                value: root.monitor?.sdrMaxLuminance ?? 250
                                from: 50; to: 2000; stepSize: 10
                                enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                                onValueChanged: {
                                    if (value === (root.monitor?.sdrMaxLuminance ?? 250)) return
                                    monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { sdrMaxLuminance: value })
                                    monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            ConfigSpinBox {
                                Layout.fillWidth: true
                                icon: "nightlight"
                                text: Translation.tr("HDR min (nits)")
                                value: root.monitor?.minLuminance ?? 0
                                from: 0; to: 100; stepSize: 1
                                enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                                onValueChanged: {
                                    if (value === (root.monitor?.minLuminance ?? 0)) return
                                    monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { minLuminance: value })
                                    monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                                }
                            }

                            ConfigSpinBox {
                                Layout.fillWidth: true
                                icon: "hdr_strong"
                                text: Translation.tr("HDR peak (nits)")
                                value: root.monitor?.maxLuminance ?? 1000
                                from: 100; to: 10000; stepSize: 50
                                enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                                onValueChanged: {
                                    if (value === (root.monitor?.maxLuminance ?? 1000)) return
                                    monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { maxLuminance: value })
                                    monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                                }
                            }
                        }

                        ConfigSpinBox {
                            icon: "hdr_weak"
                            text: Translation.tr("HDR max average luminance (nits)")
                            value: root.monitor?.maxAvgLuminance ?? 250
                            from: 50; to: 5000; stepSize: 10
                            enabled: root.monitor?.cm === "hdr" || root.monitor?.cm === "hdredid"
                            onValueChanged: {
                                if (value === (root.monitor?.maxAvgLuminance ?? 250)) return
                                monitorConfig.updateMonitor(monitorCanvas.selectedIndex, { maxAvgLuminance: value })
                                monitorConfig.saveHdr(monitorCanvas.selectedIndex)
                            }
                        }
                    }
                }
            }
        }
    }
}
