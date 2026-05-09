Write-Host "=== IMPOSTAZIONE DNS DI GOOGLE (8.8.8.8 / 8.8.4.4) ===" -ForegroundColor Cyan

# 1. Identificazione interfacce attive o configurate
$interfaces = Get-NetAdapter | Where-Object { $_.Status -ne 'Disconnected' }

if ($interfaces) {
    foreach ($adapter in $interfaces) {
        Write-Host "Configurazione interfaccia: $($adapter.Name)..." -ForegroundColor Yellow
        try {
            # Imposta i DNS primario e secondario di Google
            Set-DnsClientServerAddress -InterfaceAlias $adapter.Name -ServerAddresses ("8.8.8.8","8.8.4.4") -ErrorAction Stop
            Write-Host "✅ DNS impostati con successo su $($adapter.Name)" -ForegroundColor Green
        } catch {
            Write-Host "⚠️ Impossibile impostare i DNS su $($adapter.Name). Potrebbero essere necessari privilegi di amministratore." -ForegroundColor Yellow
        }
    }
} else {
    # Se non trova schede connesse, prova a colpire il Wi-Fi per nome (visto che era il piu probabile)
    Write-Host "Nessuna interfaccia attiva rilevata, provo a configurare il Wi-Fi per il futuro..." -ForegroundColor Gray
    Set-DnsClientServerAddress -InterfaceAlias "Wi-Fi" -ServerAddresses ("8.8.8.8","8.8.4.4") -ErrorAction SilentlyContinue
}

# 2. Pulizia cache DNS
Write-Host "`n[2] Pulizia cache DNS..." -ForegroundColor Yellow
Clear-DnsClientCache
Write-Host "✅ Cache DNS pulita." -ForegroundColor Green

# 3. Verifica finale
Write-Host "`n=== NUOVA CONFIGURAZIONE DNS ===" -ForegroundColor Cyan
Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses -contains "8.8.8.8" } | Format-Table -AutoSize
