# OmSettings: a system settings app for Omarchy

A graphical settings app for Omarchy that puts every common setting in one
window, searchable, keyboard-driven and following the current theme.

## Status

- **2026-12-06:** Project created; plan written.
- **2026-12-06:** Scaffolded from the Omarchy app templates (C++ and Qt Quick).
  The window lists every section below. Two work end to end through `omarchy`
  commands: Appearance (theme list and apply) and Windows and workspaces
  (default layout). The rest show what they will hold and their phase. The
  status line shows each change's command. `bin/test` passes (backend against
  a fake `omarchy`, theme, translator, catalogs, and the window driven by
  keys). Checked by eye in a dark and a light theme, Danish and Arabic.
  Not yet a git repository with a remote; not installed to the launcher.
- **In progress:** nothing.
- **Next:** the rest of phase 1: wallpaper, fonts, icons and text size in
  Appearance; the scrolling column width in Windows; then Displays, Input,
  Power, Default apps and About.

## Decisions

1. **Language: C++ with Qt Quick** (decided 2026-12-06), the way Omarchy's own
   apps are built (Folio, Omaview and others), with the shared theme and
   translator from the Omarchy app templates. It keeps the upstream option
   open.

## Open decisions

1. **Personal or shared?** For personal use only, or offered to the Omarchy
   project (packaging in `omacom/omarchy-pkgs`)? The scaffold follows
   Omarchy's conventions either way.

## Principles

- **A front end to the `omarchy` command line.** Omarchy has about 800
  commands (`omarchy commands --all`), many with `--json` output. Every change
  goes through a command where one exists, and current state is read from
  `--json` output where available. That keeps the app compatible with Omarchy
  updates and with changes made by hand.
- **Never edit `/usr/share/omarchy/`.** Where no command exists, edit only the
  user's own files in `~/.config/` (for example `~/.config/hypr/looknfeel.lua`),
  and back the file up first.
- **Reflect outside changes live.** Watch the config files and command state,
  so a change made in a terminal or from the bar shows up straight away.
- **Reuse the shell's panels.** The Omarchy shell already has panels for audio,
  Bluetooth, network, monitors, power, camera, fingerprint, Tailscale and more
  (`/usr/share/omarchy/shell/plugins/panels/`). Open those rather than
  rebuilding them.
- **Follow the theme and language live**, like Omarchy's own apps.
- **Keyboard first**, like the rest of Omarchy.
- **Confirm before anything destructive** (resets, snapshot restores, removals).

## Sections

| Section | Contents |
|---|---|
| **Appearance** | Theme gallery with live previews, wallpaper picker, fonts, icon sets, text size, rounded or square corners, gaps, transparency, animations, night light |
| **Displays** | Drag-to-arrange monitors, resolution, refresh rate, scaling, rotation, internal display on or off, mirroring |
| **Windows and workspaces** | Default layout (tiling, scrolling, floating), scrolling column width, focus behaviour, simple per-app window rules |
| **Keyboard shortcuts** | Searchable list of every shortcut, rebinding with a warning when two clash, reset to default |
| **Input** | Keyboard layouts and switching, repeat rate, touchpad gestures, natural scrolling, mouse sensitivity, keyboard top row (media or F keys), input methods for other languages |
| **Bar, dock and notifications** | Bar position, arranging widgets by drag and drop, installing plugins, dock contents, do-not-disturb |
| **Network, Bluetooth, sound** | Open the shell's existing panels; per-app volume and default devices |
| **Power and battery** | Power profile per power source, idle and lock timing, hibernation, lid behaviour, battery health |
| **Apps** | Default apps and file types, installing and removing curated apps, web apps, terminal apps |
| **Language and region** | Display language, date and number formats |
| **Privacy and security** | Fingerprint, camera, screen-sharing permissions, disk encryption status, later firewall status |
| **Updates and snapshots** | Run an update, release channel, version, list and restore system snapshots |
| **AI** | Agent accounts, local models, dictation |
| **Automation** | List, enable and edit hooks (such as theme-change scripts) |
| **About and troubleshooting** | Hardware details, debug report (`omarchy-debug --no-sudo --print`), reset any section to defaults, always with a confirmation |

Useful command groups to start from: `omarchy theme`, `font`, `icons`,
`display`, `hyprland`, `device`, `bar`, `dock`, `notification`, `audio`,
`bluetooth`, `network`, `battery`, `brightness`, `hibernation`, `default`,
`install`, `remove`, `webapp`, `language`, `region`, `update`, `snapshot`,
`agent`, `dictation`, `hook`, `refresh`, `toggle`. `omarchy <group> --help`
lists each group's commands.

## Extras that set it apart

- **Search across every setting**, built from the commands' descriptions
  (`omarchy commands --json`), so typing "column width" or "night light"
  jumps straight there.
- **"Show command" on each setting**, so users learn the terminal equivalent.
- **Undo and backups:** a timestamped backup before every config edit, and an
  undo for the last change.
- **"What have I customized?":** a page comparing the user's config with
  Omarchy's defaults, with a revert button for each difference.

## Settings without a command

Some settings have no `omarchy` command yet, for example the scrolling layout's
column width (`scrolling.column_width` in `~/.config/hypr/looknfeel.lua`) and
per-app window rules. For these the app writes to the user's own config files,
then runs `hyprctl reload` and checks `hyprctl configerrors`. Each of these is
a candidate for a small command proposed upstream to Omarchy.

## Build order

1. **First version:** Appearance, Displays, Windows and workspaces, Input,
   Power, Default apps, About.
2. **Next:** Bar and dock, the existing shell panels, Updates and snapshots.
3. **Then:** keyboard shortcut editor, apps store, automation, search across
   settings, "What have I customized?".
