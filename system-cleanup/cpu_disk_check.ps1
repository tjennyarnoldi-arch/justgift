Write-Host "=== VELOCITA REALE PROCESSORE ===" -ForegroundColor Cyan
$cpu = Get-CimInstance Win32_Processor
$current = $cpu.CurrentClockSpeed
$max = $cpu.MaxClockSpeed

Write-Host "Velocita Massima: $max MHz"
Write-Host "Velocita Corrente: $current MHz"

if ($current -lt ($max * 0.6)) {
    Write-Host "⚠️ La CPU e bloccata a bassa velocita! (Throttling)" -ForegroundColor Red
} else {
    Write-Host "✅ La CPU sta girando a una velocita corretta." -ForegroundColor Green
}

Write-Host "`n=== CARICO DISCO ATTUALE ===" -ForegroundColor Yellow
Get-Counter '\PhysicalDisk(_Total)\% Disk Time' | Select-Object -ExpandProperty CounterSamples | Select-Object CookedValue | Format-Table -AutoSize
