param(
    [Parameter(Mandatory = $true)][string]$Path,
    [string]$Out,
    [string[]]$Sheet
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$full = (Resolve-Path -LiteralPath $Path).Path
$lines = New-Object System.Collections.Generic.List[string]

function Add-Line([string]$s) { $script:lines.Add($s) }

$zip = [System.IO.Compression.ZipFile]::OpenRead($full)
try {
    function Read-Entry([string]$name) {
        $e = $zip.Entries | Where-Object { $_.FullName -eq $name } | Select-Object -First 1
        if (-not $e) { return $null }
        $s = $e.Open()
        try {
            $r = New-Object System.IO.StreamReader($s, [System.Text.Encoding]::UTF8)
            return $r.ReadToEnd()
        } finally { $s.Dispose() }
    }

    # --- shared strings ---
    $shared = New-Object System.Collections.Generic.List[string]
    $ssXml = Read-Entry 'xl/sharedStrings.xml'
    if ($ssXml) {
        [xml]$ss = $ssXml
        foreach ($si in $ss.sst.si) {
            $txt = ''
            if ($si.t) {
                if ($si.t -is [string]) { $txt = $si.t } else { $txt = $si.t.'#text' }
            }
            elseif ($si.r) {
                foreach ($run in $si.r) {
                    if ($run.t -is [string]) { $txt += $run.t } else { $txt += $run.t.'#text' }
                }
            }
            $shared.Add($txt)
        }
    }

    # --- workbook / rels ---
    [xml]$wb = Read-Entry 'xl/workbook.xml'
    [xml]$rels = Read-Entry 'xl/_rels/workbook.xml.rels'
    $relMap = @{}
    foreach ($rel in $rels.Relationships.Relationship) { $relMap[$rel.Id] = $rel.Target }
    $nsR = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'

    $sheets = @()
    foreach ($sh in $wb.workbook.sheets.sheet) {
        $rid = $sh.GetAttribute('id', $nsR)
        $target = $relMap[$rid]
        if (-not $target) { continue }
        $sheets += [pscustomobject]@{ Name = $sh.name; Target = $target }
    }
    if ($Sheet) {
        $sheets = $sheets | Where-Object { $Sheet -contains $_.Name }
        if (-not $sheets) { throw "Листы не найдены: $($Sheet -join ', ')" }
    }

    foreach ($si in $sheets) {
        Add-Line "===== SHEET: $($si.Name) ====="
        $sheetPath = 'xl/' + ($si.Target -replace '^/','' -replace '^\.\./','')
        $sheetXml = Read-Entry $sheetPath
        if (-not $sheetXml) { Add-Line "  (missing $sheetPath)"; continue }

        $hlMap = @{}
        $relXml = Read-Entry ($sheetPath -replace 'worksheets/(.*)\.xml$','worksheets/_rels/$1.xml.rels')
        if ($relXml) {
            [xml]$srels = $relXml
            foreach ($r in $srels.Relationships.Relationship) { $hlMap[$r.Id] = $r.Target }
        }

        [xml]$sx = $sheetXml
        $rowNum = 0
        foreach ($row in $sx.worksheet.sheetData.row) {
            $rowNum++
            $cells = New-Object System.Collections.Generic.List[string]
            foreach ($c in $row.c) {
                $val = $null
                if ($c.is) {
                    $val = ''
                    if ($c.is.t) {
                        if ($c.is.t -is [string]) { $val = $c.is.t } else { $val = $c.is.t.'#text' }
                    }
                    elseif ($c.is.r) {
                        foreach ($run in $c.is.r) {
                            if ($run.t -is [string]) { $val += $run.t } else { $val += $run.t.'#text' }
                        }
                    }
                }
                elseif ($c.v -ne $null) { $val = $c.v }

                if ($c.t -eq 's' -and $val -ne $null -and "$val" -match '^\d+$') { $val = $shared[[int]$val] }
                if ($c.t -eq 'b' -and $val -ne $null) { $val = if ("$val" -eq '1') { 'TRUE' } else { 'FALSE' } }
                if ($val -eq $null) { $val = '' }
                $cells.Add(("$($c.r)=$val"))
            }
            if ($cells.Count -gt 0) { Add-Line ("R$rowNum| " + ($cells -join ' | ')) }
        }

        if ($sx.worksheet.hyperlinks) {
            foreach ($h in $sx.worksheet.hyperlinks.hyperlink) {
                $rid = $h.GetAttribute('id', $nsR)
                $target = if ($rid -and $hlMap.ContainsKey($rid)) { $hlMap[$rid] } else { $h.location }
                Add-Line ("HYPERLINK| " + $h.ref + ' -> ' + $target)
            }
        }
    }
}
finally { $zip.Dispose() }

# Числовые даты Excel (серийный номер) — подсказка для чтения
Add-Line ''
Add-Line 'HINT| Даты Excel — серийный номер: [DateTime]::FromOADate(<число>)'
Add-Line 'HINT| Лист «Изменения» хранит ММ/ДД/ГГ: 12/17/25 = 17.12.2025'

$text = ($lines -join "`r`n")
if ($Out) {
    $outFull = [System.IO.Path]::GetFullPath($Out)
    $dir = Split-Path -Parent $outFull
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    [System.IO.File]::WriteAllText($outFull, $text, (New-Object System.Text.UTF8Encoding($false)))
    Write-Output "OK -> $outFull ($($lines.Count) строк)"
}
else { $text }
