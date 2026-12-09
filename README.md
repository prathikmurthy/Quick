# Quick

macOS menu bar app for pasting saved links and text. Hold your shortcut (default: Left Option), pick a wedge on the radial menu, and release to paste.

![Quick demo](docs/demo.gif)

Edit slots from the menu bar: **Quick → Edit Links…**

## Build and run

Requires Xcode or Swift toolchain on macOS.

```bash
cd Quick
./scripts/build-app.sh
open dist/Quick.app
```

On first launch, allow **Accessibility** (and **Input Monitoring** if macOS asks) in System Settings so Quick can paste into other apps.