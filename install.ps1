# scokura-theme installer for Windows
# Co-created by scove & Antigravity

$ErrorActionPreference = "Stop"

Write-Host "🌸 Starting scokura-theme installation..." -ForegroundColor Magenta

# 1. Install Oh My Posh via Winget
if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Oh My Posh..." -ForegroundColor Cyan
    winget install JanDeDobbeleer.OhMyPosh -s winget --accept-source-agreements --accept-package-agreements | Out-Null
} else {
    Write-Host "Oh My Posh is already installed." -ForegroundColor Green
}

# 2. Install Fastfetch via Winget
if (-not (Get-Command fastfetch -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Fastfetch..." -ForegroundColor Cyan
    winget install Fastfetch-cli.Fastfetch -s winget --accept-source-agreements --accept-package-agreements | Out-Null
} else {
    Write-Host "Fastfetch is already installed." -ForegroundColor Green
}

# Install Zoxide via Winget
if (-not (Get-Command zoxide -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Zoxide..." -ForegroundColor Cyan
    winget install ajeetdsouza.zoxide -s winget --accept-source-agreements --accept-package-agreements | Out-Null
} else {
    Write-Host "Zoxide is already installed." -ForegroundColor Green
}

# Install Fzf via Winget
if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Fzf..." -ForegroundColor Cyan
    winget install junegunn.fzf -s winget --accept-source-agreements --accept-package-agreements | Out-Null
} else {
    Write-Host "Fzf is already installed." -ForegroundColor Green
}

# Install btop4win via Winget
if (-not (Get-Command btop -ErrorAction SilentlyContinue)) {
    Write-Host "Installing btop4win..." -ForegroundColor Cyan
    winget install aristocratos.btop4win -s winget --accept-source-agreements --accept-package-agreements | Out-Null
} else {
    Write-Host "btop4win is already installed." -ForegroundColor Green
}

# Install rusty-rain via Winget
$rustyExe = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\cowboy8625.rusty-rain_Microsoft.Winget.Source_8wekyb3d8bbwe\rusty-rain.exe"
if (-not (Test-Path $rustyExe) -and -not (Get-Command rusty-rain -ErrorAction SilentlyContinue)) {
    Write-Host "Installing rusty-rain..." -ForegroundColor Cyan
    winget install cowboy8625.rusty-rain -s winget --accept-source-agreements --accept-package-agreements | Out-Null
} else {
    Write-Host "rusty-rain is already installed." -ForegroundColor Green
}


# 3. Create Fastfetch Config Directory
$fastfetchDir = Join-Path $env:USERPROFILE ".config\fastfetch"
$artDir = Join-Path $fastfetchDir "art"
if (-not (Test-Path $artDir)) {
    New-Item -Path $artDir -ItemType Directory -Force | Out-Null
}

# 4. Copy Configs & Art Files
Write-Host "Copying theme configurations and ASCII art..." -ForegroundColor Cyan
$repoPath = $PSScriptRoot
Copy-Item -Path (Join-Path $repoPath "fastfetch\config.jsonc") -Destination $fastfetchDir -Force
Copy-Item -Path (Join-Path $repoPath "fastfetch\art\*.txt") -Destination $artDir -Force

# Create initial catgirl.txt
Copy-Item -Path (Join-Path $artDir "catgirl1.txt") -Destination (Join-Path $fastfetchDir "catgirl.txt") -Force

# Copy OMP config, backgrounds and initial background to PowerShell directory
$psDocDir = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell"
$psBgDir = Join-Path $psDocDir "backgrounds"
if (-not (Test-Path $psDocDir)) {
    New-Item -Path $psDocDir -ItemType Directory -Force | Out-Null
}
if (-not (Test-Path $psBgDir)) {
    New-Item -Path $psBgDir -ItemType Directory -Force | Out-Null
}
Copy-Item -Path (Join-Path $repoPath "scokura.omp.json") -Destination $psDocDir -Force
Copy-Item -Path (Join-Path $repoPath "cbonsai.py") -Destination $psDocDir -Force
Copy-Item -Path (Join-Path $repoPath "matrix.py") -Destination $psDocDir -Force
Copy-Item -Path (Join-Path $repoPath "backgrounds\*.jpg") -Destination $psBgDir -Force
$localBgDir = Join-Path $env:LOCALAPPDATA "scokura"
if (-not (Test-Path $localBgDir)) { New-Item -Path $localBgDir -ItemType Directory -Force | Out-Null }
Copy-Item -Path (Join-Path $psBgDir "bg1.jpg") -Destination (Join-Path $localBgDir "sakura_bg.jpg") -Force

# 5. Configure PowerShell Profiles
$profilePaths = @(
    (Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\Microsoft.PowerShell_profile.ps1"),
    (Join-Path ([Environment]::GetFolderPath("MyDocuments")) "WindowsPowerShell\Microsoft.PowerShell_profile.ps1")
)

$profileScript = @'
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Host.UI.RawUI.WindowTitle = "🌸 scokura ~ PowerShell"
Write-Host -NoNewline "`033]2;🌸 scokura ~ PowerShell`007"

$poshTheme = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\scokura.omp.json"

# Cute Japanese-style Hierarchy Visualizer (List Tree)
function Get-HierarchyVisualizer {
    param(
        [string]$Path = ".",
        [int]$MaxDepth = 2,
        [string]$Indent = ""
    )
    if ($MaxDepth -lt 0) { return }
    $resolvedPath = Resolve-Path $Path
    $items = Get-ChildItem -Path $resolvedPath -Force -ErrorAction SilentlyContinue | Sort-Object @{Expression={$_.PSIsContainer}; Descending=$true}, @{Expression={$_.Name}; Ascending=$true}
    if ($null -eq $items) { return }
    $count = $items.Count
    for ($i = 0; $i -lt $count; $i++) {
        $item = $items[$i]
        if ($item.Name -eq "." -or $item.Name -eq "..") { continue }
        $isLast = ($i -eq ($count - 1))
        
        $c_l = [char]0x2514 # └
        $c_t = [char]0x251C # ├
        $c_h = [char]0x2500 # ─
        $c_v = [char]0x2502 # │
        
        $prefix = ""
        $nextIndent = ""
        if ($isLast) {
            $prefix = "$c_l$c_h$c_h "
            $nextIndent = $Indent + "    "
        } else {
            $prefix = "$c_t$c_h$c_h "
            $nextIndent = $Indent + "$c_v   "
        }
        
        $icon = [char]0xF15B
        $color = "Cyan"
        if ($item.PSIsContainer) {
            if ($item.Name -eq ".git") {
                $icon = [char]0x26E9
                $color = "Red"
            } else {
                $icon = [char]0xF07C
                $color = "Magenta"
            }
            Write-Host "$Indent$prefix" -NoNewline -ForegroundColor Gray
            Write-Host "$icon $($item.Name)" -ForegroundColor $color
            Get-HierarchyVisualizer -Path $item.FullName -MaxDepth ($MaxDepth - 1) -Indent $nextIndent
        } else {
            if ($item.Extension -in ".json", ".xml", ".yaml", ".yml", ".config") {
                $icon = [char]0x273F # ✿ (flower)
                $color = "Yellow"
            } elseif ($item.Extension -in ".js", ".ts", ".jsx", ".tsx", ".py", ".cs", ".go", ".html", ".css") {
                $icon = [char]0xF18C #  (sprout/leaf)
                $color = "Green"
            } elseif ($item.Extension -in ".md", ".txt") {
                $icon = [char]0xF15C #  (doc)
                $color = "White"
            }
            Write-Host "$Indent$prefix" -NoNewline -ForegroundColor Gray
            Write-Host "$icon $($item.Name)" -ForegroundColor $color
        }
    }
}

function Show-Hierarchy {
    param(
        [string]$Path = ".",
        [int]$Depth = 2
    )
    $resolved = Resolve-Path $Path
    $name = ""
    if ($resolved.ChildName) { $name = $resolved.ChildName } else { $name = $resolved.Path }
    $torii = [char]0x26E9
    Write-Host "$torii  $name" -ForegroundColor Green
    Get-HierarchyVisualizer -Path $resolved -MaxDepth $Depth
}
Set-Alias -Name lt -Value Show-Hierarchy -Force

# Custom Git & Utility Shortcuts
function Git-AddCommit {
    param([string]$Message = "cute commit 🌸")
    git add .
    git commit -m $Message
}
Set-Alias -Name gac -Value Git-AddCommit -Force
function Git-Push { git push }
Set-Alias -Name gpush -Value Git-Push -Force
function Git-Status { git status }
Set-Alias -Name gst -Value Git-Status -Force
function Git-Log { git log -n 10 --oneline }
Set-Alias -Name glog -Value Git-Log -Force

function Get-Weather {
    curl.exe -s "wttr.in?m"
}
Set-Alias -Name weather -Value Get-Weather -Force

function Clear-ZenHost {
    Clear-Host
    $gate = [char]0x26E9
    Write-Host "`n  $gate  Cherry blossoms are blooming... 🌸`n" -ForegroundColor Magenta
}
try { Set-Alias -Name c -Value Clear-ZenHost -Force -ErrorAction SilentlyContinue } catch {}
try { Set-Alias -Name clear -Value Clear-ZenHost -Force -ErrorAction SilentlyContinue } catch {}

function Start-Btop {
    $btopExe = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\aristocratos.btop4win_Microsoft.Winget.Source_8wekyb3d8bbwe\btop4win\btop4win.exe"
    if (Test-Path $btopExe) {
        & $btopExe $args
    } elseif (Get-Command btop4win -ErrorAction SilentlyContinue) {
        btop4win $args
    } elseif (Get-Command btop -ErrorAction SilentlyContinue) {
        btop $args
    } else {
        Write-Warning "btop4win executable not found."
    }
}
try { Set-Alias -Name btop -Value Start-Btop -Force } catch {}

function Start-Bonsai {
    $script = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\cbonsai.py"
    if (Test-Path $script) {
        python $script $args
    } else {
        Write-Warning "cbonsai.py not found."
    }
}
Set-Alias -Name cbonsai -Value Start-Bonsai -Force

function Start-Matrix {
    $rustyExe = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\cowboy8625.rusty-rain_Microsoft.Winget.Source_8wekyb3d8bbwe\rusty-rain.exe"
    if (Test-Path $rustyExe) {
        & $rustyExe -g jap -C 255,182,193 -H 255,240,245
    } else {
        $script = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\matrix.py"
        if (Test-Path $script) {
            python $script
        } else {
            Write-Warning "matrix.py not found."
        }
    }
}
Set-Alias -Name matrix -Value Start-Matrix -Force

function Start-Bontrix {
    $script = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\cbontrix.py"
    if (Test-Path $script) {
        python $script $args
    } else {
        Write-Warning "cbontrix.py not found."
    }
}
Set-Alias -Name cbontrix -Value Start-Bontrix -Force

# Custom App Starter Generator
function Register-App {
    $appName = Read-Host "Enter the alias name for the app (e.g., Osu, Lazer)"
    if ([string]::IsNullOrWhiteSpace($appName)) {
        Write-Host "App name cannot be empty." -ForegroundColor Red
        return
    }

    Write-Host "Opening file selector window..." -ForegroundColor Cyan

    # Load Windows Forms
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Filter = "Executable Files (*.exe)|*.exe|All Files (*.*)|*.*"
    $dialog.InitialDirectory = "C:\Program Files"
    $dialog.Title = "Select the executable for your app '$appName'"
    
    # Show Dialog on top
    $dialog.ShowHelp = $true
    
    # Open Dialog
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $finalExe = $dialog.FileName
    } else {
        Write-Host "Selection cancelled." -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $finalExe)) {
        Write-Host "File does not exist: $finalExe" -ForegroundColor Red
        return
    }

    # Save to custom_apps.ps1
    $customAppsPath = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\custom_apps.ps1"
    $appFunction = @"

function global:Start-$appName {
    Start-Process -FilePath "$finalExe"
}
Set-Alias -Name $appName -Value Start-$appName -Force -Scope Global
"@

    Add-Content -Path $customAppsPath -Value $appFunction -Encoding utf8
    Write-Host "Successfully registered alias '$appName'! Type '$appName' to launch the app. 🌸" -ForegroundColor Green
    
    # Reload custom apps immediately
    . $customAppsPath
}

