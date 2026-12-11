# Builds the Windows app, then its installer and a zip file with everything it
# needs, and adds their SHA-256 to build\SHA256SUMS:
#   powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1
# Needs Inno Setup 6 (https://jrsoftware.org/isinfo.php, or `choco install innosetup`).
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Set-Location $root

# On GitHub, an error is also shown on the run's page, where it can be read
# without signing in.
function Stop-WithError([string]$Title, [string]$Text) {
    if ($env:GITHUB_ACTIONS) {
        $message = $Text.Replace('%', '%25').Replace("`r", '').Replace("`n", '%0A')
        Write-Output "::error title=$Title::$message"
    }
    Write-Error "$Title`n$Text" -ErrorAction Continue
    exit 1
}
trap { Stop-WithError 'Packaging failed' "$_`n$($_.InvocationInfo.PositionMessage)" }

# Runs a program and shows what it printed. Plugins print notes on the error
# stream, such as local_auth's "Nuget.exe not found", so only the exit code
# says whether it failed.
function Invoke-Logged([string]$Title, [scriptblock]$Command) {
    $ErrorActionPreference = 'Continue'
    $lines = @(& $Command 2>&1 | ForEach-Object { "$_" })
    $code = $LASTEXITCODE
    $lines | ForEach-Object { Write-Host $_ }
    if ($code -ne 0) {
        Stop-WithError $Title (($lines | Select-Object -Last 30) -join "`n")
    }
}

Invoke-Logged 'Windows build failed' { flutter build windows --release }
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
    (Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source
    foreach ($folder in ${env:ProgramFiles(x86)}, $env:ProgramFiles, "$env:LOCALAPPDATA\Programs") {
        if ($folder) {
            (Get-ChildItem "$folder\Inno Setup *\ISCC.exe" -ErrorAction SilentlyContinue |
                Sort-Object FullName | Select-Object -Last 1).FullName
        }
    }
) | Where-Object { $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup is not installed.' }
Write-Host "Inno Setup: $iscc"
$script = Join-Path $root 'windows\installer\dwaneeq.iss'
Invoke-Logged 'Installer build failed' {
    & $iscc /Q "/DAppVersion=$version" "/DSourceDir=$release" "/DOutputDir=$out" $script
}
$setup = Join-Path $out "Dwaneeq-$version-setup.exe"

# The app checks a downloaded update against this file. The Android job may
# add its line to the same file in the release.
$sums = Join-Path $out 'SHA256SUMS'
$lines = foreach ($file in $setup, $zip) {
    '{0}  {1}' -f (Get-FileHash $file -Algorithm SHA256).Hash.ToLower(), (Split-Path $file -Leaf)
}
[IO.File]::WriteAllText($sums, ($lines -join "`n") + "`n")
Write-Output $setup $zip $sums
