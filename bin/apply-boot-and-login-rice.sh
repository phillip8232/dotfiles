#!/usr/bin/env bash
# ==============================================================================
# Silent GRUB + Riced Obsidian Monochrome LightDM Login Screen Setup
# Backs up existing configs before modifying. Must be run with sudo.
# ==============================================================================
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Please run with sudo: sudo $0"
  exit 1
fi

USER_HOME="$(getent passwd "${SUDO_USER:-$USER}" | cut -d: -f6)"

echo "[1/4] Copying Obsidian-Mono theme, Goddess Hana wallpaper, avatar, icons, cursors & fonts to /usr/share..."
# Wallpaper & Avatar (readable by lightdm user)
install -Dm644 "$USER_HOME/Pictures/Wallpapers/goddess-hana-1366x768.png" /usr/share/backgrounds/goddess-hana-1366x768.png
install -Dm644 "$USER_HOME/Pictures/Wallpapers/goddess-hana-avatar.png" /usr/share/backgrounds/goddess-hana-avatar.png

# Obsidian-Mono GTK theme
rm -rf /usr/share/themes/Obsidian-Mono
cp -r "$USER_HOME/.themes/Obsidian-Mono" /usr/share/themes/Obsidian-Mono
chmod -R a+rX /usr/share/themes/Obsidian-Mono

# Bibata-Modern-Classic cursors & Papirus-Dark icons (including base Papirus inheritance)
rm -rf /usr/share/icons/Bibata-Modern-Classic /usr/share/icons/Papirus-Dark /usr/share/icons/Papirus
cp -r "$USER_HOME/.local/share/icons/Bibata-Modern-Classic" /usr/share/icons/Bibata-Modern-Classic
cp -r "$USER_HOME/.local/share/icons/Papirus" /usr/share/icons/Papirus
cp -r "$USER_HOME/.local/share/icons/Papirus-Dark" /usr/share/icons/Papirus-Dark
chmod -R a+rX /usr/share/icons/Bibata-Modern-Classic /usr/share/icons/Papirus /usr/share/icons/Papirus-Dark

# Inter font for crisp login typography
mkdir -p /usr/local/share/fonts/Inter
cp -r "$USER_HOME/.local/share/fonts/Inter/"* /usr/local/share/fonts/Inter/
chmod -R a+rX /usr/local/share/fonts/Inter
fc-cache -f >/dev/null 2>&1 || true

echo "[2/4] Hiding GRUB boot menu & enabling clean silent boot..."
cp -n /etc/default/grub /etc/default/grub.bak

# Update /etc/default/grub cleanly
python3 - <<'PY'
path = "/etc/default/grub"
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

updates = {
    "GRUB_TIMEOUT_STYLE": "GRUB_TIMEOUT_STYLE=hidden",
    "GRUB_TIMEOUT": "GRUB_TIMEOUT=0",
    "GRUB_CMDLINE_LINUX_DEFAULT": "GRUB_CMDLINE_LINUX_DEFAULT='quiet loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0'",
}
seen = set()
out = []
for line in lines:
    stripped = line.strip()
    if stripped.startswith("GRUB_BACKGROUND="):
        out.append("#" + line)
        continue
    replaced = False
    for k, v in updates.items():
        if stripped.startswith(k + "="):
            out.append(v + "\n")
            seen.add(k)
            replaced = True
            break
    if not replaced:
        out.append(line)

for k, v in updates.items():
    if k not in seen:
        out.append(v + "\n")

with open(path, "w", encoding="utf-8") as f:
    f.writelines(out)
PY

echo "[3/4] Regenerating /boot/grub/grub.cfg..."
grub-mkconfig -o /boot/grub/grub.cfg

echo "[4/4] Configuring LightDM GTK Greeter (Goddess Hana + Obsidian-Mono)..."
cp -n /etc/lightdm/lightdm-gtk-greeter.conf /etc/lightdm/lightdm-gtk-greeter.conf.bak

cat > /etc/lightdm/lightdm-gtk-greeter.conf <<'EOF'
[greeter]
background = /usr/share/backgrounds/goddess-hana-1366x768.png
user-background = false
theme-name = Obsidian-Mono
icon-theme-name = Papirus-Dark
cursor-theme-name = Bibata-Modern-Classic
cursor-theme-size = 24
font-name = Inter 10
xft-antialias = true
xft-hintstyle = hintslight
xft-rgba = rgb
indicators = ~spacer;~clock;~spacer;~power
clock-format = %a %b %d  •  %I:%M %p
position = 50%,center 68%,center
default-user-image = /usr/share/backgrounds/goddess-hana-avatar.png
hide-user-image = false
EOF

echo ""
echo "Done! Changes applied:"
echo "  - GRUB menu is now hidden (hold Shift or tap Esc at boot if you ever need it)"
echo "  - LightDM login screen now uses Goddess Hana + Obsidian-Mono (solid, no BlackArch branding)"
echo "  - Backups saved at /etc/default/grub.bak and /etc/lightdm/lightdm-gtk-greeter.conf.bak"
