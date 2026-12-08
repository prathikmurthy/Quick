# Link Radial — Product & Technical Specification (v1)

**Working title:** Link Radial  
**Platform:** macOS 14+ (Sonoma and later)  
**Goal:** Hold **Left Option**, aim at one of three link icons on a glassy radial ring, release to paste that URL into the focused text field—then restore the previous clipboard.

---

## 1. Summary

| Area | Decision |
|------|----------|
| Activation | Hold **Left Option** (`keyCode` 58 / `kVK_Option`) |
| Items | **3** URL snippets, **icons on a ring with gaps** (not solid pie wedges) |
| Cancel | Release over **center dead zone** → no paste; no selection change |
| Insert | **Paste** (write pasteboard → synthetic ⌘V) |
| Clipboard | **Always restore** previous pasteboard contents after insert |
| Data | **Hardcoded** snippets, **one global** profile |
| Visual | **Soft glass** + **neon accent** highlights |
| Shell | **Menu bar agent** only (no settings window in v1) |
| Distribution | **Local dev build** (not App Store); notarized DMG optional later |

Unresolved defaults (chosen for simplicity) are marked **(default)** in sections below.

---

## 2. User stories

1. **Paste a link:** With focus in a text field, hold Left Option → ring appears → move cursor toward an icon → release Option → URL appears in the field; clipboard afterward matches what it was before the gesture.
2. **Cancel:** Hold Option, keep cursor in the center, release → ring dismisses, no paste, clipboard unchanged.
3. **Permissions:** On first launch, user grants **Accessibility** (and **Input Monitoring** if macOS prompts for the event tap)—app explains why in a single alert + menu bar status.

---

## 3. Interaction model

### 3.1 Gesture

```
[Idle]
  │ Left Option keyDown (left only; ignore right Option)
  ▼
[Armed] — capture anchor point P₀ (cursor at keyDown), show overlay
  │ mouse move → update hovered slot (0..2 or none)
  │ Left Option keyUp
  ▼
[Commit or Cancel]
  • If hovered slot ∈ {0,1,2} → paste snippet URL → restore clipboard → dismiss
  • Else (dead zone / no slot) → dismiss only
  ▼
[Idle]
```

### 3.2 Input details (default)

| Topic | Behavior |
|-------|----------|
| Right Option | Ignored for activation |
| Other keys while holding | **(default)** Do not intercept; user may still type if focus remains (ring stays until Option up) |
| Esc | **(default)** Dismiss overlay without paste (v1 nice-to-have; not required for MVP if dead zone is enough) |
| Mouse buttons | No effect on selection |
| Scroll / click outside | **(default)** Clicks pass through transparent overlay except on icon hit regions; no click-to-select (selection is aim + Option release only) |
| Focus | **(default)** Paste to **current first responder** at **Option keyUp**; if none, cancel silently |

### 3.3 Geometry

- **Anchor:** Ring center at **P₀** (cursor position at Left Option keyDown), fixed until dismiss. **(default)**
- **Display:** Overlay window on the **screen containing P₀**. **(default)**
- **Layout:** Three icons equally spaced at **120°** on a circle (e.g. top, lower-right, lower-left). Gaps between icons (no contiguous pie fill).
- **Ring diameter:** **280 pt** outer visual; icon centers at **~100 pt** radius from center **(default)**.
- **Dead zone:** Inner circle **radius ≤ 40 pt** → no slot highlighted; release = cancel **(default)**.
- **Selection:** Pointer angle from center (and **outside dead zone**) maps to nearest of 3 sectors (120° wide each, centered on each icon). **(default)** Apply **8° hysteresis** at sector boundaries to reduce flicker **(default)**.
- **No minimum “joystick throw”** beyond dead zone: any angle outside dead zone selects a slot **(default)**.

### 3.4 Paste pipeline

