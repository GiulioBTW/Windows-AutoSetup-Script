<#
.SYNOPSIS
    Windows Auto Setup Script - All-in-One
    Esegue tweak, installa software e gestisce il loop di Windows Update.
#>

# 1. AUTO-ELEVAZIONE (Richiede privilegi Admin)
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

$LogFile = "$env:TEMP\setup_log.txt"
"Inizio script: $(Get-Date)" | Out-File $LogFile -Append

# 2. FUNZIONE PULIZIA FINALE
function Cleanup-And-Finish {
    Write-Host "--- Operazioni completate. Pulizia in corso... ---" -ForegroundColor Cyan
    Unregister-ScheduledTask -TaskName "SetupWindowsUpdate" -Confirm:$false -ErrorAction SilentlyContinue
    [Environment]::SetEnvironmentVariable("SETUP_UPDATE_MODE", $null, "Machine")
    Write-Host "Setup completato con successo!" -ForegroundColor Green
    Remove-Item $LogFile -ErrorAction SilentlyContinue
    pause
    exit
}

# 3. TWEAK REGISTRO & SISTEMA (Eseguiti solo al primo avvio)
if (-not $env:SETUP_UPDATE_MODE) {
    Write-Host "--- Applicazione Tweak di Sistema ---" -ForegroundColor Cyan

    # Classic Context Menu (Win11)
    $regPath = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    if (!(Test-Path $regPath)) { New-Item $regPath -Force | Out-Null }
    Set-ItemProperty $regPath -Name "(Default)" -Value ""

    # Mostra Estensioni File & Dark Mode
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -Value 0
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -Value 0

    # Disabilita UAC (Richiede riavvio per effetto totale)
    Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Value 0

    # Power Plan: Prestazioni Elevate e stop timeout
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    powercfg /change monitor-timeout-ac 0
    powercfg /change standby-timeout-ac 0
    bcdedit /timeout 3

    # 4. INSTALLAZIONE CHOCOLATEY & APP
    Write-Host "--- Installazione Software (Chocolatey) ---" -ForegroundColor Cyan
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org'))

    $apps = "googlechrome", "firefox", "vlc", "k-lite-codec-pack-mega", "7zip", "everything", "teracopy", "adobereader", "hwinfo", "jre8"
    choco install $apps -y --no-progress

    # 5. INSTALLAZIONE OFFICE 2024
    Write-Host "--- Download Office 2024 ---" -ForegroundColor Cyan
    $officeUrl = "https://live.com"
    $officeSetup = "$env:TEMP\OfficeSetup.exe"
    (New-Object System.Net.WebClient).DownloadFile($officeUrl, $officeSetup)
    Start-Process $officeSetup -ArgumentList "/configure" -Wait

    # Imposta variabile per i riavvii successivi
    [Environment]::SetEnvironmentVariable("SETUP_UPDATE_MODE", "Running", "Machine")
    $env:SETUP_UPDATE_MODE = "Running"
}

# 6. LOOP WINDOWS UPDATE (Persistente al riavvio)
Write-Host "--- Controllo Windows Update ---" -ForegroundColor Cyan

# Registra il task per riprendere dopo il reboot
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath` Text"
$trigger = New-ScheduledTaskTrigger -AtLogOn
Register-ScheduledTask -TaskName "SetupWindowsUpdate" -Action $action -Trigger $trigger -RunLevel Highest -Force | Out-Null

# Installa modulo Windows Update se manca
if (!(Get-Module -ListAvailable PSWindowsUpdate)) {
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force
    Install-Module PSWindowsUpdate -Force
}

Import-Module PSWindowsUpdate
$updates = Get-WindowsUpdate -AcceptAll -IgnoreReboot

if ($updates) {
    Write-Host "Aggiornamenti trovati. Installazione in corso..." -ForegroundColor Yellow
    Install-WindowsUpdate -AcceptAll -AutoReboot
} else {
    Write-Host "Nessun aggiornamento rimasto." -ForegroundColor Green
    Cleanup-And-Finish
}
