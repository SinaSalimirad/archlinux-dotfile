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

## Greeter test-mode note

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

## Not yet confirmed

- Whether `xorg-server` is installed.
- Whether SDDM is enabled.
- Whether `/etc/sddm.conf` or `/etc/sddm.conf.d/` contains existing configuration.
- Whether the QML prototype passes the installed greeter runtime.
- Which exact session names and model roles are exposed by the greeter.
