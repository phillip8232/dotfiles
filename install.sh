#!/usr/bin/env bash
# ==============================================================================
# Obsidian Monochrome + Goddess Hana XFCE Dotfiles Bootstrapper
# Installs all themes, icons, cursors, fonts, CLI tools, Flatpak apps,
# Hyprland-style keybinds, Spotlight search, and Kitty/Fastfetch/Starship rice.
# ==============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"
TMP_DIR="$(mktemp -d /tmp/dotfiles-install.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "================================================================"
echo "  Installing Obsidian Monochrome + Goddess Hana XFCE Dotfiles"
echo "================================================================"

render_template() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  sed "s|__HOME__|$HOME_DIR|g" "$src" > "$dst"
}

echo "[1/8] Creating directories & backing up existing ~/.config/xfce4..."
mkdir -p \
  "$HOME_DIR/bin" \
  "$HOME_DIR/.local/bin" \
  "$HOME_DIR/.local/opt" \
  "$HOME_DIR/.themes" \
  "$HOME_DIR/.local/share/themes" \
  "$HOME_DIR/.local/share/icons" \
  "$HOME_DIR/.local/share/fonts" \
  "$HOME_DIR/.local/share/applications" \
  "$HOME_DIR/.local/share/xfce4/helpers" \
  "$HOME_DIR/.config/gtk-3.0" \
  "$HOME_DIR/.config/gtk-4.0" \
  "$HOME_DIR/.config/kitty" \
  "$HOME_DIR/.config/fastfetch" \
  "$HOME_DIR/.config/autostart" \
  "$HOME_DIR/.config/xfce4/panel" \
  "$HOME_DIR/.config/xfce4/terminal" \
  "$HOME_DIR/.gemini/antigravity-cli" \
  "$HOME_DIR/Pictures/Wallpapers" \
  "$HOME_DIR/Documents"

if [[ -d "$HOME_DIR/.config/xfce4" ]] && [[ ! -d "$HOME_DIR/.config/xfce4-rice-backup" ]]; then
  cp -r "$HOME_DIR/.config/xfce4" "$HOME_DIR/.config/xfce4-rice-backup"
fi

echo "[2/8] Installing Obsidian-Mono theme, wallpapers, icons, cursors & fonts..."
rm -rf "$HOME_DIR/.themes/Obsidian-Mono" "$HOME_DIR/.local/share/themes/Obsidian-Mono" \
       "$HOME_DIR/.themes/Ivory-Mono" "$HOME_DIR/.local/share/themes/Ivory-Mono"
cp -r "$REPO_DIR/themes/Obsidian-Mono" "$HOME_DIR/.themes/Obsidian-Mono"
cp -r "$REPO_DIR/themes/Obsidian-Mono" "$HOME_DIR/.local/share/themes/Obsidian-Mono"
cp -r "$REPO_DIR/themes/Ivory-Mono" "$HOME_DIR/.themes/Ivory-Mono"
cp -r "$REPO_DIR/themes/Ivory-Mono" "$HOME_DIR/.local/share/themes/Ivory-Mono"

ln -sf "$HOME_DIR/.themes/Obsidian-Mono/gtk-4.0/gtk.css" "$HOME_DIR/.config/gtk-4.0/gtk.css"
ln -sf "$HOME_DIR/.themes/Obsidian-Mono/gtk-4.0/gtk-dark.css" "$HOME_DIR/.config/gtk-4.0/gtk-dark.css"

cp "$REPO_DIR/wallpapers/"* "$HOME_DIR/Pictures/Wallpapers/"
cp "$REPO_DIR/wallpapers/goddess-hana-avatar.png" "$HOME_DIR/.face"

