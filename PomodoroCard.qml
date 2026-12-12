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

    PluginGlobalVar {
        id: globalRemainingSeconds
        varName: "remainingSeconds"
        defaultValue: 0
    }

    PluginGlobalVar {
        id: globalTotalSeconds
        varName: "totalSeconds"
        defaultValue: 0
    }

    PluginGlobalVar {
        id: globalIsRunning
        varName: "isRunning"
        defaultValue: false
    }

    PluginGlobalVar {
        id: globalTimerState
        varName: "timerState"
        defaultValue: "work"
    }

    PluginGlobalVar {
        id: globalCompletedPomodoros
        varName: "completedPomodoros"
        defaultValue: 0
    }

    readonly property string stateLabel: {
        if (globalTimerState.value === "work")
            return "Work";
        if (globalTimerState.value === "shortBreak")
            return "Short Break";
        return "Long Break";
    }

    readonly property string stateIcon: {
        if (globalTimerState.value === "work")
            return "work";
        if (globalTimerState.value === "longBreak")
            return "weekend";
        return "coffee";
    }

    readonly property real progress: {
        const total = globalTotalSeconds.value;
        if (total <= 0)
            return 0;
        return Math.max(0, Math.min(1, globalRemainingSeconds.value / total));
    }

    readonly property string timeText: PomodoroSounds.formatTime(globalRemainingSeconds.value, false)
    readonly property int completedCount: Number(globalCompletedPomodoros.value) || 0

    Row {
        id: headerRow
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
            width: parent.width - Theme.iconSizeSmall - parent.spacing - (countBadge.visible ? countBadge.width + parent.spacing : 0)
            text: root.stateLabel
            font.pixelSize: Theme.fontSizeSmall
            font.weight: Theme.fontWeightMedium
            color: root.mutedColor
            elide: Text.ElideRight
        }

        StyledText {
            id: countBadge
            anchors.verticalCenter: parent.verticalCenter
            visible: root.wide
            text: root.completedCount + " done"
            font.pixelSize: Theme.fontSizeSmall
            color: root.mutedColor
        }
    }

    // Compact 1x1 layout
    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingXS
        visible: !root.wide && !root.tall

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.spacingXS

            NumericText {
                anchors.verticalCenter: parent.verticalCenter
                isMonospace: false
                text: root.timeText
                font.pixelSize: Theme.fontSizeXLarge
                font.weight: Theme.fontWeightMedium
                color: root.contentColor
            }

            DIconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showControls
                iconName: globalIsRunning.value ? "pause" : "play_arrow"
                variant: "filled"
                size: "s"
                containerColor: root.accentColor
                contentColor: root.onAccentColor
                onClicked: root.toggleTimer()
            }
        }
    }

    // Wide 2x1 / 3x1 layout
    Row {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingM
        visible: root.wide && !root.tall

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - (wideControls.visible ? wideControls.width + parent.spacing : 0)
            spacing: 2

            NumericText {
                width: parent.width
                isMonospace: false
                text: root.timeText
                font.pixelSize: Theme.fontSizeXXLarge
                font.weight: Theme.fontWeightMedium
                color: root.accentColor
            }

            StyledText {
                width: parent.width
                text: globalIsRunning.value ? "Running" : "Paused"
                font.pixelSize: Theme.fontSizeSmall
                color: root.mutedColor
                elide: Text.ElideRight
            }
        }

        Row {
            id: wideControls
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacingXS
            visible: root.showControls

            DIconButton {
                iconName: globalIsRunning.value ? "pause" : "play_arrow"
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
    }

    // Tall 1x2 / 2x2 / 3x2 layout
    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingS
        visible: root.tall

        NumericText {
            anchors.horizontalCenter: parent.horizontalCenter
            isMonospace: false
            text: root.timeText
            font.pixelSize: root.wide ? Theme.fontSizeDisplay : Theme.fontSizeXXLarge
            font.weight: Theme.fontWeightMedium
            color: root.accentColor
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.spacingS
            visible: root.showControls

            DIconButton {
                iconName: globalIsRunning.value ? "pause" : "play_arrow"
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
                variant: globalTimerState.value === "work" ? "filled" : "tonal"
                onClicked: root.startWork()
            }

            DButton {
                width: modeRow.btnWidth
                buttonHeight: Style.buttonHeightXS
                text: "Short"
                variant: globalTimerState.value === "shortBreak" ? "filled" : "tonal"
                onClicked: root.startShortBreak()
            }

            DButton {
                width: modeRow.btnWidth
                buttonHeight: Style.buttonHeightXS
                text: "Long"
                variant: globalTimerState.value === "longBreak" ? "filled" : "tonal"
                onClicked: root.startLongBreak()
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.spacingS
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
