# Keyboard Light

A small GTK app for Linux that sets the colour and brightness of the RGB
keyboard on Clevo-based laptops. It has an on/off switch, a brightness slider,
a colour picker and nine presets, and restores your last colour at login.

<img src="screenshot.png" width="400" alt="Keyboard Light window with a light switch, brightness slider, colour button and colour presets">

## Compatibility

Tested on one machine only: a Monster Abra A5 V17.3 (Intel 11th gen) running
Ubuntu with GNOME and kernel 7.0.

It needs a Clevo-based laptop with a **single-zone RGB** keyboard. Three-zone,
per-key and white-only keyboards aren't supported by the app. The driver also
refuses to load on some newer CPUs unless the laptop is made by TUXEDO.

The installer uses `apt`, so it is meant for Ubuntu and Debian-like systems.
The app needs Python 3, GTK 4 and libadwaita 1.4 or newer
(`python3-gi gir1.2-gtk-4.0 gir1.2-adw-1`).

## Install

Don't install this alongside TUXEDO's own `tuxedo-drivers` package: both
provide the same kernel modules.

```
git clone https://github.com/EgorGDPS/clevo-keyboard-light.git
cd clevo-keyboard-light
sudo ./install.sh
```

Then open **Keyboard Light** from the app menu.

The installer:

- builds four kernel modules with DKMS, which rebuilds them after kernel updates
- adds a udev rule so your user's group can change the light without a password
- installs the app, its menu entry and a login entry that restores the colour

With Secure Boot on, you may need to enrol the DKMS signing key (MOK) before the
modules will load.

## Remove

```
sudo ./install.sh --remove
```

## Command line

`kbd-rgb --restore` applies the saved colour. Settings are kept in
`~/.config/kbd-rgb.json`.

## Credits and licence

The code in `driver/` is a subset of
[tuxedo-drivers](https://gitlab.com/tuxedocomputers/development/packages/tuxedo-drivers)
4.26.1 (commit `be20bb8`) by TUXEDO Computers GmbH. The C sources are unmodified;
only the build files were cut down to the four modules needed. See
`driver/LICENSE` for its copyright details.

This project is not affiliated with TUXEDO Computers, Clevo or Monster.
Licensed under the GNU GPL version 2; see `LICENSE`.
