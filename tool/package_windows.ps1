# Builds the Windows app and puts everything it needs in one zip file:
#   powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Set-Location $root

flutter build windows --release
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
$zip = Join-Path $root "build\Dwaneeq-$version-windows.zip"
$folder = Join-Path $root 'build\Dwaneeq'
if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
Copy-Item $release $folder -Recurse
Compress-Archive -Path $folder -DestinationPath $zip -Force
Write-Output $zip
