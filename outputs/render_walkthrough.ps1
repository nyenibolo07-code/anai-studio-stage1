Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$sourcePath = Join-Path $PSScriptRoot 'anai-stage1-dashboard.png'
$outputPath = Join-Path $PSScriptRoot 'anai-stage1-walkthrough.avi'
$source = [System.Drawing.Bitmap]::new($sourcePath)
$width = 1280
$height = 720
$fps = 12
$frameCount = 144
$frameData = [System.Collections.Generic.List[byte[]]]::new()
$maxFrameBytes = 0
$jpegEncoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' } | Select-Object -First 1
$quality = [System.Drawing.Imaging.Encoder]::Quality

function Get-Color([string]$hex) {
  return [System.Drawing.ColorTranslator]::FromHtml($hex)
}

function New-RoundedPath([float]$x, [float]$y, [float]$width, [float]$height, [float]$radius) {
  $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $diameter = [Math]::Min($radius * 2, [Math]::Min($width, $height))
  $path.AddArc($x, $y, $diameter, $diameter, 180, 90)
  $path.AddArc($x + $width - $diameter, $y, $diameter, $diameter, 270, 90)
  $path.AddArc($x + $width - $diameter, $y + $height - $diameter, $diameter, $diameter, 0, 90)
  $path.AddArc($x, $y + $height - $diameter, $diameter, $diameter, 90, 90)
  $path.CloseFigure()
  return $path
}

function Fill-Round($graphics, $brush, [float]$x, [float]$y, [float]$width, [float]$height, [float]$radius) {
  if ($width -le 0 -or $height -le 0) { return }
  $path = New-RoundedPath $x $y $width $height $radius
  $graphics.FillPath($brush, $path)
  $path.Dispose()
}

function Draw-Round($graphics, $pen, [float]$x, [float]$y, [float]$width, [float]$height, [float]$radius) {
  $path = New-RoundedPath $x $y $width $height $radius
  $graphics.DrawPath($pen, $path)
  $path.Dispose()
}

function Get-Ease([double]$value) {
  $v = [Math]::Max(0, [Math]::Min(1, $value))
  return $v * $v * (3 - 2 * $v)
}

function Write-Text($graphics, [string]$text, $font, $brush, [float]$x, [float]$y) {
  $graphics.DrawString($text, $font, $brush, $x, $y)
}