# Load Custom Apps
$customAppsPath = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\custom_apps.ps1"
if (Test-Path $customAppsPath) {
    . $customAppsPath
}

try {
    # PSReadLine Options
    $psReadLineOptions = @{
        Colors = @{
            Command   = '#87CEEB'
            Parameter = '#98FB98'
            Operator  = '#FFB6C1'
            Variable  = '#DDA0DD'
            String    = '#FFDAB9'
            Number    = '#B0E0E6'
            Type      = '#F0E68C'
            Comment   = '#D3D3D3'
            Keyword   = '#8367c7'
            Error     = '#FF6347'
        }
    }
    if ($PSVersionTable.PSVersion.Major -ge 7) {
        $psReadLineOptions['PredictionViewStyle'] = 'ListView'
    }
    Set-PSReadLineOption @psReadLineOptions
} catch {}


# Run Fastfetch & Init OMP
try { Clear-Host } catch {}

# Randomize background wallpaper
$bgDir = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\backgrounds"
if (Test-Path $bgDir) {
    $bgFiles = Get-ChildItem -Path $bgDir -Filter *.jpg
    if ($bgFiles) {
        $randomBg = $bgFiles | Get-Random
        $localBgDir = Join-Path $env:LOCALAPPDATA "scokura"
        if (-not (Test-Path $localBgDir)) { New-Item -Path $localBgDir -ItemType Directory -Force | Out-Null }
        Copy-Item -Path $randomBg.FullName -Destination (Join-Path $localBgDir "sakura_bg.jpg") -Force
    }
}

