# Progress log

## SDDM — initial investigation (historical; superseded by the audit below)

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

## SDDM audit — 2026-12-12

### Executed

- Inspected every theme file, local Qt tools, installed greeter help, and package versions.
- Ran `sddm --help` (exit 1, help printed); `sddm --version` prints usage rather than a version.
- Ran `sddm-greeter-qt6 --help` and `sddm-greeter-qt6 --help-all` with desktop access after sandbox launch failed (exit 134).
- Ran `sddm-greeter-qt6 --test-mode --theme /home/archer/Projects/archlinux-dotfile/dotfiles/sddm/theme`.
- Ran temporary instrumented copies under `/tmp/sddm-audit-before` and `/tmp/sddm-audit-after`; captured the theme itself at 1920×1080 without capturing other desktop content.
- Refactored keyboard-accessible buttons and a modal power confirmation into focused components. Added authentication state, invalid-session checks, image fallbacks, and explicit local-font fallback.
- Removed decorative gradients/glow from the bundled wallpaper.
- No packages, system configuration, service state, or Git history changed by this audit.

### Verified

- Installed greeter supports `--test-mode`, not `--test`.
- Initial and revised themes render on the target eDP-1 display at 1920×1080.
- Installed context/model symbols match the SDDM 0.21 API: `sddm`, `userModel`, `sessionModel`, `lastUser`, `lastIndex`, `name`, `login(user, password, sessionIndex)`, `canPowerOff`, `canReboot`, `powerOff()`, `reboot()`, and login feedback signals. Checked upstream v0.21.0 declarations and runtime model data.
- Actual session model currently exposes one entry: `Hyprland`. UWSM's desktop file exists, but `uwsm` is unavailable; SDDM filters that entry using `TryExec`.
- `qmllint` found no syntax errors. Remaining unqualified-access notices concern SDDM-injected context objects; they are checked in the actual greeter rather than silenced.

### Proposed

- Review the verified repository revision before considering deployment.
- Install/configure this revision only after review and explicit permission for exact system commands.

### Blocked

- Real authentication, actual power actions, and the system greeter backend cannot be verified with a disconnected test-mode greeter.
- UWSM session testing requires the optional `uwsm` executable. No package installation was attempted.

### Interaction verification

- Executed `python /tmp/prepare-sddm-check.py` to prepare a disposable copy with a QtTest input driver and assertions. No test hooks are shipped in the theme.
- Executed `QT_FORCE_STDERR_LOGGING=1 timeout 9s sddm-greeter-qt6 --test-mode --theme /tmp/sddm-interaction-check` on the real display. The timeout deliberately closes the preview (exit 124).
- Passed: empty username/password validation and focus, disabled controls and duplicate-submit guard while busy, injected `loginFailed` handling/password clearing, injected information feedback, modal focus, Cancel default, Tab containment, Escape/focus restoration, keyboard appearance toggle, populated real session popup, missing wallpaper fallback, advancing clock, and empty-model login prevention.
- Signal handling was exercised with synthetic signals; no login or power request was sent. Missing-asset warnings in this check are deliberate. The disconnected test greeter's socket warning is expected.
- Added local override ignore rules, corrected preview documentation, and documented proposed TTY recovery. No recovery/system commands were executed.
- During this session `AGENTS.md` disappeared from the working tree independently of the theme edits. Left that deletion untouched; continued following the supplied instructions.

### Final verification

- Passed the missing-avatar fallback check in the second interaction run. All 18 interaction assertions passed.
- Visually inspected 1920×1080 captures including the window overlay: dark login, light session popup, and power confirmation with a visible Cancel focus border. Clock/date, wallpaper, icons, form, and session label rendered correctly.
- Ran `/usr/lib/qt6/bin/qmllint dotfiles/sddm/theme/Main.qml dotfiles/sddm/theme/components/*.qml`: exit 0; only SDDM context-object unqualified-access notices remain. Components have no lint warnings.
- Ran `git diff --check`: exit 0.
- Phase 02 source audit and phase 03 greeter preview are complete for the observed 1920×1080 target. System authentication/power actions remain unverified and deployment is proposed only.

## Requested login interaction revision — 2026-12-12

### Executed

