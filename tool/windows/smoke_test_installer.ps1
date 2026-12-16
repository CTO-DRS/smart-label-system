# CI smoke test: silent per-user install -> files, shortcut, file association ->
# launch the app and check it stays alive -> silent uninstall -> everything removed.
param([Parameter(Mandatory = $true)][string]$Setup)
$ErrorActionPreference = 'Stop'
function Fail($m) { Write-Host "::error::$m"; exit 1 }
$dir = Join-Path $env:LOCALAPPDATA 'Programs\Smart Label'
$exe = Join-Path $dir 'SmartLabel.exe'
$log = Join-Path $env:RUNNER_TEMP 'sls-install.log'

Write-Host "== install $Setup"
$p = Start-Process -FilePath $Setup -ArgumentList '/VERYSILENT', '/CURRENTUSER', '/SUPPRESSMSGBOXES', '/NORESTART', '/TASKS=assoc', "/LOG=$log" -Wait -PassThru
Get-Content $log -Tail 15
if ($p.ExitCode -ne 0) { Fail "setup exit code $($p.ExitCode)" }
if (-not (Test-Path $exe)) { Fail "missing $exe" }
foreach ($f in 'flutter_windows.dll', 'data\app.so', 'data\icudtl.dat', 'sqlite3.dll', 'SmartLabel.ico', 'unins000.exe') {
  if (-not (Test-Path (Join-Path $dir $f))) { Fail "missing $f" }
}
Get-ChildItem $dir -Filter *.dll | ForEach-Object { Write-Host "  dll: $($_.Name)" }
$lnk = Get-ChildItem "$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Filter *.lnk -Recurse | Where-Object { $_.Name -match 'Smart Label|الملصقات' }
if (-not $lnk) { Fail 'Start Menu shortcut not found' }
Write-Host "shortcut: $($lnk[0].FullName)"
$assoc = (Get-ItemProperty 'HKCU:\Software\Classes\.slabel' -ErrorAction SilentlyContinue).'(default)'
if ($assoc -ne 'SmartLabel.Design') { Fail ".slabel association missing (got '$assoc')" }
$cmd = (Get-ItemProperty 'HKCU:\Software\Classes\SmartLabel.Design\shell\open\command').'(default)'
Write-Host "open command: $cmd"
$un = Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall' | Where-Object { $_.PSChildName -like '*CB45D2B9*' }
if (-not $un) { Fail 'uninstall entry missing' }
Write-Host "uninstall entry: $((Get-ItemProperty $un.PSPath).DisplayName) $((Get-ItemProperty $un.PSPath).DisplayVersion)"

Write-Host '== launch'
$app = Start-Process -FilePath $exe -PassThru
Start-Sleep -Seconds 12
if ($app.HasExited) { Fail "app exited early with code $($app.ExitCode)" }
$app.Refresh()
Write-Host "app alive after 12 s: pid $($app.Id), working set $([math]::Round($app.WorkingSet64 / 1MB)) MB, title '$($app.MainWindowTitle)'"
$dataDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SmartLabel'
if (Test-Path (Join-Path $dataDir 'sls.sqlite')) { Write-Host "database created in $dataDir" } else { Write-Host "::warning::no database in $dataDir yet" }
Stop-Process -Id $app.Id -Force
Start-Sleep -Seconds 2

Write-Host '== uninstall'
$u = Start-Process -FilePath (Join-Path $dir 'unins000.exe') -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -Wait -PassThru
# The uninstaller re-launches itself from %TEMP%; wait for the files to go.
for ($i = 0; $i -lt 60 -and (Test-Path $exe); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path $exe) { Fail 'app still present after uninstall' }
if (Test-Path 'HKCU:\Software\Classes\SmartLabel.Design') { Fail 'association left behind' }
if (Test-Path $dataDir) { Write-Host "user data kept (silent uninstall): $dataDir" }
Write-Host "uninstall ok (exit $($u.ExitCode))"
