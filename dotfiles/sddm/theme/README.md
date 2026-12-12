# SDDM Minimal

A local Qt 6 / QML theme for SDDM 0.21, with a clock/date, configurable wallpaper and avatar, a centered login form revealed by typing, bottom-right SDDM session selection, and confirmed power actions. Uses Qt Quick Controls Basic; no Plasma, web runtime, network assets, or bundled font dependency.

## Preview from the repository

Run from the repository root in your graphical session:

```bash
sddm-greeter-qt6 --test-mode --theme "$PWD/dotfiles/sddm/theme"
```

This option was verified using the installed `sddm-greeter-qt6 --help` on SDDM `0.21.0-7`. `--test` is invalid. The daemon `sddm` is not the preview program.

The preview has no daemon socket: it cannot authenticate or execute power actions, and power buttons are normally disabled. A socket connection warning is expected. If Enter is pressed in the password field with nonempty credentials, it may remain in “Signing in…” because no authentication result arrives. Close and reopen the preview rather than using a real password. The supported login and power APIs are used only through SDDM.

Close the preview with your compositor's normal close-window shortcut (on a default Hyprland setup, `SUPER+Q`). The preview does not change the active login path.

To explicitly preview with the Qt X11 backend (also available through XWayland):

```bash
sddm-greeter-qt6 --platform xcb --test-mode --theme "$PWD/dotfiles/sddm/theme"
```

The Caps Lock warning was tested with this backend and the real SDDM keyboard model, including on/off changes and restoring the original lock state. The default preview and an explicit Wayland preview also reported an enabled keyboard model on this installed build. No system configuration changes are needed.

## Customize locally

Create `dotfiles/sddm/theme/theme.conf.user` next to `theme.conf`:

```ini
[General]
background=assets/backgrounds/local/wallpaper.jpg
avatar=assets/avatars/local/profile.png
appearance=dark
defaultUser=
clockFormat=HH:mm
dateFormat=dddd, d MMMM yyyy
```

Copy your own images into those local directories, creating them if needed. Local image directories and `theme.conf.user` are ignored by Git. Paths are relative to the theme directory; no QML edits are needed. SDDM reads `theme.conf.user` as overrides of the shipped defaults.

Missing/empty image settings fall back to the bundled wallpaper/avatar; a failed image load can print a warning before falling back. If even the wallpaper fallback is unavailable, the neutral root surface remains. The default background is deliberately flat. In light mode the wallpaper is faded to keep the clock and date readable. Inter is used when installed, otherwise the system sans-serif font is used.

The optional `defaultUser` setting preselects a username. When empty, the theme uses SDDM's last user or the first user supplied by its model (currently `archer` on the observed machine). This selects an account only; it does not enable automatic login.

The appearance button changes only the current greeter instance. `appearance=dark` or `appearance=light` controls the initial mode; toggles are not persisted.

## Interaction

- The top-right buttons are ordered left to right: appearance, restart, power off.
- While the login card is shown, Caps Lock displays an inline amber warning below the password. It reads `keyboard.capsLock` from SDDM; it does not guess from typed letter case or modify the keyboard state. The warning clears when Caps Lock is off and remains separate from login errors. The X11 preview command above was used for live lock-state tests.
- Buttons do not show tooltips; accessible names and keyboard focus borders remain.
- Card reveal/dismissal uses a brief 180ms fade and 8px movement; Change resizes/repositions over 140ms, and popups use short fades. Typing, Enter, and focus respond immediately; dismissal clears the password before the fade finishes.
- Clock and date both use 16px text; the date was increased from 14px.
- The login card starts hidden. Typing reveals the card and transfers the first character to the password field without dropping it. Input is masked. Enter while idle can reveal an empty form for keyboard navigation.
- The selected username is shown above the password. Choose Change to edit it; switching users clears the password. Enter in the username field accepts the username without submitting a login.
- PAM information messages, including a reported account lock, remain visible after a failed login instead of being overwritten with a generic password error. The real five-attempt/15-minute SDDM-only policy is prepared separately in [the PAM directory](../pam/README.md) and needs approved installation; QML alone does not enforce it.
- There is no login button or submit arrow. Enter in the password field submits to SDDM. Empty input shows feedback; pending authentication disables the form, and failure clears the password and restores focus.
- Escape clears the password and returns to the hidden-card state. Escape first dismisses an open session popup or power confirmation.
- The keyboard layout indicator sits beside the bottom-right session selector. It reads SDDM's current keyboard group (EN/FA for the observed English/Persian layouts), updates when the model changes, and displays `—` when unavailable. It is a read-only status, not a layout switch; it does not infer the keyboard layout from the system locale or shell commands.
- The session selector is at the bottom right and opens upward. Selection comes from SDDM's model and is available while the card is hidden. Missing sessions prevent login.
- Tab/Shift+Tab navigate controls. Power confirmation initially focuses Cancel, traps Tab between its actions, supports Escape/outside click to cancel, and restores the previous focus. Actual actions require SDDM's corresponding capability.
- Install UWSM separately only if you intend to use its session. Its `.desktop` file alone does not make it selectable when `TryExec=uwsm` cannot be resolved.

## Deployment and recovery — proposed, not executed

The repository revision has been previewed on the target machine. Real authentication, actual power actions, and the system greeter backend still require an approved rollout. `/usr/share/sddm/themes/sddm-minimal` already exists on the observed machine; previewing this repository does not update that copy.

Before deployment, inspect and back up the existing installed theme and `/etc/sddm.conf.d/10-theme.conf` (currently selects `maya`). The intended selection is shown in `../config/20-theme.conf.example`. Have the exact copy/configuration/service commands reviewed and explicitly approved before running them. Never overwrite the existing configuration blindly or enable SDDM as part of a preview.

Keep a TTY login available: use `Ctrl+Alt+F3`, log in, and keep your current manual session-start method documented before enabling a display manager. If a later, approved SDDM switch fails, the proposed recovery command is:

```bash
sudo systemctl disable --now sddm.service
```

This stops the greeter and can terminate its graphical session. Run it from a TTY only after explicit approval. Restore the backed-up theme selection before another attempt. The observed baseline has SDDM disabled/inactive and no `display-manager.service`; returning to TTY/manual startup preserves that baseline without changing the boot target. No reboot is required for the repository preview.

See `../../../docs/progress.md` for the verification evidence and remaining limits.
