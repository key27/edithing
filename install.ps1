# edithing Installer Script (PowerShell)
param(
    [string]$InstallDir = "$env:LocalAppData\edithing"
)

Write-Host "Installing edithing to $InstallDir..." -ForegroundColor Cyan

# 1. Create installation directory
if (!(Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
}

# 2. Copy Release files
$SourceDir = "build\windows\x64\runner\Release"
if (!(Test-Path $SourceDir)) {
    Write-Host "Error: Release build not found at $SourceDir. Please run 'flutter build windows --release' first." -ForegroundColor Red
    exit 1
}

Copy-Item -Path "$SourceDir\*" -Destination $InstallDir -Recurse -Force
Write-Host "Files copied successfully." -ForegroundColor Green

# 3. Create Desktop Shortcut
$DesktopPath = [Environment]::GetFolderPath("Desktop")
$WScriptShell = New-Object -ComObject WScript.Shell
$Shortcut = $WScriptShell.CreateShortcut("$DesktopPath\edithing.lnk")
$Shortcut.TargetPath = "$InstallDir\flutter_rust_bridge.exe"
$Shortcut.WorkingDirectory = $InstallDir
$Shortcut.Description = "edithing by RNF - Notepad++ style text editor"
$Shortcut.Save()
Write-Host "Desktop shortcut created." -ForegroundColor Green

# 4. Create Start Menu Shortcut
$StartMenuDir = "$env:AppData\Microsoft\Windows\Start Menu\Programs\edithing"
if (!(Test-Path $StartMenuDir)) {
    New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
}
$StartShortcut = $WScriptShell.CreateShortcut("$StartMenuDir\edithing.lnk")
$StartShortcut.TargetPath = "$InstallDir\flutter_rust_bridge.exe"
$StartShortcut.WorkingDirectory = $InstallDir
$StartShortcut.Description = "edithing by RNF"
$StartShortcut.Save()

# 5. Create Uninstaller script in install directory
$UninstallerScript = @"
param()
Write-Host "Uninstalling edithing..." -ForegroundColor Yellow
`$installDir = "$InstallDir"
`$desktopShortcut = "$DesktopPath\edithing.lnk"
`$startMenuDir = "$StartMenuDir"

if (Test-Path \$desktopShortcut) { Remove-Item \$desktopShortcut -Force }
if (Test-Path \$startMenuDir) { Remove-Item \$startMenuDir -Recurse -Force }
if (Test-Path \$installDir) { Remove-Item \$installDir -Recurse -Force }
Write-Host "edithing has been successfully uninstalled." -ForegroundColor Green
Read-Host "Press Enter to exit"
"@
Set-Content -Path "$InstallDir\uninstall.ps1" -Value $UninstallerScript

Write-Host "`nInstallation completed successfully! You can now launch edithing from your desktop." -ForegroundColor Green
Read-Host "Press Enter to exit"
