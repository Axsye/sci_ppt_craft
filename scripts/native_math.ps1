<#
.SYNOPSIS
Zero-dependency native PowerPoint OMML equation injector (Windows + Microsoft Office).

.DESCRIPTION
Replaces explicit placeholder tokens (e.g. {{EQ_EOM}}) inside slide text runs with
PowerPoint native editable Cambria Math equations (<a14:m><m:oMath>...) using Office's
built-in MML2OMML.XSL stylesheet and .NET XslCompiledTransform. Requires no Python or lxml.

.EXAMPLE
powershell -ExecutionPolicy Bypass -File scripts/native_math.ps1 `
  -InputPath deck_base.pptx -OutputPath deck_final.pptx -SpecPath equations.json -FontSize 16.5
#>
param(
  [Parameter(Mandatory=$true)][string]$InputPath,
  [Parameter(Mandatory=$true)][string]$OutputPath,
  [Parameter(Mandatory=$true)][string]$SpecPath,
  [double]$FontSize = 16.5,
  [string]$XsltPath = ""
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Find-Mml2OmmlXslt([string]$explicitPath) {
  if ($explicitPath) {
    if (-not (Test-Path -LiteralPath $explicitPath)) {
      throw "Specified MML2OMML.XSL not found: $explicitPath"
    }
    return (Resolve-Path -LiteralPath $explicitPath).Path
  }
  $candidates = @(
    "C:\Program Files\Microsoft Office\root\Office16\MML2OMML.XSL",
    "C:\Program Files (x86)\Microsoft Office\root\Office16\MML2OMML.XSL",
    "C:\Program Files\Microsoft Office\Office16\MML2OMML.XSL",
    "C:\Program Files (x86)\Microsoft Office\Office16\MML2OMML.XSL",
    "C:\Program Files\Microsoft Office\root\Office15\MML2OMML.XSL",
    "C:\Program Files\Microsoft Office\Office15\MML2OMML.XSL"
  )
  foreach ($c in $candidates) {
    if (Test-Path -LiteralPath $c) { return $c }
  }
  throw "Could not locate Microsoft Office MML2OMML.XSL. Pass -XsltPath explicitly."
}

$resolvedXslt = Find-Mml2OmmlXslt $XsltPath

$NS_A   = "http://schemas.openxmlformats.org/drawingml/2006/main"
$NS_A14 = "http://schemas.microsoft.com/office/drawing/2010/main"
$NS_M   = "http://schemas.openxmlformats.org/officeDocument/2006/math"
$NS_W   = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
$NS_MML = "http://www.w3.org/1998/Math/MathML"
$NS_XML = "http://www.w3.org/XML/1998/namespace"

$xslt = New-Object System.Xml.Xsl.XslCompiledTransform
$xslt.Load($resolvedXslt)

$specsObj = Get-Content -LiteralPath $SpecPath -Raw -Encoding UTF8 | ConvertFrom-Json
$specs = @{}
foreach ($p in $specsObj.PSObject.Properties) { $specs[$p.Name] = $p.Value }
if ($specs.Count -eq 0) { throw "No placeholder specs found in $SpecPath" }

function Make-DrawingRPr([System.Xml.XmlDocument]$doc, [System.Xml.XmlElement]$baseRPr, [double]$pt, [string]$color) {
  $rpr = if ($null -ne $baseRPr) { $doc.ImportNode($baseRPr, $true) } else { $doc.CreateElement("a", "rPr", $NS_A) }
  if ($rpr.LocalName -ne "rPr" -or $rpr.NamespaceURI -ne $NS_A) {
    $rpr = $doc.CreateElement("a", "rPr", $NS_A)
  }
  $rpr.SetAttribute("sz", [string][Math]::Round($pt * 100))
  $rpr.SetAttribute("lang", "en-US")
  foreach ($attr in @("i", "b", "baseline", "spc", "u")) {
    if ($rpr.HasAttribute($attr)) { $rpr.RemoveAttribute($attr) }
  }
  $toRemove = @()
  foreach ($ch in $rpr.ChildNodes) {
    if ($ch.NamespaceURI -eq $NS_A -and $ch.LocalName -in @("latin", "ea", "cs", "sym")) { $toRemove += $ch }
    if ($color -and $ch.NamespaceURI -eq $NS_A -and $ch.LocalName -in @("solidFill", "noFill", "gradFill", "pattFill")) { $toRemove += $ch }
  }
  foreach ($n in $toRemove) { [void]$rpr.RemoveChild($n) }
  if ($color) {
    $fill = $doc.CreateElement("a", "solidFill", $NS_A)
    $clr = $doc.CreateElement("a", "srgbClr", $NS_A)
    $clr.SetAttribute("val", $color.TrimStart('#'))
    [void]$fill.AppendChild($clr)
    [void]$rpr.AppendChild($fill)
  }
  foreach ($fn in @("latin", "ea", "cs")) {
    $fe = $doc.CreateElement("a", $fn, $NS_A)
    $fe.SetAttribute("typeface", "Cambria Math")
    [void]$rpr.AppendChild($fe)
  }
  return $rpr
}

function Build-A14Math([System.Xml.XmlDocument]$doc, $spec, [double]$defaultPt, [bool]$defaultDisplay, [System.Xml.XmlElement]$baseRPr) {
  $mml = [string]$spec.mathml
  if ($mml -notmatch "<math") { $mml = "<math xmlns=`"$NS_MML`">$mml</math>" }
  $sr = New-Object System.IO.StringReader($mml)
  $xr = [System.Xml.XmlReader]::Create($sr)
  $sw = New-Object System.IO.StringWriter
  $xw = [System.Xml.XmlWriter]::Create($sw, $xslt.OutputSettings)
  $xslt.Transform($xr, $xw)
  $xr.Close(); $xw.Close()

  $tmpDoc = New-Object System.Xml.XmlDocument
  $tmpDoc.PreserveWhitespace = $true
  $tmpDoc.LoadXml($sw.ToString())
  $omath = $doc.ImportNode($tmpDoc.DocumentElement, $true)

  $pt = if ($null -ne $spec.font_size) { [double]$spec.font_size } else { $defaultPt }
  $isDisp = if ($null -ne $spec.display) { [bool]$spec.display } else { $defaultDisplay }
  $col = if ($null -ne $spec.color) { [string]$spec.color } else { "" }
  $ftype = if ($null -ne $spec.fraction_type) { [string]$spec.fraction_type } elseif ($isDisp) { "bar" } else { "skw" }

  $props = Make-DrawingRPr $doc $baseRPr $pt $col

  # Normalize fraction style
  foreach ($f in @($omath.GetElementsByTagName("f", $NS_M))) {
    $fpr = $null
    foreach ($c in $f.ChildNodes) { if ($c.LocalName -eq "fPr" -and $c.NamespaceURI -eq $NS_M) { $fpr = $c; break } }
    if ($null -eq $fpr) {
      $fpr = $doc.CreateElement("m", "fPr", $NS_M)
      [void]$f.PrependChild($fpr)
    }
    $ft = $null
    foreach ($c in $fpr.ChildNodes) { if ($c.LocalName -eq "type" -and $c.NamespaceURI -eq $NS_M) { $ft = $c; break } }
    if ($null -eq $ft) {
      $ft = $doc.CreateElement("m", "type", $NS_M)
      [void]$fpr.AppendChild($ft)
    }
    [void]$ft.SetAttribute("val", $NS_M, $ftype)
  }

  # Strip Word-specific w:rPr
  foreach ($wr in @($omath.GetElementsByTagName("rPr", $NS_W))) {
    [void]$wr.ParentNode.RemoveChild($wr)
  }

  # Apply DrawingML a:rPr to each math run
  foreach ($mr in @($omath.GetElementsByTagName("r", $NS_M))) {
    foreach ($ch in @($mr.ChildNodes)) {
      if ($ch.NamespaceURI -eq $NS_A -and $ch.LocalName -eq "rPr") { [void]$mr.RemoveChild($ch) }
    }
    $clone = $props.CloneNode($true)
    if ($mr.ChildNodes.Count -gt 0 -and $mr.FirstChild.LocalName -eq "rPr" -and $mr.FirstChild.NamespaceURI -eq $NS_M) {
      [void]$mr.InsertAfter($clone, $mr.FirstChild)
    } else {
      [void]$mr.PrependChild($clone)
    }
  }

  # Apply m:ctrlPr styling to structural math properties
  foreach ($pr in @($omath.GetElementsByTagName("*", $NS_M))) {
    if ($pr.LocalName.EndsWith("Pr") -and $pr.LocalName -notin @("rPr", "ctrlPr", "oMathParaPr")) {
      $ctrl = $null
      foreach ($c in $pr.ChildNodes) { if ($c.LocalName -eq "ctrlPr" -and $c.NamespaceURI -eq $NS_M) { $ctrl = $c; break } }
      if ($null -eq $ctrl) {
        $ctrl = $doc.CreateElement("m", "ctrlPr", $NS_M)
        [void]$pr.AppendChild($ctrl)
      }
      [void]$ctrl.AppendChild($props.CloneNode($true))
    }
  }

  # Optional non-breaking box for short expressions
  if ($null -ne $spec.nowrap -and [bool]$spec.nowrap) {
    $box = $doc.CreateElement("m", "box", $NS_M)
    $bpr = $doc.CreateElement("m", "boxPr", $NS_M)
    $nb = $doc.CreateElement("m", "noBreak", $NS_M)
    [void]$nb.SetAttribute("val", $NS_M, "on")
    [void]$bpr.AppendChild($nb)
    $ctrl = $doc.CreateElement("m", "ctrlPr", $NS_M)
    [void]$ctrl.AppendChild($props.CloneNode($true))
    [void]$bpr.AppendChild($ctrl)
    [void]$box.AppendChild($bpr)
    $ee = $doc.CreateElement("m", "e", $NS_M)
    foreach ($ch in @($omath.ChildNodes)) { [void]$ee.AppendChild($ch) }
    [void]$box.AppendChild($ee)
    [void]$omath.AppendChild($box)
  }

  $wrapper = $doc.CreateElement("a14", "m", $NS_A14)
  $wrapper.SetAttribute("xmlns:m", $NS_M)
  if ($isDisp) {
    $para = $doc.CreateElement("m", "oMathPara", $NS_M)
    if ($null -ne $spec.math_align -and $spec.math_align) {
      $ppr = $doc.CreateElement("m", "oMathParaPr", $NS_M)
      $jc = $doc.CreateElement("m", "jc", $NS_M)
      [void]$jc.SetAttribute("val", $NS_M, [string]$spec.math_align)
      [void]$ppr.AppendChild($jc)
      [void]$para.AppendChild($ppr)
    }
    [void]$para.AppendChild($omath)
    [void]$wrapper.AppendChild($para)
  } else {
    [void]$wrapper.AppendChild($omath)
  }
  return $wrapper
}

