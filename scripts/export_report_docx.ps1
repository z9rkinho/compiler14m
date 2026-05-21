param(
  [string]$Source = "docs/course_report_variant14.md",
  [string]$Output = "docs/course_report_variant14.docx"
)

Write-Host "export_report_docx.ps1 version: 2026-05-21.3"
Write-Host "Source: $Source"
Write-Host "Output: $Output"

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$srcPath = Join-Path $projectRoot $Source
$outPath = Join-Path $projectRoot $Output
$outDir = Split-Path -Parent $outPath

if (-not (Test-Path $srcPath)) {
  throw "Source file not found: $srcPath"
}

if (-not (Test-Path $outDir)) {
  New-Item -ItemType Directory -Path $outDir | Out-Null
}

# Word constants
$wdFormatDocumentDefault = 16
$wdStyleNormal = -1
$wdAlignParagraphJustify = 3
$wdAlignParagraphCenter = 1
$wdLineSpace1pt5 = 1
$wdLineSpaceSingle = 0
$wdPrimaryFooter = 1

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
Write-Host "Word COM initialized"

try {
  $doc = $word.Documents.Add()
  Write-Host "Document created"

  # Page setup for print format: 30/15/20/20 mm
  $doc.PageSetup.LeftMargin = 85.04
  $doc.PageSetup.RightMargin = 42.52
  $doc.PageSetup.TopMargin = 56.69
  $doc.PageSetup.BottomMargin = 56.69

  # Base style
  $normal = $doc.Styles.Item($wdStyleNormal)
  $normal.Font.Name = "Times New Roman"
  $normal.Font.Size = 14
  $normal.ParagraphFormat.Alignment = $wdAlignParagraphJustify
  $normal.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
  $normal.ParagraphFormat.FirstLineIndent = 35.45

  $sel = $word.Selection
  $lines = Get-Content -Path $srcPath -Encoding UTF8
  Write-Host "Loaded lines: $($lines.Count)"
  $inCode = $false

  foreach ($line in $lines) {
    $trim = $line.TrimEnd()

    if ($trim -eq '```') {
      $inCode = -not $inCode
      continue
    }

    if ($trim -eq '---') {
      $sel.TypeParagraph()
      continue
    }

    if ($inCode) {
      $sel.Style = $wdStyleNormal
      $sel.Font.Name = "Consolas"
      $sel.Font.Size = 11
      $sel.ParagraphFormat.LineSpacingRule = $wdLineSpaceSingle
      $sel.ParagraphFormat.FirstLineIndent = 0
      $sel.ParagraphFormat.Alignment = $wdAlignParagraphJustify
      $sel.TypeText($trim)
      $sel.TypeParagraph()
      continue
    }

    if ($trim.StartsWith("# ")) {
      $sel.Style = $wdStyleNormal
      $sel.Font.Name = "Times New Roman"
      $sel.Font.Size = 16
      $sel.Font.Bold = 1
      $sel.ParagraphFormat.Alignment = $wdAlignParagraphCenter
      $sel.ParagraphFormat.FirstLineIndent = 0
      $sel.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
      $sel.TypeText($trim.Substring(2))
      $sel.TypeParagraph()
      $sel.Font.Bold = 0
      continue
    }

    if ($trim.StartsWith("## ")) {
      $sel.Style = $wdStyleNormal
      $sel.Font.Name = "Times New Roman"
      $sel.Font.Size = 14
      $sel.Font.Bold = 1
      $sel.ParagraphFormat.Alignment = $wdAlignParagraphJustify
      $sel.ParagraphFormat.FirstLineIndent = 0
      $sel.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
      $sel.TypeText($trim.Substring(3))
      $sel.TypeParagraph()
      $sel.Font.Bold = 0
      continue
    }

    if ($trim.StartsWith("### ")) {
      $sel.Style = $wdStyleNormal
      $sel.Font.Name = "Times New Roman"
      $sel.Font.Size = 14
      $sel.Font.Bold = 1
      $sel.ParagraphFormat.Alignment = $wdAlignParagraphJustify
      $sel.ParagraphFormat.FirstLineIndent = 0
      $sel.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
      $sel.TypeText($trim.Substring(4))
      $sel.TypeParagraph()
      $sel.Font.Bold = 0
      continue
    }

    $sel.Style = $wdStyleNormal
    $sel.Font.Name = "Times New Roman"
    $sel.Font.Size = 14
    $sel.Font.Bold = 0
    $sel.ParagraphFormat.Alignment = $wdAlignParagraphJustify
    $sel.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
    $sel.ParagraphFormat.FirstLineIndent = 35.45
    $sel.TypeText($trim)
    $sel.TypeParagraph()
  }

  # Page numbers
  $footer = $doc.Sections.Item(1).Footers.Item($wdPrimaryFooter)
  $null = $footer.PageNumbers.Add()

  $doc.SaveAs($outPath, $wdFormatDocumentDefault)
  Write-Host "Document saved"
  $doc.Close()
}
finally {
  $word.Quit()
  [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($word)
}

Write-Host "DOCX created: $outPath"
