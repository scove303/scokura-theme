# scokura-theme uninstaller for Windows
# Co-created by scove & Antigravity

$ErrorActionPreference = "Continue"

Write-Host "🌸 Starting scokura-theme uninstallation..." -ForegroundColor Magenta

# 1. Restore PowerShell Profiles
$profilePaths = @(
    (Join-Path [Environment]::GetFolderPath("MyDocuments") "PowerShell\Microsoft.PowerShell_profile.ps1"),
    (Join-Path [Environment]::GetFolderPath("MyDocuments") "WindowsPowerShell\Microsoft.PowerShell_profile.ps1")
)

foreach ($p in $profilePaths) {
    $bak = "$p.bak"
    if (Test-Path $bak) {
        Write-Host "Restoring backup profile: $bak" -ForegroundColor Cyan
        Copy-Item -Path $bak -Destination $p -Force
        Remove-Item -Path $bak -Force
    } else {
        if (Test-Path $p) {
            Write-Host "Removing profile: $p" -ForegroundColor Cyan
            Remove-Item -Path $p -Force
        }
    }
}

# Remove cache files
$psDocDir = Join-Path [Environment]::GetFolderPath("MyDocuments") "PowerShell"
Remove-Item -Path (Join-Path $psDocDir "oh-my-posh-cache.ps1") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "zoxide-cache.ps1") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "fzf-cache.ps1") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "scokura.omp.json") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "cbonsai.py") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "matrix.py") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "cbontrix.py") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "custom_apps.ps1") -ErrorAction SilentlyContinue
Remove-Item -Path (Join-Path $psDocDir "sakura_bg.jpg") -ErrorAction SilentlyContinue
if (Test-Path (Join-Path $psDocDir "backgrounds")) {
    Remove-Item -Path (Join-Path $psDocDir "backgrounds") -Recurse -Force -ErrorAction SilentlyContinue
}

# 2. Restore Git Bash profiles (.bashrc / .bash_profile)
$bashrcPath = Join-Path $env:USERPROFILE ".bashrc"
$bashProfilePath = Join-Path $env:USERPROFILE ".bash_profile"

if (Test-Path $bashrcPath) {
    Write-Host "Cleaning Git Bash .bashrc..." -ForegroundColor Cyan
    $content = Get-Content -Path $bashrcPath -Raw
    # Remove our config block
    $content = $content -replace "(?s)# SCOKURA-THEME START.*?# SCOKURA-THEME END\r?\n?", ""
    $content = $content -replace "eval `"\$\(oh-my-posh init bash --config .*?`"\r?\n?", ""
    if ([string]::IsNullOrWhiteSpace($content)) {
        Remove-Item -Path $bashrcPath -Force
    } else {
        Set-Content -Path $bashrcPath -Value $content.Trim() -Encoding utf8
    }
}
Remove-Item -Path $bashProfilePath -ErrorAction SilentlyContinue

# 3. Clean up CMD Clink scripts
$clinkScriptDir = Join-Path $env:LOCALAPPDATA "clink"
if (Test-Path $clinkScriptDir) {
    Write-Host "Cleaning CMD Clink scripts..." -ForegroundColor Cyan
    Remove-Item -Path (Join-Path $clinkScriptDir "oh-my-posh.lua") -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $clinkScriptDir "zoxide.lua") -ErrorAction SilentlyContinue
}

# 4. Clean up Fastfetch configuration
$fastfetchDir = Join-Path $env:USERPROFILE ".config\fastfetch"
if (Test-Path $fastfetchDir) {
    Write-Host "Cleaning Fastfetch configs..." -ForegroundColor Cyan
    Remove-Item -Path (Join-Path $fastfetchDir "config.jsonc") -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $fastfetchDir "catgirl.txt") -ErrorAction SilentlyContinue
    if (Test-Path (Join-Path $fastfetchDir "art")) {
        Remove-Item -Path (Join-Path $fastfetchDir "art") -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 5. Restore Windows Terminal settings.json defaults
$wtSettingsPath = Join-Path $env:LOCALAPPDATA "Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $wtSettingsPath) {
    try {
        $json = Get-Content $wtSettingsPath -Raw | ConvertFrom-Json
        
        # Remove Sakura Window Theme
        $themeName = "Sakura Theme"
        if ($null -ne $json.themes) {
            $newThemes = @()
            foreach ($t in $json.themes) {
                if ($t.name -ne $themeName) {
                    $newThemes += $t
                }
            }
            $json.themes = $newThemes
        }
        if ($null -ne $json.theme -and $json.theme -eq $themeName) {
            $json.PSObject.Properties.Remove("theme")
        }

        # Remove Sakura Pastel color scheme
        $schemeName = "Sakura Pastel"
        if ($null -ne $json.schemes) {
            $newSchemes = @()
            foreach ($s in $json.schemes) {
                if ($s.name -ne $schemeName) {
                    $newSchemes += $s
                }
            }
            $json.schemes = $newSchemes
        }

        # Remove defaults configurations
        if ($null -ne $json.profiles -and $null -ne $json.profiles.defaults) {
            $defaults = $json.profiles.defaults
            $defaults.PSObject.Properties.Remove("colorScheme")
            $defaults.PSObject.Properties.Remove("cursorShape")
            $defaults.PSObject.Properties.Remove("font")
            $defaults.PSObject.Properties.Remove("opacity")
            $defaults.PSObject.Properties.Remove("useAcrylic")
            $defaults.PSObject.Properties.Remove("backgroundImage")
            $defaults.PSObject.Properties.Remove("backgroundImageOpacity")
            $defaults.PSObject.Properties.Remove("backgroundImageStretchMode")
            $defaults.PSObject.Properties.Remove("backgroundImageAlignment")
        }

        # Restore launch commandlines and profile names
        if ($null -ne $json.profiles -and $null -ne $json.profiles.list) {
            foreach ($p in $json.profiles.list) {
                if ($p.name -eq "⛩️ Command Prompt" -or $p.name -eq "Command Prompt") {
                    $p.commandline = "%SystemRoot%\System32\cmd.exe"
                    $p.name = "Command Prompt"
                }
                elseif ($p.name -eq "🌸 Windows PowerShell" -or $p.name -eq "Windows PowerShell") {
                    $p.commandline = "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
                    $p.name = "Windows PowerShell"
                }
                elseif ($p.name -eq "🎋 PowerShell Core" -or $p.name -eq "PowerShell") {
                    $p.commandline = "pwsh.exe"
                    $p.name = "PowerShell"
                }
            }
        }

        $json | ConvertTo-Json -Depth 100 | Set-Content $wtSettingsPath -Encoding utf8
        Write-Host "Windows Terminal settings restored to default." -ForegroundColor Green
    } catch {
        Write-Warning "Could not restore Windows Terminal settings automatically: $_"
    }
}

Write-Host "🌸 scokura-theme uninstalled successfully! Everything is back to defaults." -ForegroundColor Green
