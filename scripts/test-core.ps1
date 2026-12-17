[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$buildDir = Join-Path $root 'build\tests'

if (-not (Test-Path $csc)) {
    throw "C# compiler not found at $csc"
}

New-Item -ItemType Directory -Force -Path $buildDir | Out-Null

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

$testSources = @(Get-ChildItem (Join-Path $root 'tests\TextFramer.Core.Tests') -Recurse -Filter '*.cs' | ForEach-Object { $_.FullName })
$testExe = Join-Path $buildDir 'TextFramer.Core.Tests.exe'
Invoke-Csc -Output $testExe -Target 'exe' -Sources $testSources -References @('System.dll', 'System.Core.dll', $coreDll)

& $testExe
if ($LASTEXITCODE -ne 0) {
    throw "Core tests failed."
}

Write-Host ''
Write-Host 'Core tests passed.' -ForegroundColor Green