- Re-inspected the complete theme tree and installed `sddm-greeter-qt6 --help`, `sddm --help`, and `pacman -Q sddm qt6-declarative`. Reconfirmed preview with `QT_FORCE_STDERR_LOGGING=1 timeout 3s sddm-greeter-qt6 --test-mode --theme /home/archer/Projects/archlinux-dotfile/dotfiles/sddm/theme`.
- Set date text to 16px (previously 14px), and clock text to the same 16px size.
- Added user preselection from `defaultUser`, SDDM's last user, or the first entry in its user model; added Change to edit the username and clear the password.
- Hid the card until typing begins; retained the first typed character using a masked idle text input. Escape clears the password and hides the card.
- Moved the SDDM session selector to the bottom right with an upward popup; removed the login button. Enter in the password field is the submission action.
- Centralized feedback state so the missing-session message remains reactive after other validation messages.
- Ran `python /tmp/check-sddm-reveal.py` to prepare a disposable copy with a QtTest input driver and a login recorder. Then ran `QT_FORCE_STDERR_LOGGING=1 timeout 13s sddm-greeter-qt6 --test-mode --theme /tmp/sddm-reveal-check`. The timeout deliberately ends the preview (exit 124). The recorder captures username, password length, and session index, never a password value or an actual authentication request.

### Verified

- All 22 assertions passed on the actual 1920×1080 display: initially hidden card, actual `archer` preselection, equal 16px clock/date, bottom-right session placement, first-character retention, subsequent typing, no submission before Enter, selected-user/session submission through the recorder, busy/duplicate guards, failed-login feedback, Change/empty-user behavior, Enter in username accepting only the account, empty-password rejection, password clearing when switching users, Escape/idle reset, upward populated session popup, focus restoration, typing after session selection, and power confirmation focus/cancellation.
- Captured idle, revealed password, user change, light appearance, and session popup states in `/tmp/sddm-reveal-*.png`. Captures contain only the greeter window with synthetic test input.
- The real SDDM user model exposes the `name` role and supplies `archer`; no hard-coded account name is shipped. Upstream reference: https://github.com/sddm/sddm/blob/v0.21.0/src/greeter/UserModel.cpp .

### Proposed

- Review the updated repository preview before any system installation.

### Blocked

- Actual PAM authentication and power operations remain outside disconnected greeter preview coverage. No packages, services, `/etc` files, installed theme, or Git history changed.

### Final revision checks

- Ran `QT_FORCE_STDERR_LOGGING=1 timeout 4s sddm-greeter-qt6 --test-mode --theme /home/archer/Projects/archlinux-dotfile/dotfiles/sddm/theme` against the final repository source, without test hooks. No QML/runtime errors; only the expected disconnected test-socket warning. Timeout exit 124 is intentional.
- Visually inspected all five state captures at 1920×1080, including the upward session popup, light-mode password input, and Change view.
- Ran `/usr/lib/qt6/bin/qmllint dotfiles/sddm/theme/Main.qml dotfiles/sddm/theme/components/*.qml`: exit 0; remaining notices are SDDM's injected context objects. `git diff --check` passed.

## Restrained native motion and tooltip removal — 2026-12-12

### Executed

- Re-inspected the theme and installed greeter help/version before changing motion. Ran `QT_FORCE_STDERR_LOGGING=1 timeout 3s sddm-greeter-qt6 --test-mode --theme /home/archer/Projects/archlinux-dotfile/dotfiles/sddm/theme` against the previous source; exit 124 intentionally ends the preview.
- Removed all ToolTip attachments from the icon buttons while preserving accessible names and keyboard focus indicators.
- Added a 180ms opacity/8px translation transition for the login card, plus 140ms height/content repositioning for the Change view. The card receives focus immediately on reveal and disables immediately on hide; it remains visible only until its exit fade finishes.
- Added short session/power popup fades (80–120ms) and a 90ms icon-button surface-color transition. Power Cancel receives focus before the opening transition, without refocusing when the transition finishes.
- Ran `python /tmp/check-sddm-motion.py` to prepare a disposable copy with a QtTest input driver and a login recorder; ran `QT_FORCE_STDERR_LOGGING=1 timeout 14s sddm-greeter-qt6 --test-mode --theme /tmp/sddm-motion-check` on the real display. No authentication or power requests are sent. Timeout exit 124 intentionally closes the preview.

### Verified

