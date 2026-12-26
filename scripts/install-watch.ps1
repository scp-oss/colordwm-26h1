# Автоприменение поправки HDR при входе в Windows: задача планировщика «colordwm-26h1 HDR watch».
#   install-watch.ps1 [-Dir <папка colordwm>]   - поставить
#   install-watch.ps1 -Remove                   - убрать
param([string]$Dir = (Join-Path $env:USERPROFILE 'Desktop\colordwm'), [switch]$Remove)
$name = 'colordwm-26h1 HDR watch'
if ($Remove) {
    schtasks /delete /f /tn $name | Out-Null
    Get-Process DwmLutGUI -ErrorAction SilentlyContinue | Stop-Process -Force
    Write-Host 'Задача удалена.'; exit
}
if (-not (Test-Path (Join-Path $Dir 'DwmLutGUI.exe'))) { Write-Host "Нет DwmLutGUI.exe в $Dir" -ForegroundColor Red; exit 1 }
$ps = Join-Path $PSScriptRoot 'hdrwatch.ps1'
$tr = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ps`" -Dir `"$Dir`""
schtasks /create /f /tn $name /sc onlogon /rl highest /it /tr $tr | Out-Null
schtasks /run /tn $name | Out-Null
Write-Host "Готово: при входе и при включении HDR поправка применяется сама. Лог: $env:LOCALAPPDATA\colordwm-26h1\hdrwatch.log" -ForegroundColor Green
