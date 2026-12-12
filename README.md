# archlinux-dotfile

A personal, learning-first Arch Linux workstation configuration.

This repository is being rebuilt from a clean baseline. Existing dotfiles and previous experiments are references only; do not copy them into this repository automatically.

## Current focus

The first tracked component is a custom SDDM login theme:

- Qt 6 / QML
- Minimal, neutral visual language inspired by shadcn/ui
- Pixie is a visual reference only; this project does not vendor or modify Pixie
- Editable wallpaper and avatar
- Clock and date in the top-left
- Power off, restart, and dark/light controls in the top-right
- Centered login card and session selection

The included SDDM QML is an initial prototype, not a verified release. It must be reviewed and tested on the target machine before SDDM is enabled.

## Repository layout

```text
.
├── AGENTS.md
├── docs/
│   ├── decisions.md
│   ├── github-setup.md
│   ├── progress.md
│   ├── roadmap.md
│   └── system-baseline.md
├── dotfiles/
│   └── sddm/
│       ├── README.md
│       ├── config/
│       └── theme/
├── packages/
├── prompts/
└── scripts/
```

## Working principles

1. Learn and understand each component before automating it.
2. Keep proposed actions separate from commands actually executed.
3. Do not overwrite live system configuration without reviewing and backing up the current state.
4. Test login-manager changes without disabling the current working login path.
5. Keep the configuration reproducible, documented, and easy to recover.

See [AGENTS.md](AGENTS.md) for instructions intended for Codex.
