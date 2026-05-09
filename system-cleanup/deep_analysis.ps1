Write-Host '=== STATO DISCO C: ===' -ForegroundColor Cyan
Get-PSDrive C | Select-Object @{N='Usato_GB';E={[math]::Round($_.Used/1GB,2)}}, @{N='Libero_GB';E={[math]::Round($_.Free/1GB,2)}}, @{N='Totale_GB';E={[math]::Round(($_.Used+$_.Free)/1GB,2)}} | Format-Table -AutoSize

Write-Host '=== ANALISI CARTELLE UTENTE (Top 10) ===' -ForegroundColor Yellow
$userProfile = $env:USERPROFILE
Get-ChildItem -Path $userProfile -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    if ($size -gt 0) {
        [PSCustomObject]@{ Cartella=$_.Name; GB=[math]::Round($size/1GB,2) }
    }
} | Sort-Object GB -Descending | Select-Object -First 10 | Format-Table -AutoSize

Write-Host '=== ANALISI APPDATA LOCAL (Top 10) ===' -ForegroundColor Yellow
$localAppData = $env:LOCALAPPDATA
Get-ChildItem -Path $localAppData -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    if ($size -gt 0) {
        [PSCustomObject]@{ App=$_.Name; GB=[math]::Round($size/1GB,2) }
    }
} | Sort-Object GB -Descending | Select-Object -First 10 | Format-Table -AutoSize
