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
