import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Caelestia.Components
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services

ColumnLayout {
    id: root

    // Current PipeWire output and its matching Bluetooth device, when applicable.
    readonly property var outputSink: Pipewire.defaultAudioSink
    readonly property bool isBluetoothOutput: {
        const sink = outputSink;
        const identity = sink
            ? (String(sink.name ?? "") + " " + String(sink.description ?? "") + " " + String(sink.nickname ?? "")).toLowerCase()
            : "";
        return identity.includes("bluez") || identity.includes("bluetooth");
    }
    readonly property var bluetoothOutputDevice: {
        if (!isBluetoothOutput || !outputSink)
            return null;

        const sinkIdentity = [outputSink.name ?? "", outputSink.description ?? "", outputSink.nickname ?? ""]
            .join(" ")
            .toLowerCase()
            .replace(/[^a-z0-9]/g, "");
        const devices = Bluetooth.devices.values;

        return devices.find(device => {
            const address = String(device.address ?? "").toLowerCase().replace(/[^a-f0-9]/g, "");
            const deviceName = String(device.name || device.deviceName || "").toLowerCase().replace(/[^a-z0-9]/g, "");

            return (address.length >= 12 && sinkIdentity.includes(address))
                || (deviceName.length >= 5 && sinkIdentity.includes(deviceName));
        }) ?? (devices.length === 1 ? devices[0] : null);
    }
    readonly property string outputDeviceLabel: {
        const device = bluetoothOutputDevice;
        const sink = outputSink;

        if (device)
            return device.name || device.deviceName || "Bluetooth";
        return sink ? (sink.description || sink.nickname || sink.name || "Saída de áudio") : "";
    }
    readonly property int outputBatteryPercent: bluetoothOutputDevice && bluetoothOutputDevice.batteryAvailable
        ? Math.round(Math.max(0, Math.min(1, bluetoothOutputDevice.battery)) * 100)
        : -1

    function outputBatteryIcon(): string {
        const level = outputBatteryPercent;
        if (level < 0)
            return "battery_unknown";
        if (level <= 10)
            return "battery_0_bar";
        if (level <= 25)
            return "battery_1_bar";
        if (level <= 40)
            return "battery_2_bar";
        if (level <= 55)
            return "battery_3_bar";
        if (level <= 70)
            return "battery_4_bar";
        if (level <= 85)
            return "battery_5_bar";
        return "battery_6_bar";
    }



    // ATLAS_DYNAMIC_FONT_V2_BEGIN
    readonly property var atlasFontStyles: [
        { family: "Rubik", weight: Font.Dem
    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

    iBold, italic: false, spacing: 0.0 },
            { family: "DejaVu Serif", weight: Font.Medium, italic: true, spacing: 0.15 },
            { family: "DejaVu Sans Mono", weight: Font.Normal, italic: false, spacing: 0.0 },
            { family: "Noto Sans", weight: Font.Bold, italic: false, spacing: 0.3 },
            { family: "Liberation Serif", weight: Font.DemiBold, italic: true, spacing: 0.1 }
        ]
        readonly property string atlasTrackKey:
            (Players.active?.trackTitle ?? "") + "|" +
            (Players.active?.trackArtist ?? "")
        property string atlasPreviousTrackKey: ""
        property int atlasStyleIndex: 0
    
        onAtlasTrackKeyChanged: {
            if (atlasTrackKey.length === 0)
                return;
            if (atlasPreviousTrackKey.length === 0) {
                atlasPreviousTrackKey = atlasTrackKey;
                return;
            }
            if (atlasTrackKey !== atlasPreviousTrackKey) {
                atlasPreviousTrackKey = atlasTrackKey;
                atlasStyleIndex = (atlasStyleIndex + 1) % atlasFontStyles.length;
            }
        }
    
        function atlasFont(baseFont) {
            const style = atlasFontStyles[atlasStyleIndex];
            const properties = {
                family: style.family,
                weight: style.weight,
                italic: style.italic,
                letterSpacing: style.spacing,
                kerning: baseFont.kerning,
                capitalization: baseFont.capitalization,
                wordSpacing: baseFont.wordSpacing
            };
            if (baseFont.pixelSize > 0)
                properties.pixelSize = baseFont.pixelSize;
            else if (baseFont.pointSize > 0)
                properties.pointSize = baseFont.pointSize;
            return Qt.font(properties

        Rectangle {
            id: outputDeviceBadge

            visible: root.outputSink !== null
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            Layout.preferredWidth: root.isBluetoothOutput ? 190 : 154
            Layout.minimumWidth: root.isBluetoothOutput ? 116 : 96
            Layout.maximumWidth: 212
            Layout.preferredHeight: 34
            radius: 17
            color: Colours.palette.m3surfaceContainerHigh
            border.color: Colours.palette.m3outlineVariant
            border.width: 1
            clip: true

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Tokens.padding.small
                anchors.rightMargin: Tokens.padding.small
                spacing: Tokens.spacing.small

                MaterialIcon {
                    text: root.isBluetoothOutput ? "bluetooth_connected" : "headphones"
                    fontStyle: Tokens.font.icon.medium
                    color: Colours.palette.m3primary
                }

                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    color: Colours.palette.m3primary

                    SequentialAnimation on opacity {
                        running: root.outputSink !== null
                        loops: Animation.Infinite

                        NumberAnimation {
                            to: 0.35
                            duration: 850
                            easing.type: Easing.InOutSine
                        }

                        NumberAnimation {
                            to: 1
                            duration: 850
                            easing.type: Easing.InOutSine
                        }
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 26
                    text: root.outputDeviceLabel
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.label.medium
                    elide: Text.ElideRight
                    animate: true
                }

                RowLayout {
                    visible: root.isBluetoothOutput
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: root.outputBatteryIcon()
                        fontStyle: Tokens.font.icon.medium
                        color: root.outputBatteryPercent >= 0 && root.outputBatteryPercent <= 20
                            ? Colours.palette.m3error
                            : Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        text: root.outputBatteryPercent >= 0 ? root.outputBatteryPercent + "%" : "N/D"
                        color: root.outputBatteryPercent >= 0 && root.outputBatteryPercent <= 20
                            ? Colours.palette.m3error
                            : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                    }
                }
            }
        }
    }
);
    }
    // ATLAS_DYNAMIC_FONT_V2_END
    readonly property bool hasUnknownLength: (Players.active?.length ?? 0) > 2147483647

    function lengthStr(length: int): string {
        if (length < 0)
            return "-1:-1";

        const hours = Math.floor(length / 3600);
        const mins = Math.floor((length % 3600) / 60);
        const secs = Math.floor(length % 60).toString().padStart(2, "0");

        if (hours > 0)
            return `${hours}:${mins.toString().padStart(2, "0")}:${secs}`;
        return `${mins}:${secs}`;
    }

    spacing: Tokens.spacing.medium

    Timer {
        running: Players.active?.isPlaying ?? false
        interval: GlobalConfig.dashboard.mediaUpdateInterval
        triggeredOnStart: true
        repeat: true
        onTriggered: Players.active?.positionChanged()
    }

    StyledText {
        Layout.fillWidth: true
        text: Players.active?.trackTitle ?? ""
        color: Colours.palette.m3primary
        font: {
            const key = (Players.active?.trackTitle ?? '') + '|' + (Players.active?.trackArtist ?? '');
            let hash = 0;
            for (let i = 0; i < key.length; i++)
                hash = (hash * 31 + key.charCodeAt(i)) >>> 0;
            const styles = [{ family: "Rubik", weight: Font.DemiBold, italic: false, spacing: 0.0 },
            { family: "DejaVu Serif", weight: Font.Medium, italic: true, spacing: 0.1 },
            { family: "DejaVu Sans Mono", weight: Font.Medium, italic: false, spacing: 0.25 },
            { family: "Noto Sans", weight: Font.Bold, italic: false, spacing: 0.0 },
            { family: "Liberation Serif", weight: Font.DemiBold, italic: true, spacing: 0.15 }];
            const selected = styles[hash % styles.length];
            const base = Tokens.font.title.medium;
            const result = {
                family: selected.family,
                weight: selected.weight,
                italic: selected.italic,
                letterSpacing: selected.spacing,
                kerning: true
            };
            if (base.pixelSize > 0)
                result.pixelSize = base.pixelSize;
            else if (base.pointSize > 0)
                result.pointSize = base.pointSize;
            return result;
        }
        elide: Text.ElideRight
        animate: true

            Behavior on color {
                ColorAnimation {
                    duration: 240
                    easing.type: Easing.OutCubic
                }
            }
}

    StyledText {
        Layout.fillWidth: true
        text: Players.active?.trackArtist || Tr.tr("Unknown artist")
        color: Colours.palette.m3onSurface
        font: Tokens.font.body.medium
        elide: Text.ElideRight
        animate: true
    }

    StyledText {
        Layout.fillWidth: true
        text: Players.active?.trackAlbum || Tr.tr("Unknown album")
        color: Colours.palette.m3secondary
        font: Tokens.font.label.medium
        elide: Text.ElideRight
        animate: true
    }

    RowLayout {
        Layout.topMargin: Tokens.spacing.extraLargeIncreased
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        TextMetrics {
            id: timeMetrics

            text: Players.active ? root.lengthStr(Math.max(Players.active.position, root.hasUnknownLength ? 0 : Players.active.length)).replace(/[1-9]/g, "0") : "00:00"
            font: Tokens.font.label.medium
        }

        StyledText {
            id: positionLabel

            Layout.preferredWidth: timeMetrics.width
            text: root.lengthStr(Players.active?.position ?? -1)
            color: Colours.palette.m3onSurfaceVariant
            font: timeMetrics.font
            horizontalAlignment: Text.AlignHCenter
        }

        StyledSlider {
            id: positionSlider

            Layout.fillWidth: true
            value: Players.active ? Players.active.position / (Players.active.length || 1) : 0
            enabled: (Players.active?.canSeek ?? false) && !root.hasUnknownLength
            wavy: true
            animateWave: Players.active?.isPlaying ?? false
            waveFrequency: 4
            waveDuration: 2200
            interactionOnMove: false
            onInteraction: value => {
                const active = Players.active;
                if (active?.canSeek && active?.positionSupported)
                    active.position = value * active.length;
            }

            Binding {
                target: positionLabel
                property: "text"
                value: root.lengthStr(positionSlider.pos * (Players.active?.length ?? 0))
                when: positionSlider.dragging
            }
        }

        StyledText {
            Layout.preferredWidth: timeMetrics.width
            text: root.hasUnknownLength ? "--:--" : root.lengthStr(Players.active?.length ?? -1)
            color: Colours.palette.m3onSurfaceVariant
            font: timeMetrics.font
            horizontalAlignment: Text.AlignHCenter
        }
    }

    ButtonRow {
        Layout.topMargin: Tokens.spacing.large
        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        IconButton {
            type: IconButton.Tonal
            icon: "shuffle"
            isRound: true
            shapeMorph: true
            checked: Players.active?.shuffle ?? false
            font: Tokens.font.icon.large
            disabled: !Players.active?.shuffleSupported
            onClicked: Players.active.shuffle = !Players.active?.shuffle
        }

        IconButton {
            id: previousBtn

            type: IconButton.Tonal
            icon: "skip_previous"
            isRound: true
            shapeMorph: true
            font: Tokens.font.icon.large
            disabled: !Players.active?.canGoPrevious
            onClicked: Players.active?.previous()
        }

        IconButton {
            id: playPauseBtn
            type: IconButton.Filled
            activeColour: Colours.palette.m3primary

            icon: Players.active?.isPlaying ? "pause" : "play_arrow"
            isRound: true
            shapeMorph: true
            fillWidth: true
            checked: Players.active?.isPlaying ?? false
            font: Tokens.font.icon.builders.large.scale(1.2).build()
            disabled: !Players.active?.canTogglePlaying
            onClicked: Players.active?.togglePlaying()
        }

        IconButton {
            id: nextBtn

            type: IconButton.Tonal
            icon: "skip_next"
            isRound: true
            shapeMorph: true
            font: Tokens.font.icon.large
            disabled: !Players.active?.canGoNext
            onClicked: Players.active?.next()
        }

        IconButton {
            type: IconButton.Tonal
            icon: Players.active?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
            isRound: true
            shapeMorph: true
            checked: Players.active?.loopState === MprisLoopState.Track || Players.active?.loopState === MprisLoopState.Playlist
            font: Tokens.font.icon.large
            disabled: !Players.active?.loopSupported
            onClicked: {
                const state = Players.active.loopState;
                if (state === MprisLoopState.None)
                    Players.active.loopState = MprisLoopState.Playlist;
                else if (state === MprisLoopState.Playlist)
                    Players.active.loopState = MprisLoopState.Track;
                else
                    Players.active.loopState = MprisLoopState.None;
            }
        }
    }
}
