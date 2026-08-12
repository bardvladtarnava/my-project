[CmdletBinding()]
param(
    [string]$ManifestPath = (Join-Path $PSScriptRoot '..\DiiaOpenSourceTests\ReferenceImages\NativeDemoPixelPerfect\manifest.json')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Drawing

function ConvertTo-Hsv {
    param([byte]$Red, [byte]$Green, [byte]$Blue)

    $redValue = $Red / 255.0
    $greenValue = $Green / 255.0
    $blueValue = $Blue / 255.0
    $maximum = [Math]::Max($redValue, [Math]::Max($greenValue, $blueValue))
    $minimum = [Math]::Min($redValue, [Math]::Min($greenValue, $blueValue))
    $delta = $maximum - $minimum
    $hue = 0.0
    if ($delta -ne 0) {
        if ($maximum -eq $redValue) { $hue = 60 * ((($greenValue - $blueValue) / $delta) % 6) }
        elseif ($maximum -eq $greenValue) { $hue = 60 * ((($blueValue - $redValue) / $delta) + 2) }
        else { $hue = 60 * ((($redValue - $greenValue) / $delta) + 4) }
    }
    if ($hue -lt 0) { $hue += 360 }
    $saturation = if ($maximum -eq 0) { 0.0 } else { $delta / $maximum }
    return @($hue, $saturation, $maximum)
}

function New-Rectangle {
    param($Rectangle)
    return [System.Drawing.Rectangle]::new([int]$Rectangle.x, [int]$Rectangle.y, [int]$Rectangle.width, [int]$Rectangle.height)
}

function Set-MaskRectangle {
    param([System.Drawing.Bitmap]$Bitmap, [System.Drawing.Rectangle]$Rectangle)
    $graphics = [System.Drawing.Graphics]::FromImage($Bitmap)
    try { $graphics.FillRectangle([System.Drawing.Brushes]::Black, $Rectangle) }
    finally { $graphics.Dispose() }
}

$manifestFullPath = [System.IO.Path]::GetFullPath($ManifestPath)
$manifestDirectory = Split-Path -Parent $manifestFullPath
$repositoryRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$manifest = Get-Content -Raw -LiteralPath $manifestFullPath | ConvertFrom-Json

if ($manifest.referenceCanvas.width -ne 390 -or $manifest.referenceCanvas.height -ne 844) {
    throw 'manifest referenceCanvas must be 390x844.'
}
if ($manifest.comparisonContentSize.width -ne 390 -or $manifest.comparisonContentSize.height -ne 728) {
    throw 'manifest comparisonContentSize must be 390x728.'
}

foreach ($reference in $manifest.references) {
    $sourcePath = Join-Path $repositoryRoot $reference.sourcePath
    if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        throw "Missing reference source: $($reference.sourcePath)"
    }
    $sourceHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $sourcePath).Hash.ToLowerInvariant()
    if ($sourceHash -ne $reference.sourceSHA256.ToLowerInvariant()) {
        throw "Reference hash changed for $($reference.id): expected $($reference.sourceSHA256), got $sourceHash"
    }

    $source = [System.Drawing.Bitmap]::FromFile($sourcePath)
    $canvasBaseline = $null
    $canvasMask = $null
    $baseline = $null
    $mask = $null
    try {
        if ($source.Width -ne $reference.sourceSize.width -or $source.Height -ne $reference.sourceSize.height) {
            throw "Reference dimensions changed for $($reference.id): expected $($reference.sourceSize.width)x$($reference.sourceSize.height), got $($source.Width)x$($source.Height)"
        }
        $crop = New-Rectangle $reference.crop
        $sourceBounds = [System.Drawing.Rectangle]::new(0, 0, $source.Width, $source.Height)
        if (-not $sourceBounds.Contains($crop)) { throw "Invalid crop for $($reference.id)" }

        $canvasBaseline = [System.Drawing.Bitmap]::new(390, 844, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($canvasBaseline)
        try {
            $graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
            $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
            $graphics.DrawImage($source, [System.Drawing.Rectangle]::new(0, 0, 390, 844), $crop, [System.Drawing.GraphicsUnit]::Pixel)
        } finally { $graphics.Dispose() }

        $canvasMask = [System.Drawing.Bitmap]::new(390, 844, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $maskGraphics = [System.Drawing.Graphics]::FromImage($canvasMask)
        try { $maskGraphics.Clear([System.Drawing.Color]::White) }
        finally { $maskGraphics.Dispose() }

        for ($y = 0; $y -lt $canvasBaseline.Height; $y++) {
            for ($x = 0; $x -lt $canvasBaseline.Width; $x++) {
                $pixel = $canvasBaseline.GetPixel($x, $y)
                $hsv = ConvertTo-Hsv $pixel.R $pixel.G $pixel.B
                if (($hsv[0] -le 15 -or $hsv[0] -ge 345) -and $hsv[1] -ge 0.65 -and $hsv[2] -ge 0.65) {
                    $canvasMask.SetPixel($x, $y, [System.Drawing.Color]::Black)
                }
            }
        }
        foreach ($rectangle in $reference.maskedRectangles) {
            Set-MaskRectangle $canvasMask (New-Rectangle $rectangle)
        }

        $contentRect = New-Rectangle $reference.referenceContentRect
        $canvasBounds = [System.Drawing.Rectangle]::new(0, 0, 390, 844)
        if (-not $canvasBounds.Contains($contentRect)) {
            throw "Invalid referenceContentRect for $($reference.id)"
        }
        $outputWidth = [int]$manifest.comparisonContentSize.width
        $outputHeight = [int]$manifest.comparisonContentSize.height
        $outputRect = [System.Drawing.Rectangle]::new(0, 0, $outputWidth, $outputHeight)

        $baseline = [System.Drawing.Bitmap]::new($outputWidth, $outputHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $contentGraphics = [System.Drawing.Graphics]::FromImage($baseline)
        try {
            $contentGraphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
            $contentGraphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $contentGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $contentGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $contentGraphics.DrawImage($canvasBaseline, $outputRect, $contentRect, [System.Drawing.GraphicsUnit]::Pixel)
        } finally { $contentGraphics.Dispose() }

        $mask = [System.Drawing.Bitmap]::new($outputWidth, $outputHeight, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $contentMaskGraphics = [System.Drawing.Graphics]::FromImage($mask)
        try {
            $contentMaskGraphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
            $contentMaskGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
            $contentMaskGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
            $contentMaskGraphics.DrawImage($canvasMask, $outputRect, $contentRect, [System.Drawing.GraphicsUnit]::Pixel)
        } finally { $contentMaskGraphics.Dispose() }

        $baselinePath = Join-Path $manifestDirectory $reference.baselinePath
        $maskPath = Join-Path $manifestDirectory $reference.maskPath
        $baseline.Save($baselinePath, [System.Drawing.Imaging.ImageFormat]::Png)
        $mask.Save($maskPath, [System.Drawing.Imaging.ImageFormat]::Png)
        Write-Output ("Generated {0} and {1}" -f $reference.baselinePath, $reference.maskPath)
    } finally {
        if ($null -ne $canvasBaseline) { $canvasBaseline.Dispose() }
        if ($null -ne $canvasMask) { $canvasMask.Dispose() }
        if ($null -ne $baseline) { $baseline.Dispose() }
        if ($null -ne $mask) { $mask.Dispose() }
        $source.Dispose()
    }
}
