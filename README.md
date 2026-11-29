# Obsidian Monochrome + Goddess Hana XFCE Dotfiles

A lightweight, solid **Obsidian & Halo White** monochrome XFCE desktop rice featuring **Goddess Hana (halo & butterflies)**, **Hyprland-style keybinds**, a custom **macOS Spotlight-style app & file search**, a **Kitty + Fastfetch + Starship** anime terminal, and **Ladybird / Moonlight / Steam / Antigravity CLI**.

## Highlights
- **Ultra-Lightweight Solid Theme (`Obsidian-Mono`)**: 2.2 KB CSS built on GTK's compiled `Adwaita-dark` engine + solid OLED black `xfwm4` borders (zero transparency everywhere except Kitty terminal).
- **Icons, Cursors & Fonts**: `Papirus-Dark` (monochrome white folders), `Bibata-Modern-Classic` cursors, `Inter`, and `JetBrainsMono Nerd Font`.
- **Flat, Borderless Top Bar & Auto-Hiding Bottom Dock**: Flush full-width top bar with zero borders/rounding and minimal RAM overhead.
- **Kitty Terminal (`0.86` translucency)**: Native HD **Goddess Hana** portrait in Fastfetch (`kitty-direct`), monochrome Starship powerline prompt, `eza` icon listings, and Antigravity CLI (`agy`) keybinds.
- **Custom GTK3 Tools**:
  - **`Super + R`** — Spotlight-style app, file, folder, calculator, web, and shell launcher (`bin/spotlight-search`).
  - **`Super + /`** — Searchable keybinds spreadsheet viewer (`bin/keybinds-cheatsheet`).
- **Apps Installed via User Flatpak**: **Ladybird Browser** (set as default browser), **Moonlight**, and **Steam**.

## Install on a New Laptop
```bash
git clone https://github.com/phillip8232/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

### Optional: Silent GRUB & Riced LightDM Login/Lock Screen
```bash
sudo ~/bin/apply-boot-and-login-rice.sh
```

## Keybinds Quick Reference (`Super + /` anytime)
| Keybind | Action |
| :--- | :--- |
| `Super + R` | Spotlight App & File Search |
| `Super + /` | Toggle Keybinds Spreadsheet |
| `Super + Return` | Maximized Kitty Terminal |
| `Super + Shift + Return` | Admin Kitty Terminal (`sudo -v`) |
| `Super + C` | Open Antigravity |
| `Super + B` | Open Default Browser (Ladybird) |
| `Super + E` | Open File Manager (Thunar) |
| `Super + Q` | Close Active Window |
| `Super + F` / `Super + V` | Fullscreen / Maximize |
| `Super + Arrows` | Tile Left / Right / Up / Down |
| `Super + 1..4` / `Shift + 1..4` | Switch / Move Window to Workspace 1–4 |
| `Super + L` / `Super + M` | Lock Screen / Logout Dialog |
| `Ctrl + Shift + A` / `O` *(in Kitty)* | Launch Antigravity CLI (`agy`) Tab / Split |
