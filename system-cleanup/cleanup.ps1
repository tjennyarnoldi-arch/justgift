$deleted = 0
$errors = 0

function Remove-SafeFiles {
    param($Path, $Filter = '*')
    $count = 0
    Get-ChildItem -Path $Path -Recurse -Force -Filter $Filter -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            Remove-Item $_.FullName -Recurse -Force -ErrorAction Stop
            $count++
        } catch {
            # file in uso, skip
        }
    }
    return $count
}

Write-Host "====== PULIZIA IN CORSO ======" -ForegroundColor Cyan

# 1. Temp Utente
Write-Host "`n[1] Pulizia Temp Utente..." -ForegroundColor Yellow
$n = Remove-SafeFiles -Path $env:TEMP
Write-Host "    Rimossi $n elementi."
$deleted += $n

# 2. Temp Windows
Write-Host "`n[2] Pulizia Temp Windows..." -ForegroundColor Yellow
$n = Remove-SafeFiles -Path 'C:\Windows\Temp'
Write-Host "    Rimossi $n elementi."
$deleted += $n

# 3. Cache Windows Update (stop servizio, pulisci, riavvia)
Write-Host "`n[3] Pulizia Cache Aggiornamenti Windows..." -ForegroundColor Yellow
Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
$n = Remove-SafeFiles -Path 'C:\Windows\SoftwareDistribution\Download'
Start-Service -Name wuauserv -ErrorAction SilentlyContinue
Write-Host "    Rimossi $n elementi."
$deleted += $n

# 4. Prefetch
Write-Host "`n[4] Pulizia Prefetch..." -ForegroundColor Yellow
$n = Remove-SafeFiles -Path 'C:\Windows\Prefetch' -Filter '*.pf'
Write-Host "    Rimossi $n elementi."
$deleted += $n

# 5. Cache Miniature (thumbcache)
Write-Host "`n[5] Pulizia Cache Miniature..." -ForegroundColor Yellow
$thumbPath = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
$n = 0
Get-ChildItem -Path $thumbPath -Filter 'thumbcache_*.db' -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        Remove-Item $_.FullName -Force -ErrorAction Stop
        $n++
    } catch {}
}
Write-Host "    Rimossi $n file."
$deleted += $n

# 6. Svuota Cestino
Write-Host "`n[6] Svuotamento Cestino..." -ForegroundColor Yellow
try {
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    Write-Host "    Cestino svuotato."
} catch {
    Write-Host "    Cestino gia' vuoto o non accessibile."
}

Write-Host "`n====== PULIZIA COMPLETATA ======" -ForegroundColor Green
Write-Host "Totale elementi rimossi: $deleted" -ForegroundColor Green

# Verifica spazio disco recuperato
Write-Host "`n--- Spazio disco attuale ---" -ForegroundColor Cyan
Get-PSDrive C | Select-Object @{N='Drive';E={$_.Name}}, @{N='UsedGB';E={[math]::Round($_.Used/1GB,2)}}, @{N='FreeGB';E={[math]::Round($_.Free/1GB,2)}}, @{N='TotalGB';E={[math]::Round(($_.Used+$_.Free)/1GB,2)}} | Format-Table -AutoSize
