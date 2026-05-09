$report = @()

# 1. Temp Utente
$userTempPath = $env:TEMP
$userTempSize = (Get-ChildItem -Path $userTempPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
$report += [PSCustomObject]@{ ID=1; Categoria='Temp Utente'; SizeMB=[math]::Round($userTempSize/1MB,2); Sicuro='SI'; Percorso=$userTempPath }

# 2. Temp Windows
$winTempPath = 'C:\Windows\Temp'
$winTempSize = (Get-ChildItem -Path $winTempPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
$report += [PSCustomObject]@{ ID=2; Categoria='Temp Windows'; SizeMB=[math]::Round($winTempSize/1MB,2); Sicuro='SI'; Percorso=$winTempPath }

# 3. Cache Windows Update
$wuPath = 'C:\Windows\SoftwareDistribution\Download'
$wuSize = (Get-ChildItem -Path $wuPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
$report += [PSCustomObject]@{ ID=3; Categoria='Cache Aggiornamenti Windows'; SizeMB=[math]::Round($wuSize/1MB,2); Sicuro='SI'; Percorso=$wuPath }

# 4. Prefetch
$prefetchPath = 'C:\Windows\Prefetch'
$prefetchSize = (Get-ChildItem -Path $prefetchPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
$report += [PSCustomObject]@{ ID=4; Categoria='Prefetch Windows'; SizeMB=[math]::Round($prefetchSize/1MB,2); Sicuro='SI'; Percorso=$prefetchPath }

# 5. Windows.old
$winOldPath = 'C:\Windows.old'
if (Test-Path $winOldPath) {
    $winOldSize = (Get-ChildItem -Path $winOldPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    $report += [PSCustomObject]@{ ID=5; Categoria='Vecchia installazione Windows'; SizeMB=[math]::Round($winOldSize/1MB,2); Sicuro='SI'; Percorso=$winOldPath }
} else {
    $report += [PSCustomObject]@{ ID=5; Categoria='Vecchia installazione Windows'; SizeMB=0; Sicuro='N/A'; Percorso='NON PRESENTE' }
}

# 6. Cache Miniature
$thumbPath = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
$thumbSize = (Get-ChildItem -Path $thumbPath -Filter 'thumbcache_*.db' -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
$report += [PSCustomObject]@{ ID=6; Categoria='Cache Miniature'; SizeMB=[math]::Round($thumbSize/1MB,2); Sicuro='SI'; Percorso=$thumbPath }

# 7. Crash Dump Minidump
$dumpPath = 'C:\Windows\Minidump'
if (Test-Path $dumpPath) {
    $dumpSize = (Get-ChildItem -Path $dumpPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    $report += [PSCustomObject]@{ ID=7; Categoria='File Crash (Minidump)'; SizeMB=[math]::Round($dumpSize/1MB,2); Sicuro='SI'; Percorso=$dumpPath }
} else {
    $report += [PSCustomObject]@{ ID=7; Categoria='File Crash (Minidump)'; SizeMB=0; Sicuro='N/A'; Percorso='NON PRESENTE' }
}

# 8. Log eventi grandi
Write-Host "=== LOG EVENTI GRANDI (>10MB) ===" -ForegroundColor Yellow
Get-WinEvent -ListLog * -ErrorAction SilentlyContinue | Where-Object { $_.FileSize -gt 10MB } | Sort-Object FileSize -Descending | Select-Object -First 5 | ForEach-Object {
    Write-Host "  $($_.LogName): $([math]::Round($_.FileSize/1MB,2)) MB"
}

# Output tabella
Write-Host ""
Write-Host "=== REPORT FILE OBSOLETI ===" -ForegroundColor Cyan
$report | Format-Table ID, Categoria, SizeMB, Sicuro -AutoSize

$totale = ($report | Measure-Object -Property SizeMB -Sum).Sum
$totaleGB = [math]::Round($totale/1024, 2)
Write-Host ">>> TOTALE SPAZIO RECUPERABILE: $totale MB ($totaleGB GB)" -ForegroundColor Green
