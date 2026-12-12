# SDDM Minimal

A minimal SDDM theme built with Qt 6 / QML. The layout uses a quiet, shadcn-inspired visual language: restrained surfaces, subtle borders, clear typography and simple outline icons.

## Included

- Editable wallpaper and avatar paths
- Clock and date in the top-left corner
- Power-off and restart actions with confirmation
- In-session dark/light appearance toggle
- Username and password login
- Session selection (for example, Hyprland and Hyprland UWSM)
- Qt 6 theme metadata

## Install the theme

Extract this directory, then run:

```bash
sudo install -d /usr/share/sddm/themes/sddm-minimal
sudo cp -a sddm-minimal/. /usr/share/sddm/themes/sddm-minimal/
sudo chown -R root:root /usr/share/sddm/themes/sddm-minimal
sudo chmod -R a+rX /usr/share/sddm/themes/sddm-minimal
```

Do not enable or restart SDDM until you have tested the theme and confirmed that you can recover through a TTY.

## Test without replacing your current desktop session

```bash
sddm-greeter-qt6 --test --theme /usr/share/sddm/themes/sddm-minimal
```

Test mode does not authenticate users or execute power actions. It is for checking the QML layout and theme assets.

## Select the theme

After the test looks correct, create:

`/etc/sddm.conf.d/20-theme.conf`

```ini
[Theme]
Current=sddm-minimal
```

The greeter display server is left at the SDDM default (X11) for the initial rollout.

## Change the wallpaper

Copy your image into:

`/usr/share/sddm/themes/sddm-minimal/assets/backgrounds/`

Then create or edit:

`/usr/share/sddm/themes/sddm-minimal/theme.conf.user`

Example:

```ini
[General]
background=assets/backgrounds/my-wallpaper.jpg
avatar=assets/avatar.svg
appearance=dark
clockFormat=HH:mm
dateFormat=dddd, d MMMM yyyy
```

Use `sudo nano` to edit the file because the theme directory is root-owned.

## Change the avatar

Replace `assets/avatar.svg`, or copy a PNG into `assets/` and set `avatar=assets/my-avatar.png` in `theme.conf.user`.

## Appearance

The top-right appearance button toggles dark/light mode for the current greeter session. To choose the initial mode on every boot, set `appearance=dark` or `appearance=light` in `theme.conf.user`.

## Notes

- The theme requires the Qt 6 SDDM greeter (`sddm-greeter-qt6`).
- The theme does not install SDDM, enable services, change the boot target, or overwrite existing SDDM configuration.
- Use the `Hyprland (UWSM-managed)` session from the session selector if that is the session you normally use.
