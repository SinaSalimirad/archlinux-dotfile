# Progress log

## SDDM — initial investigation

### Executed / reported by user

- Installed SDDM and Qt 6 packages listed in `system-baseline.md`.
- Confirmed the Qt 6 greeter binary exists.
- Listed available Hyprland sessions and installed SDDM themes.
- Checked `display-manager.service`; unit was not found.
- Tried `sddm-greeter-qt6 --test`; installed greeter rejected the `--test` option.

### Verified

- SDDM package version reported as `0.21.0-7`.
- Qt package versions reported as `6.12.1-1`.
- `/usr/bin/sddm-greeter-qt6` exists.
- The `--test` option is not accepted by the installed greeter.

### Proposed / not executed

- Inspect the installed greeter's help output to find its supported preview/test option.
- Review and fix the initial QML prototype.
- Install the theme into `/usr/share/sddm/themes/`.
- Configure SDDM to use the custom theme.
- Enable SDDM and switch the display manager only after explicit user approval and successful preview.

### Blocked

- Runtime verification of the QML theme is blocked until the correct greeter test invocation and any QML issues are resolved.
