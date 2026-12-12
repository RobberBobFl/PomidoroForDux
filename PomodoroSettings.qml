import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins
import qs.DCommon.Widgets
import "PomodoroSounds.js" as PomodoroSounds

PluginSettings {
    id: root
    pluginId: "PomodoroForDux"

    property int currentVolume: 80

    PomodoroAudioPlayer {
        id: previewPlayer
    }

    function syncVolume() {
        const raw = Number(root.loadValue("soundVolume", 80));
        currentVolume = isNaN(raw) ? 80 : Math.max(0, Math.min(100, Math.round(raw)));
    }

    Component.onCompleted: syncVolume()
    onPluginServiceChanged: syncVolume()

    Connections {
        target: root.pluginService
        enabled: root.pluginService !== null

        function onPluginDataChanged(changedPluginId) {
            if (changedPluginId === root.pluginId) {
                root.syncVolume();
            }
        }
    }

    component SliderControl: Column {
        id: sliderRoot

        required property string settingKey
        required property string label
        property string description: ""
        property int defaultValue: 0
        property int minimum: 0
        property int maximum: 100
        property string unit: ""
        property string startIcon: ""
        property string endIcon: ""
        property int value: defaultValue
        property bool initialized: false

        width: parent.width
        spacing: Theme.spacingXS

        function loadValue() {
            if (!root.pluginService)
                return;
            const raw = Number(root.loadValue(settingKey, defaultValue));
            const loaded = isNaN(raw) ? defaultValue : Math.max(minimum, Math.min(maximum, Math.round(raw)));
            initialized = false;
            value = loaded;
            initialized = true;
        }

        function commitValue(newVal) {
            const clamped = Math.max(minimum, Math.min(maximum, Math.round(newVal)));
            if (value !== clamped)
                value = clamped;
            if (initialized && root.pluginService)
                root.saveValue(settingKey, clamped);
        }

        Component.onCompleted: Qt.callLater(loadValue)

        Connections {
            target: root
            function onPluginServiceChanged() {
                sliderRoot.loadValue();
            }
        }

        Row {
            width: parent.width
            spacing: Theme.spacingM

            Column {
                width: parent.width - valueBadge.width - Theme.spacingM
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                StyledText {
                    text: sliderRoot.label
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Theme.fontWeightMedium
                    color: Theme.surfaceText
                    width: parent.width
                }

                StyledText {
                    text: sliderRoot.description
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: sliderRoot.description !== ""
                }
            }

            StyledText {
                id: valueBadge
                anchors.verticalCenter: parent.verticalCenter
                text: sliderRoot.value + sliderRoot.unit
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Theme.fontWeightMedium
                color: Theme.primary
            }
        }

        DSlider {
            width: parent.width
            value: sliderRoot.value
            minimum: sliderRoot.minimum
            maximum: sliderRoot.maximum
            startIcon: sliderRoot.startIcon
            endIcon: sliderRoot.endIcon
            unit: sliderRoot.unit
            wheelEnabled: false
            upDownKeysStep: false
            onSliderValueChanged: newValue => {
                sliderRoot.commitValue(newValue);
            }
        }
    }

    component DurationSetting: Column {
        id: durationRoot

        required property string settingKey
        required property string label
        property string description: ""
        property int defaultValue: 25
        property int minimum: 1
        property int maximum: 120
        property int value: defaultValue
        property bool initialized: false

        width: parent.width
        spacing: Theme.spacingXS

        function loadValue() {
            if (!root.pluginService)
                return;
            const loaded = PomodoroSounds.parseDuration(
                root.loadValue(settingKey, defaultValue),
                defaultValue,
                minimum,
                maximum
            );
            initialized = false;
            value = loaded;
            durationInput.text = String(loaded);
            initialized = true;
        }

        function commitValue(newVal) {
            const clamped = Math.max(minimum, Math.min(maximum, Math.round(newVal)));
            if (value !== clamped) {
                value = clamped;
            }
            if (durationInput.text !== String(clamped)) {
                durationInput.text = String(clamped);
            }
            if (initialized && root.pluginService) {
                root.saveValue(settingKey, clamped);
            }
        }

        Component.onCompleted: Qt.callLater(loadValue)

        Connections {
            target: root
            function onPluginServiceChanged() {
                durationRoot.loadValue();
            }
        }

        Row {
            width: parent.width
            spacing: Theme.spacingM

            Column {
                width: parent.width - inputGroup.width - Theme.spacingM
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                StyledText {
                    text: durationRoot.label
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Theme.fontWeightMedium
                    color: Theme.surfaceText
                    width: parent.width
                }

                StyledText {
                    text: durationRoot.description
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: durationRoot.description !== ""
                }
            }

            Row {
                id: inputGroup
                spacing: Theme.spacingXS
                anchors.verticalCenter: parent.verticalCenter

                DTextField {
                    id: durationInput
                    width: 72
                    placeholderText: String(durationRoot.defaultValue)
                    validator: IntValidator {
                        bottom: durationRoot.minimum
                        top: durationRoot.maximum
                    }
                    onEditingFinished: {
                        const parsed = parseInt(text, 10);
                        durationRoot.commitValue(isNaN(parsed) ? durationRoot.value : parsed);
                    }
                    onActiveFocusChanged: {
                        if (!activeFocus) {
                            const parsed = parseInt(text, 10);
                            durationRoot.commitValue(isNaN(parsed) ? durationRoot.value : parsed);
                        }
                    }
                }

                StyledText {
                    text: "min"
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        DSlider {
            width: parent.width
            minimum: durationRoot.minimum
            maximum: durationRoot.maximum
            value: durationRoot.value
            unit: " min"
            wheelEnabled: false
            upDownKeysStep: false
            onSliderValueChanged: newValue => {
                durationRoot.commitValue(newValue);
            }
        }
    }

    component SoundEventSetting: Column {
        id: soundRoot

        required property string settingKey
        required property string customPathKey
        required property string label
        property string description: ""
        property string defaultSound: "soft-bell"
        property string selectedSound: defaultSound
        property string customPath: ""
        property bool initialized: false

        width: parent.width
        spacing: Theme.spacingS

        readonly property var optionLabels: {
            const arr = [];
            for (let i = 0; i < PomodoroSounds.soundOptions.length; i++) {
                arr.push(PomodoroSounds.soundOptions[i].label);
            }
            return arr;
        }

        function labelForValue(val) {
            for (let i = 0; i < PomodoroSounds.soundOptions.length; i++) {
                if (PomodoroSounds.soundOptions[i].value === val)
                    return PomodoroSounds.soundOptions[i].label;
            }
            return val;
        }

        function valueForLabel(lbl) {
            for (let i = 0; i < PomodoroSounds.soundOptions.length; i++) {
                if (PomodoroSounds.soundOptions[i].label === lbl)
                    return PomodoroSounds.soundOptions[i].value;
            }
            return lbl;
        }

        function loadValue() {
            if (!root.pluginService)
                return;
            initialized = false;
            selectedSound = root.loadValue(settingKey, defaultSound);
            customPath = root.loadValue(customPathKey, "");
            if (!customPathField.activeFocus) {
                customPathField.text = customPath;
            }
            initialized = true;
        }

        function commitCustomPath() {
            if (!initialized)
                return;
            const trimmed = customPathField.text.trim();
            if (trimmed === customPath)
                return;
            customPath = trimmed;
            root.saveValue(customPathKey, trimmed);
        }

        Component.onCompleted: Qt.callLater(loadValue)

        Connections {
            target: root
            function onPluginServiceChanged() {
                soundRoot.loadValue();
            }
        }

        Row {
            width: parent.width
            spacing: Theme.spacingS

            DDropdown {
                id: soundDropdown
                downKeyOpens: false
                width: parent.width - previewBtn.width - Theme.spacingS
                text: soundRoot.label
                description: soundRoot.description
                currentValue: soundRoot.labelForValue(soundRoot.selectedSound)
                options: soundRoot.optionLabels
                onValueChanged: newLabel => {
                    const mapped = soundRoot.valueForLabel(newLabel);
                    if (mapped !== soundRoot.selectedSound) {
                        soundRoot.selectedSound = mapped;
                        if (soundRoot.initialized) {
                            root.saveValue(soundRoot.settingKey, mapped);
                        }
                    }
                }
            }

            DIconButton {
                id: previewBtn
                anchors.bottom: soundDropdown.bottom
                anchors.bottomMargin: 2
                iconName: "volume_up"
                variant: "tonal"
                size: "m"
                enabled: soundRoot.selectedSound !== "none" && (soundRoot.selectedSound !== "custom" || soundRoot.customPath.trim() !== "")
                onClicked: {
                    soundRoot.commitCustomPath();
                    previewPlayer.play(soundRoot.selectedSound, soundRoot.customPath, root.currentVolume);
                }
            }
        }

        Column {
            width: parent.width
            spacing: Theme.spacingXS
            visible: soundRoot.selectedSound === "custom"

            DTextField {
                id: customPathField
                width: parent.width
                placeholderText: "~/Music/chime.wav or /path/to/sound.ogg"
                onEditingFinished: soundRoot.commitCustomPath()
                onActiveFocusChanged: {
                    if (!activeFocus)
                        soundRoot.commitCustomPath();
                }
            }

            StyledText {
                text: "Supports .wav, .ogg, .oga, .mp3, .flac (use absolute path or ~/...)"
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
                width: parent.width
                wrapMode: Text.WordWrap
            }
        }
    }

    StyledText {
        width: parent.width
        text: "Pomodoro Settings"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Configure timer durations, behavior, and notification sounds"
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    StyledRect {
        width: parent.width
        height: durationsColumn.implicitHeight + Theme.spacingL * 2
        radius: Theme.cornerRadius
        color: Theme.surfaceContainerHigh

        Column {
            id: durationsColumn
            anchors.fill: parent
            anchors.margins: Theme.spacingL
            spacing: Theme.spacingM

            StyledText {
                text: "Durations"
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.Medium
                color: Theme.surfaceText
            }

            DurationSetting {
                settingKey: "workDuration"
                label: "Work Duration"
                description: "Length of each focus session"
                defaultValue: 25
                minimum: 1
                maximum: 120
            }

            DurationSetting {
                settingKey: "shortBreakDuration"
                label: "Short Break"
                description: "Break after each pomodoro"
                defaultValue: 5
                minimum: 1
                maximum: 60
            }

            DurationSetting {
                settingKey: "longBreakDuration"
                label: "Long Break"
                description: "Length of the long break"
                defaultValue: 15
                minimum: 1
                maximum: 90
            }

            SliderControl {
                settingKey: "longBreakFrequency"
                label: "Long Break Frequency"
                description: "Start a long break after this many pomodoros"
                defaultValue: 4
                minimum: 1
                maximum: 12
            }
        }
    }

    StyledRect {
        width: parent.width
        height: soundsColumn.implicitHeight + Theme.spacingL * 2
        radius: Theme.cornerRadius
        color: Theme.surfaceContainerHigh

        Column {
            id: soundsColumn
            anchors.fill: parent
            anchors.margins: Theme.spacingL
            spacing: Theme.spacingM

            StyledText {
                text: "Sounds & Volume"
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.Medium
                color: Theme.surfaceText
            }

            ToggleSetting {
                settingKey: "soundsEnabled"
                label: "Enable Timer Sounds"
                description: "Play audio alerts for interval transitions (independent from system volume)"
                defaultValue: true
            }

            SliderControl {
                settingKey: "soundVolume"
                label: "Timer Sound Volume"
                description: "Separate volume level for Pomodoro alerts"
                defaultValue: 80
                minimum: 0
                maximum: 100
                unit: "%"
                startIcon: "volume_mute"
                endIcon: "volume_up"
            }

            SoundEventSetting {
                settingKey: "breakStartSound"
                customPathKey: "breakStartCustomPath"
                label: "Break Start Sound"
                description: "Played when a work session ends or a break starts"
                defaultSound: "calm-drop"
            }

            SoundEventSetting {
                settingKey: "breakEndSound"
                customPathKey: "breakEndCustomPath"
                label: "Break End Sound"
                description: "Played when a break finishes (also used as single transition alert if Auto-start Pomodoros is on)"
                defaultSound: "double-chime"
            }

            SoundEventSetting {
                settingKey: "workStartSound"
                customPathKey: "workStartCustomPath"
                label: "Work Start Sound"
                description: "Played when starting a work interval manually"
                defaultSound: "focus-pulse"
            }
        }
    }

    StyledRect {
        width: parent.width
        height: behaviorColumn.implicitHeight + Theme.spacingL * 2
        radius: Theme.cornerRadius
        color: Theme.surfaceContainerHigh

        Column {
            id: behaviorColumn
            anchors.fill: parent
            anchors.margins: Theme.spacingL
            spacing: Theme.spacingM

            StyledText {
                text: "Behavior"
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.Medium
                color: Theme.surfaceText
            }

            ToggleSetting {
                settingKey: "autoStartBreaks"
                label: "Auto-start Breaks"
                description: "Automatically start break timers after work sessions"
                defaultValue: false
            }

            ToggleSetting {
                settingKey: "autoStartPomodoros"
                label: "Auto-start Pomodoros"
                description: "Automatically start work sessions after breaks"
                defaultValue: false
            }

            ToggleSetting {
                settingKey: "autoSetDND"
                label: "Do Not Disturb Work"
                description: "Automatically enable Do Not Disturb mode during work sessions"
                defaultValue: false
            }

            ToggleSetting {
                settingKey: "showBarText"
                label: "Show Timer Text in Bar"
                description: "Show the remaining time next to the timer icon"
                defaultValue: true
            }
        }
    }

    StyledRect {
        width: parent.width
        height: infoColumn.implicitHeight + Theme.spacingL * 2
        radius: Theme.cornerRadius
        color: Theme.surface
        Column {
            id: infoColumn
            anchors.fill: parent
            anchors.margins: Theme.spacingL
            spacing: Theme.spacingM

            Row {
                spacing: Theme.spacingM

                DIcon {
                    name: "info"
                    size: Theme.iconSize
                    color: Theme.primary
                    anchors.verticalCenter: parent.verticalCenter
                }

                StyledText {
                    text: "About Pomodoro Technique"
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            StyledText {
                text: "The Pomodoro Technique uses focused work sessions followed by short and long breaks. You can add this timer to the DankBar, the Dash Overview, or both.\n\nNotifications and custom sound alerts will notify you when intervals start or complete."
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
                wrapMode: Text.WordWrap
                width: parent.width
                lineHeight: 1.4
            }
        }
    }
}
