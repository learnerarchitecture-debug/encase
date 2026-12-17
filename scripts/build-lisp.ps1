#requires -Version 3.0
<#
.SYNOPSIS
    Validates lisp\TextFramer.lsp and regenerates lisp\TextFramer.dcl.

.DESCRIPTION
    The AutoLISP file is the single source of truth. The DCL dialog lives
    between the ";;; DCL-BEGIN" and ";;; DCL-END" markers as quoted LISP
    strings. This script extracts those strings, unescapes them, and writes
    the standalone TextFramer.dcl file.

    The LISP check is a lightweight lexical check: parentheses, strings, and
    comments are tracked. It catches truncation and unbalanced edits, which
    are the common failure modes for long AutoLISP files.
#>
[CmdletBinding()]
param(
    [string]$Source = "",
    [string]$Output = ""
)

$ErrorActionPreference = "Stop"

$scriptDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrEmpty($Source)) {
    $Source = Join-Path $scriptDirectory "..\lisp\TextFramer.lsp"
}
if ([string]::IsNullOrEmpty($Output)) {
    $Output = Join-Path $scriptDirectory "..\lisp\TextFramer.dcl"
}

function Test-LispSyntax {
    param([string]$Text)

    $depth = 0
    $inString = $false
    $inComment = $false
    $escaped = $false
    $line = 1
    $stringCount = 0
    $stringStart = 0
    $openParensAt = New-Object System.Collections.Generic.List[int]

    foreach ($ch in $Text.ToCharArray()) {
        if ($ch -eq "`n") {
            if ($inString) {
                throw "Unterminated string starting on line $stringStart."
            }
            $line++
            $inComment = $false
            continue
        }
        if ($ch -eq "`r") { continue }

        if ($inComment) { continue }

        if ($inString) {
            if ($escaped) {
                $escaped = $false
            }
            elseif ($ch -eq '\') {
                $escaped = $true
            }
            elseif ($ch -eq '"') {
                $inString = $false
                $stringCount++
            }
            continue
        }

        if ($ch -eq ';') {
            $inComment = $true
            continue
        }
        if ($ch -eq '"') {
            $inString = $true
            $stringStart = $line
            continue
        }
        if ($ch -eq '(') {
            $depth++
            $openParensAt.Add($line)
        }
        elseif ($ch -eq ')') {
            $depth--
            if ($depth -lt 0) {
                throw "Unbalanced ')' on line $line."
            }
            if ($openParensAt.Count -gt 0) {
                $openParensAt.RemoveAt($openParensAt.Count - 1)
            }
        }
    }

    if ($inString) {
        throw "Unterminated string starting on line $stringStart."
    }
    if ($depth -ne 0) {
        $where = if ($openParensAt.Count -gt 0) { " First unclosed '(' is on line $($openParensAt[0])." } else { "" }
        throw "Unbalanced parentheses: $depth unclosed '(' at end of file.$where"
    }

    return [pscustomobject]@{
        Lines   = $line
        Strings = $stringCount
    }
}