- All 34 assertions passed: previous hidden-card/Enter-only/user/session behavior, intermediate opacity/position, first-character retention and Enter before reveal finishes, immediate secret clearing and disable during exit, popup keyboard focus during its transition, and rapid hide/reveal reversal settling correctly.
- Inspected captured entering/leaving frames at 1920×1080. The theme remains understated and preserves the previous layout.
- `rg -n 'ToolTip|tooltip' dotfiles/sddm/theme/components dotfiles/sddm/theme/Main.qml` found no tooltip code.
- `qmllint` and `git diff --check` pass; lint notices remain limited to the injected SDDM context objects.

### Proposed

- Review the motion in the repository preview before any system installation.

### Blocked

- Actual authentication, system power actions, and deployment remain outside this preview. No packages, installed themes, services, `/etc` files, or Git history changed.

## Action order and Caps Lock warning — 2026-12-12

### Executed

- Re-inspected the theme, installed greeter/daemon help, binary keyboard symbols, and `/usr/lib/qt6/qml/SddmComponents/PasswordBox.qml`. Confirmed the installed component uses `keyboard.capsLock` and compared the SDDM 0.21 KeyboardModel API.
- Ran `QT_FORCE_STDERR_LOGGING=1 timeout 3s sddm-greeter-qt6 --test-mode --theme /home/archer/Projects/archlinux-dotfile/dotfiles/sddm/theme` before editing.
- Reordered the actual top-right controls to appearance, restart, power off. Added an inline warning under the password, reading SDDM's lock state without overwriting login feedback. The user confirmed only this one feature is requested.
- Ran `python /tmp/check-sddm-caps.py`, then `QT_FORCE_STDERR_LOGGING=1 timeout 9s sddm-greeter-qt6 --platform xcb --test-mode --theme /tmp/sddm-caps-check`. This disposable test reads the initial lock state, toggles it through the real SDDM keyboard API, and restores it before completion (also installs a destruction cleanup). No login or power request is sent. Timeout exit 124 intentionally ends the preview.
- Added documentation for the optional X11 preview invocation. Rechecked actual keyboard-model availability rather than relying on upstream Wayland backend limitations.

### Verified

- All 14 assertions passed at 1920×1080 with the real X11 keyboard backend enabled: physical/control order, hidden-card behavior, live Caps Lock on/off warning, warning placement, coexistence with login feedback, preserved password focus/typing, restored original lock state, and return to idle.
- The original Caps Lock state was off and was restored to off. Inspected dark/light warning captures in `/tmp/sddm-caps-*.png`.
- `/usr/lib/qt6/bin/qmllint dotfiles/sddm/theme/Main.qml dotfiles/sddm/theme/components/*.qml` and `git diff --check` pass. Lint notices concern SDDM-injected context objects, including `keyboard`.

### Proposed

- Review the repository preview; `--platform xcb` selects the backend used for the lock-state test.

### Blocked

- Physical key presses in a system greeter, real PAM authentication, and power actions remain untested. No packages, installed themes, services, `/etc` files, or Git history changed.

### Keyboard availability recheck

- Ran `QT_FORCE_STDERR_LOGGING=1 timeout 3s sddm-greeter-qt6 --test-mode --theme /tmp/sddm-keyboard-readonly` and `QT_FORCE_STDERR_LOGGING=1 timeout 3s sddm-greeter-qt6 --platform wayland --test-mode --theme /tmp/sddm-keyboard-readonly`. Both read-only invocations reported `keyboard.enabled=true` and `capsLock=false`; timeout exit 124 intentionally ends the preview.
- An earlier assumption that this installed build's Wayland model would be unavailable was not supported by these observations. Removed that restriction from the documentation. Lock-state on/off interaction assertions were run specifically with `--platform xcb`.

## Keyboard layout and SDDM-only failed-login policy — 2026-12-12

### Executed

