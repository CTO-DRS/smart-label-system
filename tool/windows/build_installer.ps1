# Builds installer\windows\Output\SmartLabel-Setup-<version>.exe with Inno Setup.
# Installs Inno Setup through Chocolatey when the runner does not have it.
param([string]$ReleaseDir = 'app\build\windows\x64\runner\Release')
$ErrorActionPreference = 'Stop'
$line = Select-String -Path app\pubspec.yaml -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)' | Select-Object -First 1
if (-not $line) { throw 'version not found in app/pubspec.yaml' }
$version = $line.Matches[0].Groups[1].Value
function Find-Iscc {
  foreach ($root in @(${env:ProgramFiles(x86)}, $env:ProgramFiles, "$env:LOCALAPPDATA\Programs")) {
    if (-not $root) { continue }
    $hit = Get-ChildItem -Path $root -Filter ISCC.exe -Recurse -Depth 2 -ErrorAction SilentlyContinue |
      Where-Object { $_.DirectoryName -like '*Inno Setup*' } | Select-Object -First 1
    if ($hit) { return $hit.FullName }
  }
  return $null
}
$iscc = Find-Iscc
if (-not $iscc) {
  choco install innosetup -y --no-progress | Out-Host
  $iscc = Find-Iscc
}
if (-not $iscc) { throw 'ISCC.exe not found after install' }
Write-Host "ISCC: $iscc"
$release = (Resolve-Path $ReleaseDir).Path
& $iscc "/DAppVersion=$version" "/DSourceDir=$release" installer\windows\smart_label.iss
if ($LASTEXITCODE -ne 0) { throw "ISCC failed ($LASTEXITCODE)" }
$setup = Get-Item "installer\windows\Output\SmartLabel-Setup-$version.exe"
$hash = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLower()
Write-Host "setup: $($setup.Name) $($setup.Length) bytes sha256 $hash"
"$hash  $($setup.Name)" | Out-File -Encoding ascii "installer\windows\Output\SHA256SUMS.txt"
