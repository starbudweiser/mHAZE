# mHAZE

## About

**mHAZE** is a native macOS menu bar app that dims everything behind the window you are working in. When you switch windows, the dimming follows.

- Authors: Starbudweiser & Claude Code (Anthropic). MIT License, © 2026 Starbudweiser.
- Provided as is, without warranty. Part of the **DESKTOP MAC TOOLKIT**. Inspired by HazeOver; no code shared, not affiliated with its author.
- In the app: right-click the icon, then **About mHAZE**.

![The mHAZE window: veil, windows and displays that stay clear, pause list.](dev/docs/img/main-en.png)

## Features

- Intensity from 0 to 100 %, optional background blur, fade from 0 to 5 seconds, five veil colors. You can keep one veil for light mode and another for dark mode.
- Optional: dim the menu bar and the Dock too. Each one clears when the pointer is over it, and both clear when you click the desktop. You can blur them like the background or keep them unblurred.
- Keep only the active window clear, or all the windows of its app that sit in front of the others.
- With several displays, keep one window clear on each, or dim every display except the active one.
- The veil goes away on the desktop, in full screen, in Mission Control, and while an app from your pause list is in front.
- Scroll over the menu bar icon to change the intensity, click it for the quick panel, right-click it for the menu. ⌃⌥⌘H turns the veil on and off, and you can choose another shortcut.
- French, English, Spanish and Italian. Dark and sand themes, a highly legible font, text up to 150 %, interface from 90 to 150 % (⌥ + and ⌥ −).

The blur relies on a private macOS interface that a system update could break; if it is missing, the setting disappears.

mHAZE needs macOS 14 or later and works without any permission. If you allow it to control the Mac (optional), it follows windows of the same app at once; otherwise a keyboard switch such as ⌘` can take about a second.

## Français

mHAZE assombrit tout ce qui se trouve derrière la fenêtre où vous travaillez, et suit quand vous changez de fenêtre. L'intensité, le flou, la durée du fondu et la couleur se règlent, avec un voile différent pour le mode clair et le mode sombre si vous le souhaitez. Le voile disparaît sur le bureau, en plein écran, dans Mission Control et avec les applis de votre liste de pause. Aucune autorisation n'est nécessaire ; le contrôle du Mac, facultatif, rend le suivi immédiat entre les fenêtres d'une même appli. En option, la barre des menus et le Dock sont voilés aussi : chacun redevient net au survol, et les deux quand vous cliquez sur le bureau. Vous pouvez les flouter comme l'arrière-plan ou les laisser sans flou.

## Development

```
DEV=1 ./build_app.sh      # mHAZE DEV edition (fr.stephan.mhaze.dev), in dev/work/build
./build_app.sh            # local version, installed in Applications Personnelles
mHAZE --selftest          # placement, settings and translation tests
mHAZE --capture main dark out.png   # draws a screen without opening a window
./release.sh 1.0.0        # notarization and GitHub release (on request)
```

See `dev/docs/ARCHITECTURE.md`.

## Support / Soutenir

This app is free. If it is useful to you, you can support the project (optional, no reward expected): [GitHub Sponsors](https://github.com/sponsors/starbudweiser).

Cette appli est gratuite. Si elle vous est utile, vous pouvez soutenir le projet (facultatif, sans contrepartie) : [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
