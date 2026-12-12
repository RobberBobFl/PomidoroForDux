import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import "PomodoroSounds.js" as PomodoroSounds

PluginComponent {
    id: root

    property var popoutService: null

    readonly property int workDuration: PomodoroSounds.parseDuration(pluginData.workDuration, 25, 1, 120)
    readonly property int shortBreakDuration: PomodoroSounds.parseDuration(pluginData.shortBreakDuration, 5, 1, 60)
    readonly property int longBreakDuration: PomodoroSounds.parseDuration(pluginData.longBreakDuration, 15, 1, 90)
    readonly property int longBreakFrequency: PomodoroSounds.parseDuration(pluginData.longBreakFrequency, 4, 1, 12)

    readonly property bool autoStartBreaks: pluginData.autoStartBreaks ?? false
    readonly property bool autoStartPomodoros: pluginData.autoStartPomodoros ?? false
    readonly property bool autoSetDND: pluginData.autoSetDND ?? false

    readonly property bool soundsEnabled: pluginData.soundsEnabled ?? pluginData.playCompletionSound ?? true
    readonly property int soundVolume: {
        const raw = Number(pluginData.soundVolume);
        return isNaN(raw) ? 80 : Math.max(0, Math.min(100, Math.round(raw)));
    }
    readonly property string breakStartSound: pluginData.breakStartSound ?? "calm-drop"
    readonly property string breakStartCustomPath: pluginData.breakStartCustomPath ?? ""
    readonly property string breakEndSound: pluginData.breakEndSound ?? "double-chime"
    readonly property string breakEndCustomPath: pluginData.breakEndCustomPath ?? ""
    readonly property string workStartSound: pluginData.workStartSound ?? "focus-pulse"
    readonly property string workStartCustomPath: pluginData.workStartCustomPath ?? ""

    property string currentDateKey: ""
    property bool breakStartAnnounced: false

    PomodoroAudioPlayer {
        id: audioPlayer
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

    PluginGlobalVar {
        id: globalLast7DaysData
        varName: "last7DaysData"
        defaultValue: []
    }

    onPluginServiceChanged: {
        if (pluginService) {
            currentDateKey = formatDateKey(new Date());
            const savedCount = Number(pluginService.loadPluginState(pluginId, "completedPomodoros-" + currentDateKey)) || 0;
            globalCompletedPomodoros.set(savedCount);
            loadLast7Days();
        }
    }

    Component.onCompleted: {
        if (globalRemainingSeconds.value === 0 && globalTotalSeconds.value === 0) {
            startWork(false, true);
        }
        if (pluginService) {
            currentDateKey = formatDateKey(new Date());
            const savedCount = Number(pluginService.loadPluginState(pluginId, "completedPomodoros-" + currentDateKey)) || 0;
            globalCompletedPomodoros.set(savedCount);
            loadLast7Days();
        }
    }

    onWorkDurationChanged: {
        if (globalTimerState.value === "work" && globalTotalSeconds.value > 0) {
            const newTotal = workDuration * 60;
            const elapsed = globalTotalSeconds.value - globalRemainingSeconds.value;
            globalTotalSeconds.set(newTotal);
            globalRemainingSeconds.set(Math.max(1, newTotal - elapsed));
        }
    }

    onShortBreakDurationChanged: {
        if (globalTimerState.value === "shortBreak" && globalTotalSeconds.value > 0) {
            const newTotal = shortBreakDuration * 60;
            const elapsed = globalTotalSeconds.value - globalRemainingSeconds.value;
            globalTotalSeconds.set(newTotal);
            globalRemainingSeconds.set(Math.max(1, newTotal - elapsed));
        }
    }

    onLongBreakDurationChanged: {
        if (globalTimerState.value === "longBreak" && globalTotalSeconds.value > 0) {
            const newTotal = longBreakDuration * 60;
            const elapsed = globalTotalSeconds.value - globalRemainingSeconds.value;
            globalTotalSeconds.set(newTotal);
            globalRemainingSeconds.set(Math.max(1, newTotal - elapsed));
        }
    }

    Timer {
        id: dateCheckTimer
        interval: 60000
        repeat: true
        running: true
        onTriggered: {
            const newDateKey = formatDateKey(new Date());
            if (newDateKey !== root.currentDateKey) {
                root.currentDateKey = newDateKey;
                if (pluginService) {
                    const savedCount = Number(pluginService.loadPluginState(pluginId, "completedPomodoros-" + newDateKey)) || 0;
                    globalCompletedPomodoros.set(savedCount);
                    loadLast7Days();
                }
            }
        }
    }

    Timer {
        id: pomodoroTimer
        interval: 1000
        repeat: true
        running: globalIsRunning.value
        onTriggered: {
            if (globalRemainingSeconds.value > 0) {
                globalRemainingSeconds.set(globalRemainingSeconds.value - 1);
            } else {
                root.timerComplete();
            }
        }
    }

    function playEventSound(eventName) {
        if (!soundsEnabled)
            return;
        switch (eventName) {
        case "breakStart":
            audioPlayer.play(breakStartSound, breakStartCustomPath, soundVolume);
            break;
        case "breakEnd":
            audioPlayer.play(breakEndSound, breakEndCustomPath, soundVolume);
            break;
        case "workStart":
            audioPlayer.play(workStartSound, workStartCustomPath, soundVolume);
            break;
        }
    }

    function formatDateKey(date) {
        const year = date.getFullYear();
        const month = (date.getMonth() + 1).toString().padStart(2, "0");
        const day = date.getDate().toString().padStart(2, "0");
        return year + "-" + month + "-" + day;
    }

    function loadLast7Days() {
        if (!pluginService)
            return;
        let data = [];
        const today = new Date();
        const todayKey = formatDateKey(today);

        for (let i = 6; i >= 0; i--) {
            const date = new Date(today);
            date.setDate(today.getDate() - i);
            const dateKey = formatDateKey(date);

            let count = 0;
            if (dateKey === todayKey) {
                count = Number(globalCompletedPomodoros.value) || 0;
            } else {
                count = Number(pluginService.loadPluginState(pluginId, "completedPomodoros-" + dateKey)) || 0;
            }

            data.push({
                date: dateKey,
                count: count,
                dayLabel: i === 0 ? "Today" : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][date.getDay()]
            });
        }

        globalLast7DaysData.set(data);
        cleanupOldData();
    }

    function cleanupOldData() {
        if (!pluginService)
            return;
        const today = new Date();

        for (let daysAgo = 8; daysAgo <= 30; daysAgo++) {
            const date = new Date(today);
            date.setDate(today.getDate() - daysAgo);
            const dateKey = formatDateKey(date);
            const key = "completedPomodoros-" + dateKey;

            const value = pluginService.loadPluginState(pluginId, key);
            if (value !== null && value !== undefined) {
                pluginService.savePluginState(pluginId, key, undefined);
            }
        }
    }

    function timerComplete() {
        globalIsRunning.set(false);

        if (globalTimerState.value === "work") {
            const completed = (Number(globalCompletedPomodoros.value) || 0) + 1;
            globalCompletedPomodoros.set(completed);
            if (pluginService) {
                const dateKey = formatDateKey(new Date());
                pluginService.savePluginState(pluginId, "completedPomodoros-" + dateKey, completed);
                loadLast7Days();
            }
            const isLongBreak = completed % root.longBreakFrequency === 0;

            // Stop DND before playing the alert so automatic work DND doesn't suppress it.
            if (root.autoSetDND) {
                SessionData.setDoNotDisturb(false);
            }
            playEventSound("breakStart");
            Quickshell.execDetached(["dms", "notify", "--urgency", "normal", "Pomodoro Complete", "Time for a " + (isLongBreak ? "long" : "short") + " break!"]);

            if (isLongBreak) {
                root.startLongBreak(root.autoStartBreaks, true);
            } else {
                root.startShortBreak(root.autoStartBreaks, true);
            }
            root.breakStartAnnounced = !root.autoStartBreaks;
        } else {
            // When autoStartPomodoros is enabled, play a single universal transition sound
            // instead of overlapping break-end and work-start alerts.
            if (root.autoStartPomodoros) {
                if (soundsEnabled) {
                    const fallbackId = breakEndSound !== "none" ? breakEndSound : workStartSound;
                    const fallbackCustom = breakEndSound !== "none" ? breakEndCustomPath : workStartCustomPath;
                    audioPlayer.play(fallbackId, fallbackCustom, soundVolume);
                }
            } else {
                playEventSound("breakEnd");
            }
            Quickshell.execDetached(["dms", "notify", "--urgency", "normal", "Break Complete", "Ready for another pomodoro?"]);
            root.startWork(root.autoStartPomodoros, true);
        }
    }

    function startWork(autoStart, silent) {
        const run = autoStart ?? false;
        globalTimerState.set("work");
        globalTotalSeconds.set(root.workDuration * 60);
        globalRemainingSeconds.set(globalTotalSeconds.value);
        root.breakStartAnnounced = false;
        if (run) {
            if (root.autoSetDND) {
                SessionData.setDoNotDisturb(true);
            }
            if (!silent) {
                playEventSound("workStart");
            }
        } else if (root.autoSetDND) {
            SessionData.setDoNotDisturb(false);
        }
        globalIsRunning.set(run);
    }

    function startShortBreak(autoStart, silent) {
        const run = autoStart ?? false;
        if (globalTimerState.value === "work" && root.autoSetDND) {
            SessionData.setDoNotDisturb(false);
        }
        globalTimerState.set("shortBreak");
        globalTotalSeconds.set(root.shortBreakDuration * 60);
        globalRemainingSeconds.set(globalTotalSeconds.value);
        root.breakStartAnnounced = false;
        if (run && !silent) {
            playEventSound("breakStart");
        }
        globalIsRunning.set(run);
    }

    function startLongBreak(autoStart, silent) {
        const run = autoStart ?? false;
        if (globalTimerState.value === "work" && root.autoSetDND) {
            SessionData.setDoNotDisturb(false);
        }
        globalTimerState.set("longBreak");
        globalTotalSeconds.set(root.longBreakDuration * 60);
        globalRemainingSeconds.set(globalTotalSeconds.value);
        root.breakStartAnnounced = false;
        if (run && !silent) {
            playEventSound("breakStart");
        }
        globalIsRunning.set(run);
    }

    function toggleTimer() {
        const willRun = !globalIsRunning.value;
        if (willRun && globalRemainingSeconds.value > 0 && globalRemainingSeconds.value === globalTotalSeconds.value) {
            if (globalTimerState.value === "work") {
                playEventSound("workStart");
            } else if (!root.breakStartAnnounced) {
                playEventSound("breakStart");
            }
            root.breakStartAnnounced = false;
        }
        globalIsRunning.set(willRun);
        if (root.autoSetDND && globalTimerState.value === "work") {
            SessionData.setDoNotDisturb(willRun);
        }
    }

    function resetTimer() {
        globalIsRunning.set(false);
        root.breakStartAnnounced = false;
        if (root.autoSetDND && globalTimerState.value === "work") {
            SessionData.setDoNotDisturb(false);
        }
        globalRemainingSeconds.set(globalTotalSeconds.value);
    }

    IpcHandler {
        target: "PomodoroForDux"

        function resetTimer(): string {
            root.resetTimer();
            return "POMDORO_TIME_RESET_SUCCESS";
        }

        function toggleTimer(): string {
            root.toggleTimer();
            return globalIsRunning.value ? "Timer is running" : "Timer is paused";
        }

        function startWork(): string {
            root.startWork(true);
            return "POMODORO_WORK_STARTED";
        }

        function startShortBreak(): string {
            root.startShortBreak(true);
            return "POMODORO_SHORT_BREAK_STARTED";
        }

        function startLongBreak(): string {
            root.startLongBreak(true);
            return "POMODORO_LONG_BREAK_STARTED";
        }
    }
}
