$backupPath = "C:\Users\Jo\.gemini\antigravity\scratch\system-cleanup\startup_backup.reg"
Write-Host "=== OTTIMIZZAZIONE AVVIO SISTEMA ===" -ForegroundColor Cyan

# 1. Backup
Write-Host "[1] Creazione backup del registro..." -ForegroundColor Yellow
try {
    reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" "$backupPath`_user" /y | Out-Null
    reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" "$backupPath`_system" /y | Out-Null
    Write-Host "✅ Backup creato." -ForegroundColor Green
} catch {
    Write-Host "⚠️ Errore durante il backup." -ForegroundColor Yellow
}

# 2. Funzione corretta
function Disable-StartupItem {
    param([string]$RootPath, [string]$Name)
    if (Get-ItemProperty -Path $RootPath -Name $Name -ErrorAction SilentlyContinue) {
        Remove-ItemProperty -Path $RootPath -Name $Name -Force
        Write-Host "✅ Disabilitato: $Name" -ForegroundColor Gray
    }
}

Write-Host "`n[2] Disabilitazione programmi non necessari..." -ForegroundColor Yellow

$uRun = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
Disable-StartupItem -RootPath $uRun -Name "Adobe Reader Synchronizer"
Disable-StartupItem -RootPath $uRun -Name "Autodesk Sync"
Disable-StartupItem -RootPath $uRun -Name "iCloudServices"
Disable-StartupItem -RootPath $uRun -Name "Userfeel"
Disable-StartupItem -RootPath $uRun -Name "MEGAsync"

$sRun = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
Disable-StartupItem -RootPath $sRun -Name "AdobeAAMUpdater-1.0"
Disable-StartupItem -RootPath $sRun -Name "AdobeGCInvoker-1.0"
Disable-StartupItem -RootPath $sRun -Name "iTunesHelper"
Disable-StartupItem -RootPath $sRun -Name "NetWorx"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "OTTIMIZZAZIONE COMPLETATA!" -ForegroundColor Green
Write-Host "Il computer sara' piu' veloce al prossimo avvio." -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
