Write-Host "=== ANALISI STATO BATTERIA ===" -ForegroundColor Cyan

# 1. Informazioni di base sulla batteria via WMI
Write-Host "[1] Rilevamento hardware batteria..." -ForegroundColor Yellow
$battery = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
if ($battery) {
    $battery | Select-Object Name, DeviceID, EstimatedRunTime, EstimatedChargeRemaining, Status | Format-Table -AutoSize
} else {
    Write-Host "⚠️ ATTENZIONE: Windows NON rileva alcuna batteria collegata al sistema!" -ForegroundColor Red
}

# 2. Stato ACPI
Write-Host "`n[2] Stato alimentatore e driver ACPI..." -ForegroundColor Yellow
Get-PnpDevice -FriendlyName "*Batteria*" | Select-Object FriendlyName, Status, Service | Format-Table -AutoSize

# 3. Generazione Battery Report ufficiale di Windows
Write-Host "`n[3] Generazione Battery Report dettagliato..." -ForegroundColor Yellow
$reportPath = "C:\Users\Jo\.gemini\antigravity\scratch\system-cleanup\battery-report.html"
powercfg /batteryreport /output $reportPath

if (Test-Path $reportPath) {
    Write-Host "✅ Report generato con successo: $reportPath" -ForegroundColor Green
} else {
    Write-Host "❌ Impossibile generare il report della batteria." -ForegroundColor Red
}
