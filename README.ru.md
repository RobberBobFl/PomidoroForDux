[English](README.md) | **Русский**

# Pomodoro Focus (`PomodoroForDux`)

Кастомный плагин таймера Помодоро для **Dux Modular Shell (DMS)**.

> Форкнуто и доработано на основе виджета **DankPomodoroTimer** из оригинального репозитория [duxlabs-dev/dux-plugins](https://github.com/duxlabs-dev/dux-plugins).

## Возможности

- **Работа в панели и в режиме Обзора (Dash Overview):** композитный плагин (`daemon` + `widget` + `dashCard`). Таймер можно добавить только на панель, только в Обзор или в оба места сразу — состояние синхронизируется через общий фоновый демон.
- **Адаптивная карточка для Обзора:** поддерживает размеры от `1x1` до `3x2` (компактный вид, широкий вид с кнопками управления, высокий вид с быстрым переключением `Work / Short / Long`), настройку тона, отображение прогресса и кнопок.
- **Три отдельных звуковых события:**
  - звук начала перерыва (`Break Start Sound`);
  - звук окончания перерыва (`Break End Sound`, при включённом автостарте Помодоро проигрывается один универсальный сигнал);
  - звук начала рабочего интервала (`Work Start Sound`).
- **Выбор и предпрослушивание звуков:**
  - 5 встроенных сигналов в папке `sounds/` (`soft-bell`, `double-chime`, `calm-drop`, `focus-pulse`, `zen-gong`);
  - системные звуки Freedesktop (`/usr/share/sounds/freedesktop/stereo/*.oga`);
  - свой аудиофайл по пути с диска (`.wav`, `.ogg`, `.oga`, `.mp3`, `.flac`);
  - отключение звука для отдельного события (`Muted (Off)`);
  - кнопка предпрослушивания рядом с каждым событием в настройках.
- **Отдельная громкость и отключение:** независимый от общей громкости уведомлений DMS ползунок (`0–100%`) и общий переключатель звука.
- **Настройка длительности интервалов:** слайдеры, синхронизированные с числовыми полями ввода для `Work`, `Short Break`, `Long Break`, и частота длинного перерыва.
- **Дополнительно:** автостарт перерывов и рабочих сессий, автоматический режим «Не беспокоить» (DND) во время работы, статистика за 7 дней и управление через IPC.

## Требования

- **DMS** `>= 2.0.0`
- Для воспроизведения звуков: `pw-play` (PipeWire; входит в стандартную поставку) и опционально `mpv` или `ffplay` для форматов вроде `.mp3` / `.m4a`.

## Установка

### Вариант 1: клонировать напрямую в папку плагинов DMS

```bash
git clone https://github.com/RobberBobFl/PomidoroForDux.git ~/.config/dms/plugins/PomodoroForDux
```

### Вариант 2: клонировать в отдельную папку и подключить симлинком

```bash
git clone https://github.com/RobberBobFl/PomidoroForDux.git ~/PomidoroForDux
ln -s ~/PomidoroForDux ~/.config/dms/plugins/PomodoroForDux
```

> Если используешь SSH, замени адрес на `git@github.com:RobberBobFl/PomidoroForDux.git`.

### Активация

1. Если DMS уже запущен, перезапусти оболочку, чтобы подхватились новые QML-компоненты и звуки:
   ```bash
   dms restart
   ```
2. Включи плагин **Pomodoro Focus** в **Настройки DMS → Плагины / Виджеты панели** или через терминал:
   ```bash
   dms ipc call plugins enable PomodoroForDux
   ```
3. Добавь виджет **Pomodoro Focus** на панель (DankBar) и/или карточку **Pomodoro** в режиме редактирования **Обзора**.

## Управление через IPC

```bash
dms ipc call PomodoroForDux toggleTimer
dms ipc call PomodoroForDux resetTimer
dms ipc call PomodoroForDux startWork
dms ipc call PomodoroForDux startShortBreak
dms ipc call PomodoroForDux startLongBreak
```

## Структура проекта

- `plugin.json` — манифест композитного плагина (`daemon`, `widget`, `dashCard`)
- `PomodoroDaemon.qml` — фоновый таймер, уведомления, DND, IPC и запуск звуков
- `PomodoroWidget.qml` — виджет для DankBar и всплывающее окно с графиком за 7 дней
- `PomodoroCard.qml` — карточка для режима Обзора (Dash Overview)
- `PomodoroSettings.qml` — страница настроек плагина
- `PomodoroAudioPlayer.qml` / `PomodoroSounds.js` — выбор и воспроизведение звуков
- `sounds/` — встроенные `.wav`-сигналы
