# Roadmap

Status legend: `Done`, `In progress`, `Planned`, `Blocked`.

| Phase | Scope | Status |
|---|---|---|
| 01 | Repository bootstrap and working rules | In progress |
| 02 | Audit and stabilize the custom SDDM QML theme | Done |
| 03 | Test the greeter without replacing the current login path | Done |
| 04 | Configure SDDM theme, keyboard/session status, and isolated PAM policy | In progress |
| 05 | Enable SDDM with a documented TTY recovery path | In progress |
| 06 | Refine wallpaper, avatar, typography, and dark/light behavior | In progress |
| 07 | Move on to the remaining workstation dotfiles | Planned |
| 08 | Package inventory, install scripts, and final documentation | Planned |

Do not mark a phase complete until its result has been tested on the target machine.

Phases 02–03 were verified on 2026-12-12 with the installed Qt 6 greeter at 1920×1080. This covers rendering and simulated interaction, not real authentication or system power actions. See `progress.md`.

The requested hidden-card/Enter-only login, user Change action, bottom-right session selector, and 16px clock/date were previewed on the target display on 2026-12-12. Phase 06 remains open for further visual preferences; deployment phases remain planned.

Phase 06 now includes the user-requested tooltip removal and restrained motion. Its interaction checks passed on 2026-12-12; visual refinement remains in progress pending user review.

Phase 06 also includes the requested action order and inline Caps Lock warning, tested with the live X11 keyboard model on 2026-12-12. Default and explicit Wayland previews also reported an enabled keyboard model; no deployment change was made.

Phase 04: keyboard status and authentication feedback are implemented; an SDDM-only five-failure/15-minute PAM policy passed isolated module tests. System installation awaits explicit approval; no service switch has been made.

PAM installation was approved, but the first command was blocked by sudo requiring a password; no installation occurred. Phase 04 remains in progress pending execution in the user's local terminal and verification.

User-side PAM installation was verified on 2026-12-12 (policy/include/backup match, root-owned permissions). Phase 04 now awaits updating and previewing the installed theme and selecting it. Phase 05 remains planned; SDDM is disabled/inactive.

The installed theme now matches repository sources and its preview was accepted by the user. Theme selection and next-boot-only enablement commands are prepared; actual enablement and the first authenticated SDDM login remain pending.
