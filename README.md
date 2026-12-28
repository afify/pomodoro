# Pomo

A minimal pomodoro timer for the Mac menu bar.

<img src="Screenshots/popover.png" width="300" alt="The Pomo timer with 16:40 left and a quote below the ring">

## Install

Needs an Apple silicon Mac with macOS 26 or newer.

```sh
xcode-select --install   # only if you don't have Apple's command line tools
git clone https://github.com/afify/pomodoro.git
cd pomodoro
make install
```

To update, run `git pull && make install`. To remove it, run `make uninstall`.

## Features

- Focus and break sessions, with lengths you can change
- A message, a sound and a quote when a session ends
- Session names such as Work and Personal
- History by week, month and year
- Five themes
- Start at login

<img src="Screenshots/message.png" width="400" alt="The message shown when a break starts">

<img src="Screenshots/history.png" width="500" alt="The history window with focus time by day and by name">

<img src="Screenshots/themes.png" alt="The five themes: Dark, Glass, Color, Aurora and Glow">

## License

[BSD 3-Clause](LICENSE)
