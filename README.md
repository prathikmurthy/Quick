# Quickly

macOS menu bar utility: hold **Left Option**, aim at a link on the radial menu, release to paste. Clipboard is restored after each paste.

## Features

- 8-slot PS5-style radial ring with wedge highlighting
- Real site favicons (LinkedIn, portfolio, GitHub)
- Hold Left ⌥ to open, center dead zone to cancel
- Accessibility-powered global key + paste injection

## Build

```bash
cd Quickly
swift build -c release
./scripts/build-app.sh
open dist/Quickly.app
```

Enable **Accessibility** (and **Input Monitoring** if prompted) for `Quickly.app` in System Settings.

## Customize links

Edit [`Quickly/Sources/Quickly/Snippets.swift`](Quickly/Sources/Quickly/Snippets.swift).

## Spec

See [SPEC.md](SPEC.md) for interaction and architecture notes.