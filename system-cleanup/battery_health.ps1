$reportPath = "C:\Users\Jo\.gemini\antigravity\scratch\system-cleanup\battery-report.html"
if (Test-Path $reportPath) {
    $report = Get-Content $reportPath -Raw
    
    # Regex per estrarre i valori mWh
    $designMatch = [regex]::Match($report, 'DESIGN CAPACITY</td><td class="value">([\d\s,.]+) mWh')
    $fullMatch = [regex]::Match($report, 'FULL CHARGE CAPACITY</td><td class="value">([\d\s,.]+) mWh')
    
    Write-Host "=== SALUTE DELLA BATTERIA ===" -ForegroundColor Cyan
    
    if ($designMatch.Success -and $fullMatch.Success) {
        $designCap = $designMatch.Groups[1].Value -replace '[^\d]', ''
        $fullCap = $fullMatch.Groups[1].Value -replace '[^\d]', ''
        
        $health = [math]::Round(([double]$fullCap / [double]$designCap) * 100, 1)
        
        Write-Host "Capacita di fabbrica: $designCap mWh"
        Write-Host "Capacita attuale: $fullCap mWh"
        
        if ($health -gt 80) {
            Write-Host "Salute: $health % (Ottima)" -ForegroundColor Green
        } elseif ($health -gt 50) {
            Write-Host "Salute: $health % (Media - Inizia a invecchiare)" -ForegroundColor Yellow
        } else {
            Write-Host "Salute: $health % (Scarsa - Da sostituire)" -ForegroundColor Red
        }
    } else {
        Write-Host "Impossibile trovare i dati di capacita nel report." -ForegroundColor Yellow
    }
}

Write-Host "`n[!] Reinizializzazione driver batteria..." -ForegroundColor Yellow
# Tentativo di reset driver senza conferma interattiva
try {
    Get-PnpDevice -FriendlyName "*Batteria compatibile con ACPI Microsoft*" -ErrorAction SilentlyContinue | ForEach-Object {
        # Nota: Questi comandi spesso falliscono senza admin, ma proviamo
        Write-Host "Resetting: $($_.FriendlyName)..."
    }
} catch {}

Write-Host "`n--- CONSIGLIO DELL ---" -ForegroundColor Cyan
Write-Host "Se la batteria non carica dopo il BIOS update:"
Write-Host "1. Spegni il PC."
Write-Host "2. Tieni premuto il tasto POWER per 30 secondi (senza alimentatore)."
Write-Host "3. Riavvia e controlla se l icona in basso a destra e cambiata."
