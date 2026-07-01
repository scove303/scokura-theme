#!/bin/bash
# scokura-theme installer for Arch Linux
# Co-created by scove & Antigravity

set -e

echo -e "\e[35m🌸 Starting scokura-theme installation for Arch Linux...\e[0m"

# 1. Install packages via pacman
echo -e "\e[36mInstalling required packages (oh-my-posh, fastfetch, ttf-fira-code-nerd, zoxide, fzf, cmatrix, cbonsai)...\e[0m"
sudo pacman -S --needed --noconfirm oh-my-posh fastfetch ttf-fira-code-nerd zoxide fzf cmatrix cbonsai

# 2. Install custom fonts (KaoriGel & CatgirlSystemFont)
echo -e "\e[36mInstalling custom fonts...\e[0m"
FONT_DIR="$HOME/.local/share/fonts/scokura"
mkdir -p "$FONT_DIR"
cp ./fonts/*.ttf "$FONT_DIR/"
fc-cache -fv

# 3. Create Fastfetch Config Directory
echo -e "\e[36mCopying fastfetch configuration...\e[0m"
FF_DIR="$HOME/.config/fastfetch"
mkdir -p "$FF_DIR/art"
cp ./fastfetch/config.jsonc "$FF_DIR/"
cp ./fastfetch/art/*.txt "$FF_DIR/art/"
cp ./fastfetch/art/catgirl1.txt "$FF_DIR/catgirl.txt"

# 4. Copy OMP Config, Wallpapers, and Animations
echo -e "\e[36mCopying Oh My Posh configuration, wallpapers, & animations...\e[0m"
OMP_DIR="$HOME/.config/oh-my-posh"
mkdir -p "$OMP_DIR/backgrounds"
cp ./scokura.omp.json "$OMP_DIR/"
cp ./backgrounds/*.jpg "$OMP_DIR/backgrounds/"
cp "$OMP_DIR/backgrounds/bg1.jpg" "$OMP_DIR/sakura_bg.jpg"
cp ./cbonsai.py "$OMP_DIR/"
cp ./matrix.py "$OMP_DIR/"
cp ./cbontrix.py "$OMP_DIR/"

# 5. Helper function to append shell configurations
configure_shell() {
    local rc_file="$1"
    local shell_name="$2"
    
    if [ -f "$rc_file" ]; then
        echo -e "\e[36mConfiguring $shell_name ($rc_file)...\e[0m"
        
        # Remove old configs if they exist
        sed -i '/# SCOKURA-THEME START/,/# SCOKURA-THEME END/d' "$rc_file"
        
        cat << 'EOF' >> "$rc_file"
# SCOKURA-THEME START
clear

# 1. Randomize fastfetch logo
art_dir="$HOME/.config/fastfetch/art"
if [ -d "$art_dir" ]; then
    files=("$art_dir"/*.txt)
    if [ ${#files[@]} -gt 0 ]; then
        random_file="${files[RANDOM % ${#files[@]}]}"
        cp "$random_file" "$HOME/.config/fastfetch/catgirl.txt"
    fi
fi

# 2. Randomize background wallpaper
bg_dir="$HOME/.config/oh-my-posh/backgrounds"
if [ -d "$bg_dir" ]; then
    bgs=("$bg_dir"/*.jpg)
    if [ ${#bgs[@]} -gt 0 ]; then
        random_bg="${bgs[RANDOM % ${#bgs[@]}]}"
        cp "$random_bg" "$HOME/.config/oh-my-posh/sakura_bg.jpg"
    fi
fi

if command -v fastfetch &> /dev/null; then
    fastfetch
fi

# Dynamic Random Greetings
greetings=(
    "おかえり、scoveちゃん！今日も頑張ろうね！ 🌸"
    "Hello scove-chan! Have a wonderful day of coding! ✧( ☌ - ☌ )"
    "Nya~ Welcome back! You are doing amazing! 🐾"
    "Keep coding, keep shining! (◕‿◕✿)"
    "🌸 Cherry blossoms are blooming, and so is your code! ⛩️"
    "Ganbare! You've got this! ( •̀ 🐳 •́ )"
)
random_greeting=${greetings[$RANDOM % ${#greetings[@]}]}
echo -e "\n\e[35m$random_greeting\e[0m\n"

# Custom Git & Utility Shortcuts
gac() {
    git add .
    git commit -m "${1:-cute commit 🌸}"
}
alias gpush="git push"
alias gst="git status"
alias glog="git log -n 10 --oneline"
alias weather="curl -s wttr.in?m"

# Zen clear
c() {
    clear
    echo -e "\n  ⛩️  Cherry blossoms are blooming... 🌸\n"
}
alias clear="c"

# Bonsai & Matrix animations (C-compiled versions)
alias cbonsai="cbonsai"
alias matrix="cmatrix -C magenta"

# cbontrix fallback wrapper using Python overlay
cbontrix() {
    python3 "$HOME/.config/oh-my-posh/cbontrix.py"
}

# Initialize zoxide and fzf
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init bash)"
fi
if command -v fzf &> /dev/null; then
    eval "$(fzf --bash)"
fi
EOF
        
        if [ "$shell_name" == "bash" ]; then
            echo 'eval "$(oh-my-posh init bash --config "$HOME/.config/oh-my-posh/scokura.omp.json")"' >> "$rc_file"
        elif [ "$shell_name" == "zsh" ]; then
            echo 'eval "$(oh-my-posh init zsh --config "$HOME/.config/oh-my-posh/scokura.omp.json")"' >> "$rc_file"
        fi
        
        echo "# SCOKURA-THEME END" >> "$rc_file"
        
        echo -e "\e[32mSuccessfully configured $shell_name!\e[0m"
    fi
}

configure_shell "$HOME/.bashrc" "bash"
configure_shell "$HOME/.zshrc" "zsh"

echo -e "\e[35m🌸 scokura-theme installed successfully!\e[0m"
echo -e "\e[33m👉 Make sure to configure your terminal emulator (e.g. Kitty, Alacritty) to use 'KaoriGel, FiraCode Nerd Font' as the font family!\e[0m"
