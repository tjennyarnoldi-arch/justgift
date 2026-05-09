Write-Host '=== ANALISI KASPERSKY ===' -ForegroundColor Cyan

# 1. Ricerca software installato
Write-Host "[1] Ricerca software Kaspersky nelle App..." -ForegroundColor Yellow
$apps = Get-ItemProperty HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | 
        Where-Object { $_.DisplayName -like '*Kaspersky*' }
if ($apps) {
    $apps | Select-Object DisplayName, DisplayVersion | Format-Table -AutoSize
} else {
    Write-Host "Nessun software Kaspersky trovato nell'elenco disinstallazione." -ForegroundColor Gray
}

# 2. Ricerca driver nel sistema
Write-Host "`n[2] Ricerca driver di rete Kaspersky..." -ForegroundColor Yellow
$dev = Get-PnpDevice | Where-Object { $_.FriendlyName -like '*Kaspersky*' }
if ($dev) {
    $dev | Select-Object FriendlyName, Status, InstanceId | Format-Table -AutoSize
} else {
    Write-Host "Nessun driver di rete Kaspersky rilevato." -ForegroundColor Gray
}

# 3. Analisi INF (file driver)
Write-Host "`n[3] Ricerca file .inf di Kaspersky..." -ForegroundColor Yellow
pnputil /enum-drivers | Select-String "Kaspersky" -Context 3,0
