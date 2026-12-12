# SDDM

The custom theme source lives in `theme/`.

## Current state

The QML source is an initial prototype generated before runtime verification. Treat it as work in progress. Codex should audit the code against the installed SDDM 0.21.x / Qt 6 environment before adding installer automation or changing the active display manager.

## Theme preview

First inspect the local greeter options:

```bash
sddm-greeter-qt6 --help
```

Then use the supported preview/test invocation shown by that installed binary. Do not assume a flag based on another SDDM version.

## Configuration example

`config/20-theme.conf.example` shows the intended SDDM theme selection. Do not copy it into `/etc` until the preview has passed and the user explicitly approves the change.