1. On commit, read `NSPasteboard.general` → save **all** representative types needed for restore (at minimum: string content + changeCount; ideally archive pasteboard for faithful restore).
2. Set pasteboard to plain string (UTF-8 URL).
3. Post **⌘V** via `CGEvent` to the process that had focus, or system-wide if needed.
4. After **~50–150 ms** **(default)**, restore saved pasteboard.
5. Do not add newline/tab suffix.

**Fallback (v1.1, not MVP):** If paste fails detection (optional), type characters via `CGEvent` keyboard events.

---

## 4. Snippet data (hardcoded v1)

Edit `Snippets.swift` (or equivalent) before build:

| Slot | Label (UI only) | SF Symbol | URL (placeholder) |
|------|-----------------|-----------|-------------------|
| 0 | LinkedIn | `link.circle.fill` | `https://www.linkedin.com/in/prathikmurthy/` |
| 1 | Portfolio | `globe` | `https://www.prathikm.dev/` |
| 2 | GitHub | `chevron.left.forwardslash.chevron.right` | `https://github.com/prathikmurthy` |

**Slot order on ring (default):** 0 at **12 o’clock**, 1 at **4 o’clock**, 2 at **8 o’clock** (icons stay upright; ring does not rotate with angle).

---

## 5. Visual & motion design

### 5.1 Direction

**Soft glass + neon accent:** frosted translucent panel, subtle border glow, selected icon gets neon ring/glow (e.g. cyan `#5CE1E6` or magenta `#E879F9`—pick one primary accent in implementation). Unselected icons: white at ~70% opacity.

### 5.2 Structure

- Full-screen **clear** `NSPanel` (non-activating), only a small region at P₀ draws content **(default)** OR fixed-size panel centered on P₀ **~320×320** **(default: fixed panel for performance)**.
- Background: `NSVisualEffectView` / SwiftUI `.ultraThinMaterial` with **~40%** additional dimming vignette optional **(default: light dim 15% on full-screen passthrough layer)**.

### 5.3 Components

- **Center hub:** faint glass dot; indicates dead zone (no text).
- **Orbit:** thin glass arc segments between icons (gaps emphasized), 1 pt stroke, low opacity.
- **Icons:** 44×44 pt touch targets **(default)**; SF Symbols, hierarchical rendering.
- **Selection:** neon outer ring + scale **1.0 → 1.12** on selected icon; smooth crossfade between slots **~80 ms**.

### 5.4 Animation

| Phase | Motion **(default)** |
|-------|----------------------|
| Appear (Option down) | Scale ring 0.85→1.0, opacity 0→1, **spring** (response 0.35, damping 0.82); icons stagger 20 ms |
| Hover change | Highlight spring; optional `NSHapticFeedbackManager` generic alignment haptic on slot change |
| Dismiss (success) | Selected icon brief pulse; ring scale 1.0→0.9, opacity→0, **120 ms** |
| Dismiss (cancel) | Fade only, **100 ms** |

### 5.5 Theme

**(default)** Overlay palette is **dark-glass** (readable on light and dark pages); does not need to mirror macOS menu bar theme in v1.

---

## 6. Application shell

| Item | v1 choice |
|------|-----------|
| UI | **Menu bar extra** only: icon shows armed/idle; menu: “About”, “Quit”, link to open System Settings → Privacy if permissions missing |
| Settings window | **None** (snippets in source) |
| Login item | **Off** by default; user adds manually if desired **(default)** |
| First run | Single `NSAlert`: explain Accessibility → open System Settings |
| Process | `LSUIElement` (no Dock icon) **(default)** |

---

## 7. Technical architecture

### 7.1 Stack

- **Swift 5.9+**, **SwiftUI** for radial UI embedded in `NSHostingView`.
- **AppKit** `NSPanel` for overlay.
- **Quartz Event Services** `CGEvent.tapCreate` for Left Option keyDown/keyUp (flagsChanged or key events as appropriate for Option).
- **Accessibility:** Required for synthetic ⌘V and/or focus checks; document in README.

### 7.2 Modules

