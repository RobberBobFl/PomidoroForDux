.pragma library

var soundOptions = [
    { value: "soft-bell", label: "Soft Bell (Built-in)", file: "sounds/soft-bell.wav" },
    { value: "double-chime", label: "Double Chime (Built-in)", file: "sounds/double-chime.wav" },
    { value: "calm-drop", label: "Calm Drop (Built-in)", file: "sounds/calm-drop.wav" },
    { value: "focus-pulse", label: "Focus Pulse (Built-in)", file: "sounds/focus-pulse.wav" },
    { value: "zen-gong", label: "Zen Gong (Built-in)", file: "sounds/zen-gong.wav" },
    { value: "sys:complete", label: "System: Complete", absPath: "/usr/share/sounds/freedesktop/stereo/complete.oga" },
    { value: "sys:bell", label: "System: Bell", absPath: "/usr/share/sounds/freedesktop/stereo/bell.oga" },
    { value: "sys:message", label: "System: Message", absPath: "/usr/share/sounds/freedesktop/stereo/message.oga" },
    { value: "sys:message-new-instant", label: "System: Instant Message", absPath: "/usr/share/sounds/freedesktop/stereo/message-new-instant.oga" },
    { value: "sys:alarm-clock-elapsed", label: "System: Alarm", absPath: "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga" },
    { value: "sys:service-login", label: "System: Service Login", absPath: "/usr/share/sounds/freedesktop/stereo/service-login.oga" },
    { value: "sys:service-logout", label: "System: Service Logout", absPath: "/usr/share/sounds/freedesktop/stereo/service-logout.oga" },
    { value: "custom", label: "Custom Audio File...", absPath: "" },
    { value: "none", label: "Muted (Off)", absPath: "" }
];

function normalizePath(rawUrlOrPath) {
    if (!rawUrlOrPath)
        return "";
    let s = String(rawUrlOrPath).trim();
    if (s.startsWith("file://"))
        s = s.slice(7);
    const qIdx = s.indexOf("?");
    if (qIdx !== -1)
        s = s.slice(0, qIdx);
    return s;
}

function resolveSoundPath(soundId, customPath, baseDirPath) {
    if (!soundId || soundId === "none")
        return "";
    if (soundId === "custom")
        return normalizePath(customPath);

    for (let i = 0; i < soundOptions.length; i++) {
        const opt = soundOptions[i];
        if (opt.value === soundId) {
            if (opt.file) {
                const base = normalizePath(baseDirPath);
                if (!base)
                    return "";
                return base.endsWith("/") ? base + opt.file : base + "/" + opt.file;
            }
            return opt.absPath || "";
        }
    }
    return "";
}

function parseDuration(value, fallback, minVal, maxVal) {
    const min = minVal !== undefined ? minVal : 1;
    const max = maxVal !== undefined ? maxVal : 180;
    const parsed = parseInt(value, 10);
    if (isNaN(parsed) || parsed < min)
        return fallback;
    return Math.min(max, parsed);
}

function formatTime(seconds, isVertical) {
    const safe = Math.max(0, Math.floor(seconds || 0));
    const mins = Math.floor(safe / 60);
    const secs = safe % 60;
    const mm = String(mins).padStart(2, "0");
    const ss = String(secs).padStart(2, "0");
    return isVertical ? mm + "\n" + ss : mm + ":" + ss;
}
