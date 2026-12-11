# Builds the Windows app, then its installer and a zip file with everything it
# needs, and adds their SHA-256 to build\SHA256SUMS:
#   powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1
# Needs Inno Setup 6 (https://jrsoftware.org/isinfo.php, or `choco install innosetup`).
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Set-Location $root

# Plugins print notes on the error stream, such as local_auth's "Nuget.exe not
# found". Only the exit code says whether the build failed.
cmd /c "flutter build windows --release 2>&1"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$release = Join-Path $root 'build\windows\x64\runner\Release'

# Not every PC has these parts of Visual C++, so the app brings its own.
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$studio = & $vswhere -latest -products * -property installationPath
$runtime = Get-ChildItem "$studio\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory |
    Sort-Object FullName | Select-Object -Last 1
foreach ($name in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    Copy-Item (Join-Path $runtime.FullName $name) $release
}

$version = (Select-String -Path pubspec.yaml -Pattern '^version: ([\d.]+)').Matches[0].Groups[1].Value
$out = Join-Path $root 'build'

$zip = Join-Path $out "Dwaneeq-$version-windows.zip"
$folder = Join-Path $out 'Dwaneeq'
if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
Copy-Item $release $folder -Recurse
Compress-Archive -Path $folder -DestinationPath $zip -Force

$iscc = @(
    (Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source,
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 is not installed.' }
& $iscc /Q "/DAppVersion=$version" "/DSourceDir=$release" "/DOutputDir=$out" `
    (Join-Path $root 'windows\installer\dwaneeq.iss')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$setup = Join-Path $out "Dwaneeq-$version-setup.exe"

# The app checks a downloaded update against this file. The Android job may
# add its line to the same file in the release.
$sums = Join-Path $out 'SHA256SUMS'
$lines = foreach ($file in $setup, $zip) {
    '{0}  {1}' -f (Get-FileHash $file -Algorithm SHA256).Hash.ToLower(), (Split-Path $file -Leaf)
}
[IO.File]::WriteAllText($sums, ($lines -join "`n") + "`n")
Write-Output $setup $zip $sums
