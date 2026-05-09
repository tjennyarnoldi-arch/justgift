Write-Host "====== ANALISI RAPIDA SPAZIO DISCO ======" -ForegroundColor Cyan

# Funzione rapida con robocopy /L (non copia, solo conta)
function Get-FolderSizeFast {
    param([string]$Path)
    try {
        $result = robocopy $Path NULL /L /S /NJH /BYTES /NC /NDL /XJ 2>$null | Select-String "Bytes"
        if ($result) {
            $bytes = [regex]::Match($result[-1], '[\d,]+').Value -replace ',',''
            return [math]::Round([long]$bytes / 1GB, 2)
        }
    } catch {}
    return 0
}

Write-Host "`n[1/4] Cartelle principali di C:\" -ForegroundColor Yellow
$mainFolders = @(
    'C:\Windows',
    'C:\Program Files',
    'C:\Program Files (x86)',
    'C:\ProgramData',
    "C:\Users\$env:USERNAME"
)
$mainResults = @()
foreach ($f in $mainFolders) {
    if (Test-Path $f) {
        $gb = Get-FolderSizeFast -Path $f
        $mainResults += [PSCustomObject]@{ Cartella=$f; GB=$gb }
        Write-Host "  $f -> $gb GB"
    }
}

Write-Host "`n[2/4] Sottocartelle utente" -ForegroundColor Yellow
$userPath = "C:\Users\$env:USERNAME"
$userResults = @()
Get-ChildItem $userPath -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $gb = Get-FolderSizeFast -Path $_.FullName
    $userResults += [PSCustomObject]@{ Cartella=$_.Name; GB=$gb }
    Write-Host "  $($_.Name) -> $gb GB"
}

Write-Host "`n[3/4] AppData\Local (top apps)" -ForegroundColor Yellow
$localResults = @()
Get-ChildItem "$env:LOCALAPPDATA" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $gb = Get-FolderSizeFast -Path $_.FullName
    if ($gb -gt 0.01) {
        $localResults += [PSCustomObject]@{ App=$_.Name; GB=$gb }
    }
}

Write-Host "`n[4/4] AppData\Roaming (top apps)" -ForegroundColor Yellow
$roamingResults = @()
Get-ChildItem "$env:APPDATA" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $gb = Get-FolderSizeFast -Path $_.FullName
    if ($gb -gt 0.01) {
        $roamingResults += [PSCustomObject]@{ App=$_.Name; GB=$gb }
    }
}

# --- REPORT FINALE ---
Write-Host "`n`n========================================" -ForegroundColor Cyan
Write-Host "           REPORT FINALE" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host ">> CARTELLE PRINCIPALI" -ForegroundColor Yellow
$mainResults | Sort-Object GB -Descending | Format-Table -AutoSize

Write-Host ">> CARTELLE UTENTE" -ForegroundColor Yellow
$userResults | Sort-Object GB -Descending | Format-Table -AutoSize

Write-Host ">> TOP 10 AppData\Local" -ForegroundColor Yellow
$localResults | Sort-Object GB -Descending | Select-Object -First 10 | Format-Table -AutoSize

Write-Host ">> TOP 10 AppData\Roaming" -ForegroundColor Yellow
$roamingResults | Sort-Object GB -Descending | Select-Object -First 10 | Format-Table -AutoSize

# Spazio disco corrente
Write-Host ">> SPAZIO DISCO CORRENTE" -ForegroundColor Yellow
Get-PSDrive C | Select-Object @{N='Usato(GB)';E={[math]::Round($_.Used/1GB,2)}}, @{N='Libero(GB)';E={[math]::Round($_.Free/1GB,2)}}, @{N='Totale(GB)';E={[math]::Round(($_.Used+$_.Free)/1GB,2)}} | Format-Table -AutoSize

Write-Host "====== ANALISI COMPLETATA ======" -ForegroundColor Green
