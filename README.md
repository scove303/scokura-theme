# 🌸 scokura-theme ⛩️

`scokura-theme` (scove + sakura) is a beautiful, cute, and minimalist Japanese Sakura-themed terminal setup. It features a custom pastel color scheme, a dynamic random catgirl ASCII logo generator, and a custom folder hierarchy visualizer. Designed to work seamlessly on **Windows** (PowerShell, CMD, Git Bash) and **Arch Linux** (Bash, Zsh).

---

## ✨ Features
*   🌸 **Sakura Pastel Color Scheme:** Relaxing custom palette featuring dark cherry/lavender backgrounds with soft pink, lavender, and white accents.
*   🐾 **Dynamic Catgirl ASCII Art:** Automatically selects one of 5 different cute catgirl ASCII logos every time you open your terminal.
*   ⛩️ **`lt` (List-Tree) Command:** A custom directory visualizer using standard Japanese Zenkaku symbols (`☖` for folders, `⛩️` for git root, `✿` for configs) ensuring 100% font rendering support.
*   💎 **Glassmorphic Acrylic Transparency:** Styled with a subtle 15% opacity Sakura vector branch background.

---

## 🚀 Installation

### 💻 Windows Setup (PowerShell, CMD, Git Bash)
Open a PowerShell terminal and run:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; .\install.ps1
```

### ❄️ Arch Linux Setup (Bash, Zsh)
Make the installer script executable and run it:
```bash
chmod +x ./install.sh
./install.sh
```

---

## 🛠️ Manual Settings (For Best Aesthetics)

### 🔤 Font Configuration
The theme relies on combining **KaoriGel** (for cute text) and **FiraCode Nerd Font** (for icons/fallback). 

#### 🗔 Windows Terminal:
Open Terminal Settings (`Ctrl + ,`) -> **Defaults** -> **Appearance**, and set the **Font face** to:
```text
KaoriGel, FiraCode Nerd Font
```

#### 💻 VS Code:
Open Settings (`Ctrl + ,`), search for `Terminal Integrated Font Family`, and set it to:
```json
"terminal.integrated.fontFamily": "KaoriGel, 'FiraCode Nerd Font'"
```

#### 🐱 Kitty (Linux):
Add this to your `~/.config/kitty/kitty.conf`:
```conf
font_family      KaoriGel
bold_font        KaoriGelBold
font_size        11.0
symbol_map U+E0A0-U+E0A3,U+E0C0-U+E0C7,U+F000-U+F2E0 FiraCode Nerd Font
```

---

## 📂 How to Use

### 🐾 Random Logo
Simply open a new tab or terminal window! A different catgirl ASCII art will load next to your system information on each start.

### ⛩️ `lt` Directory Tree
Type **`lt`** to visualize your current folder hierarchy. You can also specify folder paths and depths:
```powershell
lt -Path .\src -Depth 1
```

---

*Co-created with love by scove & Antigravity (Advanced Agentic Coding at Google DeepMind)* 🌸✨
