$ErrorActionPreference = 'Stop'

$repositoryPath = Join-Path $PSScriptRoot '..\DiiaOpenSource\Modules\NativeDemo\Core\NativeDemoRepository.swift'
$rendererPath = Join-Path $PSScriptRoot '..\DiiaOpenSource\Modules\NativeDemo\Services\NativeDemoServiceIconRenderer.swift'
$servicesPath = Join-Path $PSScriptRoot '..\DiiaOpenSource\Modules\NativeDemo\Services\NativeDemoServicesViewController.swift'
$searchPath = Join-Path $PSScriptRoot '..\DiiaOpenSource\Modules\NativeDemo\Services\NativeDemoServiceSearchViewController.swift'
$projectPath = Join-Path $PSScriptRoot '..\DiiaOpenSource.xcodeproj\project.pbxproj'
$resourceDirectory = Join-Path $PSScriptRoot '..\DiiaOpenSource\Resources\NativeDemoServices'

$expectedIDs = @(
    'armyHelp', 'invincibility', 'diiaCard', 'militaryBonds', 'droneLine',
    'nationalCashback', 'enemyBot', 'restoration', 'damageRegistry', 'veteranSport',
    'driver', 'residence', 'survey', 'stateHelp', 'marriage', 'idpServices',
    'business', 'unemployment', 'courtServices', 'eHouse', 'enforcement', 'certificates',
    'entertainment', 'depositRefund', 'veteranRegistry', 'housingVoucher',
    'carInsuranceCompensation'
)

function Assert-Condition {
    param(
        [Parameter(Mandatory)] [bool]$Condition,
        [Parameter(Mandatory)] [string]$Message
    )
    if (-not $Condition) { throw $Message }
}

function Assert-Sequence {
    param(
        [Parameter(Mandatory)] [object[]]$Actual,
        [Parameter(Mandatory)] [object[]]$Expected,
        [Parameter(Mandatory)] [string]$Message
    )
    Assert-Condition ($Actual.Count -eq $Expected.Count) "$Message (count $($Actual.Count), expected $($Expected.Count))"
    for ($index = 0; $index -lt $Expected.Count; $index += 1) {
        Assert-Condition ($Actual[$index] -ceq $Expected[$index]) "$Message (index ${index}: $($Actual[$index]) != $($Expected[$index]))"
    }
}

$repositoryText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $repositoryPath))
$serviceBlock = [regex]::Match(
    $repositoryText,
    '(?s)let serviceCategories: \[NativeDemoServiceCategory\] = \[(?<body>.*?)\]\.enumerated\(\)'
)
Assert-Condition $serviceBlock.Success 'Could not find the repository serviceCategories fixture'
$repositoryIDs = @([regex]::Matches($serviceBlock.Groups['body'].Value, '\("(?<id>[A-Za-z0-9]+)",\s*"[^"]+"\)') | ForEach-Object {
    $_.Groups['id'].Value
})
Assert-Sequence $repositoryIDs $expectedIDs 'Repository category order does not match the 27-ID contract'

$rendererText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $rendererPath))
$mappingBlock = [regex]::Match(
    $rendererText,
    '(?s)resourceNamesByCategoryID: \[String: String\] = \[(?<body>.*?)\n    \]'
)
Assert-Condition $mappingBlock.Success 'Could not find the renderer mapping'
$mappingMatches = @([regex]::Matches(
    $mappingBlock.Groups['body'].Value,
    '"(?<id>[A-Za-z0-9]+)":\s*"(?<resource>service_[A-Za-z0-9]+)"'
))
$mappedIDs = @($mappingMatches | ForEach-Object { $_.Groups['id'].Value })
$mappedResources = @($mappingMatches | ForEach-Object { $_.Groups['resource'].Value })
Assert-Sequence $mappedIDs $expectedIDs 'Renderer mapping order does not match the repository contract'
Assert-Sequence $mappedResources @($expectedIDs | ForEach-Object { "service_$_" }) 'Renderer resource names are not one-per-ID'
Assert-Condition (@($mappedResources | Select-Object -Unique).Count -eq 27) 'Known IDs share a renderer resource'
Assert-Condition ($rendererText.Contains('guard let resourceName = resourceName(for: categoryID) else { return nil }')) 'Unknown IDs do not explicitly return nil'

$pdfFiles = @(Get-ChildItem -LiteralPath $resourceDirectory -File -Filter '*.pdf' | Sort-Object Name)
$actualPDFNames = @($pdfFiles | ForEach-Object { $_.Name })
$expectedPDFNames = @($expectedIDs | ForEach-Object { "service_$_.pdf" } | Sort-Object)
Assert-Sequence $actualPDFNames $expectedPDFNames 'PDF filenames do not match the 27-ID contract'

