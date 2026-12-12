import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets
import qs.DCommon.Common
import qs.Modules.Plugins
import qs.Modules.DDash
import "PomodoroSounds.js" as PomodoroSounds

DashCardComponent {
    id: root

    tone: options.tone ?? ""
    opensTab: false

    readonly property bool wide: width >= DashMetrics.gridRowUnit * 2
    readonly property bool tall: height >= DashMetrics.gridRowUnit * 2
    readonly property bool showProgress: options.showProgress !== false
    readonly property bool showControls: options.showControls !== false

    readonly property var daemon: pluginService && pluginService.pluginDaemonInstances && pluginId ? (pluginService.pluginDaemonInstances[pluginId] ?? null) : null

    // DCard reparents children into contentItem, so read PluginService.globalVars directly by root.pluginId.
    readonly property var globalState: root.pluginId && PluginService.globalVars[root.pluginId] ? PluginService.globalVars[root.pluginId] : ({})
    readonly property int remainingSeconds: Number(globalState.remainingSeconds) || 0
    readonly property int totalSeconds: Number(globalState.totalSeconds) || 0
    readonly property bool isRunning: globalState.isRunning === true
    readonly property string timerState: globalState.timerState || "work"
    readonly property int completedCount: Number(globalState.completedPomodoros) || 0

    function toggleTimer() {
        if (daemon)
            daemon.toggleTimer();
    }

    function resetTimer() {
        if (daemon)
            daemon.resetTimer();
    }

    function startWork() {
        if (daemon)
            daemon.startWork(false);
    }

    function startShortBreak() {
        if (daemon)
            daemon.startShortBreak(false);
    }

    function startLongBreak() {
        if (daemon)
            daemon.startLongBreak(false);
    }

    readonly property string stateLabel: {
        if (timerState === "work")
            return "Work";
        if (timerState === "shortBreak")
            return "Short Break";
        return "Long Break";
    }

    readonly property string stateIcon: {
        if (timerState === "work")
            return "work";
        if (timerState === "longBreak")
            return "weekend";
        return "coffee";
    }

    readonly property real progress: {
        if (totalSeconds <= 0)
            return 0;
        return Math.max(0, Math.min(1, remainingSeconds / totalSeconds));
    }

    readonly property string timeText: PomodoroSounds.formatTime(remainingSeconds, false)

    // Compact 1x1 layout
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: progressBar.visible ? progressBar.top : parent.bottom
        anchors.bottomMargin: progressBar.visible ? Theme.spacingXS : 0
        visible: !root.wide && !root.tall

        Row {
            id: compactHeader
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: Theme.spacingXS

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: root.stateIcon
                size: Theme.iconSizeSmall
                color: root.accentColor
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - Theme.iconSizeSmall - parent.spacing
                text: root.stateLabel
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Theme.fontWeightMedium
                color: root.mutedColor
                elide: Text.ElideRight
            }
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: compactHeader.bottom
            anchors.bottom: parent.bottom
            spacing: Theme.spacingXS

            NumericText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - (compactPlayBtn.visible ? compactPlayBtn.width + parent.spacing : 0)
                isMonospace: false
                text: root.timeText
                font.pixelSize: Theme.fontSizeXLarge
                font.weight: Theme.fontWeightMedium
                color: root.contentColor
            }

            DIconButton {
                id: compactPlayBtn
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showControls
                iconName: root.isRunning ? "pause" : "play_arrow"
                variant: "filled"
                size: "s"
                buttonSize: 30
                iconSize: 18
                containerColor: root.accentColor
                contentColor: root.onAccentColor
                onClicked: root.toggleTimer()
            }
        }
    }

    // Wide 2x1 / 3x1 layout
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: progressBar.visible ? progressBar.top : parent.bottom
        anchors.bottomMargin: progressBar.visible ? Theme.spacingXS : 0
        visible: root.wide && !root.tall

        Row {
            anchors.fill: parent
            spacing: Theme.spacingM

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - (wideControls.visible ? wideControls.width + parent.spacing : 0)
                spacing: 2

                Row {
                    width: parent.width
                    spacing: Theme.spacingXS

                    DIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: root.stateIcon
                        size: Theme.iconSizeSmall
                        color: root.accentColor
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - Theme.iconSizeSmall - parent.spacing
                        text: root.stateLabel + " • " + root.completedCount + " done"
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Theme.fontWeightMedium
                        color: root.mutedColor
                        elide: Text.ElideRight
                    }
                }

                NumericText {
                    width: parent.width
                    isMonospace: false
                    text: root.timeText
                    font.pixelSize: Theme.fontSizeXXLarge
                    font.weight: Theme.fontWeightMedium
                    color: root.accentColor
                }
            }

            Row {
                id: wideControls
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacingXS
                visible: root.showControls

                DIconButton {
                    iconName: root.isRunning ? "pause" : "play_arrow"
                    variant: "filled"
                    size: "s"
                    buttonSize: 38
                    iconSize: 20
                    containerColor: root.accentColor
                    contentColor: root.onAccentColor
                    onClicked: root.toggleTimer()
                }

                DIconButton {
                    iconName: "refresh"
                    variant: "tonal"
                    size: "s"
                    buttonSize: 38
                    iconSize: 18
                    containerColor: root.chipColor
                    contentColor: root.contentColor
                    onClicked: root.resetTimer()
                }
            }
        }
    }

    // Tall 1x2 / 2x2 / 3x2 layout
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: progressBar.visible ? progressBar.top : parent.bottom
        anchors.bottomMargin: progressBar.visible ? Theme.spacingS : 0
        visible: root.tall

        Row {
            id: tallHeader
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: Theme.spacingXS

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: root.stateIcon
                size: Theme.iconSizeSmall
                color: root.accentColor
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - Theme.iconSizeSmall - parent.spacing - (tallCountBadge.visible ? tallCountBadge.width + parent.spacing : 0)
                text: root.stateLabel
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Theme.fontWeightMedium
                color: root.mutedColor
                elide: Text.ElideRight
            }

            StyledText {
                id: tallCountBadge
                anchors.verticalCenter: parent.verticalCenter
                visible: root.wide
                text: root.completedCount + " done"
                font.pixelSize: Theme.fontSizeSmall
                color: root.mutedColor
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 6
            spacing: Theme.spacingS

            Column {
                width: parent.width
                spacing: 0

                NumericText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    isMonospace: false
                    text: root.timeText
                    font.pixelSize: root.wide ? Theme.fontSizeDisplay : Theme.fontSizeXXLarge
                    font.weight: Theme.fontWeightMedium
                    color: root.accentColor
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.isRunning ? "Running" : "Paused"
                    font.pixelSize: Theme.fontSizeSmall
                    color: root.mutedColor
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.spacingS
                visible: root.showControls

                DIconButton {
                    iconName: root.isRunning ? "pause" : "play_arrow"
                    variant: "filled"
                    size: "m"
                    containerColor: root.accentColor
                    contentColor: root.onAccentColor
                    onClicked: root.toggleTimer()
                }

                DIconButton {
                    iconName: "refresh"
                    variant: "tonal"
                    size: "m"
                    containerColor: root.chipColor
                    contentColor: root.contentColor
                    onClicked: root.resetTimer()
                }
            }

            Row {
                id: modeRow
                width: parent.width
                spacing: Theme.spacingXS
                visible: root.wide && root.showControls

                readonly property real btnWidth: (width - spacing * 2) / 3

                DButton {
                    width: modeRow.btnWidth
                    buttonHeight: Style.buttonHeightXS
                    text: "Work"
                    variant: root.timerState === "work" ? "filled" : "tonal"
                    onClicked: root.startWork()
                }

                DButton {
                    width: modeRow.btnWidth
                    buttonHeight: Style.buttonHeightXS
                    text: "Short"
                    variant: root.timerState === "shortBreak" ? "filled" : "tonal"
                    onClicked: root.startShortBreak()
                }

                DButton {
                    width: modeRow.btnWidth
                    buttonHeight: Style.buttonHeightXS
                    text: "Long"
                    variant: root.timerState === "longBreak" ? "filled" : "tonal"
                    onClicked: root.startLongBreak()
                }
            }
        }
    }

    Rectangle {
        id: progressBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 5
        radius: height / 2
        color: root.chipColor
        visible: root.showProgress

        Rectangle {
            width: root.progress > 0 ? Math.max(height, parent.width * root.progress) : 0
            height: parent.height
            radius: height / 2
            color: root.accentColor
        }
    }
}
