**English** | [Русский](README.ru.md)

# Pomodoro Focus (`pomodoroForDux`)

A custom Pomodoro timer plugin for **Dux Modular Shell (DMS)**.

> Forked and extended from the **DankPomodoroTimer** widget in [duxlabs-dev/dux-plugins](https://github.com/duxlabs-dev/dux-plugins).

## Features

- **DankBar & Dash Overview support:** composite plugin (`daemon` + `widget` + `dashCard`). Add the timer to the bar only, to the Overview only, or to both at once — state stays synchronized via a shared background daemon.
- **Adaptive Overview card:** supports grid sizes from `1x1` to `3x2` (compact view, wide view with playback/reset controls, tall view with quick `Work / Short / Long` mode switching), plus Dash card options for tone, controls, and progress bar visibility.
- **Three separate sound events:**
  - Break Start Sound (`breakStartSound`);
  - Break End Sound (`breakEndSound`; plays a single universal alert when Auto-start Pomodoros is enabled);
  - Work Start Sound (`workStartSound`).
- **Sound selection & preview:**
  - 5 built-in `.wav` chimes in `sounds/` (`soft-bell`, `double-chime`, `calm-drop`, `focus-pulse`, `zen-gong`);
  - Freedesktop system sounds (`/usr/share/sounds/freedesktop/stereo/*.oga`);
  - Custom audio file path from disk (`.wav`, `.ogg`, `.oga`, `.mp3`, `.flac`);
  - Per-event mute (`Muted (Off)`);
  - Instant preview button next to each event in Settings.
- **Independent volume & mute:** dedicated volume slider (`0–100%`) and master sound toggle independent from DMS global notification volume.
- **Interval duration controls:** sliders synced with numeric input fields for `Work`, `Short Break`, and `Long Break`, plus `Long Break Frequency`.
- **Extras:** auto-start breaks/pomodoros, automatic Do Not Disturb (DND) during work sessions, 7-day completion history, and IPC control.

## Requirements

- **DMS** `>= 2.0.0`
- Audio playback: `pw-play` (PipeWire; included by default) and optionally `mpv` or `ffplay` for formats such as `.mp3` / `.m4a`.

## Installation

### Option 1: Clone directly into the DMS plugins directory

```bash
git clone https://github.com/RobberBobFl/PomidoroForDux.git ~/.config/dms/plugins/pomodoroForDux
```

### Option 2: Clone elsewhere and symlink it

```bash
git clone https://github.com/RobberBobFl/PomidoroForDux.git ~/PomidoroForDux
ln -s ~/PomidoroForDux ~/.config/dms/plugins/pomodoroForDux
```

> If you prefer SSH, replace the URL with `git@github.com:RobberBobFl/PomidoroForDux.git`.

### Activation

1. If DMS is already running, restart it so the shell picks up all QML components and sound files:
   ```bash
   dms restart
   ```
2. Enable **Pomodoro Focus** in **DMS Settings → Plugins / Bar Widgets**, or via CLI:
   ```bash
   dms ipc call plugins enable pomodoroForDux
   ```
3. Add the **Pomodoro Focus** widget to DankBar and/or add the **Pomodoro** card in Dash Overview edit mode.

## IPC Control

```bash
dms ipc call pomodoroForDux toggleTimer
dms ipc call pomodoroForDux resetTimer
dms ipc call pomodoroForDux startWork
dms ipc call pomodoroForDux startShortBreak
dms ipc call pomodoroForDux startLongBreak
```

## Project Structure

- `plugin.json` — composite plugin manifest (`daemon`, `widget`, `dashCard`)
- `PomodoroDaemon.qml` — background timer, notifications, DND, IPC, and sound triggers
- `PomodoroWidget.qml` — DankBar widget and popout with 7-day chart
- `PomodoroCard.qml` — Dash Overview card
- `PomodoroSettings.qml` — plugin settings UI
- `PomodoroAudioPlayer.qml` / `PomodoroSounds.js` — sound resolution and playback
- `sounds/` — built-in `.wav` chimes
