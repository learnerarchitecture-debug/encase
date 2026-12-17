[CmdletBinding()]
param(
    [string]$AutoCADPath = 'C:\Program Files\Autodesk\AutoCAD 2024',
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Release'
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$acCore = Join-Path $AutoCADPath 'AcCoreMgd.dll'
$acDb = Join-Path $AutoCADPath 'AcDbMgd.dll'
$acMgd = Join-Path $AutoCADPath 'AcMgd.dll'

if (-not (Test-Path $csc)) {
    throw "C# compiler not found at $csc"
}

if (-not (Test-Path $acCore) -or -not (Test-Path $acDb) -or -not (Test-Path $acMgd)) {
    throw "AutoCAD managed assemblies were not found under $AutoCADPath. Install the AutoCAD .NET API or pass -AutoCADPath."
}

$buildDir = Join-Path $root 'build\autocad'
$distDir = Join-Path $root 'dist\AutoCAD'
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
$hostDll = Join-Path $distDir 'TextFramer.AutoCAD.dll'
Invoke-Csc -Output $hostDll -Sources $hostSources -Defines 'AUTOCAD' -References @(
    'System.dll',
    'System.Core.dll',
    'System.Drawing.dll',
    'System.Windows.Forms.dll',
    $coreDll,
    $uiDll,
    $acCore,
    $acDb,
    $acMgd
)

Copy-Item $coreDll $distDir -Force
Copy-Item $uiDll $distDir -Force

Write-Host ''
Write-Host 'AutoCAD build complete.' -ForegroundColor Green
Write-Host "  $hostDll"
Write-Host "  $coreDll"
Write-Host "  $uiDll"
Write-Host ''
Write-Host 'In AutoCAD run NETLOAD and select TextFramer.AutoCAD.dll, then type TEXTFRAME.' -ForegroundColor Cyan