- User requested keyboard-language detection and five attempts followed by a 15-minute lock; explicitly chose SDDM-only scope so TTY/sudo retain their own policies.
- Read installed greeter/daemon help, SDDM `LayoutBox.qml`, `/etc/pam.d/sddm`, `system-login`, `system-auth`, `sudo`, `login`, `/etc/security/faillock.conf`, local PAM manuals and binary versions. Ran `faillock --help`; it prints usage and rejects `--help`, so commands use the observed supported `--dir`/`--user`/`--reset` options.
- Ran `QT_FORCE_STDERR_LOGGING=1 timeout 3s sddm-greeter-qt6 --platform xcb --test-mode --theme /home/archer/Projects/archlinux-dotfile/dotfiles/sddm/theme` before editing.
- Added `KeyboardLayoutIndicator.qml` beside the session selector, with a truthful unavailable state. This build exposes empty shortName values, so observed English/Persian longName values are also handled.
- Preserve SDDM authentication information through `loginFailed`, clear it on the next attempt, and continue clearing passwords/restoring focus. No fake attempt counter or greeter-only cooldown.
- Prepared `dotfiles/sddm/pam/{faillock-sddm.conf,sddm-auth-local,sddm-auth.patch,README.md}` with a separate persistent tally and explicit install/recovery commands. No sudo or system installation was run.
- Ran `patch --dry-run /etc/pam.d/sddm dotfiles/sddm/pam/sddm-auth.patch` successfully (read-only dry run).
- Compiled `cc -Wall -Wextra -Werror -o /tmp/sddm-pam-probe /tmp/sddm-pam-probe.c -lpam`. Ran `python /tmp/check-sddm-pam.py`; sandbox PAM returned `PAM_SYSTEM_ERR`, so repeated the same private-fixture test outside the sandbox, as the normal user.

### Verified

- All 23 isolated PAM assertions passed outside the sandbox: module/control parity with installed Arch auth, patch scope, policy values, attempts 1–4, success reset, fifth-failure lock, denial of a success fixture while locked, independent tally access, and expiry with an explicitly shortened one-second test policy. All configuration/failure records were under `/tmp`; no live user tally or system PAM service was invoked. The production 900-second wait was not timed end to end.
- Isolated final tally directory: `/tmp/sddm-pam-check-24vlbrwr`.
- The greeter's actual layout list contains English (US) and Persian (Windows), with empty shortName values. Its initial group is 0 (English).
- `qmllint` passes (only injected SDDM context notices); `git diff --check` passes.

### Proposed

- Install the reviewed SDDM-only policy using the four commands in `dotfiles/sddm/pam/README.md`, with auth routing changed last and a backup retained. This requires explicit approval before any sudo or `/etc` change.
- The policy counts five consecutive failures within a 900-second window, then denies SDDM password authentication for 900 seconds. Its persistent tally survives reboot.

### Blocked

- System policy activation awaits explicit approval under the supplied AGENTS.md safety rule. Actual SDDM/PAM authentication remains untested; no display-manager switch is authorized. The theme cannot read an authoritative PAM attempt count/deadline through the standard SDDM API.

### Final layout/feedback verification

- Ran `python /tmp/check-sddm-layout.py` and `QT_FORCE_STDERR_LOGGING=1 timeout 8s sddm-greeter-qt6 --platform xcb --test-mode --theme /tmp/sddm-layout-check`. All 17 assertions passed: actual EN label, EN/FA fixtures with empty short names, footer placement, focus/password preservation, missing/invalid layout model behavior, preserved PAM lock feedback, stale-message clearing, validation, and Enter submission through a temporary recorder. No real login was sent.
- Ran `QT_FORCE_STDERR_LOGGING=1 timeout 6s sddm-greeter-qt6 --platform xcb --test-mode --theme /tmp/sddm-layout-native`; both native checks passed: changing the actual SDDM group to Persian updated FA, and restoring its original group restored EN. The test restored the original group before exit.
- Inspected live dark/light 1920×1080 captures with EN next to Hyprland. The final new system-policy paths and backup/tally directory were checked and absent.
- Preserved the isolated policy probe/comparison tests in `tests/sddm/` so pambase drift can be checked later without using a real password or the system auth service.

- Ran the preserved command `python tests/sddm/test_pam_policy.py` outside the sandbox as the normal user. All 23 assertions passed; its private fixture files are in `/tmp/sddm-pam-check-l68oh5ez`. No system policy or live tally changed. The prepared files, patch and recovery instructions are ready for explicit installation approval.

## Approved PAM installation attempt — 2026-12-12

### Executed

- User explicitly approved proceeding with the four previously shown PAM installation commands. Re-read proposed policy/auth/patch files and installed PAM stacks, rechecked all new destinations/backup as absent, and dry-ran the patch successfully.
- Attempted the first approved command outside the sandbox: `sudo -n install -d -o root -g root -m 0755 /var/lib/sddm-faillock`. It exited 1 with `sudo: a password is required`.
- Stopped before running any remaining installation commands. No sudo password was requested or collected through chat.

### Verified

- All four new destination/backup paths remain absent; `/etc/pam.d/sddm` still routes auth through `system-login`. No system policy or tally directory was installed.

