Write-Host "=== ANALISI PRESTAZIONI POST-RIPRISTINO ===" -ForegroundColor Cyan

# 1. Controllo Velocita Processore (Throttling check)
Write-Host "[1] Controllo velocita CPU..." -ForegroundColor Yellow
$cpu = Get-CimInstance Win32_Processor
$currentSpeed = (Get-Counter '\Processor Information(_Total)\Processor Frequency').CounterSamples.CookedValue
Write-Host "  CPU: $($cpu.Name)"
Write-Host "  Velocita di base: $($cpu.MaxClockSpeed) MHz"
Write-Host "  Velocita attuale: $currentSpeed MHz"
if ($currentSpeed -lt ($cpu.MaxClockSpeed * 0.5)) {
    Write-Host "⚠️ ATTENZIONE: La CPU sembra girare a velocita ridotta (Throttling)!" -ForegroundColor Red
}

# 2. Analisi dell'ultimo Avvio (Boot Duration)
Write-Host "`n[2] Analisi tempi di avvio (ultimi 3)..." -ForegroundColor Yellow
Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Diagnostics-Performance/Operational'; ID=100} -MaxEvents 3 -ErrorAction SilentlyContinue | 
    Select-Object TimeGenerated, @{N='BootTime_Sec';E={$_.Properties[0].Value / 1000}} | Format-Table -AutoSize

# 3. Stato Indicizzazione (Windows Search)
Write-Host "`n[3] Stato Indicizzazione..." -ForegroundColor Yellow
$search = Get-Service WSearch -ErrorAction SilentlyContinue
Write-Host "  Stato servizio Search: $($search.Status)"
$perfSearch = Get-Counter '\Search Indexer\Items Indexed' -ErrorAction SilentlyContinue
Write-Host "  Elementi indicizzati: $($perfSearch.CounterSamples.CookedValue)"

# 4. Errori Explorer (Shell)
Write-Host "`n[4] Errori recenti di Explorer/Barra applicazioni..." -ForegroundColor Yellow
Get-WinEvent -FilterHashtable @{LogName='Application'; ProviderName='Application Hang'} -MaxEvents 5 -ErrorAction SilentlyContinue | 
    Where-Object { $_.Message -like '*explorer.exe*' } | Select-Object TimeGenerated, Message | Format-List

# 5. Processi che occupano Disco/CPU ora
Write-Host "`n[5] Processi pesanti in corso..." -ForegroundColor Yellow
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, @{N='CPU_s';E={$_.CPU}} | Format-Table -AutoSize
