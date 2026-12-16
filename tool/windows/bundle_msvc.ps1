# Copies the Microsoft C++ runtime DLLs the Flutter Windows build imports next to
# SmartLabel.exe (app-local deployment, allowed by the VC++ redistributable licence),
# so the app runs on PCs without "Microsoft Visual C++ Redistributable" installed.
# Prints the real imports (dumpbin) so the CI log proves which DLLs are needed.
param([Parameter(Mandatory = $true)][string]$ReleaseDir)
$ErrorActionPreference = 'Stop'
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$dumpbin = & $vswhere -latest -products * -find 'VC\Tools\MSVC\**\bin\Hostx64\x64\dumpbin.exe' | Select-Object -First 1
if (-not $dumpbin) { throw 'dumpbin.exe not found' }
$wanted = @{}
Get-ChildItem $ReleaseDir -Recurse -Include *.exe, *.dll | ForEach-Object {
  $deps = & $dumpbin /nologo /dependents $_.FullName | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '\.dll$' }
  Write-Host "== $($_.Name): $($deps -join ', ')"
  foreach ($d in $deps) {
    if ($d -match '^(msvcp140.*|vcruntime140.*|concrt140)\.dll$') { $wanted[$d.ToLower()] = $true }
  }
}
if ($wanted.Count -eq 0) { Write-Host 'No MSVC runtime imports found.'; exit 0 }
# vcruntime140_1.dll is loaded by vcruntime140 on x64 for C++ exceptions; always ship it.
$wanted['vcruntime140_1.dll'] = $true
foreach ($name in $wanted.Keys) {
  $src = Join-Path $env:WINDIR "System32\$name"
  if (-not (Test-Path $src)) { throw "missing runtime $src" }
  Copy-Item $src -Destination $ReleaseDir -Force
  $v = (Get-Item $src).VersionInfo.FileVersion
  Write-Host "bundled $name ($v)"
}
