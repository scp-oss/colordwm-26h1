# HDR watch: включает LUT colordwm, только пока в Windows включён HDR (проверка раз в 3 с).
# Заодно это автозапуск поправки при входе (берётся последняя из config.xml colordwm).
param([string]$Dir = (Join-Path $env:USERPROFILE 'Desktop\colordwm'))
$ErrorActionPreference = 'SilentlyContinue'
$dir = $Dir
$log = Join-Path $env:LOCALAPPDATA 'colordwm-26h1\hdrwatch.log'
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null
$env:COLORDWM_NO_ANALYTICS = '1'
Add-Type -Namespace X -Name D -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct LUID { public uint Lo; public int Hi; }
[StructLayout(LayoutKind.Sequential)] public struct PATH { public LUID sa; public uint sid; public uint sm; public uint ss; public LUID ta; public uint tid; public uint tm; public uint tech; public uint rot; public uint scal; public uint rrN; public uint rrD; public uint so; public int tav; public uint ts; public uint fl; }
[StructLayout(LayoutKind.Sequential)] public struct ACI { public uint type; public uint size; public LUID a; public uint id; public uint v; public uint enc; public uint bpc; }
[DllImport("user32.dll")] public static extern int GetDisplayConfigBufferSizes(uint f, out uint np, out uint nm);
[DllImport("user32.dll")] public static extern int QueryDisplayConfig(uint f, ref uint np, [Out] PATH[] p, ref uint nm, [Out] byte[] m, IntPtr t);
[DllImport("user32.dll")] public static extern int DisplayConfigGetDeviceInfo(ref ACI r);
'@
function HdrOn {
  $np = 0; $nm = 0
  if ([X.D]::GetDisplayConfigBufferSizes(2, [ref]$np, [ref]$nm) -ne 0) { return $null }
  $paths = New-Object X.D+PATH[] $np; $modes = New-Object byte[] ($nm * 64)
  if ([X.D]::QueryDisplayConfig(2, [ref]$np, $paths, [ref]$nm, $modes, [IntPtr]::Zero) -ne 0) { return $null }
  foreach ($p in $paths[0..($np-1)]) {
    $r = New-Object X.D+ACI; $r.type = 9; $r.size = 32; $r.a = $p.ta; $r.id = $p.tid
    if ([X.D]::DisplayConfigGetDeviceInfo([ref]$r) -eq 0 -and ($r.v -band 2)) { return $true }
  }
  return $false
}
function Gui([string]$a) {
  Get-Process DwmLutGUI | Stop-Process -Force
  Start-Sleep -Milliseconds 800
  Start-Process -FilePath "$dir\DwmLutGUI.exe" -ArgumentList $a -WorkingDirectory $dir
}
$prev = $null
while ($true) {
  $on = HdrOn
  if ($on -ne $null -and $on -ne $prev) {
    Start-Sleep -Seconds 2
    if ($on) { Gui '-apply -minimize' } else { Gui '-disable -exit' }
    Add-Content $log ("{0:yyyy-MM-dd HH:mm:ss} HDR {1} -> LUT {2}" -f (Get-Date), $on, $(if ($on) {'on'} else {'off'}))
    $prev = $on
  }
  Start-Sleep -Seconds 3
}
