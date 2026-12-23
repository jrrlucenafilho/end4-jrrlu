import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

DashboardCard {
    id: root

    property string title: ""
    property string icon: "hdr_on"
    property var tileShape: MaterialShape.Shape.Gem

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
                    text: Translation.tr("HDR & color output for the selected display")
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnSecondaryContainer
                    opacity: 0.75
                    elide: Text.ElideRight
                }
            }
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

                    ConfigSelectionArray {
                        text: Translation.tr("Bit depth")
                        icon: "gradient"
                        currentValue: root.monitor?.bitdepth ?? (root.monitor?.maxBpc ?? 8)
                        onSelected: newValue => {
                            DisplaysState.updateMonitor(root.index, { bitdepth: newValue })
                            DisplaysState.saveHdr(root.index)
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
                            DisplaysState.updateMonitor(root.index, { cm: newValue })
                            DisplaysState.saveHdr(root.index)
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
                                DisplaysState.updateMonitor(root.index, { sdrBrightness: newVal })
                                DisplaysState.saveHdr(root.index)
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
                                DisplaysState.updateMonitor(root.index, { sdrSaturation: newVal })
                                DisplaysState.saveHdr(root.index)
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
                                DisplaysState.updateMonitor(root.index, { sdrMinLuminance: value })
                                DisplaysState.saveHdr(root.index)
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
                                DisplaysState.updateMonitor(root.index, { sdrMaxLuminance: value })
                                DisplaysState.saveHdr(root.index)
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
                                DisplaysState.updateMonitor(root.index, { minLuminance: value })
                                DisplaysState.saveHdr(root.index)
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
                                DisplaysState.updateMonitor(root.index, { maxLuminance: value })
                                DisplaysState.saveHdr(root.index)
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
                            DisplaysState.updateMonitor(root.index, { maxAvgLuminance: value })
                            DisplaysState.saveHdr(root.index)
                        }
                    }
                }
            }
        }
    }
}
