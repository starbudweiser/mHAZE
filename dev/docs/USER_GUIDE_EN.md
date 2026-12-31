# mHAZE: user guide

Version 1.2.1 · macOS 14 or later · DESKTOP MAC TOOLKIT

mHAZE is a menu bar app that dims everything behind the window you are working in. It has no Dock icon.

![The mHAZE window](img/main-en.png)

## Install

1. Download `mHAZE.zip` from the [latest GitHub release](https://github.com/starbudweiser/mHAZE/releases/latest).
2. Unzip it and move `mHAZE.app` to your Applications folder.
3. Open the app. The veil appears behind the active window and a bubble points to the icon.
4. Choose whether mHAZE opens at login, then click "Got it".

No permission is required.

## The menu bar icon

| Gesture | Effect |
|---|---|
| Scroll | Changes the veil intensity |
| Click | Opens a panel: pause, intensity, settings, quit |
| Right-click (or ⌃ click) | Opens the menu: pause, exclude the active app, open mHAZE, settings, update, About, quit |

The ⌃⌥⌘H shortcut pauses and resumes the veil, even with no window open.

Opening mHAZE again from the Finder shows its window.

## Setting the veil

- **Intensity**: 0 to 100% (45% to start with).
- **Background blur**: zero to start with. At zero intensity, the background is blurred without being dimmed.
- **Fade duration**: 0 (instant) to 5 seconds.
- **Color**: black, midnight blue, brown, gray or cream.
- **Separate dark mode settings**: two veils, one for light appearance and one for dark. The one matching the Mac's appearance applies. The "Light" or "Dark" choice shows which one you are editing.
- **Menu bar and Dock**: dims them too. Each one clears when the pointer is over it, and both clear when you click the desktop. The switch below blurs them like the background.

The "Reset" button restores the veil shown, the window choices and the menu bar and Dock options to their defaults. The pause list and the shortcut are kept.

## Choosing what stays clear

- **Active window**: one window only.
- **Whole app**: the app's windows that sit in front of other apps. A window behind another app stays dimmed.
- **One per display**: each display keeps its top window.
- **Active display**: the other displays are fully dimmed.

## Pausing with certain apps

The veil goes away while an app from the list is in front. Add one with "Add" (running apps, or "Other app…"), or right-click the icon while that app is active and choose "Exclude". DaVinci Resolve and mTHEATER are listed to start with if they are installed.

The veil also goes away on the desktop, in full screen and in Mission Control. After a click on the desktop, it comes back when you switch to another app or open a Finder window.

## Changing the shortcut

Click the shortcut in the window, then type the new combination. It needs ⌘, ⌃ or ⌥. Esc cancels. mHAZE tells you if another app already uses it.

## App settings

The "Settings" button in the window holds open at login, control of the Mac, appearance (light, dark, auto), language (French, English, Spanish, Italian), the highly legible font, text size (100 to 150%), interface size (90 to 150%, or ⌥ + and ⌥ −) and updates.

![The settings](img/settings-en.png)

Updates install automatically while the matching switch is on. "Check now" looks for one.

## Common questions

**The veil lags when I switch windows with the keyboard.** Without permission to control the Mac, switching between windows of the same app can take about a second. For immediate tracking, click "Allow" in Settings. On macOS 27.3 or later, mHAZE shows the steps beside System Settings. This permission is optional.

**The blur setting is gone.** It relies on a private macOS interface that a system update can remove. The rest of the app keeps working.

**Where are my settings?** In `~/Library/Application Support/mHAZE/config.json`. An unreadable file is copied to `config-illisible.json`, then the app starts again from its defaults.

## Uninstall

Turn off "Open at login", quit mHAZE, move the app to the Trash and, if you wish, the `~/Library/Application Support/mHAZE` folder.

## License and support

MIT License, © 2026 Starbudweiser. Provided as is, without warranty. Inspired by HazeOver; no code shared, not affiliated with its author. The app is free; you can [support the project](https://github.com/sponsors/starbudweiser).