$fontBrand = [System.Drawing.Font]::new('Segoe UI', 18, [System.Drawing.FontStyle]::Bold)
$fontKicker = [System.Drawing.Font]::new('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
$fontTitle = [System.Drawing.Font]::new('Segoe UI', 29, [System.Drawing.FontStyle]::Bold)
$fontBody = [System.Drawing.Font]::new('Segoe UI', 12, [System.Drawing.FontStyle]::Regular)
$fontCaption = [System.Drawing.Font]::new('Segoe UI', 14, [System.Drawing.FontStyle]::Bold)
$fontSmall = [System.Drawing.Font]::new('Segoe UI', 10, [System.Drawing.FontStyle]::Regular)
$fontTiny = [System.Drawing.Font]::new('Segoe UI', 8, [System.Drawing.FontStyle]::Regular)
$white = [System.Drawing.SolidBrush]::new((Get-Color '#F5F3FF'))
$muted = [System.Drawing.SolidBrush]::new((Get-Color '#AAA7B8'))
$soft = [System.Drawing.SolidBrush]::new((Get-Color '#D9D3EC'))
$purple = [System.Drawing.SolidBrush]::new((Get-Color '#9575FF'))
$lavender = [System.Drawing.SolidBrush]::new((Get-Color '#B69EFF'))
$mint = [System.Drawing.SolidBrush]::new((Get-Color '#70D9B2'))
$dark = Get-Color '#08090E'
$panel = [System.Drawing.SolidBrush]::new((Get-Color '#12111B'))
$border = Get-Color '#302A43'
$encoderParams = [System.Drawing.Imaging.EncoderParameters]::new(1)
$encoderParams.Param[0] = [System.Drawing.Imaging.EncoderParameter]::new($quality, [long]68)

try {
  for ($frame = 0; $frame -lt $frameCount; $frame++) {
    $time = $frame / $fps
    $bitmap = [System.Drawing.Bitmap]::new($width, $height)
    $g = [System.Drawing.Graphics]::FromImage($bitmap)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear($dark)

    $glow = [System.Drawing.Drawing2D.LinearGradientBrush]::new([System.Drawing.Rectangle]::new(0, 0, 430, 720), (Get-Color '#18132A'), $dark, 0.0)
    $g.FillRectangle($glow, 0, 0, 430, 720)
    $g.FillEllipse([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(22, 148, 112, 255)), 58, 340, 290, 290)

    Fill-Round $g $panel 36 45 318 630 24
    Draw-Round $g ([System.Drawing.Pen]::new($border, 1)) 36 45 318 630 24
    Fill-Round $g $purple 58 70 36 36 12
    $g.FillEllipse($white, 69, 81, 13, 13)
    Write-Text $g 'AnAI' $fontBrand $white 105 69
    Write-Text $g 'CREATIVE STUDIO' $fontTiny $muted 107 96
    Fill-Round $g ([System.Drawing.SolidBrush]::new((Get-Color '#211C31'))) 278 76 52 20 7
    Write-Text $g 'TAHAP 1' $fontTiny $lavender 285 80
    $g.DrawLine([System.Drawing.Pen]::new($border, 1), 58, 125, 332, 125)

    Write-Text $g 'RUANG KREATIF ANAI' $fontKicker $lavender 60 151
    $titleLines = @(@('Ide', 'kreatifmu,'), @('jadi', 'karya', 'yang'), @('siap', 'dibagikan.'))
    $titleY = @(183, 222, 261)
    $wordIndex = 0
    for ($line = 0; $line -lt $titleLines.Count; $line++) {
      $x = 59.0
      foreach ($word in $titleLines[$line]) {
        $reveal = [Math]::Max(0, [Math]::Min(1, ($time - ($wordIndex * 0.23)) / 0.22))
        if ($reveal -gt 0) {
          $wordBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb([int](255 * $reveal), 245, 243, 255))
          $g.DrawString($word, $fontTitle, $wordBrush, [float]$x, [float]$titleY[$line])
          $wordSize = $g.MeasureString($word + ' ', $fontTitle)
          $x += $wordSize.Width - 3
          $wordBrush.Dispose()
        }
        $wordIndex++
      }
    }
    Write-Text $g 'Mulai dari satu ide. AnAI membantumu' $fontBody $muted 60 326
    Write-Text $g 'menyiapkan langkah kreatif berikutnya.' $fontBody $muted 60 347
    Fill-Round $g $purple 60 390 205 44 12
    Write-Text $g 'Mulai berkarya  ->' $fontCaption $white 76 402
    Write-Text $g 'Gerak halus saat kamu menjelajah' $fontSmall $soft 60 466
    $pillX = @(60, 150, 238)
    $pillText = @('AI EDIT', 'TEMPLATE', 'BELAJAR')
    for ($i=0; $i -lt 3; $i++) {
      Fill-Round $g ([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(24, 181, 158, 255))) $pillX[$i] 508 82 28 9
      Write-Text $g $pillText[$i] $fontTiny $lavender ($pillX[$i] + 7) 516
    }

    $windowX = 382; $windowY = 50; $windowW = 858; $windowH = 620
    Fill-Round $g $panel $windowX $windowY $windowW $windowH 18
    $contentX = $windowX + 14
    $contentY = $windowY + 14
    $contentW = $windowW - 28
    $contentH = $windowH - 28
    $clip = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $clipPath = New-RoundedPath $contentX $contentY $contentW $contentH 14
    $clip.AddPath($clipPath, $false)
    $clipPath.Dispose()
    $oldClip = $g.Clip
    $g.SetClip($clip)
    $sideWidth = 140
    $mainWidth = $contentW - $sideWidth
    $topHeight = 35
    $bodyHeight = $contentH - $topHeight
    $scale = $mainWidth / 1347.0
    $sourceBodyHeight = [int][Math]::Floor($bodyHeight / $scale)
    $maxScroll = [Math]::Max(0, $source.Height - 66 - $sourceBodyHeight)
    $scroll = [int]($maxScroll * (Get-Ease (($time - 1.3) / 9.1)))
    $sourceBodyY = [Math]::Min($source.Height - $sourceBodyHeight, 66 + $scroll)
    $sidebarHeight = [Math]::Min($source.Height, [int][Math]::Ceiling($contentH / ($sideWidth / 253.0)))
    $g.DrawImage($source, [System.Drawing.Rectangle]::new($contentX, $contentY, $sideWidth, $contentH), [System.Drawing.Rectangle]::new(0, 0, 253, $sidebarHeight), [System.Drawing.GraphicsUnit]::Pixel)
    $g.DrawImage($source, [System.Drawing.Rectangle]::new($contentX + $sideWidth, $contentY, $mainWidth, $topHeight), [System.Drawing.Rectangle]::new(253, 0, 1347, 66), [System.Drawing.GraphicsUnit]::Pixel)
    $g.DrawImage($source, [System.Drawing.Rectangle]::new($contentX + $sideWidth, $contentY + $topHeight, $mainWidth, $bodyHeight), [System.Drawing.Rectangle]::new(253, $sourceBodyY, 1347, $sourceBodyHeight), [System.Drawing.GraphicsUnit]::Pixel)
    $g.Clip = $oldClip
    Draw-Round $g ([System.Drawing.Pen]::new($border, 1.2)) $windowX $windowY $windowW $windowH 18

    $progress = [Math]::Min(1, $time / 12.0)
    Fill-Round $g ([System.Drawing.SolidBrush]::new((Get-Color '#262333'))) 58 625 270 5 3
    Fill-Round $g $purple 58 625 ([float](270 * $progress)) 5 3
    $g.FillEllipse($mint, [float](55 + 270 * $progress), 622, 10, 10)

    $scene = if ($time -lt 3.2) { 'Satu dashboard untuk semua ide kreatifmu.' } elseif ($time -lt 5.5) { 'Pilih AI Video, AI Photo, atau Template Viral.' } elseif ($time -lt 7.7) { 'Ikuti alur edit yang jelas, langkah demi langkah.' } elseif ($time -lt 10.0) { 'Belajar dan simpan proyekmu dalam satu ruang.' } else { 'Nyaman digunakan di desktop maupun ponsel.' }
    Fill-Round $g ([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(225, 11, 10, 17))) 388 608 844 42 12
    $g.FillEllipse($purple, 404, 623, 9, 9)
    Write-Text $g $scene $fontCaption $white 422 616

    $memory = [System.IO.MemoryStream]::new()
    $bitmap.Save($memory, $jpegEncoder, $encoderParams)
    $bytes = $memory.ToArray()
    $frameData.Add($bytes)
    if ($bytes.Length -gt $maxFrameBytes) { $maxFrameBytes = $bytes.Length }
    $memory.Dispose()
    $g.Dispose()
    $bitmap.Dispose()
    $glow.Dispose()
    $clip.Dispose()
    $oldClip.Dispose()
  }

  function Get-Bytes([string]$text) { return ,([System.Text.Encoding]::ASCII.GetBytes($text)) }
  function Write-U16($writer, [UInt16]$value) { $writer.Write($value) }
  function Write-U32($writer, [UInt32]$value) { $writer.Write($value) }
  function Write-I32($writer, [Int32]$value) { $writer.Write($value) }
  function Write-FourCC($writer, [string]$text) { $writer.Write([byte[]](Get-Bytes $text)) }
  function Add-Chunk($writer, [string]$id, [byte[]]$data) {
    Write-FourCC $writer $id
    Write-U32 $writer ([UInt32]$data.Length)
    $writer.Write($data)
    if (($data.Length % 2) -eq 1) { $writer.Write([byte]0) }
  }
  function Make-Chunk([string]$id, [byte[]]$data) {
    $m = [System.IO.MemoryStream]::new(); $w = [System.IO.BinaryWriter]::new($m)
    Add-Chunk $w $id $data; $w.Flush(); $out = $m.ToArray(); $w.Dispose(); $m.Dispose(); return ,$out
  }
  function Make-List([string]$type, [byte[][]]$chunks) {
    $m = [System.IO.MemoryStream]::new(); $w = [System.IO.BinaryWriter]::new($m)
    Write-FourCC $w $type
    foreach ($chunk in $chunks) { $w.Write($chunk) }
    $w.Flush(); $payload = $m.ToArray(); $w.Dispose(); $m.Dispose()
    return ,(Make-Chunk 'LIST' $payload)
  }

  $maxBytesPerSec = [uint32]($maxFrameBytes * $fps)
  $avih = [System.IO.MemoryStream]::new(); $aw = [System.IO.BinaryWriter]::new($avih)
  Write-U32 $aw ([uint32](1000000 / $fps)); Write-U32 $aw $maxBytesPerSec; Write-U32 $aw 0; Write-U32 $aw 16
  Write-U32 $aw $frameCount; Write-U32 $aw 0; Write-U32 $aw 1; Write-U32 $aw ([uint32]$maxFrameBytes)
  Write-U32 $aw $width; Write-U32 $aw $height
  1..4 | ForEach-Object { Write-U32 $aw 0 }
  $aw.Flush(); $avihBytes = $avih.ToArray(); $aw.Dispose(); $avih.Dispose()
  $avihChunk = Make-Chunk 'avih' $avihBytes

  $strh = [System.IO.MemoryStream]::new(); $sw = [System.IO.BinaryWriter]::new($strh)
  Write-FourCC $sw 'vids'; Write-FourCC $sw 'MJPG'; Write-U32 $sw 0; Write-U16 $sw 0; Write-U16 $sw 0
  Write-U32 $sw 0; Write-U32 $sw 1; Write-U32 $sw $fps; Write-U32 $sw 0; Write-U32 $sw $frameCount
  Write-U32 $sw ([uint32]$maxFrameBytes); Write-U32 $sw ([uint32]::MaxValue); Write-U32 $sw 0
  Write-I32 $sw 0; Write-I32 $sw 0; Write-I32 $sw $width; Write-I32 $sw $height
  $sw.Flush(); $strhBytes = $strh.ToArray(); $sw.Dispose(); $strh.Dispose()
  $strhChunk = Make-Chunk 'strh' $strhBytes

  $strf = [System.IO.MemoryStream]::new(); $fw = [System.IO.BinaryWriter]::new($strf)
  Write-U32 $fw 40; Write-I32 $fw $width; Write-I32 $fw $height; Write-U16 $fw 1; Write-U16 $fw 24
  Write-FourCC $fw 'MJPG'; Write-U32 $fw ([uint32]($width * $height * 3)); Write-I32 $fw 0; Write-I32 $fw 0
  Write-U32 $fw 0; Write-U32 $fw 0
  $fw.Flush(); $strfBytes = $strf.ToArray(); $fw.Dispose(); $strf.Dispose()
  $strfChunk = Make-Chunk 'strf' $strfBytes
  $strl = Make-List 'strl' @($strhChunk, $strfChunk)
  $hdrl = Make-List 'hdrl' @($avihChunk, $strl)

  $file = [System.IO.MemoryStream]::new(); $writer = [System.IO.BinaryWriter]::new($file)
  Write-FourCC $writer 'RIFF'; Write-U32 $writer 0; Write-FourCC $writer 'AVI '
  $writer.Write($hdrl)
  $moviListStart = [int]$file.Position
  Write-FourCC $writer 'LIST'; Write-U32 $writer 0; Write-FourCC $writer 'movi'
  $moviDataStart = [int]$file.Position
  $index = [System.Collections.Generic.List[object]]::new()
  foreach ($bytes in $frameData) {
    $chunkStart = [int]$file.Position
    Add-Chunk $writer '00dc' $bytes
    $index.Add([pscustomobject]@{ Offset = [uint32]($chunkStart - $moviDataStart); Size = [uint32]$bytes.Length })
  }
  $moviEnd = [int]$file.Position
  $moviSize = $moviEnd - ($moviListStart + 8)
  $file.Position = $moviListStart + 4
  Write-U32 $writer ([uint32]$moviSize)
  $file.Position = $moviEnd
  $idx = [System.IO.MemoryStream]::new(); $iw = [System.IO.BinaryWriter]::new($idx)
  foreach ($entry in $index) {
    Write-FourCC $iw '00dc'; Write-U32 $iw 16; Write-U32 $iw $entry.Offset; Write-U32 $iw $entry.Size
  }
  $iw.Flush(); $idxBytes = $idx.ToArray(); $iw.Dispose(); $idx.Dispose()
  Add-Chunk $writer 'idx1' $idxBytes
  $finalSize = [uint32]($file.Length - 8)
  $file.Position = 4; Write-U32 $writer $finalSize
  $writer.Flush()
  [System.IO.File]::WriteAllBytes($outputPath, $file.ToArray())
  $writer.Dispose(); $file.Dispose()
  Write-Output "Video dibuat: $outputPath ($('{0:N1}' -f ((Get-Item $outputPath).Length / 1MB)) MB)"
}
finally {
  $source.Dispose()
  $encoderParams.Dispose()
  $fontBrand.Dispose(); $fontKicker.Dispose(); $fontTitle.Dispose(); $fontBody.Dispose(); $fontCaption.Dispose(); $fontSmall.Dispose(); $fontTiny.Dispose()
  $white.Dispose(); $muted.Dispose(); $soft.Dispose(); $purple.Dispose(); $lavender.Dispose(); $mint.Dispose(); $panel.Dispose()
}
