# Quick

macOS menu bar utility: hold **Left Option**, aim at a link on the radial menu, release to paste. Clipboard is restored after each paste.

![Quick demo](docs/demo.gif)

*GitHub strips in-repo `<video>` tags; [full-quality MP4](https://github.com/prathikmurthy/Quick/releases/download/readme-demo/demo.mp4).*

## Features

- 8-slot PS5-style radial ring with wedge highlighting
- Real site favicons (LinkedIn, portfolio, GitHub)
- Hold Left ⌥ to open, center dead zone to cancel
- Accessibility-powered global key + paste injection

## Build

```bash
cd Quick
swift run QuickCoreSelfTest
swift build -c release
./scripts/build-app.sh
open dist/Quick.app
```

### Release zip

```bash
cd Quick
chmod +x scripts/release.sh
./scripts/release.sh
```

Creates `dist/Quick-<version>-b<build>.zip` from the signed app (version from `Sources/Quick/Info.plist`).

Enable **Accessibility** (and **Input Monitoring** if prompted) for `Quick.app` in System Settings.

### Stop re-enabling Accessibility every build

macOS binds Accessibility to your app’s **code signature**, not just its name.

| How you run / sign | Permissions after rebuild |
|--------------------|---------------------------|
| `swift run` or ad-hoc `codesign -s -` | **Reset** — new binary hash each time |
| `./scripts/build-app.sh` with **Apple Development** cert (Xcode) | **Usually keep** — same bundle ID + team |
| Fixed install path (e.g. `/Applications/Quick.app`) | Enable **once** for that copy |

`build-app.sh` automatically uses your **Apple Development** or **Developer ID** identity when available.

Install a stable copy you always launch:

```bash
QUICK_INSTALL=/Applications ./scripts/build-app.sh
# or: QUICK_INSTALL="$HOME/Applications" ./scripts/build-app.sh
```

Grant Accessibility to that `Quick.app`, then only rebuild/reinstall over the same path — don’t toggle permissions unless you switch signing identity or bundle ID.

## Customize links

Menu bar **Quick → Edit Links…** to edit each radial slot (label + URL). Empty slots stay on the ring but paste nothing. Data is stored in `~/Library/Application Support/Quick/slots.json`.

## Spec

See [SPEC.md](SPEC.md) for interaction and architecture notes.