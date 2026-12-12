# Instructions for Codex

## Project intent

This is a learning-first Arch Linux workstation dotfiles repository. The owner is rebuilding the setup deliberately. Treat old dotfiles and prior experiments as references, not as source material to copy wholesale.

The current task is the custom SDDM theme in `dotfiles/sddm/theme`.

## Communication

- Explain important technical decisions and trade-offs before making consequential changes.
- The user prefers concise, practical explanations and wants to understand what is being changed.
- Use English for code, identifiers, comments, and technical documentation unless the user asks otherwise.
- Do not describe the UI as AI-generated or add AI branding, filler copy, decorative gradients, excessive blur, glow, or gratuitous animations.

## System safety

- Never run `sudo`, enable/disable system services, change the boot target, replace `/etc` configuration, or reboot without first showing the exact command and obtaining explicit approval.
- Never disable the currently working login path until the new SDDM setup has been tested and the user explicitly approves the switch.
- Do not launch `sddm` directly as an ordinary user. The daemon is managed by systemd.
- Inspect existing files before editing them. Do not overwrite user configuration blindly.
- Prefer read-only inspection commands first.
- Keep a recovery path through a TTY documented for every display-manager change.
- Do not assume a command-line option exists: inspect the installed binary's `--help` output and installed version.

## SDDM implementation requirements

- Target the installed SDDM 0.21.x and Qt 6 greeter environment, but verify exact APIs and options on the machine.
- Use Qt 6 / QML. Do not introduce a web runtime or a dependency on KDE Plasma.
- Pixie is a visual reference only. Do not copy its source, assets, branding, or implementation.
- Use a restrained shadcn/ui-like visual language: neutral surfaces, subtle borders, consistent spacing, restrained radius, clear typography, and accessible focus states.
- Avoid a generic template appearance: keep the layout intentional, quiet, and polished.
- Required layout:
  - Top-left: live clock and date.
  - Top-right: power off, restart, and dark/light appearance toggle.
  - Center: login card with replaceable avatar, username, password, login feedback, and session selector.
  - Background image must be easy to replace through a documented theme setting.
- Power actions must use the supported SDDM API and show a confirmation step.
- Login and session selection must use SDDM-provided models/APIs, not shell commands.
- Handle failed login, empty input, keyboard focus, and missing wallpaper gracefully.
- Do not persist a greeter-only dark/light choice unless the implementation has a supported and documented mechanism.
- Avoid external network assets. Bundle local SVG icons and use local fonts only when present; provide sensible font fallbacks.
- Keep QML components small and focused.

## Verification

Before changing the prototype:
1. Inspect the complete theme tree.
2. Inspect `sddm-greeter-qt6 --help` and `sddm --help` on the target system.
3. Confirm the correct test-mode invocation for the installed SDDM build.
4. Validate QML imports, SDDM context objects, session model roles, login method signatures, and power API against the installed version.
5. Run the greeter preview and fix all QML/runtime errors.
6. Verify wallpaper, clock/date, buttons, login form, and session list at the actual display resolution.

Do not claim the theme works until it has been run on the target machine.

## Documentation discipline

For every meaningful step, update the relevant document:
- `docs/progress.md`: distinguish **Executed**, **Verified**, **Proposed**, and **Blocked**.
- `docs/system-baseline.md`: record only observed machine facts.
- `docs/decisions.md`: record accepted decisions and their rationale.
- `docs/roadmap.md`: update phase status.

Record package changes and system commands exactly. Never mark a proposed command as executed.

## Git discipline

- Do not commit, push, create branches, or rewrite Git history unless the user explicitly asks.
- Do not add machine-specific secrets, private keys, passwords, or personal wallpaper/avatar files.
- Keep commits focused and use clear conventional commit messages when asked to commit.
