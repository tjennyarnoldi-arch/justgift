Write-Host "=== DIAGNOSTICA GENERALE DEL SISTEMA ===" -ForegroundColor Cyan

# 1. Verifica Integrita File di Sistema (Solo verifica rapida)
Write-Host "`n[1] Verifica integrita file di sistema..." -ForegroundColor Yellow
# sfc /verifyonly e' lento, usiamo un check piu' rapido sui componenti se possibile o saltiamo a favore di altri log
Write-Host "  (Salto SFC per velocita, controllo i log degli errori critici)" -ForegroundColor Gray

# 2. Errori critici nelle ultime 24 ore
Write-Host "`n[2] Errori critici nelle ultime 24 ore..." -ForegroundColor Yellow
Get-EventLog -LogName System -EntryType Error -Newest 10 -ErrorAction SilentlyContinue | 
    Select-Object TimeGenerated, Source, Message | Format-List

# 3. Stato SSD e Ottimizzazione (TRIM)
Write-Host "`n[3] Stato ottimizzazione SSD..." -ForegroundColor Yellow
Get-Volume C | Get-Partition | Get-Disk | Select-Object FriendlyName, HealthStatus, OperationalStatus | Format-Table -AutoSize
# Verifica se il TRIM e' attivo
$trim = fsutil behavior query DisableDeleteNotify
Write-Host "  Stato TRIM: $trim"

# 4. Piano di Risparmio Energetico
Write-Host "`n[4] Piano Energetico Attivo..." -ForegroundColor Yellow
powercfg /getactivescheme

# 5. Driver con problemi
Write-Host "`n[5] Verifica Driver e Periferiche..." -ForegroundColor Yellow
$badDrivers = Get-PnpDevice | Where-Object { $_.Status -ne 'OK' }
if ($badDrivers) {
    $badDrivers | Select-Object FriendlyName, InstanceId, Status | Format-Table -AutoSize
} else {
    Write-Host "  ✅ Tutti i driver sembrano funzionare correttamente." -ForegroundColor Green
}

# 6. Processi pesanti (Top 5 CPU e RAM)
Write-Host "`n[6] Processi con alto consumo di risorse..." -ForegroundColor Yellow
Write-Host ">> TOP 5 CPU:"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, @{N='CPU_s';E={$_.CPU}} | Format-Table -AutoSize

Write-Host ">> TOP 5 RAM (Working Set):"
Get-Process | Sort-Object WorkingSet -Descending | Select-Object -First 5 Name, @{N='RAM_MB';E={[math]::Round($_.WorkingSet/1MB,2)}} | Format-Table -AutoSize

Write-Host "`n[7] Versione Windows e Aggiornamenti..." -ForegroundColor Yellow
Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" | Select-Object ProductName, ReleaseId, CurrentBuild | Format-Table -AutoSize

Write-Host "`n====== ANALISI COMPLETATA ======" -ForegroundColor Green
