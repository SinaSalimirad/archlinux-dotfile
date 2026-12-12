# Architecture and design decisions

## Accepted

| Decision | Rationale |
|---|---|
| Repository name: `archlinux-dotfile` | Dedicated home for the clean Arch workstation rebuild. |
| Learning-first rebuild | Previous configurations are references, not automatically imported. |
| Custom SDDM theme | Build and maintain our own QML theme instead of relying on a prebuilt theme. |
| Qt 6 + QML | Native SDDM greeter technology and the intended implementation stack. |
| Pixie as visual reference only | Borrow broad layout inspiration, not source code, assets, or branding. |
| Minimal shadcn/ui-like visual language | Neutral palette, subtle borders, simple controls, deliberate spacing. |
| Wallpaper is configurable | Replacing the background should not require editing QML. |
| Keep current login path until verified | Avoid locking the user out while changing the display manager. |

## Proposed / not yet accepted

- Whether the repository should be public or private.
- Whether to use GNU Stow for all dotfiles.
- Whether to add an automated SDDM installer.
- Whether to use SDDM's Wayland greeter backend after the initial X11 greeter test.
- Whether to persist the dark/light choice between boots.

## Theme stabilization — 2026-12-12

- Use Qt Quick Controls Basic explicitly so customized controls render consistently without Plasma or the user's desktop style.
- Use a modal Popup for power confirmation, initially focus Cancel, cycle Tab within its two actions, close with Escape/outside click, and restore the prior focus. Call only supported SDDM power methods after confirmation and capability checks.
- Keep the layout and configurable local assets. Use a flat neutral bundled wallpaper; reduce wallpaper opacity in light mode so dark wallpapers do not obscure the clock.
- Keep the greeter appearance toggle in memory. Configure its initial appearance with `theme.conf.user`; do not attempt unsupported persistence.
- Lock the form during authentication and release it on `loginFailed`; do not impose an arbitrary authentication timeout that could allow duplicate requests. A disconnected preview cannot authenticate.
- Use the installed session model without adding fake or shell-launched sessions. UWSM remains an optional system prerequisite.
- Use Inter only when installed; otherwise use the system sans-serif fallback. No network assets.

API references: [GreeterProxy](https://github.com/sddm/sddm/blob/v0.21.0/src/greeter/GreeterProxy.h), [SessionModel](https://github.com/sddm/sddm/blob/v0.21.0/src/greeter/SessionModel.cpp), [GreeterApp context setup](https://github.com/sddm/sddm/blob/v0.21.0/src/greeter/GreeterApp.cpp).

## Requested hidden login flow — 2026-12-12

- Increase the date one typography step (14px to 16px), and use that size for the clock too.
- Preselect an account from the supported SDDM user model, with optional `defaultUser` override. Do not hard-code the observed username or enable automatic login. Use the `name` model role verified against the installed greeter and [SDDM v0.21.0 UserModel](https://github.com/sddm/sddm/blob/v0.21.0/src/greeter/UserModel.cpp).
- Keep the card hidden initially. Use a focused, masked idle TextInput to preserve the first typed character and committed text input, then move focus to the revealed password field. A later user-requested motion revision adds a short fade/translation without delaying focus.
- Change opens username editing and clears the old password. Enter there accepts the username; Enter in the password field submits authentication. No login button/submit arrow. Escape clears sensitive input and returns to idle.
- Keep session selection independent from the hidden card in the lower-right corner, with its popup opening upward. Preserve power confirmation and focus behavior.

## Native login motion — 2026-12-12

- Remove tooltips at the user's request; retain accessible names and visible keyboard focus.
- Use only brief state transitions: 180ms/8px card reveal and dismissal, 140ms card resize/reposition, 80–120ms popup fades, and 90ms button-color feedback. No bounce, zoom, decorative animation, or new dependencies.
- Treat animation as visual presentation: focus and Enter handling begin immediately, hiding clears secrets and disables controls immediately, and interrupted transitions reverse toward the newest state. Power Cancel is focused at aboutToShow so completing the animation cannot steal keyboard focus.

## Action order and Caps Lock — 2026-12-12

- Order top-right controls left to right as appearance, restart, power off; reorder the actual controls so Tab order also matches the visual order.
- Add only the requested Caps Lock feature; the user confirmed no second feature is needed.
- Display an inline amber `Caps Lock is on` message below the password, bound directly to SDDM's `keyboard.capsLock`. Keep it independent of authentication feedback and use the existing card layout transitions. No tooltip, case guessing, shell command, or production keyboard-state mutation.
- Test the feature with Qt's `xcb` backend, matching the observed X11 greeter configuration. Do not infer platform support from upstream sources alone: this installed build reports `keyboard.enabled=true` for both default and explicit Wayland previews. Read the actual model directly without a speculative key-toggle counter.
- API reference: [SDDM KeyboardModel](https://github.com/sddm/sddm/blob/v0.21.0/src/greeter/KeyboardModel.h); the installed `SddmComponents/PasswordBox.qml` also uses `keyboard.capsLock`.

## Keyboard status and authentication lockout — 2026-12-12

- Add a small read-only keyboard layout indicator beside the session control, using `keyboard.layouts`/`currentLayout` and observed `shortName`/`longName` properties. Handle empty short names and missing models without guessing from the locale.
- User chose SDDM-only lockout. Enforce it in PAM with separate policy/tally, not a resettable QML counter. Use deny=5, fail_interval=900, unlock_time=900; success resets the consecutive failure count.
- Use `/var/lib/sddm-faillock` for persistence across reboot and separation from the global `/run/faillock` records. Preserve TTY/sudo auth and the existing default root exemption.
- Scope the local auth include to `/etc/pam.d/sddm` only, retaining the observed Arch authentication controls/jumps. Preserve keyring/account/password/session handling. A separate local auth stack requires review after pambase updates.
- Keep PAM information after login failure. Do not display invented remaining attempts or an unlock countdown; SDDM's standard theme API does not expose authoritative values.
- Installing the prepared policy requires explicit approval for exact commands under the supplied AGENTS.md system-safety rule. Keep TTY recovery/reset and rollback documented before changing the PAM include.
