[CmdletBinding()]
param(
    [string]$ZWCADPath = 'C:\Program Files\ZWSOFT\ZWCAD 2026',
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Release'
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$zwDatabase = Join-Path $ZWCADPath 'ZwDatabaseMgd.dll'
$zwManaged = Join-Path $ZWCADPath 'ZwManaged.dll'

if (-not (Test-Path $csc)) {
    throw "C# compiler not found at $csc"
}

if (-not (Test-Path $zwDatabase) -or -not (Test-Path $zwManaged)) {
    throw "ZWCAD managed assemblies were not found under $ZWCADPath. Pass -ZWCADPath with the ZWCAD install folder."
}

$buildDir = Join-Path $root 'build\zwcad'
$distDir = Join-Path $root 'dist\ZWCAD'
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

function Invoke-Csc {
    param(
        [string]$Output,
        [string[]]$Sources,
        [string[]]$References,
        [string]$Defines = ''
    )

    $cscArgs = @('/nologo', '/target:library', '/platform:anycpu', "/out:$Output")
    if ($Configuration -eq 'Release') {
        $cscArgs += '/optimize+'
    }

    if ($Defines.Length -gt 0) {
        $cscArgs += "/define:$Defines"
    }

    foreach ($reference in $References) {
        $cscArgs += "/r:$reference"
    }

    $cscArgs += $Sources
    & $csc @cscArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Compilation failed for $Output"
    }
}

$coreSources = @(Get-ChildItem (Join-Path $root 'src\TextFramer.Core') -Recurse -Filter '*.cs' | ForEach-Object { $_.FullName })
$coreDll = Join-Path $buildDir 'TextFramer.Core.dll'
Invoke-Csc -Output $coreDll -Sources $coreSources -References @('System.dll', 'System.Core.dll')

$uiSources = @(Get-ChildItem (Join-Path $root 'src\TextFramer.UI') -Recurse -Filter '*.cs' | ForEach-Object { $_.FullName })
$uiDll = Join-Path $buildDir 'TextFramer.UI.dll'
Invoke-Csc -Output $uiDll -Sources $uiSources -References @(
    'System.dll',
    'System.Core.dll',
    'System.Drawing.dll',
    'System.Windows.Forms.dll',
    $coreDll
)

$hostSources = @(Get-ChildItem (Join-Path $root 'src\TextFramer.Host') -Recurse -Filter '*.cs' | ForEach-Object { $_.FullName })
$hostDll = Join-Path $distDir 'TextFramer.ZWCAD.dll'
Invoke-Csc -Output $hostDll -Sources $hostSources -Defines 'ZWCAD' -References @(
    'System.dll',
    'System.Core.dll',
    'System.Drawing.dll',
    'System.Windows.Forms.dll',
    $coreDll,
    $uiDll,
    $zwDatabase,
    $zwManaged
)

Copy-Item $coreDll $distDir -Force
Copy-Item $uiDll $distDir -Force

Write-Host ''
Write-Host 'ZWCAD build complete.' -ForegroundColor Green
Write-Host "  $hostDll"
Write-Host "  $coreDll"
Write-Host "  $uiDll"
Write-Host ''
Write-Host 'In ZWCAD run NETLOAD and select TextFramer.ZWCAD.dll, then type TEXTFRAME.' -ForegroundColor Cyan
