pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Services
import qs.components
import qs.components.containers
import qs.components.controls
import qs.components.effects
import qs.services

Item {
    id: root



    // ATLAS_DYNAMIC_FONT_V2_BEGIN
    readonly property var atlasFontStyles: [
        { family: "Rubik", weight: Font.DemiBold, italic: false, spacing: 0.0 },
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
        return Qt.font(properties);
    }
    // ATLAS_DYNAMIC_FONT_V2_END
    // Funny binding hack to make lyrics update
    readonly property var _: {
        const p = Players.active;
        if (p)
            Lyrics.setTrack(p.trackArtist, p.trackTitle, p.trackAlbum, p.length);
        else
            Lyrics.clearTrack();
    }

    readonly property real fadeAmount: 0.14
    property bool flag
    property list<string> lyricList: Lyrics.lyrics

    layer.enabled: true
    layer.effect: Mask {
        maskSource: mask

        Rectangle {
            id: mask

            layer.enabled: true
            visible: false
            implicitWidth: root.width
            implicitHeight: root.height

            gradient: Gradient {
                orientation: Gradient.Vertical

                GradientStop {
                    color: Qt.alpha("black", 0)
                    position: 0
                }
                GradientStop {
                    color: Qt.alpha("black", 1)
                    position: root.fadeAmount
                }
                GradientStop {
                    color: Qt.alpha("black", 1)
                    position: 1 - root.fadeAmount
                }
                GradientStop {
                    color: Qt.alpha("black", 0)
                    position: 1
                }
            }
        }
    }

    state: {
        flag; // For some reason it doesn't update sometimes, so use this to force an update
        if (Lyrics.hasLyrics)
            return "hasLyrics";
        if (Lyrics.loading)
            return "loading";
        return "noLyrics";
    }

    states: [
        State {
            name: "loading"

            PropertyChanges {
                loadingIndicator.opacity: 1
                lyrics.opacity: 0
                noLyrics.opacity: 0
            }
        },
        State {
            name: "hasLyrics"

            PropertyChanges {
                loadingIndicator.opacity: 0
                lyrics.opacity: 1
                noLyrics.opacity: 0
            }
        },
        State {
            name: "noLyrics"

            PropertyChanges {
                loadingIndicator.opacity: 0
                lyrics.opacity: 0
                noLyrics.opacity: 1
            }
        }
    ]

    transitions: [
        Transition {
            from: "loading"

            SequentialAnimation {
                Anim {
                    target: loadingIndicator
                    property: "opacity"
                    type: Anim.DefaultEffects
                }
                Anim {
                    targets: [lyrics, noLyrics]
                    property: "opacity"
                    type: Anim.SlowEffects
                }
            }
        },
        Transition {
            from: "hasLyrics"

            SequentialAnimation {
                Anim {
                    target: lyrics
                    property: "opacity"
                    type: Anim.DefaultEffects
                }
                Anim {
                    targets: [loadingIndicator, noLyrics]
                    property: "opacity"
                    type: Anim.SlowEffects
                }
            }
        },
        Transition {
            from: "noLyrics"

            SequentialAnimation {
                Anim {
                    target: noLyrics
                    property: "opacity"
                    type: Anim.DefaultEffects
                }
                Anim {
                    targets: [loadingIndicator, lyrics]
                    property: "opacity"
                    type: Anim.SlowEffects
                }
            }
        }
    ]

    Connections {
        function onHasLyricsChanged() {
            root.flag = !root.flag;
        }

        target: Lyrics
    }

    Loader {
        id: loadingIndicator

        anchors.centerIn: parent
        asynchronous: true
        active: opacity > 0
        opacity: 0

        sourceComponent: ColumnLayout {
            spacing: Tokens.spacing.large

            StyledRect {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: shape.implicitSize + Tokens.padding.medium * 2
                implicitHeight: shape.implicitSize + Tokens.padding.medium * 2
                color: Colours.palette.m3primaryContainer
                radius: Tokens.rounding.full

                LoadingIndicator {
                    id: shape

                    anchors.centerIn: parent
                    implicitSize: Math.round(Tokens.sizes.dashboard.mediaSectionWidth / 5)
                    containsIcon: true // This removes the pentagon, which is not centered
                }
            }

            StyledText {
                text: Tr.tr("Loading lyrics...")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.title.medium
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    Loader {
        id: noLyrics

        anchors.centerIn: parent
        asynchronous: true
        active: opacity > 0
        opacity: 0

        sourceComponent: ColumnLayout {
            spacing: Tokens.spacing.small

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: "sentiment_sad"
                fontStyle: Tokens.font.icon.builders.large.scale(2).build()
                color: Colours.palette.m3outline
            }

            StyledText {
                text: Tr.tr("No lyrics found")
                color: Colours.palette.m3outline
                font: Tokens.font.title.medium
            }
        }
    }

    StyledListView {
        id: lyrics

        anchors.fill: parent
        anchors.topMargin: parent.height * root.fadeAmount / 2
        anchors.bottomMargin: parent.height * root.fadeAmount / 2

        displayMarginBeginning: anchors.topMargin
        displayMarginEnd: anchors.bottomMargin

        model: root.lyricList
        Component.onCompleted: {
            currentIndex = Qt.binding(() => {
                model; // Force update when lyrics change
                return Lyrics.indexForTime(Players.active?.position ?? 0);
            });
            positionViewAtIndex(currentIndex, ListView.Center);
        }
        onModelChanged: Qt.callLater(() => positionViewAtIndex(currentIndex, ListView.Center))

        highlightRangeMode: ListView.ApplyRange
        highlightMoveDuration: 240
        highlightMoveVelocity: -1
        preferredHighlightBegin: (height - (currentItem?.implicitHeight ?? 0)) / 2
        preferredHighlightEnd: (height + (currentItem?.implicitHeight ?? 0)) / 2

        spacing: Tokens.spacing.medium
        opacity: 0
        enabled: opacity > 0

        delegate: StyledText {
            id: lyric

            required property string modelData
            required property int index
            property real effectScale: ListView.isCurrentItem ? 1 : 0

            anchors.left: lyrics.contentItem.left
            anchors.right: lyrics.contentItem.right

            text: modelData || ". . ."
            opacity: ListView.isCurrentItem ? 1.0 : 0.62
            color: ListView.isCurrentItem ? Colours.palette.m3primary : mouse.containsMouse ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
            font: {
                if (!ListView.isCurrentItem) return Tokens.font.body.medium;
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
                const base = Tokens.font.body.large;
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
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere

            layer.enabled: effectScale > 0
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Colours.palette.m3primary
                shadowOpacity: 0.48 * lyric.effectScale
                shadowBlur: 0.48 * lyric.effectScale
                blur: 0.18 * lyric.effectScale
            }

            Behavior on effectScale {
                Anim {
                    type: Anim.SlowEffects
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: {
                    const p = Players.active;
                    if (p)
                        p.position = Lyrics.timeForIndex(lyric.index);
                }
            }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

            Behavior on color {
                ColorAnimation {
                    duration: 240
                    easing.type: Easing.OutCubic
                }
            }
}

        Behavior on opacity {
            Anim {
                type: Anim.SlowEffects
            }
        }
    }

    Behavior on lyricList {
        SequentialAnimation {
            Anim {
                target: lyrics
                property: "opacity"
                to: 0
                type: Anim.DefaultEffects
            }
            PropertyAction {}
            Anim {
                target: lyrics
                property: "opacity"
                to: 1
                type: Anim.SlowEffects
            }
        }
    }
}
