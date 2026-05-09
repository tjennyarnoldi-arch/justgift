Write-Host '=== FILE GRANDI (>500MB) IN DOWNLOADS E DESKTOP ===' -ForegroundColor Cyan
$paths = @("$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop")
Get-ChildItem -Path $paths -File -Recurse -Force -ErrorAction SilentlyContinue | 
    Where-Object { $_.Length -gt 500MB } | 
    Select-Object @{N='Folder';E={$_.Directory.Name}}, Name, @{N='Size_GB';E={[math]::Round($_.Length/1GB,2)}} | 
    Sort-Object Size_GB -Descending | 
    Format-Table -AutoSize
