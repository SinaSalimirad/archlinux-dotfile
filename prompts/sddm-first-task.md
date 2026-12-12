# Codex task: audit and stabilize SDDM Minimal

Work in this repository. Do not enable SDDM or change the active display manager.

## Context

Read `AGENTS.md`, `docs/system-baseline.md`, `docs/decisions.md`, `docs/progress.md`, and `dotfiles/sddm/README.md` first.

The target machine reports:
- Arch Linux
- SDDM 0.21.0-7
- Qt 6.12.1 packages
- `/usr/bin/sddm-greeter-qt6`
- Hyprland and Hyprland UWSM Wayland session desktop files
- `display-manager.service` currently does not exist
- `sddm-greeter-qt6 --test` is unsupported

## Goal

Audit and improve the initial QML theme in `dotfiles/sddm/theme` so it is a reliable, polished, minimal SDDM greeter.

## Design requirements

- Use Pixie only as a high-level visual reference; do not copy its code or assets.
- Keep a restrained shadcn/ui-like design: neutral colors, subtle borders, clean spacing, simple outline icons.
- Clock and date at the top-left.
- Three controls at the top-right: power off, restart, dark/light.
- Centered login card with replaceable avatar, username, password, login feedback, and session selection.
- Wallpaper path configurable without editing QML.
- Power actions require confirmation.
- No Arch logo, distribution branding, "powered by" label, AI references, excessive gradients, glassmorphism, glow, or decorative clutter.

## Required workflow

1. Inspect all current QML and assets before editing.
2. Inspect the actual installed command help:
   - `sddm-greeter-qt6 --help`
   - `sddm --help`
3. Verify SDDM 0.21.x QML context objects, login signatures, session model roles, power methods, and configuration semantics from installed documentation/source.
4. Identify every QML syntax, import, API, layout, and runtime issue in the current prototype.
5. Fix the theme using supported APIs only.
6. Provide the exact preview command that is confirmed to work on this machine.
7. Run the preview and resolve all errors before calling the theme ready.
8. Update documentation with commands actually executed and results actually observed.

## Safety boundary

Do not:
- run `sudo`;
- write to `/etc`;
- enable or disable system services;
- change the default systemd target;
- reboot;
- replace the user's current login manager.

Stop after a successful preview and report the exact next system-level steps for the user to approve.