function Get-DclLines {
    param([string[]]$Lines)

    $inside = $false
    $foundBegin = $false
    $foundEnd = $false
    $result = New-Object System.Collections.Generic.List[string]

    for ($i = 0; $i -lt $Lines.Length; $i++) {
        $raw = $Lines[$i]
        if ($raw -match '^\s*;;;\s*DCL-BEGIN\s*$') {
            if ($foundBegin) { throw "Duplicate DCL-BEGIN marker on line $($i + 1)." }
            $foundBegin = $true
            $inside = $true
            continue
        }
        if ($raw -match '^\s*;;;\s*DCL-END\s*$') {
            if (-not $inside) { throw "DCL-END without DCL-BEGIN on line $($i + 1)." }
            $foundEnd = $true
            $inside = $false
            continue
        }
        if (-not $inside) { continue }

        $trimmed = $raw.Trim()
        if ($trimmed.Length -eq 0) { continue }
        if ($trimmed.StartsWith('"') -and $trimmed.EndsWith('"') -and $trimmed.Length -ge 2) {
            $content = $trimmed.Substring(1, $trimmed.Length - 2)
            $content = $content.Replace('\\', '__TF_BACKSLASH__')
            $content = $content.Replace('\"', '"')
            $content = $content.Replace('__TF_BACKSLASH__', '\')
            $result.Add($content)
        }
    }

    if (-not $foundBegin) { throw "DCL-BEGIN marker not found." }
    if (-not $foundEnd) { throw "DCL-END marker not found." }
    if ($result.Count -lt 10) { throw "Only $($result.Count) DCL lines were extracted." }

    return $result
}

function Test-DclSyntax {
    param([System.Collections.Generic.List[string]]$Lines)

    $depth = 0
    $inString = $false
    $escaped = $false
    $stringStartLine = 0
    $lineNumber = 0

    foreach ($line in $Lines) {
        $lineNumber++
        foreach ($ch in $line.ToCharArray()) {
            if ($inString) {
                if ($escaped) { $escaped = $false }
                elseif ($ch -eq '\') { $escaped = $true }
                elseif ($ch -eq '"') { $inString = $false }
                continue
            }
            if ($ch -eq '"') {
                $inString = $true
                $stringStartLine = $lineNumber
                continue
            }
            if ($ch -eq '{') { $depth++ }
            elseif ($ch -eq '}') {
                $depth--
                if ($depth -lt 0) { throw "DCL: unbalanced '}' on line $lineNumber." }
            }
        }
    }

    if ($inString) { throw "DCL: unterminated string starting on line $stringStartLine." }
    if ($depth -ne 0) { throw "DCL: $depth unclosed '{' at end of file." }

    $trimmedLines = @($Lines | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
    if ($trimmedLines.Count -eq 0) { throw "DCL: no content." }
    if ($trimmedLines[0] -notmatch '^textframer\s*:\s*dialog\s*\{') {
        throw "DCL: first line must start the 'textframer' dialog."
    }
    if ($trimmedLines[$trimmedLines.Count - 1] -ne '}') {
        throw "DCL: last non-empty line must close the dialog with '}'."
    }
    foreach ($required in @('key = "shape"', 'key = "preview"', 'key = "color"', 'key = "lw"', 'ok_cancel;')) {
        if (-not ($Lines -match [regex]::Escape($required))) {
            throw "DCL: required token not found: $required"
        }
    }
}

$sourcePath = [System.IO.Path]::GetFullPath($Source)
$outputPath = [System.IO.Path]::GetFullPath($Output)

if (-not (Test-Path -LiteralPath $sourcePath)) {
    throw "Source file not found: $sourcePath"
}

$text = [System.IO.File]::ReadAllText($sourcePath)
if ($text -match '(?<!\r)\n') {
    throw "LISP source must use CRLF line endings. Normalize lisp\TextFramer.lsp before loading it in ZWCAD."
}
$lispResult = Test-LispSyntax -Text $text

foreach ($command in @('c:TEXTFRAME', 'c:TEXTFRAMEREMOVE', 'c:TEXTFRAMERELOAD', 'c:TEXTFRAMERUNLOAD')) {
    if ($text -notmatch [regex]::Escape("(defun $command ")) {
        throw "Required command definition is missing: $command"
    }
}

$lineArray = [System.IO.File]::ReadAllLines($sourcePath)
$dclLines = Get-DclLines -Lines $lineArray
Test-DclSyntax -Lines $dclLines

$outputText = ($dclLines -join "`r`n") + "`r`n"
$encoding = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outputPath, $outputText, $encoding)

Write-Host ("LISP CHECK OK  ({0} lines, {1} strings, balanced)" -f $lispResult.Lines, $lispResult.Strings)
Write-Host ("DCL CHECK OK   ({0} lines, balanced) -> {1}" -f $dclLines.Count, $outputPath)
