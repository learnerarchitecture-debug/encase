[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$buildDir = Join-Path $root 'build\demo'
$distDir = Join-Path $root 'dist\Demo'

if (-not (Test-Path $csc)) {
    throw "C# compiler not found at $csc"
}

New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

function Invoke-Csc {
    param(
        [string]$Output,
        [string]$Target,
        [string[]]$Sources,
        [string[]]$References
    )

    $cscArgs = @('/nologo', "/target:$Target", '/platform:anycpu', "/out:$Output", '/optimize+')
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
Invoke-Csc -Output $coreDll -Target 'library' -Sources $coreSources -References @('System.dll', 'System.Core.dll')

$uiSources = @(Get-ChildItem (Join-Path $root 'src\TextFramer.UI') -Recurse -Filter '*.cs' | ForEach-Object { $_.FullName })
$uiDll = Join-Path $buildDir 'TextFramer.UI.dll'
Invoke-Csc -Output $uiDll -Target 'library' -Sources $uiSources -References @(
    'System.dll',
    'System.Core.dll',
    'System.Drawing.dll',
    'System.Windows.Forms.dll',
    $coreDll
)

$demoSources = @(Get-ChildItem (Join-Path $root 'demo\TextFramer.Demo') -Recurse -Filter '*.cs' | ForEach-Object { $_.FullName })
$demoExe = Join-Path $distDir 'TextFramer.Demo.exe'
Invoke-Csc -Output $demoExe -Target 'winexe' -Sources $demoSources -References @(
    'System.dll',
    'System.Core.dll',
    'System.Drawing.dll',
    'System.Windows.Forms.dll',
    $coreDll,
    $uiDll
)

Copy-Item $coreDll $distDir -Force
Copy-Item $uiDll $distDir -Force

Write-Host ''
Write-Host 'GUI demo build complete.' -ForegroundColor Green
Write-Host "  $demoExe"
Write-Host ''
Write-Host 'Run the demo to inspect the complete interface without starting CAD.' -ForegroundColor Cyan