# Randomize fastfetch logo
$artDir = Join-Path $env:USERPROFILE ".config\fastfetch\art"
if (Test-Path $artDir) {
    $artFiles = Get-ChildItem -Path $artDir -Filter *.txt
    if ($artFiles) {
        $randomFile = $artFiles | Get-Random
        Copy-Item -Path $randomFile.FullName -Destination (Join-Path $env:USERPROFILE ".config\fastfetch\catgirl.txt") -Force
    }
}
if (Get-Command fastfetch -ErrorAction SilentlyContinue) {
    fastfetch
}
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    $poshScript = if ($PSVersionTable.PSVersion.Major -ge 6) {
        oh-my-posh init pwsh --config $poshTheme 2>$null | Out-String
    } else {
        oh-my-posh init powershell --config $poshTheme 2>$null | Out-String
    }
    if (-not [string]::IsNullOrWhiteSpace($poshScript)) {
        $poshScript | Invoke-Expression
    }
}
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    $zoxideScript = zoxide init --cmd z powershell 2>$null | Out-String
    if (-not [string]::IsNullOrWhiteSpace($zoxideScript)) {
        $zoxideScript | Invoke-Expression
    }
}

# Fzf Initialization
if (Get-Command fzf -ErrorAction SilentlyContinue) {
    $fzfScript = fzf --powershell 2>$null | Out-String
    if (-not [string]::IsNullOrWhiteSpace($fzfScript)) {
        $fzfScript | Invoke-Expression
    }
}

