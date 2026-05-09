$deletedSize = 0

function Remove-ItemSafe {
    param([string]$Path)
    if (Test-Path $Path) {
        try {
            $size = (Get-ChildItem $Path -File -Recurse -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
            Remove-Item $Path -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "Rimosso: $Path" -ForegroundColor Gray
            return $size
        } catch {
            Write-Host "Impossibile rimuovere: $Path (in uso?)" -ForegroundColor Yellow
        }
    }
    return 0
}

Write-Host "=== ESECUZIONE PULIZIA PASSO 1 E 2 ===" -ForegroundColor Cyan

# --- PASSO 1: AppData & Cache ---
Write-Host "`n[1] Pulizia AppData e Cache Browser..." -ForegroundColor Yellow

# SquirrelTemp
$deletedSize += Remove-ItemSafe -Path "$env:LOCALAPPDATA\SquirrelTemp"

# Chrome Cache
$chromeCache = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache\*"
$deletedSize += Remove-ItemSafe -Path $chromeCache

# Brave Cache
$braveCache = "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Default\Cache\*"
$deletedSize += Remove-ItemSafe -Path $braveCache


# --- PASSO 2: Downloads ---
Write-Host "`n[2] Gestione Cartella Downloads..." -ForegroundColor Yellow

# Installer DaVinci Resolve
$davinciPath = "$env:USERPROFILE\Downloads\DaVinci_Resolve_20.1_Windows.zip"
if (Test-Path $davinciPath) {
    $size = (Get-Item $davinciPath).Length
    Remove-Item $davinciPath -Force
    Write-Host "Rimosso installer DaVinci Resolve (~$([math]::Round($size/1GB, 2)) GB)" -ForegroundColor Gray
    $deletedSize += $size
}

# Altri installer vecchi (>30 giorni)
Write-Host "Ricerca altri installer (.exe, .msi) vecchi in Downloads..." -ForegroundColor Gray
Get-ChildItem -Path "$env:USERPROFILE\Downloads" -Include *.exe, *.msi -Recurse -ErrorAction SilentlyContinue | 
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-30) } | 
    ForEach-Object {
        $size = $_.Length
        Remove-Item $_.FullName -Force
        Write-Host "Rimosso installer vecchio: $($_.Name) (~$([math]::Round($size/1MB, 2)) MB)" -ForegroundColor Gray
        $deletedSize += $size
    }

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "PULIZIA COMPLETATA!" -ForegroundColor Green
Write-Host "Spazio totale recuperato: $([math]::Round($deletedSize/1GB, 2)) GB" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

# Verifica nuovo stato disco
Get-PSDrive C | Select-Object @{N='Nuovo_Libero_GB';E={[math]::Round($_.Free/1GB,2)}} | Format-Table -AutoSize