```
LinkRadialApp/
  App.swift              — Menu bar, lifecycle
  EventMonitor.swift     — CGEvent tap, Left Option state machine
  OverlayController.swift— NSPanel show/hide, positioning
  RadialMenuView.swift   — SwiftUI ring + hit testing mirror
  PasteService.swift     — Pasteboard save/restore, ⌘V
  Snippets.swift         — Hardcoded URL + icon metadata
  Geometry.swift         — Angle → slot, dead zone, hysteresis
```

### 7.3 Event tap rules

- Enable tap on **flagsChanged** to detect Left Option press/release with `CGEventSourceFlagsState` masking `.maskAlternate` and **device-independent left/right distinction** (verify left Option: `kCGEventFlagMaskAlternate` + keyCode 58 on flagsChanged from left key).
- **Note:** Option-only detection is notoriously finicky on macOS; implementation must test **physical left Option** and document if "left" is implemented via keycode on keyDown/keyUp for keyCode 58.
- Re-enable tap if disabled by timeout (standard pattern).

### 7.4 Security & privacy

- No network, no analytics, no snippet logging **(default)**.
- Snippets are public URLs only; no keychain in v1.

### 7.5 Entitlements

- **Sandbox:** Off **(default)** for event tap + accessibility workflow.
- Hardened Runtime + Developer ID signing for distribution outside App Store.

---

## 8. Acceptance criteria (MVP)

1. Hold **Left Option** in Chrome/Safari text input → ring appears centered on cursor at press.
2. Hover each of three icons → visible neon selection follows; center shows no selection.
3. Release over icon → correct hardcoded URL pasted; previous clipboard content restored within 200 ms.
4. Release in center → no paste; clipboard unchanged.
5. Right Option alone does not open ring.
6. Overlay appears on correct monitor in multi-monitor setup.
7. App runs as menu bar agent; quits cleanly from menu.

---

## 9. Out of scope (v1)

- Settings UI, rebindable trigger, editable snippets without recompile
- Profiles per app/browser
- More than 3 items, search, history
- App Store release
- Rich text / multi-line snippets
- Esc cancel (unless trivial)

---

## 10. Backlog after MVP

| Priority | Item |
|----------|------|
| P1 | Settings window: edit URLs, pick accent color |
| P1 | Rebind trigger key |
| P2 | Esc to cancel, paste fallback (type character stream) |
| P2 | Per-app profiles |
| P3 | Notarized DMG installer |
| P3 | App Store SKU (revisit sandbox strategy) |

---

## 11. Open inputs from owner

URLs are set in `LinkRadial/Sources/LinkRadial/Snippets.swift`.

Optional (can default):

- **Neon accent:** cyan vs magenta vs user-defined later **(default: cyan `#5CE1E6`)**
- **App name / menu bar icon:** **(default: SF Symbol `point.3.connected.trianglepath.dotted` in menu bar)**

---

## 12. Test plan (manual)

1. Plain `<input>` on web form (Greenhouse, Lever, Ashby).
2. `contenteditable` / Notion-like field.
3. Safari vs Chrome.
4. Secondary monitor.
5. Copy image to clipboard → paste snippet → verify image still on clipboard after restore.
6. Rapid Option tap (no accidental paste).
7. Left Option while typing (should not break normal Option+key combos if Option released before other keys—document limitation).

---

## 13. Known risks

| Risk | Mitigation |
|------|------------|
| Left vs right Option | KeyCode 58 filter on key events; test on Apple and third-party keyboards |
| Global Option conflicts | Rare for hold-only; document quit shortcut if user needs Option-heavy workflows |
| Paste blocked in some fields | v1.1 typing fallback; user report list |
| Event tap disabled by macOS | Self-healing re-enable; menu bar warning |
| Clipboard restore fidelity | Use `NSPasteboard` changeCount + `declareTypes` / archive pasteboard pattern |

---

*Spec version: 1.0 — aligned with product answers: Left Option, 3 icon ring, center cancel, URL paste + clipboard restore, hardcoded global snippets, soft glass neon.*