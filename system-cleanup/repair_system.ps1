Write-Host '=== PASSO 1: PULIZIA DISPOSITIVI NON PRESENTI ===' -ForegroundColor Cyan
# Analisi driver obsoleti/non presenti
$badDevices = Get-PnpDevice | Where-Object { $_.Status -ne 'OK' }
foreach ($dev in $badDevices) {
    Write-Host "Dispositivo con stato anomalo trovato: $($dev.FriendlyName) [$($dev.Status)]" -ForegroundColor Gray
}

Write-Host '`n=== PASSO 3: RIPARAZIONE FILE DI SISTEMA ===' -ForegroundColor Cyan
Write-Host 'Nota: Questa operazione puo richiedere 10-20 minuti.' -ForegroundColor Gray

Write-Host "`n[1/2] DISM - Riparazione magazzino componenti..." -ForegroundColor Yellow
DISM /Online /Cleanup-Image /RestoreHealth

Write-Host "`n[2/2] SFC - Scansione e riparazione file di sistema..." -ForegroundColor Yellow
sfc /scannow

Write-Host "`n====== OPERAZIONI COMPLETATE ======" -ForegroundColor Green