# Dynamic Random Greetings (Base64 encoded to prevent legacy Windows PowerShell ANSI encoding parsing crashes)
$greetingsEncoded = @(
    "44GK44GL44GI44KK44CBc2NvdmXjgaHjgoPjgpPvvIHku4rml6XjgoLpoJHlvLXjgo3jgYbjga3vvIEg8J+MuA==",
    "SGVsbG8gc2NvdmUtY2hhbiEgSGF2ZSBhIHdvbmRlcmZ1bCBkYXkgb2YgY29kaW5nIS DinKcoIOKYjCAtIOKYjCAp",
    "TnlhfiBXZWxjb21lIGJhY2shIFlvdSBhcmUgZG9pbmcgYW1hemluZyEg8J+Qvg==",
    "S2VlcCBjb2RpbmcsIGtlZXAgc2hpbmluZyEgKOKXleKAv+KXleKcvyk=",
    "8J+MuCBDaGVycnkgYmxvc3NvbXMgYXJlIGJsb29taW5nLCBhbmQgc28gaXMgeW91ciBjb2RlISDim6nvuI8=",
    "R2FuYmFyZSEgWW91J3ZlIGdvdCB0aGlzISAoIOKAosyAIPCfkLMg4oCizIEgKQ=="
)
$randomGreetingEncoded = $greetingsEncoded | Get-Random
$randomGreeting = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($randomGreetingEncoded))
Write-Host "`n$randomGreeting`n" -ForegroundColor Magenta
'@

