# System baseline

This file records facts reported from the target machine. Re-check them before relying on them because package versions and configuration can change.

## Confirmed

- Distribution: Arch Linux.
- Desktop/session: Hyprland.
- Available Wayland sessions:
  - `/usr/share/wayland-sessions/hyprland.desktop`
  - `/usr/share/wayland-sessions/hyprland-uwsm.desktop`
- SDDM package reported: `sddm 0.21.0-7`.
- Qt packages reported:
  - `qt6-declarative 6.12.1-1`
  - `qt6-svg 6.12.1-1`
  - `qt6-wayland 6.12.1-1`
- Greeter binary exists: `/usr/bin/sddm-greeter-qt6`.
- Existing SDDM theme directories reported: `aurora`, `elarun`, `maldives`, `maya`, `pixie`.

## Observed service state

The command `systemctl status display-manager.service --no-pager` returned:

```text
Unit display-manager.service could not be found.
```

At the time of inspection, SDDM had not been registered as the active display manager.

## Observed manual invocation

Launching the SDDM daemon directly from a regular user shell produced:

```text
Failed to open VT master: Permission denied
Failed to create xauth file
```

This was not a valid service test. Do not launch the daemon directly as an ordinary user; systemd should manage it.

## Greeter test-mode note (historical; resolved by the audit below)

The command using `sddm-greeter-qt6 --test` returned:

```text
Unknown option 'test'.
```

The correct test option has not yet been verified on this installed build. Inspect:

```bash
sddm-greeter-qt6 --help
sddm --help
```

Do not assume `--test-mode` without confirming it in the installed binary's help output.

## Initially unconfirmed (see direct observations below)

- Whether `xorg-server` is installed.
- Whether SDDM is enabled.
- Whether `/etc/sddm.conf` or `/etc/sddm.conf.d/` contains existing configuration.
- Whether the QML prototype passes the installed greeter runtime.
- Which exact session names and model roles are exposed by the greeter.

## Direct observations — 2026-12-12 audit

- `pacman -Q sddm qt6-base qt6-declarative qt6-svg`: SDDM `0.21.0-7`; all three Qt packages `6.12.1-1`.
- `sddm-greeter-qt6 --help`: supports `--test-mode`, `--socket`, and `--theme`. The greeter's `--version` output contains no version number; package metadata supplies the version.
- `sddm --help`: lists `--test-mode` and `--example-config`; exits 1. No daemon was launched.
- `hyprctl monitors -j`: eDP-1, 1920×1080, scale 1, approximately 60 Hz.
- Current shell session reports Hyprland/Wayland. `xrandr --current` could not open `:0` inside the sandbox.
- `fc-match Inter`: Inter Regular is installed.
- `/usr/lib/qt6/bin/qmllint`, `qmltestrunner`, and `qml` exist.
- Both Hyprland `.desktop` files exist. The UWSM file specifies `TryExec=uwsm`; `command -v uwsm` finds no executable. Actual SDDM session model count is 1, named `Hyprland`.
- `/usr/share/sddm/themes/sddm-minimal` already exists. This audit edits the repository copy only.
- Desktop access is required outside the command sandbox for graphical previews and Hyprland queries.

### Service/configuration recheck

- `systemctl is-enabled sddm.service`: `disabled`.
- `systemctl is-active sddm.service`: `inactive`.
- `systemctl status display-manager.service --no-pager`: unit not found.
- `/etc/sddm.conf` does not exist. `/etc/sddm.conf.d/10-theme.conf` exists and selects `Current=maya`, `DisplayServer=x11`, and `Numlock=on`; remembers the last user/session.
- `pacman -Q xorg-server qt6-wayland uwsm`: `xorg-server 21.1.26-1`, `qt6-wayland 6.12.1-1`; `uwsm` package not found.

### User-model recheck for the requested flow

- The actual greeter's user model supplies username `archer`; the theme selected it using the model in the 2026-12-12 interaction preview.
- `pacman -Q sddm qt6-declarative` still reports `0.21.0-7` / `6.12.1-1`; `--test-mode` is still present in greeter help.

