#!/bin/bash
# scokura-theme uninstaller for Arch Linux
# Co-created by scove & Antigravity

set -e

echo -e "\e[35m🌸 Starting scokura-theme uninstallation for Arch Linux...\e[0m"

# 1. Clean up shell configurations
clean_shell_config() {
    local rc_file="$1"
    local shell_name="$2"
    
    if [ -f "$rc_file" ]; then
        echo -e "\e[36mCleaning $shell_name ($rc_file)...\e[0m"
        sed -i '/# SCOKURA-THEME START/,/# SCOKURA-THEME END/d' "$rc_file"
        echo -e "\e[32mSuccessfully cleaned $shell_name!\e[0m"
    fi
}

clean_shell_config "$HOME/.bashrc" "bash"
clean_shell_config "$HOME/.zshrc" "zsh"

# 2. Clean up config directories
echo -e "\e[36mCleaning configuration directories...\e[0m"
rm -rf "$HOME/.config/oh-my-posh"
rm -rf "$HOME/.config/fastfetch/art"
rm -f "$HOME/.config/fastfetch/config.jsonc"
rm -f "$HOME/.config/fastfetch/catgirl.txt"

# 3. Clean up custom fonts
echo -e "\e[36mCleaning custom fonts...\e[0m"
rm -rf "$HOME/.local/share/fonts/scokura"
fc-cache -fv

echo -e "\e[35m🌸 scokura-theme uninstalled successfully! Everything is back to defaults.\e[0m"