foreach ($p in $profilePaths) {
    $parent = Split-Path $p
    if (-not (Test-Path $parent)) {
        New-Item -Path $parent -ItemType Directory -Force | Out-Null
    }
    # Back up existing profile if not already backed up
    if (Test-Path $p) {
        $bak = "$p.bak"
        if (-not (Test-Path $bak)) {
            Write-Host "Backing up existing profile to: $bak" -ForegroundColor Cyan
            Copy-Item -Path $p -Destination $bak -Force
        }
    }
    Set-Content -Path $p -Value $profileScript -Encoding utf8
    Write-Host "Configured PowerShell Profile: $p" -ForegroundColor Green
}

# 6. Configure Git Bash (.bashrc)
$bashrcPath = Join-Path $env:USERPROFILE ".bashrc"
$bashProfilePath = Join-Path $env:USERPROFILE ".bash_profile"

$bashrcScript = @'
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
echo -ne "\033]2;🌸 scokura ~ Git Bash\007"
clear

# 1. Randomize catgirl logo
art_dir="$HOME/.config/fastfetch/art"
if [ -d "$art_dir" ]; then
    files=("$art_dir"/*.txt)
    if [ ${#files[@]} -gt 0 ]; then
        random_file="${files[RANDOM % ${#files[@]}]}"
        cp "$random_file" "$HOME/.config/fastfetch/catgirl.txt"
    fi
fi

# 2. Randomize background wallpaper
bg_dir="$HOME/OneDrive/Documents/PowerShell/backgrounds"
if [ ! -d "$bg_dir" ]; then
    bg_dir="$HOME/Documents/PowerShell/backgrounds"
fi
if [ -d "$bg_dir" ]; then
    bgs=("$bg_dir"/*.jpg)
    if [ ${#bgs[@]} -gt 0 ]; then
        random_bg="${bgs[RANDOM % ${#bgs[@]}]}"
        local_bg_dir="/c/Users/scove/AppData/Local/scokura"
        mkdir -p "$local_bg_dir"
        cp "$random_bg" "$local_bg_dir/sakura_bg.jpg"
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
    "Ganbare! You've got this! ( •̀ 🐳 • host )"
)
random_greeting=${greetings[$RANDOM % ${#greetings[@]}]}
echo -e "\n\e[35m$random_greeting\e[0m\n"

# Custom Git & Utility Shortcuts
gac() {
    git add .
    git commit -m "${1:-cute commit 🌸}"
}
alias gp="git push"
alias gs="git status"
alias gl="git log -n 10 --oneline"
alias weather="curl -s wttr.in?m"

# Initialize zoxide and fzf
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init bash)"
fi
if command -v fzf &> /dev/null; then
    eval "$(fzf --bash)"
fi

omp_config="$HOME/OneDrive/Documents/PowerShell/scokura.omp.json"
if [ ! -f "$omp_config" ]; then
    omp_config="$HOME/Documents/PowerShell/scokura.omp.json"
fi
eval "$(oh-my-posh init bash --config "$(cygpath -m "$omp_config")")"
'@

$bashProfileScript = @'
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi
'@

[System.IO.File]::WriteAllText($bashrcPath, $bashrcScript, [System.Text.Encoding]::UTF8)
[System.IO.File]::WriteAllText($bashProfilePath, $bashProfileScript, [System.Text.Encoding]::UTF8)
Write-Host "Configured Git Bash profiles." -ForegroundColor Green

# 7. Configure CMD Clink Script
$clinkScriptDir = Join-Path $env:LOCALAPPDATA "clink"
if (-not (Test-Path $clinkScriptDir)) {
    New-Item -Path $clinkScriptDir -ItemType Directory -Force | Out-Null
}
$myDocsPath = [Environment]::GetFolderPath("MyDocuments")
$clinkLuaPath = Join-Path $clinkScriptDir "oh-my-posh.lua"
$clinkScript = @"
os.execute('chcp 65001 > nul && title 🌸 scokura ~ Command Prompt')
load(io.popen('oh-my-posh init cmd --config "$($myDocsPath.Replace('\', '/'))/PowerShell/scokura.omp.json"') :read("*a"))()

-- 1. Randomize catgirl logo
local handle = io.popen('dir /b "$($env:USERPROFILE.Replace('\', '\\'))\\.config\\fastfetch\\art\\*.txt"')
local files = {}
for file in handle:lines() do
    table.insert(files, file)
end
handle:close()

if #files > 0 then
    math.randomseed(os.time())
    local random_file = files[math.random(#files)]
    os.execute('copy /y "$($env:USERPROFILE.Replace('\', '\\'))\\.config\\fastfetch\\art\\' .. random_file .. '" "$($env:USERPROFILE.Replace('\', '\\'))\\.config\\fastfetch\\catgirl.txt" > nul')
end

-- 2. Randomize background wallpaper
local bg_handle = io.popen('dir /b "$($myDocsPath.Replace('\', '\\'))\\PowerShell\\backgrounds\\*.jpg"')
if bg_handle then
    local bgs = {}
    for bg in bg_handle:lines() do
        table.insert(bgs, bg)
    end
    bg_handle:close()
    
    if #bgs > 0 then
        math.randomseed(os.time())
        local random_bg = bgs[math.random(#bgs)]
        local local_bg_dir = "$($env:LOCALAPPDATA.Replace('\', '\\'))\\scokura"
        os.execute('mkdir "' .. local_bg_dir .. '" > nul 2>&1')
        os.execute('copy /y "$($myDocsPath.Replace('\', '\\'))\\PowerShell\\backgrounds\\' .. random_bg .. '" "' .. local_bg_dir .. '\\sakura_bg.jpg" > nul')
    end
end

os.execute("fastfetch")
"@
Set-Content -Path $clinkLuaPath -Value $clinkScript -Encoding utf8
Write-Host "Configured CMD Clink integration." -ForegroundColor Green

# Install Clink autorun if clink is installed
$clinkPaths = @(
    "C:\Program Files (x86)\clink\clink_x64.exe",
    "C:\Program Files\clink\clink_x64.exe"
)
foreach ($c in $clinkPaths) {
    if (Test-Path $c) {
        & $c autorun install | Out-Null
        & $c set clink.logo none | Out-Null
        Write-Host "CMD Clink autorun registered." -ForegroundColor Green
        break
    }
}

# 8. Configure Windows Terminal settings.json
$wtSettingsPath = Join-Path $env:LOCALAPPDATA "Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $wtSettingsPath) {
    try {
        $rawJson = [System.IO.File]::ReadAllText($wtSettingsPath, [System.Text.Encoding]::UTF8)
        $json = ConvertFrom-Json $rawJson
        
        # Add Sakura Window Theme
        $themeName = "Sakura Theme"
        $hasTheme = $false
        if ($null -eq $json.themes) { $json.themes = @() }
        foreach ($t in $json.themes) {
            if ($t.name -eq $themeName) { $hasTheme = $true; break }
        }
        if (-not $hasTheme) {
            $newTheme = @{
                name = $themeName
                tabRow = @{
                    background = "#221A24"
                    unfocusedBackground = "#1A131C"
                }
                tab = @{
                    background = "#2A222D"
                    unfocusedBackground = "#1A131C"
                }
                window = @{
                    applicationTheme = "dark"
                }
            }
            $json.themes += $newTheme
        }
        $json.theme = $themeName

        $schemeName = "Sakura Pastel"
        $hasScheme = $false
        if ($null -eq $json.schemes) { $json.schemes = @() }
        foreach ($s in $json.schemes) {
            if ($s.name -eq $schemeName) { $hasScheme = $true; break }
        }
        if (-not $hasScheme) {
            $newScheme = @{
                name = $schemeName
                background = "#221A24"
                foreground = "#FFFFFF"
                black = "#2A222D"
                blue = "#C7CEEA"
                brightBlack = "#4D3F52"
                brightBlue = "#D8E2DC"
                brightCyan = "#E2ECE9"
                brightGreen = "#C7F9CC"
                brightPurple = "#F3C6F1"
                brightRed = "#FFB7B2"
                brightWhite = "#FFFFFF"
                brightYellow = "#FFDAC1"
                cyan = "#C5F0F5"
                green = "#B5EAD7"
                purple = "#E8D7F1"
                red = "#FF9AA2"
                white = "#FFFFFF"
                yellow = "#E2F0CB"
            }
            $json.schemes += $newScheme
        }

        if ($null -eq $json.profiles) { $json.profiles = @{ defaults = @{} } }
        if ($null -eq $json.profiles.defaults) { $json.profiles.defaults = @{} }
        
        $json.profiles.defaults.colorScheme = $schemeName
        $json.profiles.defaults.cursorShape = "filledBox"
        $json.profiles.defaults.font = @{
            face = "KaoriGel, FiraCode Nerd Font"
            size = 11
        }
        $json.profiles.defaults.opacity = 70
        $json.profiles.defaults.useAcrylic = $true
        $json.profiles.defaults.backgroundImage = "$env:LOCALAPPDATA\scokura\sakura_bg.jpg"
        $json.profiles.defaults.backgroundImageOpacity = 0.15
        $json.profiles.defaults.backgroundImageStretchMode = "uniformToFill"
        $json.profiles.defaults.backgroundImageAlignment = "center"

        # Apply CMD chcp & cls launch settings
        foreach ($p in $json.profiles.list) {
            if ($p.name -eq "⛩️ Command Prompt" -or $p.name -eq "Command Prompt") {
                $p.commandline = "%SystemRoot%\System32\cmd.exe /k chcp 65001 && cls"
                $p.name = "⛩️ Command Prompt"
            }
            elseif ($p.name -eq "🌸 Windows PowerShell" -or $p.name -eq "Windows PowerShell") {
                $p.commandline = "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo"
                $p.name = "🌸 Windows PowerShell"
            }
            elseif ($p.name -eq "🎋 PowerShell Core" -or $p.name -eq "PowerShell") {
                $p.commandline = "pwsh.exe -NoLogo"
                $p.name = "🎋 PowerShell Core"
            }
        }

        $jsonStr = ConvertTo-Json $json -Depth 100
        [System.IO.File]::WriteAllText($wtSettingsPath, $jsonStr, [System.Text.Encoding]::UTF8)
        Write-Host "Windows Terminal settings configured successfully!" -ForegroundColor Green
    } catch {
        Write-Warning "Could not configure Windows Terminal settings automatically: $_"
    }
}

# 9. Set Execution Policy
try {
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
} catch {
    Write-Host "Note: Could not set execution policy (it might be overridden by your environment): $_" -ForegroundColor Yellow
}

Write-Host "🌸 scokura-theme installed successfully!" -ForegroundColor Green
Write-Host "👉 Please make sure the 'KaoriGel' and 'FiraCode Nerd Font' fonts are installed 'for all users' on Windows!" -ForegroundColor Yellow