$hashes = [System.Collections.Generic.List[string]]::new()
foreach ($pdf in $pdfFiles) {
    $bytes = [System.IO.File]::ReadAllBytes($pdf.FullName)
    Assert-Condition ($bytes.Length -gt 500) "$($pdf.Name) is unexpectedly small"
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    Assert-Condition ($text.StartsWith('%PDF-1.4')) "$($pdf.Name) has no PDF 1.4 signature"
    Assert-Condition ($text.Contains('/MediaBox [0 0 24 24]')) "$($pdf.Name) does not use the 24x24 vector canvas"
    Assert-Condition ($text.Contains('xref') -and $text.Contains('startxref')) "$($pdf.Name) has no cross-reference table"
    Assert-Condition ($text.TrimEnd().EndsWith('%%EOF')) "$($pdf.Name) has no PDF EOF marker"
    $hashes.Add((Get-FileHash -LiteralPath $pdf.FullName -Algorithm SHA256).Hash)
}
Assert-Condition (@($hashes | Select-Object -Unique).Count -eq 27) 'Two known IDs share identical PDF bytes'

$servicesText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $servicesPath))
$searchText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $searchPath))
$geometryLiterals = @(
    'var sideMargin: CGFloat { 24 * scale }',
    'var titleFontSize: CGFloat { 32 * scale }',
    'var searchSize: CGSize { CGSize(width: 342 * scale, height: 42 * scale) }',
    'var searchCornerRadius: CGFloat { 18 * scale }',
    'var columnGap: CGFloat { 8 * scale }',
    'var rowGap: CGFloat { 8 * scale }',
    'var cardSize: CGSize { CGSize(width: 167 * scale, height: 113 * scale) }',
    'var cardCornerRadius: CGFloat { 20 * scale }',
    'width: 33 * scale, height: 33 * scale'
)
foreach ($literal in $geometryLiterals) {
    Assert-Condition ($servicesText.Contains($literal)) "Missing Services geometry contract: $literal"
}
Assert-Condition ($servicesText.Contains('overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle')) 'Services does not force the demo light style'
Assert-Condition ($searchText.Contains('overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle')) 'Search does not force the demo light style'
Assert-Condition ($searchText.Contains('if query.count >= 2')) 'Search lost the two-character result threshold'
Assert-Condition ($searchText.Contains('query.count > 2 && visibleResults.isEmpty')) 'Search lost the three-character empty-state threshold'
Assert-Condition ($searchText.Contains('searchTextField.becomeFirstResponder()')) 'Search lost automatic focus'
Assert-Condition ($servicesText.Contains('return false') -and $searchText.Contains('return false')) 'Nil Services actions are no longer inert'

$networkTokens = @('URLSession', 'WKWebView', 'http://', 'https://')
foreach ($token in $networkTokens) {
    Assert-Condition (-not $servicesText.Contains($token)) "Services contains prohibited app-data token: $token"
    Assert-Condition (-not $searchText.Contains($token)) "Search contains prohibited app-data token: $token"
    Assert-Condition (-not $rendererText.Contains($token)) "Renderer contains prohibited app-data token: $token"
}

$projectText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $projectPath))
$projectIDCounts = [ordered]@{
    A1E600000000000000000001 = 2
    A1E600000000000000000002 = 3
    A1E600000000000000000003 = 2
    A1E600000000000000000004 = 3
}
foreach ($entry in $projectIDCounts.GetEnumerator()) {
    $count = [regex]::Matches($projectText, [regex]::Escape($entry.Key)).Count
    Assert-Condition ($count -eq $entry.Value) "PBX object $($entry.Key) appears $count times, expected $($entry.Value)"
}
Assert-Condition ($projectText.Contains('A1E600000000000000000001 /* NativeDemoServiceIconRenderer.swift in Sources */')) 'Renderer is not in the app Sources phase'
Assert-Condition ($projectText.Contains('A1E600000000000000000003 /* NativeDemoServices in Resources */')) 'Services PDFs are not in the app Resources phase'
Assert-Condition ($projectText.Contains('A1E600000000000000000004 /* NativeDemoServices */ = {isa = PBXFileReference; lastKnownFileType = folder; path = NativeDemoServices;')) 'Services resource path is not a folder reference under Resources'
Assert-Condition ([regex]::Matches($projectText, 'IPHONEOS_DEPLOYMENT_TARGET = 15\.0;').Count -ge 4) 'App/test iOS 15 deployment settings are missing'

Write-Output "repository_ids=$($repositoryIDs.Count) renderer_mappings=$($mappedIDs.Count) pdfs=$($pdfFiles.Count) unique_pdf_hashes=$(@($hashes | Select-Object -Unique).Count)"
Write-Output 'geometry=validated search_thresholds=validated offline_scan=validated'
Write-Output 'pbx_renderer_source=validated pbx_services_resources=validated ios15_settings=validated'