function Make-TextRun([System.Xml.XmlDocument]$doc, [System.Xml.XmlElement]$origRun, [string]$txt) {
  $nr = $origRun.CloneNode($true)
  foreach ($c in $nr.ChildNodes) {
    if ($c.LocalName -eq "t" -and $c.NamespaceURI -eq $NS_A) {
      $c.InnerText = $txt
      [void]$c.SetAttribute("space", $NS_XML, "preserve")
      break
    }
  }
  return $nr
}

$tokens = @($specs.Keys | Sort-Object { -$_.Length })
$pattern = [regex]::new(($tokens | ForEach-Object { [regex]::Escape($_) }) -join "|")
$counts = @{}
foreach ($t in $tokens) { $counts[$t] = 0 }

$inFull = (Resolve-Path -LiteralPath $InputPath).Path
$outFull = [IO.Path]::GetFullPath($OutputPath)
if ($inFull -eq $outFull) { throw "InputPath and OutputPath must differ." }
$outDir = Split-Path -Parent $outFull
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
if (Test-Path -LiteralPath $outFull) { Remove-Item -LiteralPath $outFull -Force }

$inZip = [System.IO.Compression.ZipFile]::OpenRead($inFull)
$outZip = [System.IO.Compression.ZipFile]::Open($outFull, [System.IO.Compression.ZipArchiveMode]::Create)
try {
  foreach ($entry in $inZip.Entries) {
    $isSlide = $entry.FullName -match "^ppt/slides/slide\d+\.xml$"
    if (-not $isSlide) {
      $newEntry = $outZip.CreateEntry($entry.FullName, [System.IO.Compression.CompressionLevel]::Optimal)
      $sIn = $entry.Open(); $sOut = $newEntry.Open()
      $sIn.CopyTo($sOut); $sIn.Close(); $sOut.Close()
      continue
    }
    $sr = New-Object System.IO.StreamReader($entry.Open(), [System.Text.Encoding]::UTF8)
    $xmlStr = $sr.ReadToEnd(); $sr.Close()
    $doc = New-Object System.Xml.XmlDocument
    $doc.PreserveWhitespace = $true
    $doc.LoadXml($xmlStr)
    $changed = $false

    foreach ($p in @($doc.GetElementsByTagName("p", $NS_A))) {
      $fullText = $p.InnerText.Trim()
      foreach ($run in @($p.ChildNodes)) {
        if ($run.LocalName -ne "r" -or $run.NamespaceURI -ne $NS_A) { continue }
        $tNode = $null
        foreach ($c in $run.ChildNodes) { if ($c.LocalName -eq "t" -and $c.NamespaceURI -eq $NS_A) { $tNode = $c; break } }
        if ($null -eq $tNode) { continue }
        $content = $tNode.InnerText
        $ms = $pattern.Matches($content)
        if ($ms.Count -eq 0) { continue }

        $baseRPr = $null
        foreach ($c in $run.ChildNodes) { if ($c.LocalName -eq "rPr" -and $c.NamespaceURI -eq $NS_A) { $baseRPr = $c; break } }

        $inserted = New-Object System.Collections.ArrayList
        $pos = 0
        foreach ($m in $ms) {
          if ($m.Index -gt $pos) {
            [void]$inserted.Add((Make-TextRun $doc $run $content.Substring($pos, $m.Index - $pos)))
          }
          $tok = $m.Value
          $isDisp = ($fullText -eq $tok)
          $mathNode = Build-A14Math $doc $specs[$tok] $FontSize $isDisp $baseRPr
          [void]$inserted.Add($mathNode)
          $counts[$tok]++
          $pos = $m.Index + $m.Length
        }
        if ($pos -lt $content.Length) {
          [void]$inserted.Add((Make-TextRun $doc $run $content.Substring($pos)))
        }
        foreach ($node in $inserted) { [void]$p.InsertBefore($node, $run) }
        [void]$p.RemoveChild($run)
        $changed = $true
      }
    }

    $newEntry = $outZip.CreateEntry($entry.FullName, [System.IO.Compression.CompressionLevel]::Optimal)
    $sOut = $newEntry.Open()
    if ($changed) {
      $settings = New-Object System.Xml.XmlWriterSettings
      $settings.Encoding = New-Object System.Text.UTF8Encoding($false)
      $settings.OmitXmlDeclaration = $false
      $xw = [System.Xml.XmlWriter]::Create($sOut, $settings)
      $doc.Save($xw); $xw.Close()
    } else {
      $bytes = [System.Text.Encoding]::UTF8.GetBytes($xmlStr)
      $sOut.Write($bytes, 0, $bytes.Length)
    }
    $sOut.Close()
  }
} finally {
  $inZip.Dispose(); $outZip.Dispose()
}

$missing = @($counts.Keys | Where-Object { $counts[$_] -eq 0 })
$counts | ConvertTo-Json
if ($missing.Count -gt 0) {
  throw ("Placeholders not found: " + ($missing -join ", "))
}
