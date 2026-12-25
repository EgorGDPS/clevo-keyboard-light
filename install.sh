#!/bin/bash
# sudo ./install.sh            install driver (DKMS) and app
# sudo ./install.sh --remove   take it all out again
set -e
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
N=clevo-kbd-light V=4.26.1
if [ "$1" = --remove ]; then
  dkms remove $N/$V --all || true
  rm -rf /usr/src/$N-$V
  rm -f /usr/local/bin/kbd-rgb /etc/udev/rules.d/90-kbd-rgb.rules \
    /usr/local/share/applications/local.kbdrgb.KeyboardLight.desktop \
    /etc/xdg/autostart/kbd-rgb-restore.desktop
  udevadm control --reload
  echo "Removed. The loaded modules stay until you reboot."
  exit
fi
# The group allowed to change the light: that of the user who ran sudo.
[ -n "$SUDO_USER" ] && [ "$SUDO_USER" != root ] || { echo "run this with sudo from your normal account"; exit 1; }
GROUP=$(id -gn "$SUDO_USER")
command -v dkms >/dev/null || apt-get install -y dkms
[ -d "/lib/modules/$(uname -r)/build" ] || apt-get install -y "linux-headers-$(uname -r)"
if dkms status $N/$V | grep -q .; then dkms remove $N/$V --all; fi
rm -rf /usr/src/$N-$V
cp -r driver /usr/src/$N-$V
chown -R root:root /usr/src/$N-$V
dkms add $N/$V
dkms install $N/$V
install -m755 kbd-rgb /usr/local/bin/kbd-rgb
sed "s/@GROUP@/$GROUP/g" 90-kbd-rgb.rules > /etc/udev/rules.d/90-kbd-rgb.rules
chmod 644 /etc/udev/rules.d/90-kbd-rgb.rules
install -Dm644 local.kbdrgb.KeyboardLight.desktop /usr/local/share/applications/local.kbdrgb.KeyboardLight.desktop
install -Dm644 kbd-rgb-restore.desktop /etc/xdg/autostart/kbd-rgb-restore.desktop
udevadm control --reload
modprobe -a clevo_acpi clevo_wmi
if [ ! -e /sys/class/leds/rgb:kbd_backlight ]; then
  echo "Installed, but no single-zone RGB keyboard light was found on this laptop."
  exit 1
fi
udevadm trigger --action=change /sys/class/leds/rgb:kbd_backlight
udevadm settle
echo "--- result"
dkms status $N/$V
ls -l /sys/class/leds/rgb:kbd_backlight/{brightness,multi_intensity}
echo "Done. Open 'Keyboard Light' from the app menu."