### Proposed

- User can execute the same four reviewed operations in a local terminal using interactive sudo (omit `-n`), then the installed files and rollback backup can be checked read-only. This is a credential-access blocker, not a missing authorization.

### Blocked

- Approved installation cannot run from the agent's noninteractive command environment because sudo requires the user's password. No services, boot target, installed theme, system policy, or Git history changed.

## User-side PAM installation verified; theme deployment next — 2026-12-12

### Executed

- After the user's `next`, inspected the installed PAM policy/auth include/backup/tally directory and compared their contents with repository sources. Read the installed theme tree and current SDDM configuration; rechecked greeter help, package version, display geometry, and service state.
- Used `stat -c '%U:%G %a %n' /etc/pam.d/sddm /etc/pam.d/sddm.before-local-lockout /etc/pam.d/sddm-auth-local /etc/security/faillock-sddm.conf /var/lib/sddm-faillock` outside the sandbox to check real ownership.
- No installation commands or sudo commands were executed by the agent in this step.

### Verified

- User-side PAM installation is present: both new files exactly match repository sources. Restoring the original auth include in the current `/etc/pam.d/sddm` produces the backup exactly. Existing keyring/account/password/session lines are preserved.
- PAM files/backup are root:root 0644; `/var/lib/sddm-faillock` is root:root 0755. The configured SDDM-only policy is deny=5, fail_interval=900, unlock_time=900 with its separate persistent tally.
- `systemctl is-enabled sddm.service`: disabled; `systemctl is-active sddm.service`: inactive; `display-manager.service` not found. `/etc/sddm.conf.d/10-theme.conf` still selects `maya`.
- Installed `/usr/share/sddm/themes/sddm-minimal` is the old prototype, with only IconButton in its components directory. It has no theme.conf.user/local personal images. The repository has the current theme and its four components.
- Proposed theme backup `/usr/share/sddm/themes/sddm-minimal.before-custom` and selection override `/etc/sddm.conf.d/20-theme.conf` are absent. Display remains eDP-1, 1920×1080 at scale 1.

### Proposed

- User installs the current theme after backing up the old directory, sets root ownership/read permissions, then runs the installed path with `sddm-greeter-qt6 --platform xcb --test-mode --theme /usr/share/sddm/themes/sddm-minimal`. Exact commands are in `dotfiles/sddm/README.md`.
- Theme selection and service activation remain subsequent steps after the installed-path preview.

### Blocked

- Installed-path theme preview and real SDDM/PAM authentication are not yet verified. The agent cannot perform interactive sudo; installation commands are provided for the user's terminal.

## Installed theme preview accepted; next-boot activation prepared — 2026-12-12

### Executed

- User confirmed the installed-path greeter preview looks/behaves correctly. Compared every repository theme file against `/usr/share/sddm/themes/sddm-minimal` by SHA-256; all match.
- Read current theme selection, default boot target, and SDDM's systemd unit/service state. No privileged write or service operation was executed.

### Verified

- Installed theme is the current repository revision; the previous theme backup `sddm-minimal.before-custom` exists. The user accepted the preview. This is not a real PAM authentication/power-action test.
- `systemctl get-default`: `graphical.target`. SDDM is disabled/inactive; `display-manager.service` is absent. Its installed unit declares `Alias=display-manager.service` and conflicts with getty@tty1.service.
- `/etc/sddm.conf.d/10-theme.conf` still selects `maya`; `/etc/sddm.conf.d/20-theme.conf` is absent.

### Proposed — user terminal, not executed

- `sudo install -o root -g root -m 0644 dotfiles/sddm/config/20-theme.conf.example /etc/sddm.conf.d/20-theme.conf` selects the custom theme through a separate override; preserves existing General/Users/cursor settings and the original config.
- `sudo systemctl enable sddm.service` registers the display-manager alias for the next graphical boot. Do not use `--now` or restart the service in the working graphical session. The default target is already graphical; no boot-target change is needed.
- From a TTY, the proposed recovery is `sudo systemctl disable --now sddm.service`; normal manual startup can then be used. To undo theme selection separately, rename `20-theme.conf` to `20-theme.conf.disabled`.

### Blocked / pending

- Theme selection and service activation await the user's execution of the displayed commands. First real SDDM login and live lockout/power behavior remain unverified. No reboot is executed or required in the current session.
