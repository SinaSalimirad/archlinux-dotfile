# SDDM

The custom Qt 6 theme lives in `theme/`. Its source has been audited and previewed with the installed SDDM 0.21 greeter at 1920×1080; real authentication and system power actions still require an approved system rollout.

From the repository root:

```bash
sddm-greeter-qt6 --test-mode --theme "$PWD/dotfiles/sddm/theme"
```

The installed greeter help confirms `--test-mode`; `--test` is invalid. This runs only the greeter preview, not the daemon or a service switch.

See [theme customization, test limitations, and TTY recovery](theme/README.md). `config/20-theme.conf.example` is an example, not installed configuration. Existing `/etc` settings and the installed theme must be reviewed and backed up before explicitly approved system changes.

## Copy and preview the theme (completed on the observed machine)

The SDDM-only PAM policy and current theme have been verified as installed, and the user accepted the installed-path preview. SDDM remains disabled/inactive. The following copy commands document the completed step; do not rerun them over the existing backup. From the repository root, run these reviewed commands in your own terminal. The backup path was checked absent; stop if any command fails, and do not rerun over an existing backup blindly.

```bash
sudo cp -a /usr/share/sddm/themes/sddm-minimal /usr/share/sddm/themes/sddm-minimal.before-custom
sudo cp -a dotfiles/sddm/theme/. /usr/share/sddm/themes/sddm-minimal/
sudo chown -R root:root /usr/share/sddm/themes/sddm-minimal
sudo chmod -R u=rwX,go=rX /usr/share/sddm/themes/sddm-minimal
sddm-greeter-qt6 --platform xcb --test-mode --theme /usr/share/sddm/themes/sddm-minimal
```

Check first-character retention, Enter-only submission, Change, EN/FA status, Caps Lock, and appearance. Use synthetic input: disconnected preview cannot authenticate. Close with the compositor's usual window-close shortcut. Theme selection and service activation come after this installed-path preview.

TTY recovery remains available with Ctrl+Alt+F3; do not enable/restart the display manager during this copy/preview step. The previous installed theme is retained in `sddm-minimal.before-custom`, and the current `maya` selection is left intact.

## Select the theme and enable for the next boot — proposed

The observed default target is already `graphical.target`, and there is no other display-manager alias. From the repository root, the reviewed next commands are:

```bash
sudo install -o root -g root -m 0644 dotfiles/sddm/config/20-theme.conf.example /etc/sddm.conf.d/20-theme.conf
sudo systemctl enable sddm.service
```

This preserves the original `10-theme.conf` and other settings. Enablement creates the display-manager alias without starting/stopping the current graphical session. Do not add `--now` or restart the display manager from this session. No boot-target change is needed. First real authentication must be verified when SDDM is next started by the system.

If a later startup fails, use Ctrl+Alt+F3, log in, and execute this reviewed recovery command to stop/disable SDDM before returning to the existing manual startup path:

```bash
sudo systemctl disable --now sddm.service
```

That recovery stops the greeter and can terminate its graphical session; run from the TTY. To separately return theme selection to `maya`, move `/etc/sddm.conf.d/20-theme.conf` to `/etc/sddm.conf.d/20-theme.conf.disabled`. All service/recovery/configuration changes require explicit approval before agent execution; the commands here are for deliberate user execution.
