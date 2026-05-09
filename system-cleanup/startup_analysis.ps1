Write-Host '=== PROGRAMMI IN AVVIO AUTOMATICO ===' -ForegroundColor Cyan
Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, Location, User | Format-Table -AutoSize

Write-Host '`n=== REGISTRO AVVIO (User) ===' -ForegroundColor Yellow
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue | 
    Get-Member -MemberType NoteProperty | Where-Object { $_.Name -notmatch 'PSPath|PSParentPath|PSChildName|PSDrive|PSProvider' } | 
    Select-Object Name, @{N='Command';E={(Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').($_.Name)}} | 
    Format-Table -AutoSize

Write-Host '`n=== REGISTRO AVVIO (System) ===' -ForegroundColor Yellow
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue | 
    Get-Member -MemberType NoteProperty | Where-Object { $_.Name -notmatch 'PSPath|PSParentPath|PSChildName|PSDrive|PSProvider' } | 
    Select-Object Name, @{N='Command';E={(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run').($_.Name)}} | 
    Format-Table -AutoSize

Write-Host '`n=== STATO AVVIO RAPIDO (Fast Startup) ===' -ForegroundColor Yellow
try {
    $fastStartup = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name HiberbootEnabled -ErrorAction SilentlyContinue
    if ($fastStartup.HiberbootEnabled -eq 1) {
        Write-Host '✅ Avvio Rapido: ATTIVO' -ForegroundColor Green
    } else {
        Write-Host '❌ Avvio Rapido: DISATTIVATO (Consigliato attivarlo)' -ForegroundColor Red
    }
} catch {
    Write-Host 'Impossibile leggere impostazione Avvio Rapido'
}

Write-Host '`n=== TIPO DI DISCO (SSD vs HDD) ===' -ForegroundColor Yellow
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, @{N='Size_GB';E={[math]::Round($_.Size/1GB,0)}} | Format-Table -AutoSize
