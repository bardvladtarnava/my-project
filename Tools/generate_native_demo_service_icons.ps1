param(
    [string]$OutputDirectory = (Join-Path $PSScriptRoot '..\DiiaOpenSource\Resources\NativeDemoServices')
)

$ErrorActionPreference = 'Stop'

$glyphs = [ordered]@{
    armyHelp = @'
7 16 m 7 15 l 8 14 l 8 10 l 8 7.2 9.7 5 12 5 c 14.3 5 16 7.2 16 10 c 16 14 l 17 15 l 17 16 l 7 16 l h S
10 18 m 10.7 19 11.3 19.5 12 19.5 c 12.7 19.5 13.3 19 14 18 c S
10.5 4 m 10.5 3.2 11.2 2.5 12 2.5 c 12.8 2.5 13.5 3.2 13.5 4 c S
'@
    invincibility = @'
13.5 2.5 m 5.5 13 l 11 13 l 9.5 21.5 l 18.5 10 l 13 10 l 13.5 2.5 l h f
'@
    diiaCard = @'
5 5 m 19 5 l 21 7 l 21 17 l 19 19 l 5 19 l 3 17 l 3 7 l 5 5 l h S
4 9 m 20 9 l S
6 14 m 13 14 l S
'@
    militaryBonds = @'
12 3 m 12 19 l S
12 8 m 8 5 l 8 11 l 8 14 9.5 15.5 12 16 c S
12 8 m 16 5 l 16 11 l 16 14 14.5 15.5 12 16 c S
8 8 m 5 6 l 5 11 l 5 14.5 8 17.5 12 18 c 16 17.5 19 14.5 19 11 c 19 6 l 16 8 l S
9 21 m 15 21 l S
'@
    droneLine = @'
5 7 m 8 7 l 10 10 l 14 10 l 16 7 l 19 7 l S
8 7 m 8 15 l 10 17 l 14 17 l 16 15 l 16 7 l S
10 13 m 14 13 l S
3 5 m 8 5 l S
16 5 m 21 5 l S
3 19 m 8 19 l S
16 19 m 21 19 l S
5.5 3 m 5.5 7 l S
18.5 3 m 18.5 7 l S
5.5 17 m 5.5 21 l S
18.5 17 m 18.5 21 l S
'@
    nationalCashback = @'
4 6 1.5 12 re f
6.5 6 1 12 re f
9 6 2 12 re f
12 6 1 12 re f
14.5 6 2.5 12 re f
18.5 6 1 12 re f
21 6 1 12 re f
3 4 m 3 2 l 7 2 l S
17 2 m 21 2 l 21 4 l S
3 20 m 3 22 l 7 22 l S
17 22 m 21 22 l 21 20 l S
'@
    enemyBot = @'
12 3 m 17 3 21 7 21 12 c 21 17 17 21 12 21 c 7 21 3 17 3 12 c 3 7 7 3 12 3 c S
12 7 m 14.8 7 17 9.2 17 12 c 17 14.8 14.8 17 12 17 c 9.2 17 7 14.8 7 12 c 7 9.2 9.2 7 12 7 c S
12 10 m 13.1 10 14 10.9 14 12 c 14 13.1 13.1 14 12 14 c 10.9 14 10 13.1 10 12 c 10 10.9 10.9 10 12 10 c f
12 1 m 12 5 l 12 1 m 12 5 l S
12 19 m 12 23 l S
1 12 m 5 12 l S
19 12 m 23 12 l S
'@
    restoration = @'
5 4 m 8 7 l 6.5 8.5 l 3.5 5.5 l 3 9 l 7 13 l 9.5 10.5 l 6 7 l S
8 13 m 16.5 21.5 l 20.5 17.5 l 12 9 l S
15 4 m 20 3 l 19 8 l 9 18 l 6 15 l 10 11 l 15 6 l 15 4 l h S
'@
    damageRegistry = @'
6 3 m 15 3 l 19 7 l 19 21 l 6 21 l 6 3 l h S
15 3 m 15 7 l 19 7 l S
9 10 m 16 10 l S
9 13 m 13 13 l S
14 16 m 16.5 14.5 l 19 16 l 18 20 l 17 21.5 15.5 22.5 14 23 c 12.5 22.5 11 21.5 10 20 c 9 16 l 11.5 14.5 l 14 16 l h S
'@
    veteranSport = @'
3 9 m 3 15 l S
5 7 m 5 17 l S
8 9 m 8 15 l S
8 12 m 16 12 l S
16 9 m 16 15 l S
19 7 m 19 17 l S
21 9 m 21 15 l S
'@
    driver = @'
4 15 m 5.5 10 l 8 7 l 16 7 l 18.5 10 l 20 15 l 20 19 l 17 19 l 16 17 l 8 17 l 7 19 l 4 19 l 4 15 l h S
6 12 m 18 12 l S
7 14 m 9 14 l S
15 14 m 17 14 l S
12 3 m 14.2 3 16 4.8 16 7 c S
'@
    residence = @'
4 11 m 12 4 l 20 11 l S
6 10 m 6 21 l 18 21 l 18 10 l S
10 21 m 10 15 l 14 15 l 14 21 l S
12 7 m 14 7 15.5 8.5 15.5 10.5 c 15.5 13.5 12 16 12 16 c 12 16 8.5 13.5 8.5 10.5 c 8.5 8.5 10 7 12 7 c S
'@
    survey = @'
5 3 m 19 3 l 19 21 l 5 21 l 5 3 l h S
8 8 m 9.5 9.5 l 12 6 l S
13 8 m 17 8 l S
8 13 m 9.5 14.5 l 12 11 l S
13 13 m 17 13 l S
8 18 m 9.5 19.5 l 12 16 l S
13 18 m 17 18 l S
'@
    stateHelp = @'
12 20 m 10 18 4.5 15.5 4.5 13.5 c 2 11 3 7 6.5 7 c 9 7 11 9.5 12 11 c 13 9.5 15 7 17.5 7 c 21 7 22 11 19.5 13.5 c 12 20 l h S
3 21 m 7 17 l 14 17 l 17 19 l 21 15 l S
'@
    marriage = @'
9 6 m 12.3 6 15 8.7 15 12 c 15 15.3 12.3 18 9 18 c 5.7 18 3 15.3 3 12 c 3 8.7 5.7 6 9 6 c S
15 6 m 18.3 6 21 8.7 21 12 c 21 15.3 18.3 18 15 18 c 13.4 18 12 17.4 11 16.4 c S
12 5 m 13 3 l 15 5 l S
'@
    idpServices = @'
8 5 m 10.2 5 12 6.8 12 9 c 12 11.2 10.2 13 8 13 c 5.8 13 4 11.2 4 9 c 4 6.8 5.8 5 8 5 c S
3 20 m 3 18 3 17 3.5 16 c 5 14 7 14 8 14 c 9.5 14 11 14.5 12 16 c S
16 7 m 20 7 l 18 5 m 20 7 l 18 9 l S
21 16 m 17 16 l 19 14 m 17 16 l 19 18 l S
16 12 m 14 12 12.5 13.5 12.5 15.5 c 12.5 17.5 14 19 16 19 c 18 19 19.5 17.5 19.5 15.5 c S
'@
    business = @'
4 8 m 20 8 l 20 20 l 4 20 l 4 8 l h S
9 8 m 9 5 l 15 5 l 15 8 l S
4 12 m 10 15 l 14 15 l 20 12 l S
10 13 m 14 13 l 14 17 l 10 17 l 10 13 l h S
'@
    unemployment = @'
8 4 m 10.2 4 12 5.8 12 8 c 12 10.2 10.2 12 8 12 c 5.8 12 4 10.2 4 8 c 4 5.8 5.8 4 8 4 c S
2.5 20 m 2.5 18 2.5 17 3 16 c 4.5 14 6.5 13 8 13 c 10 13 11.5 14 12.5 15.5 c S
16 12 m 18.8 12 21 14.2 21 17 c 21 19.8 18.8 22 16 22 c 13.2 22 11 19.8 11 17 c 11 14.2 13.2 12 16 12 c S
20 21 m 23 24 l S
'@
    courtServices = @'
12 3 m 12 21 l S
6 6 m 18 6 l S
7 6 m 3 13 l 11 13 l 7 6 l h S
17 6 m 13 13 l 21 13 l 17 6 l h S
4 13 m 4.5 16 6 17 7 17 c 8 17 9.5 16 10 13 c S
14 13 m 14.5 16 16 17 17 17 c 18 17 19.5 16 20 13 c S
8 21 m 16 21 l S
'@
    eHouse = @'
3 11 m 12 3 l 21 11 l S
5 10 m 5 21 l 19 21 l 19 10 l S
9 14 m 16 14 l S
9 17 m 15 17 l S
9 20 m 16 20 l S
9 14 m 9 20 l S
'@
    enforcement = @'
7 4 m 14 11 l 11 14 l 4 7 l 7 4 l h S
13 10 m 19 16 l S
16 15 m 20 19 l S
12 15 m 18 21 l S
4 21 m 13 21 l S
6 18 m 11 18 l 13 21 l 4 21 l 6 18 l h S
'@
    certificates = @'
6 3 m 18 3 l 18 16 l 15 14 l 12 17 l 9 14 l 6 16 l 6 3 l h S
9 7 m 15 7 l S
9 10 m 15 10 l S
12 17 m 12 22 l 9 20 l 6 22 l 6 16 l S
12 17 m 12 22 l 15 20 l 18 22 l 18 16 l S
'@
    entertainment = @'
4 6 m 20 6 l 20 10 l 17 10 17 14 20 14 c 20 18 l 4 18 l 4 14 l 7 14 7 10 4 10 c 4 6 l h S
12 8 m 13.2 10.3 l 16 10.5 l 14 12.4 l 14.7 15 l 12 13.7 l 9.3 15 l 10 12.4 l 8 10.5 l 10.8 10.3 l 12 8 l h f
'@
    depositRefund = @'
3 9 m 12 3 l 21 9 l S
5 10 m 19 10 l S
6 10 m 6 17 l S
10 10 m 10 17 l S
14 10 m 14 17 l S
18 10 m 18 17 l S
4 18 m 20 18 l 21 21 l 3 21 l 4 18 l h S
17 5 m 21 5 l 21 1 m 21 5 l 18.5 2.5 l S
'@
    veteranRegistry = @'
6 3 m 18 3 l 18 21 l 6 21 l 6 3 l h S
9 7 m 15 7 l S
9 10 m 15 10 l S
12 13 m 14.5 13 16.5 15 16.5 17.5 c 16.5 20 14.5 22 12 22 c 9.5 22 7.5 20 7.5 17.5 c 7.5 15 9.5 13 12 13 c S
12 15 m 12.8 16.7 l 14.7 17 l 13.3 18.3 l 13.6 20.2 l 12 19.3 l 10.4 20.2 l 10.7 18.3 l 9.3 17 l 11.2 16.7 l 12 15 l h f
'@
    housingVoucher = @'
3 6 m 21 6 l 21 10 l 18 10 18 14 21 14 c 21 18 l 3 18 l 3 14 l 6 14 6 10 3 10 c 3 6 l h S
8 12 m 12 8.5 l 16 12 l S
9.5 11 m 9.5 16 l 14.5 16 l 14.5 11 l S
'@
    carInsuranceCompensation = @'
3 14 m 4.5 9 l 7 7 l 15 7 l 18 10 l 19 14 l 19 17 l 16 17 l 15 15 l 7 15 l 6 17 l 3 17 l 3 14 l h S
5 11 m 17 11 l S
19 5 m 21.5 6 l 21 10 l 20 11.5 18.5 12.5 17 13 c 15.5 12.5 14 11.5 13 10 c 12.5 6 l 15 5 l 17 6 l 19 5 l h S
'@
}