### Motion preview recheck

- On 2026-12-12, package inspection still reports SDDM `0.21.0-7` and Qt Declarative `6.12.1-1`; installed greeter help still supports `--test-mode`.
- The motion interaction preview ran on the eDP-1 target at 1920×1080, using the existing Qt Quick animation types with no added packages.

### Caps Lock/X11 keyboard check

- `sddm-greeter-qt6 --platform xcb --test-mode` ran successfully at 1920×1080. Its real keyboard model reported `enabled=true` and initial `capsLock=false`.
- Controlled test changes to SDDM's Caps Lock property produced warning visibility updates; the test confirmed restoration to the original off state. Production QML only reads lock state.
- The installed `/usr/lib/qt6/qml/SddmComponents/PasswordBox.qml` uses `keyboard.capsLock`.

- Additional read-only previews with default Qt platform selection and explicit `--platform wayland` both reported `keyboard.enabled=true` and `capsLock=false` on this installed build.

### Layout/PAM inspection — 2026-12-12

- `pam 1.7.3-1`, `pambase 20260616-1`; `/usr/bin/faillock` and `pam_faillock.so` exist; `pam_start_confdir` is available in installed headers/library.
- `/etc/pam.d/sddm` includes `system-login` for auth/account/password/session. `system-login` auth includes shell/nologin checks plus `system-auth`. `system-auth` already uses `pam_faillock` preauth/authfail/authsucc with the global policy. `/etc/security/faillock.conf` has no active overrides for threshold/window/unlock; its comments document defaults 3/900/600.
- `sudo` auth includes `system-auth`; changing the global faillock policy would affect more than SDDM. `/usr/lib/tmpfiles.d/pam.conf` creates `/run/faillock`.
- SDDM's real layout list exposes group 0 `English (US)` and group 1 `Persian (Windows)`, both with empty shortName strings; initial group 0. Hyprland devices report `us,ir`, variant `,winkeys`, and `grp:win_space_toggle`, with English active. These are separate sources; the theme reads SDDM only.
- No installed files were changed by the isolated PAM fixtures or greeter tests.

- Native greeter model group changes 0→1→0 produced indicator EN→FA→EN; original keyboard group was restored. Proposed `/etc/security/faillock-sddm.conf`, `/etc/pam.d/sddm-auth-local`, `/etc/pam.d/sddm.before-local-lockout`, and `/var/lib/sddm-faillock` were absent at the final pre-install inspection.

### Approved installation access check

- `sudo -n install -d -o root -g root -m 0755 /var/lib/sddm-faillock` failed with `sudo: a password is required` on 2026-12-12. Its exit code was 1.
- Subsequent read-only inspection found the proposed policy/include/backup/tally paths still absent and the original SDDM PAM include unchanged.

### Post-user-installation observation — 2026-12-12

- `/etc/security/faillock-sddm.conf` and `/etc/pam.d/sddm-auth-local` exist and byte-match repository sources. `/etc/pam.d/sddm` now includes `sddm-auth-local` for auth; its backup matches the original routing. All four PAM files are root:root 0644. `/var/lib/sddm-faillock` exists, root:root 0755.
- SDDM remains disabled/inactive, with no display-manager.service. The current theme selection remains `maya` in `10-theme.conf`. `20-theme.conf` and `sddm-minimal.before-custom` are absent.
- Installed sddm-minimal still contains the original prototype; only IconButton.qml is installed under its components directory. The current repository components include PowerDialog, ThemeButton, and KeyboardLayoutIndicator as well.

### Installed theme / activation precheck

- Every source theme file SHA-256 matches its installed counterpart under `/usr/share/sddm/themes/sddm-minimal`; previous installed theme backup exists. User confirmed the installed-path preview.
- Default boot target observed as `graphical.target`. SDDM is disabled/inactive, with no display-manager.service alias. The installed unit provides `Alias=display-manager.service` and `Conflicts=getty@tty1.service`.
- Theme override `20-theme.conf` remains absent; existing `10-theme.conf` still selects `maya`.
