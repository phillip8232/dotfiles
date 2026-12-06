<div align="center">

# Obsidian Mono × Goddess Hana

![XFCE](https://img.shields.io/badge/DE-XFCE_4.18-111114?style=flat-square&logo=xfce&logoColor=f4f4f5)
![Theme](https://img.shields.io/badge/Theme-Obsidian--Mono_(2.2KB)-111114?style=flat-square&logoColor=f4f4f5)
![Terminal](https://img.shields.io/badge/Terminal-Kitty_+_Starship_+_Fastfetch-111114?style=flat-square&logoColor=f4f4f5)
![Browser](https://img.shields.io/badge/Browser-LibreWolf-111114?style=flat-square&logoColor=f4f4f5)

<br>

### Desktop — Dark & Light (`Super + Shift + T`)
<table>
  <tr>
    <td align="center"><b>Obsidian-Mono (Dark)</b></td>
    <td align="center"><b>Ivory-Mono (Light)</b></td>
  </tr>
  <tr>
    <td><img src="screenshots/desktop.png" alt="Dark Desktop" /></td>
    <td><img src="screenshots/desktop-light.png" alt="Light Desktop" /></td>
  </tr>
</table>

### Terminal (`Super + Enter`)
![Terminal](screenshots/terminal.png)

### File Manager (`Super + E`)
![File Manager](screenshots/files.png)

<table>
  <tr>
    <td align="center"><b>Spotlight Search (<code>Super + R</code>)</b></td>
    <td align="center"><b>Keybinds Cheatsheet (<code>Super + /</code>)</b></td>
  </tr>
  <tr>
    <td><img src="screenshots/spotlight.png" alt="Spotlight Search" /></td>
    <td><img src="screenshots/keybinds.png" alt="Keybinds Cheatsheet" /></td>
  </tr>
</table>

</div>

---

## Install

```bash
git clone https://github.com/phillip8232/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

### Optional — Silent GRUB & Lock/Login Screen
```bash
sudo ~/bin/apply-boot-and-login-rice.sh
```

---

## Keybinds

| Shortcut | Action |
| :--- | :--- |
| `Super + R` | Spotlight App & File Search (`Shift + Enter` reveals in Thunar) |
| `Super + /` | Keybinds Cheatsheet |
| `Super + Enter` | Maximized Kitty Terminal |
| `Super + Shift + Enter` | Admin Kitty Terminal (`sudo -v`) |
| `Super + B` | LibreWolf Browser |
| `Super + E` | Thunar File Manager |
| `Super + C` | Antigravity |
| `Super + Q` | Close Window |
| `Super + F` / `Super + V` | Fullscreen / Maximize |
| `Super + Arrows` | Tile Half (`Shift`/`Ctrl` + `Left`/`Right` for quarters) |
| `Super + 1..4` / `Shift + 1..4` | Switch / Move Window to Workspace 1–4 |
| `Super + Shift + T` | Toggle Dark / Light Mode (`Obsidian-Mono` ↔ `Ivory-Mono`) |
| `Super + N` | Connectivity Center (Wi-Fi, Bluetooth & PS5 Pairing) |
| `Ctrl + Shift + M` | Task Manager (`btop`) |
| `Super + L` / `Super + M` | Lock Screen / Logout |
| `Super + Shift + S` | Region Screenshot |
| `Ctrl + Shift + A` / `O` *(Kitty)* | Antigravity CLI (`agy`) Tab / Split |
