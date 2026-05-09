Write-Host "====== ANALISI SPAZIO DISCO C: ======" -ForegroundColor Cyan
Write-Host "Scansione in corso... (potrebbe richiedere qualche minuto)" -ForegroundColor Gray

function Get-FolderSize {
    param([string]$Path)
    try {
        $size = (Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue | 
                 Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        return [math]::Round($size / 1GB, 2)
    } catch { return 0 }
}

# Cartelle di primo livello da analizzare
$topFolders = @(
    'C:\Windows',
    'C:\Program Files',
    'C:\Program Files (x86)',
    $env:USERPROFILE,
    'C:\ProgramData',
    'C:\Users'
)

Write-Host "`n--- TOP CARTELLE PRINCIPALI ---" -ForegroundColor Yellow
$results = @()
foreach ($folder in $topFolders) {
    if (Test-Path $folder) {
        $gb = Get-FolderSize -Path $folder
        $results += [PSCustomObject]@{ Cartella = $folder; DimensioneGB = $gb }
    }
}
$results | Sort-Object DimensioneGB -Descending | Format-Table -AutoSize

# Analisi sottocartelle utente
Write-Host "`n--- SOTTOCARTELLE UTENTE ($env:USERPROFILE) ---" -ForegroundColor Yellow
$userSubs = @()
Get-ChildItem -Path $env:USERPROFILE -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $gb = Get-FolderSize -Path $_.FullName
    $userSubs += [PSCustomObject]@{ Cartella = $_.FullName; DimensioneGB = $gb }
}
$userSubs | Sort-Object DimensioneGB -Descending | Select-Object -First 10 | Format-Table -AutoSize

# Analisi sottocartelle AppData
$appDataPath = $env:APPDATA
Write-Host "`n--- TOP 10 APP PIU' PESANTI (AppData\Roaming) ---" -ForegroundColor Yellow
$appSubs = @()
Get-ChildItem -Path $appDataPath -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $gb = Get-FolderSize -Path $_.FullName
    $appSubs += [PSCustomObject]@{ App = $_.Name; DimensioneGB = $gb; Percorso = $_.FullName }
}
$appSubs | Sort-Object DimensioneGB -Descending | Select-Object -First 10 | Format-Table App, DimensioneGB -AutoSize

# AppData Local
$localAppData = $env:LOCALAPPDATA
Write-Host "`n--- TOP 10 APP PIU' PESANTI (AppData\Local) ---" -ForegroundColor Yellow
$localSubs = @()
Get-ChildItem -Path $localAppData -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $gb = Get-FolderSize -Path $_.FullName
    $localSubs += [PSCustomObject]@{ App = $_.Name; DimensioneGB = $gb; Percorso = $_.FullName }
}
$localSubs | Sort-Object DimensioneGB -Descending | Select-Object -First 10 | Format-Table App, DimensioneGB -AutoSize

# File singoli piu grandi su tutto il disco
Write-Host "`n--- TOP 15 FILE PIU' GRANDI SU C: ---" -ForegroundColor Yellow
Write-Host "(Esclude Windows\WinSxS e cartelle di sistema critiche)" -ForegroundColor Gray
Get-ChildItem -Path 'C:\' -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object { !$_.PSIsContainer -and $_.FullName -notmatch 'WinSxS|pagefile|hiberfil|swapfile' } |
    Sort-Object Length -Descending |
    Select-Object -First 15 |
    Select-Object @{N='DimensioneMB';E={[math]::Round($_.Length/1MB,1)}}, FullName |
    Format-Table -AutoSize

Write-Host "`n====== ANALISI COMPLETATA ======" -ForegroundColor Green