function New-VectorPDF {
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$DrawingCommands
    )

    $stream = "q`n1 J 1 j 1.65 w 0 0 0 RG 0 0 0 rg`n$DrawingCommands`nQ`n"
    $streamLength = [System.Text.Encoding]::ASCII.GetByteCount($stream)
    $objects = @(
        "1 0 obj`n<< /Type /Catalog /Pages 2 0 R >>`nendobj`n",
        "2 0 obj`n<< /Type /Pages /Kids [3 0 R] /Count 1 >>`nendobj`n",
        "3 0 obj`n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 24 24] /Resources << >> /Contents 4 0 R >>`nendobj`n",
        "4 0 obj`n<< /Length $streamLength >>`nstream`n$stream" + "endstream`nendobj`n"
    )

    $builder = [System.Text.StringBuilder]::new()
    [void]$builder.Append("%PDF-1.4`n% NativeDemo monochrome vector icon`n")
    $offsets = [System.Collections.Generic.List[int]]::new()
    foreach ($object in $objects) {
        $offsets.Add([System.Text.Encoding]::ASCII.GetByteCount($builder.ToString()))
        [void]$builder.Append($object)
    }

    $xrefOffset = [System.Text.Encoding]::ASCII.GetByteCount($builder.ToString())
    [void]$builder.Append("xref`n0 5`n0000000000 65535 f `n")
    foreach ($offset in $offsets) {
        [void]$builder.Append(('{0:D10} 00000 n ' -f $offset))
        [void]$builder.Append("`n")
    }
    [void]$builder.Append("trailer`n<< /Size 5 /Root 1 0 R >>`nstartxref`n$xrefOffset`n%%EOF`n")

    [System.IO.File]::WriteAllBytes(
        $Path,
        [System.Text.Encoding]::ASCII.GetBytes($builder.ToString())
    )
}

[System.IO.Directory]::CreateDirectory((Resolve-Path -LiteralPath (Split-Path -Parent $OutputDirectory)).Path) | Out-Null
if (-not (Test-Path -LiteralPath $OutputDirectory)) {
    [System.IO.Directory]::CreateDirectory($OutputDirectory) | Out-Null
}

foreach ($entry in $glyphs.GetEnumerator()) {
    $outputPath = Join-Path $OutputDirectory ("service_{0}.pdf" -f $entry.Key)
    New-VectorPDF -Path $outputPath -DrawingCommands $entry.Value.Trim()
}

Write-Output "Generated $($glyphs.Count) NativeDemo Services vector PDFs in $OutputDirectory"
