# OmSettings

The settings app for [Omarchy](https://omarchy.org): every common setting in
one window, keyboard-driven, following the current theme and language.

Every change goes through Omarchy's own `omarchy` command line, so the app stays
in step with Omarchy updates and with changes made from a terminal or the bar,
and the status line shows the command each change ran.

**Status:** early scaffold. Appearance (theme) and Windows and workspaces
(default layout) work; the other sections show what is planned for them. See
[PLAN.md](PLAN.md).

## Shortcuts

| Key | Action |
|---|---|
| ↑ ↓ | Move through the sections, or the choices on a page |
| Enter, Space | Open the section, or apply the choice |
| Tab | Switch between the sections and the page |
| Esc | Back to the sections |
| F5 | Read the settings again |
| ? | Show or hide the shortcuts |
| Q | Quit |

## Build and test

```bash
bin/build    # cmake into build/
bin/test     # builds, then runs the tests offscreen
```

Try it in the app launcher before it is packaged:

```bash
cmake --install build --prefix ~/.local
```

## Layout

- `src/omarchycli.{h,cpp}`: runs `omarchy` commands without blocking the window.
- `src/backend.{h,cpp}`: the settings the window shows; follows Omarchy's state
  files in `~/.local/state/omarchy` so outside changes appear at once.
- `src/Main.qml`: the window, its sections and keys.
- `src/AppearancePage.qml`, `src/WindowsPage.qml`: the working sections.
- `src/PlannedPage.qml`: what a section not built yet will hold.
- `src/theme.*`, `src/translator.*`: the Omarchy palette and language, shared
  with Omarchy's own apps.
- `src/i18n/`: `en.json` lists every string; `da.json` is Danish.
- `tests/omsettings_tests.cpp`: the backend against a fake `omarchy`, the
  theme, the translator, the catalogs, and the real window driven by keys.
