# Builds a self-contained Linux release in publish/, with Node.js included, so the server needs neither Node.js
# nor npm. Run "npm install" first if the packages have changed.
#   .\deploy\publish.ps1
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot -Parent
$publish = Join-Path $root 'publish'
$out = Join-Path $publish 'linux-x64'
$tar = "$env:SystemRoot\System32\tar.exe"

Push-Location $root
try {
    npm run build
    if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
} finally { Pop-Location }

if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory $out | Out-Null
Copy-Item (Join-Path $root 'dist\standalone') (Join-Path $out 'app') -Recurse

# Bundle the newest Node.js 24, checked against the checksum nodejs.org publishes for it.
$base = 'https://nodejs.org/dist/latest-v24.x'
$sums = (Invoke-WebRequest "$base/SHASUMS256.txt" -UseBasicParsing).Content
if ($sums -notmatch '(?m)^([0-9a-f]{64})  (node-(v[\d.]+)-linux-x64)\.tar\.gz') { throw 'Node.js download not found.' }
$hash, $name, $version = $Matches[1], $Matches[2], $Matches[3]
$download = Join-Path $publish "$name.tar.gz"
if (-not (Test-Path $download)) { Invoke-WebRequest "$base/$name.tar.gz" -OutFile $download -UseBasicParsing }
if ((Get-FileHash $download -Algorithm SHA256).Hash -ne $hash) {
    Remove-Item $download
    throw 'The Node.js download is damaged. Run this again.'
}
& $tar -xzf $download -C $out --strip-components=2 "$name/bin/node"
if ($LASTEXITCODE -ne 0) { throw 'Unpacking Node.js failed.' }

$archive = Join-Path $publish 'profile-editor-linux-x64.tar.gz'
& $tar -czf $archive -C $out .
if ($LASTEXITCODE -ne 0) { throw 'Packing failed.' }
Write-Host "Release with Node.js $version`: $archive"
