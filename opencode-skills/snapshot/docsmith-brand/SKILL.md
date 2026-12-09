---
name: docsmith-brand
description: "Brand, icon, launch-animation and window-chrome rules for the Docsmith desktop app (Markdown to Word, D:\\dev-secrets\\md-docx-studio). Use whenever designing or changing the app icon, title-bar lockup, splash/launch animation, exit confirmation, or any chrome that carries the product identity. Also use when generating icon sizes/ICO, or when a UI change must stay inside the Docsmith design language."
metadata:
  version: "1.0.0"
---

# Docsmith brand and chrome

Docsmith is a Windows desktop app that turns Markdown into styled Word documents.
Restrained neubrutalism: flat cream, ink borders, one saturated accent, hard shadow,
uppercase micro-labels. No gradients, no blur, no translucency in the app UI.

## Tokens (keep in step with src/shared/tokens.ts)

| Name | Value |
|---|---|
| canvas | `#F2EFE6` |
| surface | `#FFFFFF` |
| surface sunken | `#E8E4D8` |
| ink | `#111111` |
| ink muted | `#5B5852` |
| accent | `#2B47FF` |
| accent wash | `#FFD84D` |
| danger | `#C4271C` |
| border | `2px solid #111111` |
| raised shadow | `3px 3px 0 #111111` |
| sheet shadow | `5px 5px 0 #111111` |
| type UI | Segoe UI Variable Text → Segoe UI → system |
| type mono | Cascadia Mono → Consolas |
| display tracking | `.16em`–`.2em`, weight 800, uppercase |

## The mark

One page, a brand band, three text rules, and a blue conversion arrow leaving the right
edge. Readability at 16 px is the acceptance test: page silhouette + blue arrow must
survive; the yellow band and rules are texture, not meaning.

- Canonical vector: `src/renderer/brand/mark.svg` (transparent background).
- Icon composition: `build/icon.svg` (cream square + mark inset ~4 %).
- Geometry: page `500×744` at `(200,140)`; band `388×76` at `(256,196)`; rules `48` high;
  arrow tail at the page edge `x=690`, tip `x=908`, ink stroke `34`; page stroke `56`.
- Never copy the Microsoft Word icon, a red-PDF/blue-DOCX pair, or a generic "file with
  arrows" stock mark. Never round the page corners.

## Regenerating icons

```bash
npm run build          # not required
npx electron scripts/make-icons.cjs
```

Writes `build/icon.ico` (16/24/32/48/64/128/256 PNG entries), `build/icon.png` (512),
`build/icon-1024.png`. `electron-builder.yml` sets `win.icon: build/icon.ico`; the window
uses `build/icon.png` in development. Verify by extracting the icon from the packaged
exe, not by trusting the file list.

## Title-bar lockup

Mark 22 px + `DOCSMITH` at 12 px/800/`.16em` + `Markdown → Word` at 9 px/700/`.12em`
muted. The mark and wordmark sit in one flex group with an 8 px gap; the subtitle is
separate, not part of the lockup.

## Launch animation

A second, transparent, frameless window (`src/renderer/splash.html`) — not a delay in the
main window. The app window is created first so it owns the session; the splash is created
after it and closes when the main window has loaded.

- **Trigger on `did-finish-load`, never only `ready-to-show`.** Hidden windows can be
  suppressed from painting on some Windows sessions, so `ready-to-show` silently never
  fires and the card never appears. Loading is the reliable signal; keep a safety timer
  and a watchdog so no code path can trap the user.
- Measure the minimum hold from the moment the card is *visible*, not from process start,
  or a slow boot reduces a 1.1 s hold to a flash.
- `alwaysOnTop: true`, `skipTaskbar: true`, no `x`/`y` (Electron centres it on the primary
  display). It is focusable; set `focusable: false` only if it must never take focus.

- Window: 460×300, `transparent: true`, `backgroundColor: '#00000000'`, no shadow on the
  window, `alwaysOnTop`, `skipTaskbar`, `show: false` until ready. Card inset 10 px with
  `2px` ink border and `6px 6px 0` ink shadow. Corners stay square.
- Choreography: card 220 ms rise, mark 420 ms (80 ms delay), word 520 ms with tracking
  `0.46em → 0.2em` (220 ms delay), sub 380 ms (460 ms), rule 1100 ms width sweep (120 ms).
  Exit: `splash--leaving` 160 ms fade/scale, then destroy.
- Minimum hold 1100 ms (`SPLASH_HOLD_MS`), override with `DOCSMITH_SPLASH_MS`;
  `DOCSMITH_NO_SPLASH=1` disables it for tests and scripted runs.
- `prefers-reduced-motion: reduce` removes all movement and shows the settled card.
- Never block the app on the splash: a 6 s watchdog reveals the main window regardless.

## Exit confirmation

Closing goes through `installExitGuard` (main) → `app:close-requested` → `ExitConfirm`
(renderer) → `app:close-confirmed|cancelled`. Cancel is focused by default; `Esc`
cancels; a 15 s watchdog closes anyway so the user is never trapped. Tests bypass with
`DOCSMITH_NO_EXIT_CONFIRM=1`.

## Window chrome

The maximize control swaps to a restore glyph (two offset squares) when maximized and
follows OS-driven changes (`maximize`/`unmaximize`/full-screen). Never derive that state
from a local click alone.

## Verification

- Splash transparency: sample the PNG alpha — corners must be `0`, card `255`.
- Icon: view `build/icon-1024.png` and `shots/maximize...`/title-bar screenshots at 100 %.
- Maximize: click and assert the accessible name flips between "Maximize window" and
  "Restore window".
- Launch: `DOCSMITH_E2E=1` prints `[docsmith] splash-created` / `splash-closed`.
