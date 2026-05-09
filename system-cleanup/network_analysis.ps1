Write-Host "=== VERIFICA DISPOSITIVI RIMANENTI ===" -ForegroundColor Cyan
$badDevices = Get-PnpDevice | Where-Object { $_.Status -ne 'OK' }
if ($badDevices) {
    Write-Host "Ci sono ancora $($badDevices.Count) dispositivi con problemi o non presenti:" -ForegroundColor Yellow
    $badDevices | Select-Object FriendlyName, Status | Format-Table -AutoSize
} else {
    Write-Host "✅ Ottimo! Non ci sono piu dispositivi 'Unknown' o in errore." -ForegroundColor Green
}

Write-Host "`n=== ANALISI CONNESSIONE INTERNET ===" -ForegroundColor Cyan

# 1. Stato Schede di Rete
Write-Host "[1] Stato Schede di Rete..." -ForegroundColor Yellow
Get-NetAdapter | Select-Object Name, InterfaceDescription, Status, LinkSpeed | Format-Table -AutoSize

# 2. Test Latenza (Ping)
Write-Host "`n[2] Test Latenza (Ping a Google DNS)..." -ForegroundColor Yellow
Test-Connection -ComputerName 8.8.8.8 -Count 4 -ErrorAction SilentlyContinue | 
    Select-Object Address, ResponseTime | Format-Table -AutoSize

# 3. Processi che usano la rete (Top 5)
Write-Host "`n[3] App che stanno usando internet in questo momento..." -ForegroundColor Yellow
Get-NetTCPConnection -State Established | 
    Group-Object -Property OwningProcess | 
    Select-Object @{N='ProcessName';E={(Get-Process -Id $_.Name -ErrorAction SilentlyContinue).Name}}, Count | 
    Sort-Object Count -Descending | Select-Object -First 5 | Format-Table -AutoSize

# 4. Impostazioni DNS
Write-Host "`n[4] Configurazione DNS attuale..." -ForegroundColor Yellow
Get-DnsClientServerAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, ServerAddresses | Format-Table -AutoSize

# 5. Background Intelligent Transfer Service (Windows Updates in corso?)
Write-Host "`n[5] Download in background (Windows Update/BITS)..." -ForegroundColor Yellow
$bits = Get-BitsTransfer -AllUsers -ErrorAction SilentlyContinue
if ($bits) {
    Write-Host "Ci sono $($bits.Count) download in corso in background." -ForegroundColor Yellow
} else {
    Write-Host "Nessun download di sistema in background rilevato." -ForegroundColor Green
}
