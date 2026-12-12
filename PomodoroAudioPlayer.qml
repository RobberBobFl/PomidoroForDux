import QtQuick
import Quickshell.Io
import "PomodoroSounds.js" as PomodoroSounds

Item {
    id: root

    visible: false
    width: 0
    height: 0

    readonly property string baseDir: PomodoroSounds.normalizePath(Qt.resolvedUrl("."))

    Process {
        id: soundProcess
        property string targetPath: ""
        property real pwVolume: 0.8
        property int pctVolume: 80

        command: [
            "sh",
            "-c",
            "p=\"$1\"; case \"$p\" in \"~/\"*) p=\"$HOME/${p#~/}\" ;; esac; [ -f \"$p\" ] || exit 1; " +
            "if command -v pw-play >/dev/null 2>&1 && pw-play --volume \"$2\" \"$p\" 2>/dev/null; then exit 0; fi; " +
            "if command -v mpv >/dev/null 2>&1 && mpv --no-video --really-quiet --volume=\"$3\" \"$p\" 2>/dev/null; then exit 0; fi; " +
            "if command -v ffplay >/dev/null 2>&1; then exec ffplay -nodisp -autoexit -loglevel quiet -volume \"$3\" \"$p\"; fi; " +
            "exit 1",
            "_",
            targetPath,
            pwVolume.toFixed(3),
            String(pctVolume)
        ]
    }

    function stop() {
        if (soundProcess.running)
            soundProcess.running = false;
    }

    function play(soundId, customPath, volumePercent) {
        const volPct = Math.max(0, Math.min(100, Math.round(volumePercent ?? 80)));
        if (volPct <= 0)
            return false;

        const resolved = PomodoroSounds.resolveSoundPath(soundId, customPath, root.baseDir);
        if (!resolved)
            return false;

        stop();
        soundProcess.targetPath = resolved;
        soundProcess.pctVolume = volPct;
        soundProcess.pwVolume = volPct / 100.0;
        soundProcess.running = true;
        return true;
    }
}
