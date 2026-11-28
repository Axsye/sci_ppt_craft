param(
  [Parameter(Mandatory=$true)][string]$InputPath,
  [Parameter(Mandatory=$true)][string]$OutDir,
  [string]$PdfPath = "",
  [int]$Width = 1600,
  [int]$Height = 900,
  [double]$FooterLimitIn = -1,
  [double]$OverflowTolPt = 3.0,
  [switch]$SkipOverflowCheck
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

  if (-not $SkipOverflowCheck) {
    $slideH = [double]$deck.PageSetup.SlideHeight
    $footerLimitPt = if ($FooterLimitIn -gt 0) { $FooterLimitIn * 72.0 } else { $slideH - 36.0 }
    $warnings = New-Object System.Collections.ArrayList

    foreach ($slide in $deck.Slides) {
      $sIdx = $slide.SlideIndex
      foreach ($shape in $slide.Shapes) {
        try {
          if ($shape.HasTextFrame -ne -1) { continue }
          if ($shape.TextFrame2.HasText -ne -1) { continue }
          $tr = $shape.TextFrame2.TextRange
          $txt = ($tr.Text -replace "[\r\n\v]+", " ").Trim()
          if (-not $txt) { continue }
          $snippet = if ($txt.Length -gt 48) { $txt.Substring(0, 48) + "..." } else { $txt }

          $sTop = [double]$shape.Top
          $sH   = [double]$shape.Height
          $sBot = $sTop + $sH
          $bTop = [double]$tr.BoundTop
          $bH   = [double]$tr.BoundHeight
          $bBot = $bTop + $bH

          if ($bBot -gt ($sBot + $OverflowTolPt)) {
            $overPt = [Math]::Round($bBot - $sBot, 1)
            [void]$warnings.Add(("  [OVERFLOW] Slide {0} | {1} | +{2} pt past box bottom (boxBot={3:N2} in, textBot={4:N2} in) | ""{5}""" -f $sIdx, $shape.Name, $overPt, ($sBot / 72.0), ($bBot / 72.0), $snippet))
          }

          $isFooterBand = ($sTop -ge ($footerLimitPt - 4.0))
          $isFullCanvas = ($sH -gt ($slideH * 0.85))
          if (-not $isFooterBand -and -not $isFullCanvas -and ($bBot -gt $footerLimitPt)) {
            $overIn = [Math]::Round(($bBot - $footerLimitPt) / 72.0, 2)
            [void]$warnings.Add(("  [FOOTER]   Slide {0} | {1} | +{2} in past footer line ({3:N2} in > {4:N2} in) | ""{5}""" -f $sIdx, $shape.Name, $overIn, ($bBot / 72.0), ($footerLimitPt / 72.0), $snippet))
          }
        } catch {
          # Skip non-standard text containers (charts, OLE, grouped shapes) cleanly
        }
      }
    }

    Write-Output ("OVERFLOW_CHECK: {0} warning(s) (footerLimit={1:N2} in, tol={2:N1} pt)" -f $warnings.Count, ($footerLimitPt / 72.0), $OverflowTolPt)
    foreach ($w in $warnings) { Write-Output $w }
  }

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