# Papirus-Dark icons + monochrome white folders
if [[ ! -d "$HOME_DIR/.local/share/icons/Papirus-Dark" ]]; then
  echo "  -> Downloading Papirus-Dark icons..."
  PAP_TAG=$(curl -fsSL https://api.github.com/repos/PapirusDevelopmentTeam/papirus-icon-theme/releases/latest | grep '"tag_name"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "https://github.com/PapirusDevelopmentTeam/papirus-icon-theme/archive/refs/tags/${PAP_TAG}.tar.gz" -o "$TMP_DIR/papirus.tar.gz"
  tar -xzf "$TMP_DIR/papirus.tar.gz" -C "$TMP_DIR"
  cp -r "$TMP_DIR/papirus-icon-theme-${PAP_TAG}/Papirus" "$TMP_DIR/papirus-icon-theme-${PAP_TAG}/Papirus-Dark" "$HOME_DIR/.local/share/icons/"
  curl -fsSL https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-folders/master/papirus-folders -o "$TMP_DIR/papirus-folders"
  chmod +x "$TMP_DIR/papirus-folders"
  "$TMP_DIR/papirus-folders" -C white --theme Papirus-Dark -u || true
  gtk-update-icon-cache -f -t "$HOME_DIR/.local/share/icons/Papirus-Dark" 2>/dev/null || true
fi

# Bibata-Modern-Classic cursors
if [[ ! -d "$HOME_DIR/.local/share/icons/Bibata-Modern-Classic" ]]; then
  echo "  -> Downloading Bibata-Modern-Classic cursors..."
  BIB_URL=$(curl -fsSL https://api.github.com/repos/ful1e5/Bibata_Cursor/releases/latest | grep '"browser_download_url"' | grep -i 'Bibata-Modern-Classic\.tar\.xz"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$BIB_URL" -o "$TMP_DIR/bibata.tar.xz"
  tar -xf "$TMP_DIR/bibata.tar.xz" -C "$HOME_DIR/.local/share/icons/"
fi

# Inter & JetBrainsMono Nerd Font
if [[ ! -d "$HOME_DIR/.local/share/fonts/Inter" ]]; then
  echo "  -> Downloading Inter font..."
  INTER_URL=$(curl -fsSL https://api.github.com/repos/rsms/inter/releases/latest | grep '"browser_download_url"' | grep -i '\.zip"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$INTER_URL" -o "$TMP_DIR/Inter.zip"
  mkdir -p "$HOME_DIR/.local/share/fonts/Inter"
  unzip -qo "$TMP_DIR/Inter.zip" "extras/ttf/*" -d "$HOME_DIR/.local/share/fonts/Inter/" || unzip -qo "$TMP_DIR/Inter.zip" -d "$HOME_DIR/.local/share/fonts/Inter/"
fi

if [[ ! -d "$HOME_DIR/.local/share/fonts/JetBrainsMonoNerdFont" ]]; then
  echo "  -> Downloading JetBrainsMono Nerd Font..."
  JBM_URL=$(curl -fsSL https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | grep '"browser_download_url"' | grep 'JetBrainsMono\.tar\.xz"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$JBM_URL" -o "$TMP_DIR/JetBrainsMono.tar.xz"
  mkdir -p "$HOME_DIR/.local/share/fonts/JetBrainsMonoNerdFont"
  tar -xf "$TMP_DIR/JetBrainsMono.tar.xz" -C "$HOME_DIR/.local/share/fonts/JetBrainsMonoNerdFont"
fi
fc-cache -f >/dev/null 2>&1 || true

echo "[3/8] Installing Kitty, Starship, Fastfetch, eza, GitHub CLI & Antigravity CLI..."
if ! command -v kitty >/dev/null 2>&1 && [[ ! -x "$HOME_DIR/.local/kitty.app/bin/kitty" ]]; then
  curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n
fi
if [[ -x "$HOME_DIR/.local/kitty.app/bin/kitty" ]]; then
  ln -sf "$HOME_DIR/.local/kitty.app/bin/kitty" "$HOME_DIR/.local/bin/kitty"
  ln -sf "$HOME_DIR/.local/kitty.app/bin/kitten" "$HOME_DIR/.local/bin/kitten"
  ln -sf "$HOME_DIR/.local/kitty.app/bin/kitty" "$HOME_DIR/bin/kitty"
fi

if ! command -v starship >/dev/null 2>&1; then
  ST_URL=$(curl -fsSL https://api.github.com/repos/starship/starship/releases/latest | grep '"browser_download_url"' | grep 'x86_64-unknown-linux-musl\.tar\.gz"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$ST_URL" -o "$TMP_DIR/starship.tar.gz"
  tar -xzf "$TMP_DIR/starship.tar.gz" -C "$HOME_DIR/.local/bin" starship
  chmod +x "$HOME_DIR/.local/bin/starship"
  ln -sf "$HOME_DIR/.local/bin/starship" "$HOME_DIR/bin/starship"
fi

if ! command -v fastfetch >/dev/null 2>&1; then
  FF_URL=$(curl -fsSL https://api.github.com/repos/fastfetch-cli/fastfetch/releases/latest | grep '"browser_download_url"' | grep 'linux-amd64\.tar\.gz"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$FF_URL" -o "$TMP_DIR/fastfetch.tar.gz"
  tar -xzf "$TMP_DIR/fastfetch.tar.gz" -C "$TMP_DIR"
  find "$TMP_DIR" -path '*/bin/fastfetch' -type f -exec cp {} "$HOME_DIR/.local/bin/fastfetch" \;
  chmod +x "$HOME_DIR/.local/bin/fastfetch"
  ln -sf "$HOME_DIR/.local/bin/fastfetch" "$HOME_DIR/bin/fastfetch"
fi

if ! command -v eza >/dev/null 2>&1; then
  EZA_URL=$(curl -fsSL https://api.github.com/repos/eza-community/eza/releases/latest | grep '"browser_download_url"' | grep 'eza_x86_64-unknown-linux-musl\.tar\.gz"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$EZA_URL" -o "$TMP_DIR/eza.tar.gz"
  tar -xzf "$TMP_DIR/eza.tar.gz" -C "$TMP_DIR"
  find "$TMP_DIR" -name eza -type f -exec cp {} "$HOME_DIR/.local/bin/eza" \;
  chmod +x "$HOME_DIR/.local/bin/eza"
  ln -sf "$HOME_DIR/.local/bin/eza" "$HOME_DIR/bin/eza"
fi

if ! command -v gh >/dev/null 2>&1; then
  GH_URL=$(curl -fsSL https://api.github.com/repos/cli/cli/releases/latest | grep '"browser_download_url"' | grep 'linux_amd64\.tar\.gz"' | head -n 1 | cut -d'"' -f4)
  curl -fsSL "$GH_URL" -o "$TMP_DIR/gh.tar.gz"
  tar -xzf "$TMP_DIR/gh.tar.gz" -C "$TMP_DIR"
  find "$TMP_DIR" -path '*/bin/gh' -type f -exec cp {} "$HOME_DIR/.local/bin/gh" \;
  chmod +x "$HOME_DIR/.local/bin/gh"
  ln -sf "$HOME_DIR/.local/bin/gh" "$HOME_DIR/bin/gh"
fi

if ! command -v btop >/dev/null 2>&1; then
  BTOP_URL=$(curl -fsSL https://api.github.com/repos/aristocratos/btop/releases/latest | grep '"browser_download_url"' | grep -iE 'x86_64.*linux.*musl\.tar\.gz"' | head -n 1 | cut -d'"' -f4)
  if [[ -n "$BTOP_URL" ]]; then
    curl -fsSL "$BTOP_URL" -o "$TMP_DIR/btop.tar.gz"
    tar -xzf "$TMP_DIR/btop.tar.gz" -C "$TMP_DIR"
    find "$TMP_DIR" -path '*/bin/btop' -type f -exec cp {} "$HOME_DIR/.local/bin/btop" \;
    chmod +x "$HOME_DIR/.local/bin/btop"
    ln -sf "$HOME_DIR/.local/bin/btop" "$HOME_DIR/bin/btop"
  fi
fi

if ! command -v agy >/dev/null 2>&1 && [[ ! -x "$HOME_DIR/.local/bin/agy" ]]; then
  curl -fsSL https://antigravity.google/cli/install.sh | bash || true
  [[ -x "$HOME_DIR/.local/bin/agy" ]] && ln -sf "$HOME_DIR/.local/bin/agy" "$HOME_DIR/bin/agy"
fi

echo "[4/8] Installing Flatpak apps (LibreWolf, Moonlight, Steam)..."
if command -v flatpak >/dev/null 2>&1; then
  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  flatpak install --user -y --noninteractive flathub io.gitlab.librewolf-community || true
  flatpak install --user -y --noninteractive flathub com.moonlight_stream.Moonlight || true
  flatpak install --user -y --noninteractive flathub com.valvesoftware.Steam || true
  flatpak override --user \
    --filesystem=xdg-config/gtk-3.0:ro \
    --filesystem=xdg-config/gtk-4.0:ro \
    --filesystem=~/.themes:ro \
    --filesystem=~/.local/share/icons:ro \
    --env=GTK_THEME=Obsidian-Mono
else
  echo "  ! flatpak not installed; skipping LibreWolf, Moonlight, and Steam."
fi

echo "[5/8] Restoring dotfiles, custom scripts, desktop entries & helpers..."
cp "$REPO_DIR/config/gtk-3.0/gtk.css" "$HOME_DIR/.config/gtk-3.0/gtk.css"
cp "$REPO_DIR/config/gtk-3.0/gtk-dark.css" "$HOME_DIR/.config/gtk-3.0/gtk-dark.css"
cp "$REPO_DIR/config/gtk-3.0/gtk-light.css" "$HOME_DIR/.config/gtk-3.0/gtk-light.css"
cp "$REPO_DIR/config/gtk-3.0/settings.ini" "$HOME_DIR/.config/gtk-3.0/settings.ini"
cp "$REPO_DIR/config/gtk-4.0/settings.ini" "$HOME_DIR/.config/gtk-4.0/settings.ini"
cp "$REPO_DIR/config/gtkrc-2.0" "$HOME_DIR/.gtkrc-2.0"
cp "$REPO_DIR/config/starship-dark.toml" "$HOME_DIR/.config/starship-dark.toml"
cp "$REPO_DIR/config/starship-light.toml" "$HOME_DIR/.config/starship-light.toml"
ln -sf "$HOME_DIR/.config/starship-dark.toml" "$HOME_DIR/.config/starship.toml"
cp "$REPO_DIR/config/kitty/theme-dark.conf" "$HOME_DIR/.config/kitty/theme-dark.conf"
cp "$REPO_DIR/config/kitty/theme-light.conf" "$HOME_DIR/.config/kitty/theme-light.conf"
ln -sf "$HOME_DIR/.config/kitty/theme-dark.conf" "$HOME_DIR/.config/kitty/theme.conf"
cp "$REPO_DIR/config/fastfetch/goddess-hana-portrait.png" "$HOME_DIR/.config/fastfetch/"
cp "$REPO_DIR/config/fastfetch/goddess-hana-portrait-light.png" "$HOME_DIR/.config/fastfetch/"
cp "$REPO_DIR/config/fastfetch/anime-logo.txt" "$HOME_DIR/.config/fastfetch/"
cp "$REPO_DIR/config/xfce4/panel/whiskermenu-7.rc" "$HOME_DIR/.config/xfce4/panel/"
cp "$REPO_DIR/config/xfce4/helpers.rc" "$HOME_DIR/.config/xfce4/"
cp "$REPO_DIR/config/xfce4/terminal/terminalrc" "$HOME_DIR/.config/xfce4/terminal/"
cp "$REPO_DIR/config/autostart/"*.desktop "$HOME_DIR/.config/autostart/" 2>/dev/null || true
cp "$REPO_DIR/config/antigravity-cli/settings.json" "$HOME_DIR/.gemini/antigravity-cli/settings.json"
echo "dark" > "$HOME_DIR/.config/obsidian-theme-mode"

render_template "$REPO_DIR/config/kitty/kitty.conf" "$HOME_DIR/.config/kitty/kitty.conf"
render_template "$REPO_DIR/config/fastfetch/config-dark.jsonc" "$HOME_DIR/.config/fastfetch/config-dark.jsonc"
render_template "$REPO_DIR/config/fastfetch/config-light.jsonc" "$HOME_DIR/.config/fastfetch/config-light.jsonc"
ln -sf "$HOME_DIR/.config/fastfetch/config-dark.jsonc" "$HOME_DIR/.config/fastfetch/config.jsonc"
render_template "$REPO_DIR/docs/hyprland-keybinds.csv" "$HOME_DIR/Documents/hyprland-keybinds.csv"
render_template "$REPO_DIR/shell/bashrc" "$HOME_DIR/.bashrc"
render_template "$REPO_DIR/shell/zshrc" "$HOME_DIR/.zshrc"

for script in spotlight-search keybinds-cheatsheet kitty-admin connectivity-center pair-ps5-controller toggle-theme apply-boot-and-login-rice.sh librewolf moonlight steam; do
  render_template "$REPO_DIR/bin/$script" "$HOME_DIR/bin/$script"
  chmod +x "$HOME_DIR/bin/$script"
done

mkdir -p "$HOME_DIR/.config/btop/themes"
cp "$REPO_DIR/config/btop/btop.conf" "$HOME_DIR/.config/btop/"
cp "$REPO_DIR/config/btop/themes/obsidian-mono.theme" "$HOME_DIR/.config/btop/themes/"
cp "$REPO_DIR/config/btop/themes/ivory-mono.theme" "$HOME_DIR/.config/btop/themes/"

for d in spotlight-search.desktop keybinds-cheatsheet.desktop kitty.desktop antigravity.desktop task-manager.desktop connectivity-center.desktop toggle-theme.desktop; do
  render_template "$REPO_DIR/local/share/applications/$d" "$HOME_DIR/.local/share/applications/$d"
done
render_template "$REPO_DIR/local/share/xfce4/helpers/kitty.desktop" "$HOME_DIR/.local/share/xfce4/helpers/kitty.desktop"
cp "$REPO_DIR/local/share/xfce4/helpers/librewolf.desktop" "$HOME_DIR/.local/share/xfce4/helpers/librewolf.desktop"
ln -sf "$HOME_DIR/.local/share/xfce4/helpers/librewolf.desktop" "$HOME_DIR/.local/share/xfce4/helpers/io.gitlab.librewolf-community.desktop"
update-desktop-database "$HOME_DIR/.local/share/applications" 2>/dev/null || true

echo "[6/8] Applying dark mode, LibreWolf default browser, and XFCE appearance..."
if command -v gsettings >/dev/null 2>&1; then
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
  gsettings set org.gnome.desktop.interface gtk-theme 'Obsidian-Mono' || true
  gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || true
  gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic' || true
  gsettings set org.gnome.desktop.interface font-name 'Inter 10' || true
  gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10' || true
fi

if command -v xdg-settings >/dev/null 2>&1 && [[ -e "$HOME_DIR/.local/share/flatpak/exports/share/applications/io.gitlab.librewolf-community.desktop" ]]; then
  xdg-settings set default-web-browser io.gitlab.librewolf-community.desktop || true
  xdg-mime default io.gitlab.librewolf-community.desktop x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml || true
fi

if command -v xfconf-query >/dev/null 2>&1 && [[ -n "${DISPLAY:-}" ]]; then
  echo "[7/8] Configuring XFCE desktop, panels, compositor & Hyprland-style keybinds..."
  # xsettings
  xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "Obsidian-Mono"
  xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "Papirus-Dark"
  xfconf-query -c xsettings -p /Gtk/CursorThemeName -n -t string -s "Bibata-Modern-Classic"
  xfconf-query -c xsettings -p /Gtk/CursorThemeSize -n -t int -s 24
  xfconf-query -c xsettings -p /Gtk/FontName -n -t string -s "Inter 10"
  xfconf-query -c xsettings -p /Gtk/MonospaceFontName -n -t string -s "JetBrainsMono Nerd Font 10"
  xfconf-query -c xsettings -p /Xft/Antialias -n -t int -s 1
  xfconf-query -c xsettings -p /Xft/Hinting -n -t int -s 1
  xfconf-query -c xsettings -p /Xft/HintStyle -n -t string -s "hintslight"
  xfconf-query -c xsettings -p /Xft/RGBA -n -t string -s "rgb"

  # xfwm4 (100% solid, lightweight flat OLED look)
  xfconf-query -c xfwm4 -p /general/theme -n -t string -s "Obsidian-Mono"
  xfconf-query -c xfwm4 -p /general/title_font -n -t string -s "Inter SemiBold 9"
  xfconf-query -c xfwm4 -p /general/title_alignment -n -t string -s "center"
  xfconf-query -c xfwm4 -p /general/button_layout -n -t string -s "|HMC"
  xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
  xfconf-query -c xfwm4 -p /general/frame_opacity -n -t int -s 100
  xfconf-query -c xfwm4 -p /general/inactive_opacity -n -t int -s 100
  xfconf-query -c xfwm4 -p /general/move_opacity -n -t int -s 100
  xfconf-query -c xfwm4 -p /general/resize_opacity -n -t int -s 100
  xfconf-query -c xfwm4 -p /general/popup_opacity -n -t int -s 100
  xfconf-query -c xfwm4 -p /general/show_frame_shadow -n -t bool -s false
  xfconf-query -c xfwm4 -p /general/show_dock_shadow -n -t bool -s false
  xfconf-query -c xfwm4 -p /general/show_popup_shadow -n -t bool -s false
  xfconf-query -c xfwm4 -p /general/zoom_desktop -n -t bool -s false
  xfconf-query -c xfwm4 -p /general/zoom_pointer -n -t bool -s false
  xfconf-query -c xfwm4 -p /general/cycle_preview -n -t bool -s false
  xfconf-query -c xfwm4 -p /general/workspace_count -n -t int -s 4
  xfconf-query -c xfwm4 -p /general/workspace_names -n -a -t string -s "1" -t string -s "2" -t string -s "3" -t string -s "4"

  # Wallpaper across all connected monitors/workspaces
  WALL="$HOME_DIR/Pictures/Wallpapers/goddess-hana-butterflies.png"
  for prop in $(xfconf-query -c xfce4-desktop -l | grep -E 'last-image$|image-path$'); do
    xfconf-query -c xfce4-desktop -p "$prop" -s "$WALL"
  done
  for sprop in $(xfconf-query -c xfce4-desktop -l | grep -E 'image-style$'); do
    xfconf-query -c xfce4-desktop -p "$sprop" -s 5
  done
  xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-home -n -t bool -s false
  xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-filesystem -n -t bool -s false
  xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-trash -n -t bool -s false
  xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-removable -n -t bool -s false

  # Notifications, Thunar & Lock screen
  xfconf-query -c thunar -p /last-menubar-visible -n -t bool -s false
  xfconf-query -c thunar -p /last-location-bar -n -t string -s "ThunarLocationButtons"
  xfconf-query -c thunar -p /last-statusbar-visible -n -t bool -s true
  xfconf-query -c thunar -p /last-side-pane -n -t string -s "ThunarShortcutsPane"
  xfconf-query -c thunar -p /last-separator-position -n -t int -s 185
  xfconf-query -c thunar -p /last-icon-view-zoom-level -n -t string -s "THUNAR_ZOOM_LEVEL_100_PERCENT"
  xfconf-query -c thunar -p /misc-middle-click-in-tab -n -t bool -s true
  xfconf-query -c thunar -p /misc-open-new-window-as-tab -n -t bool -s true
  xfconf-query -c thunar -p /misc-full-path-in-tab-title -n -t bool -s false
  xfconf-query -c thunar -p /misc-show-delete-action -n -t bool -s true
  xfconf-query -c thunar -p /misc-date-style -n -t string -s "THUNAR_DATE_STYLE_SHORT"

  xfconf-query -c xfce4-notifyd -p /initial-opacity -n -t double -s 1.0
  xfconf-query -c xfce4-notifyd -p /expire-timeout -n -t int -s 5
  xfconf-query -c xfce4-notifyd -p /notify-location -n -t uint -s 2
  xfconf-query -c xfce4-session -p /general/LockCommand -n -t string -s "dm-tool lock"

  # Panel 1 (Flush borderless flat top bar) + Panel 2 (Auto-hiding bottom dock)
  xfconf-query -c xfce4-panel -p /panels -n -a -t int -s 1 -t int -s 2
  xfconf-query -c xfce4-panel -p /panels/dark-mode -n -t bool -s true
  xfconf-query -c xfce4-panel -p /panels/panel-1/length -n -t uint -s 100
  xfconf-query -c xfce4-panel -p /panels/panel-1/size -n -t uint -s 34
  xfconf-query -c xfce4-panel -p /panels/panel-1/icon-size -n -t uint -s 18
  xfconf-query -c xfce4-panel -p /panels/panel-1/background-style -n -t uint -s 0
  xfconf-query -c xfce4-panel -p /panels/panel-1/position -n -t string -s "p=9;x=683;y=17"
  xfconf-query -c xfce4-panel -p /panels/panel-1/position-locked -n -t bool -s true
  xfconf-query -c xfce4-panel -p /panels/panel-1/enable-struts -n -t bool -s true
  mkdir -p "$HOME_DIR/.config/xfce4/panel/launcher-16"
  cp "$HOME_DIR/.local/share/applications/connectivity-center.desktop" "$HOME_DIR/.config/xfce4/panel/launcher-16/connectivity.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-16 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-16/items -n -a -t string -s "connectivity.desktop"
  xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -n -a \
    -t int -s 7 -t int -s 4 -t int -s 2 -t int -s 3 -t int -s 12 -t int -s 15 -t int -s 6 -t int -s 16 -t int -s 8 -t int -s 9
  xfconf-query -c xfce4-panel -p /plugins/plugin-15 -n -t string -s "separator"
  xfconf-query -c xfce4-panel -p /plugins/plugin-15/expand -n -t bool -s true
  xfconf-query -c xfce4-panel -p /plugins/plugin-15/style -n -t uint -s 0
  xfconf-query -c xfce4-panel -p /plugins/plugin-4/rows -n -t uint -s 1
  xfconf-query -c xfce4-panel -p /plugins/plugin-4/miniature-view -n -t bool -s false
  xfconf-query -c xfce4-panel -p /plugins/plugin-4/numbering -n -t bool -s false
  xfconf-query -c xfce4-panel -p /plugins/plugin-12/digital-layout -n -t uint -s 3
  xfconf-query -c xfce4-panel -p /plugins/plugin-12/digital-time-format -n -t string -s "%a %b %d  •  %I:%M %p"
  xfconf-query -c xfce4-panel -p /plugins/plugin-12/digital-time-font -n -t string -s "Inter SemiBold 9.5"

  # Dock launchers
  for id in 20 21 22 23 24 25 26; do mkdir -p "$HOME_DIR/.config/xfce4/panel/launcher-$id"; done
  [[ -e "$HOME_DIR/.local/share/flatpak/exports/share/applications/io.gitlab.librewolf-community.desktop" ]] && cp -L "$HOME_DIR/.local/share/flatpak/exports/share/applications/io.gitlab.librewolf-community.desktop" "$HOME_DIR/.config/xfce4/panel/launcher-20/librewolf.desktop"
  cp "$HOME_DIR/.local/share/applications/kitty.desktop" "$HOME_DIR/.config/xfce4/panel/launcher-21/kitty.desktop"
  cp /usr/share/applications/thunar.desktop "$HOME_DIR/.config/xfce4/panel/launcher-22/thunar.desktop" 2>/dev/null || true
  cp /usr/share/applications/xfce-settings-manager.desktop "$HOME_DIR/.config/xfce4/panel/launcher-23/settings.desktop" 2>/dev/null || true
  cp "$HOME_DIR/.local/share/applications/antigravity.desktop" "$HOME_DIR/.config/xfce4/panel/launcher-24/antigravity.desktop"
  [[ -e "$HOME_DIR/.local/share/flatpak/exports/share/applications/com.moonlight_stream.Moonlight.desktop" ]] && cp -L "$HOME_DIR/.local/share/flatpak/exports/share/applications/com.moonlight_stream.Moonlight.desktop" "$HOME_DIR/.config/xfce4/panel/launcher-25/moonlight.desktop"
  [[ -e "$HOME_DIR/.local/share/flatpak/exports/share/applications/com.valvesoftware.Steam.desktop" ]] && cp -L "$HOME_DIR/.local/share/flatpak/exports/share/applications/com.valvesoftware.Steam.desktop" "$HOME_DIR/.config/xfce4/panel/launcher-26/steam.desktop"

  xfconf-query -c xfce4-panel -p /panels/panel-2/position -n -t string -s "p=10;x=683;y=740"
  xfconf-query -c xfce4-panel -p /panels/panel-2/position-locked -n -t bool -s true
  xfconf-query -c xfce4-panel -p /panels/panel-2/length -n -t uint -s 1
  xfconf-query -c xfce4-panel -p /panels/panel-2/length-adjust -n -t bool -s true
  xfconf-query -c xfce4-panel -p /panels/panel-2/size -n -t uint -s 46
  xfconf-query -c xfce4-panel -p /panels/panel-2/icon-size -n -t uint -s 30
  xfconf-query -c xfce4-panel -p /panels/panel-2/autohide-behavior -n -t uint -s 1
  xfconf-query -c xfce4-panel -p /panels/panel-2/background-style -n -t uint -s 0
  xfconf-query -c xfce4-panel -p /panels/panel-2/enable-struts -n -t bool -s false
  xfconf-query -c xfce4-panel -p /panels/panel-2/plugin-ids -n -a -t int -s 20 -t int -s 24 -t int -s 25 -t int -s 26 -t int -s 21 -t int -s 22 -t int -s 23
  xfconf-query -c xfce4-panel -p /plugins/plugin-20 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-20/items -n -a -t string -s "librewolf.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-21 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-21/items -n -a -t string -s "kitty.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-22 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-22/items -n -a -t string -s "thunar.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-23 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-23/items -n -a -t string -s "settings.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-24 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-24/items -n -a -t string -s "antigravity.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-25 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-25/items -n -a -t string -s "moonlight.desktop"
  xfconf-query -c xfce4-panel -p /plugins/plugin-26 -n -t string -s "launcher"
  xfconf-query -c xfce4-panel -p /plugins/plugin-26/items -n -a -t string -s "steam.desktop"

  # Hyprland-style keyboard shortcuts
  xfconf-query -c xfce4-keyboard-shortcuts -p /commands/custom/override -n -t bool -s true
  xfconf-query -c xfce4-keyboard-shortcuts -p /xfwm4/custom/override -n -t bool -s true
  xfconf-query -c xfce4-keyboard-shortcuts -p /commands/custom/Super_L -r 2>/dev/null || true
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>space' -r 2>/dev/null || true
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>slash' -n -t string -s "$HOME_DIR/bin/keybinds-cheatsheet"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Shift><Super>question' -n -t string -s "$HOME_DIR/bin/keybinds-cheatsheet"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>Return' -n -t string -s "$HOME_DIR/.local/bin/kitty --start-as=maximized"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Shift><Super>Return' -n -t string -s "$HOME_DIR/.local/bin/kitty --start-as=maximized $HOME_DIR/bin/kitty-admin"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>c' -n -t string -s "$HOME_DIR/.local/opt/Antigravity/antigravity"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>b' -n -t string -s 'exo-open --launch WebBrowser'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>e' -n -t string -s 'thunar'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>r' -n -t string -s "$HOME_DIR/bin/spotlight-search"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Shift><Super>t' -n -t string -s "$HOME_DIR/bin/toggle-theme"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>n' -n -t string -s "$HOME_DIR/bin/connectivity-center"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>l' -n -t string -s 'dm-tool lock'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>m' -n -t string -s 'xfce4-session-logout'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Shift><Super>s' -n -t string -s 'xfce4-screenshooter -r'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Primary><Shift>m' -n -t string -s "$HOME_DIR/.local/bin/kitty --start-as=maximized --title=TaskManager $HOME_DIR/.local/bin/btop"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Shift><Super>m' -n -t string -s "$HOME_DIR/.local/bin/kitty --start-as=maximized --title=TaskManager $HOME_DIR/.local/bin/btop"
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Shift><Super>x' -n -t string -s 'xkill'

  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>q' -n -t string -s 'close_window_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>f' -n -t string -s 'fullscreen_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>v' -n -t string -s 'maximize_window_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>p' -n -t string -s 'stick_window_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>t' -n -t string -s 'above_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>h' -n -t string -s 'hide_window_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>d' -n -t string -s 'show_desktop_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>Tab' -n -t string -s 'cycle_windows_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>Left' -n -t string -s 'tile_left_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>Right' -n -t string -s 'tile_right_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>Up' -n -t string -s 'tile_up_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>Down' -n -t string -s 'tile_down_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>Left' -n -t string -s 'tile_up_left_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>Right' -n -t string -s 'tile_up_right_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Primary><Super>Left' -n -t string -s 'tile_down_left_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Primary><Super>Right' -n -t string -s 'tile_down_right_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>1' -n -t string -s 'workspace_1_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>2' -n -t string -s 'workspace_2_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>3' -n -t string -s 'workspace_3_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>4' -n -t string -s 'workspace_4_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>exclam' -n -t string -s 'move_window_workspace_1_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>at' -n -t string -s 'move_window_workspace_2_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>numbersign' -n -t string -s 'move_window_workspace_3_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>dollar' -n -t string -s 'move_window_workspace_4_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>bracketleft' -n -t string -s 'left_workspace_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>bracketright' -n -t string -s 'right_workspace_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>braceleft' -n -t string -s 'move_window_left_workspace_key'
  xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Shift><Super>braceright' -n -t string -s 'move_window_right_workspace_key'

  xfce4-panel -r || true
  xfdesktop --reload || true
fi

echo "[8/8] Done!"
echo ""
echo "Optional system-level steps:"
echo "  1. Silent GRUB + Goddess Hana LightDM login screen:"
echo "       sudo ~/bin/apply-boot-and-login-rice.sh"
echo "  2. Install Antigravity Desktop App (extract to ~/.local/opt/Antigravity):"
echo "       https://antigravity.google/download"
