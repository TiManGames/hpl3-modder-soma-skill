param(
    [Parameter(Mandatory = $true)]
    [string]$InputXml,

    [Parameter(Mandatory = $true)]
    [string]$OutputDir,

    [switch]$Overwrite
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Xml.Linq

function Sanitize-PathComponent {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    $safe = $Value -replace '[<>:"/\\|?*\x00-\x1F]', '-'
    $safe = $safe.Trim().TrimEnd('.', ' ')

    if ([string]::IsNullOrWhiteSpace($safe)) {
        $safe = "_"
    }

    $reservedNames = @(
        "CON", "PRN", "AUX", "NUL",
        "COM1", "COM2", "COM3", "COM4", "COM5", "COM6", "COM7", "COM8", "COM9",
        "LPT1", "LPT2", "LPT3", "LPT4", "LPT5", "LPT6", "LPT7", "LPT8", "LPT9"
    )
    $stem = $safe.Split('.', 2)[0].ToUpperInvariant()
    if ($reservedNames -contains $stem) {
        $safe = "_$safe"
    }

    return $safe
}

function Get-OutputPathFromTitle {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Title,

        [Parameter(Mandatory = $true)]
        [string]$RootDir
    )

    $parts = @($Title.Split('/') | Where-Object { $_ -ne "" })
    if ($parts.Count -eq 0) {
        $parts = @("_")
    }

    $safeParts = @($parts | ForEach-Object { Sanitize-PathComponent -Value $_ })
    $fileName = "$($safeParts[-1]).md"

    if ($safeParts.Count -eq 1) {
        return (Join-Path -Path $RootDir -ChildPath $fileName)
    }

    $dirAbs = $RootDir
    foreach ($segment in $safeParts[0..($safeParts.Count - 2)]) {
        $dirAbs = Join-Path -Path $dirAbs -ChildPath $segment
    }
    return (Join-Path -Path $dirAbs -ChildPath $fileName)
}

function Get-UniquePath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$CandidatePath,

        [Parameter(Mandatory = $true)]
        [hashtable]$Seen
    )

    $normalized = [System.IO.Path]::GetFullPath($CandidatePath).ToLowerInvariant()
    if (-not $Seen.ContainsKey($normalized)) {
        $Seen[$normalized] = 1
        return $CandidatePath
    }

    $idx = [int]$Seen[$normalized]
    $Seen[$normalized] = $idx + 1
    $dir = [System.IO.Path]::GetDirectoryName($CandidatePath)
    $stem = [System.IO.Path]::GetFileNameWithoutExtension($CandidatePath)
    $ext = [System.IO.Path]::GetExtension($CandidatePath)
    return (Join-Path -Path $dir -ChildPath ("{0}__dup{1}{2}" -f $stem, $idx, $ext))
}

$resolvedInput = (Resolve-Path -LiteralPath $InputXml).Path
$resolvedOutput = [System.IO.Path]::GetFullPath($OutputDir)
[System.IO.Directory]::CreateDirectory($resolvedOutput) | Out-Null

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$seenPaths = @{}
$written = 0
$skipped = 0
$emptyTitles = 0

$settings = New-Object System.Xml.XmlReaderSettings
$settings.DtdProcessing = [System.Xml.DtdProcessing]::Ignore
$reader = [System.Xml.XmlReader]::Create($resolvedInput, $settings)

try {
    while ($reader.Read()) {
        if ($reader.NodeType -ne [System.Xml.XmlNodeType]::Element -or $reader.LocalName -ne "page") {
            continue
        }

        $page = [System.Xml.Linq.XElement]::ReadFrom($reader)
        $ns = $page.Name.Namespace

        $titleNode = $page.Element($ns + "title")
        if ($null -eq $titleNode) {
            $emptyTitles++
            continue
        }
        $title = [string]$titleNode.Value
        if ([string]::IsNullOrWhiteSpace($title)) {
            $emptyTitles++
            continue
        }
        $title = $title.Trim()

        $revisionNode = $page.Element($ns + "revision")
        $textNode = $null
        if ($null -ne $revisionNode) {
            $textNode = $revisionNode.Element($ns + "text")
        }
        $text = ""
        if ($null -ne $textNode) {
            $text = [string]$textNode.Value
        }

        $outPath = Get-OutputPathFromTitle -Title $title -RootDir $resolvedOutput
        $outPath = Get-UniquePath -CandidatePath $outPath -Seen $seenPaths

        if ((Test-Path -LiteralPath $outPath) -and -not $Overwrite) {
            $skipped++
            continue
        }

        $parent = [System.IO.Path]::GetDirectoryName($outPath)
        if (-not [string]::IsNullOrWhiteSpace($parent)) {
            [System.IO.Directory]::CreateDirectory($parent) | Out-Null
        }

        [System.IO.File]::WriteAllText($outPath, $text, $utf8NoBom)
        $written++
    }
}
finally {
    $reader.Dispose()
}

Write-Host ("Finished. Wrote {0} markdown files to: {1}" -f $written, $resolvedOutput)
if ($skipped -gt 0) {
    Write-Host ("Skipped existing files (use -Overwrite to replace): {0}" -f $skipped)
}
if ($emptyTitles -gt 0) {
    Write-Host ("Skipped pages with empty titles: {0}" -f $emptyTitles)
}
