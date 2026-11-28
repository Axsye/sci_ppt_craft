param(
  [Parameter(Mandatory=$true)][string]$InputPath,
  [Parameter(Mandatory=$true)][string]$OutDir,
  [string]$PdfPath = "",
  [int]$Width = 1600,
  [int]$Height = 900
)
$ErrorActionPreference = "Stop"
$inputFile = (Resolve-Path -LiteralPath $InputPath).Path
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$outputDir = (Resolve-Path -LiteralPath $OutDir).Path
$pptApp = $null
$deck = $null
$existingCount = -1
try {
  $pptApp = New-Object -ComObject PowerPoint.Application
  $existingCount = $pptApp.Presentations.Count
  $deck = $pptApp.Presentations.Open($inputFile, $true, $false, $false)
  $deck.Export($outputDir, "PNG", $Width, $Height)
  Write-Output ("PNG: " + $outputDir)
  if ($PdfPath) {
    $pdfFile = [IO.Path]::GetFullPath($PdfPath)
    $pdfDirectory = Split-Path -Parent $pdfFile
    if ($pdfDirectory -and -not (Test-Path -LiteralPath $pdfDirectory)) { New-Item -ItemType Directory -Path $pdfDirectory -Force | Out-Null }
    $deck.SaveAs($pdfFile, 32)
    Write-Output ("PDF: " + $pdfFile)
  }
} finally {
  if ($null -ne $deck) { $deck.Close(); [void][Runtime.InteropServices.Marshal]::ReleaseComObject($deck) }
  if ($null -ne $pptApp) {
    if ($existingCount -eq 0 -and $pptApp.Presentations.Count -eq 0) { $pptApp.Quit() }
    [void][Runtime.InteropServices.Marshal]::ReleaseComObject($pptApp)
  }
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
