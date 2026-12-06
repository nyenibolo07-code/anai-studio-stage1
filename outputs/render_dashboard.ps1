Add-Type -AssemblyName System.Drawing

$width = 1600
$height = 1800
$bitmap = New-Object System.Drawing.Bitmap($width, $height)
$script:graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$script:graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$script:graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$script:graphics.Clear([System.Drawing.Color]::FromArgb(9, 10, 16))

function Get-Color([string]$hex, [int]$alpha = 255) {
  $value = $hex.TrimStart('#')
  return [System.Drawing.Color]::FromArgb($alpha, [Convert]::ToInt32($value.Substring(0, 2), 16), [Convert]::ToInt32($value.Substring(2, 2), 16), [Convert]::ToInt32($value.Substring(4, 2), 16))
}

function Fill-Box([float]$x, [float]$y, [float]$w, [float]$h, [string]$color) {
  $brush = New-Object System.Drawing.SolidBrush((Get-Color $color))
  $script:graphics.FillRectangle($brush, $x, $y, $w, $h)
  $brush.Dispose()
}

function Fill-Round([float]$x, [float]$y, [float]$w, [float]$h, [float]$radius, [string]$color, [int]$alpha = 255) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $diameter = $radius * 2
  $path.AddArc($x, $y, $diameter, $diameter, 180, 90)
  $path.AddArc($x + $w - $diameter, $y, $diameter, $diameter, 270, 90)
  $path.AddArc($x + $w - $diameter, $y + $h - $diameter, $diameter, $diameter, 0, 90)
  $path.AddArc($x, $y + $h - $diameter, $diameter, $diameter, 90, 90)
  $path.CloseFigure()
  $brush = New-Object System.Drawing.SolidBrush((Get-Color $color $alpha))
  $script:graphics.FillPath($brush, $path)
  $brush.Dispose()
  $path.Dispose()
}

function Stroke-Round([float]$x, [float]$y, [float]$w, [float]$h, [float]$radius, [string]$color, [float]$thickness = 1) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $diameter = $radius * 2
  $path.AddArc($x, $y, $diameter, $diameter, 180, 90)
  $path.AddArc($x + $w - $diameter, $y, $diameter, $diameter, 270, 90)
  $path.AddArc($x + $w - $diameter, $y + $h - $diameter, $diameter, $diameter, 0, 90)
  $path.AddArc($x, $y + $h - $diameter, $diameter, $diameter, 90, 90)
  $path.CloseFigure()
  $pen = New-Object System.Drawing.Pen((Get-Color $color), $thickness)
  $script:graphics.DrawPath($pen, $path)
  $pen.Dispose()
  $path.Dispose()
}

function Draw-Text([string]$text, [float]$x, [float]$y, [float]$size, [string]$color, [bool]$bold = $false, [string]$family = 'Segoe UI') {
  $style = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
  $font = New-Object System.Drawing.Font($family, $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
  $brush = New-Object System.Drawing.SolidBrush((Get-Color $color))
  $script:graphics.DrawString($text, $font, $brush, $x, $y)
  $font.Dispose()
  $brush.Dispose()
}

function Draw-Line([float]$x1, [float]$y1, [float]$x2, [float]$y2, [string]$color, [float]$thickness = 1) {
  $pen = New-Object System.Drawing.Pen((Get-Color $color), $thickness)
  $script:graphics.DrawLine($pen, $x1, $y1, $x2, $y2)
  $pen.Dispose()
}

function Draw-Circle([float]$x, [float]$y, [float]$diameter, [string]$color, [int]$alpha = 255) {
  $brush = New-Object System.Drawing.SolidBrush((Get-Color $color $alpha))
  $script:graphics.FillEllipse($brush, $x, $y, $diameter, $diameter)
  $brush.Dispose()
}

function Draw-Glow([float]$x, [float]$y, [float]$diameter, [string]$color, [int]$alpha = 60) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddEllipse($x, $y, $diameter, $diameter)
  $brush = New-Object System.Drawing.Drawing2D.PathGradientBrush($path)
  $brush.CenterColor = Get-Color $color $alpha
  $brush.SurroundColors = [System.Drawing.Color[]]@((Get-Color $color 0))
  $script:graphics.FillPath($brush, $path)
  $brush.Dispose()
  $path.Dispose()
}

# Sidebar
Fill-Box 0 0 254 $height '#0C0D14'
Draw-Line 253 0 253 $height '#20212A'
Fill-Round 22 24 38 38 12 '#8068FF'
Draw-Text '✦' 31 29 20 '#FFFFFF' $true
Draw-Text 'AnAI' 70 23 22 '#F4F3F9' $true 'Segoe UI Semibold'
Draw-Text 'CREATIVE STUDIO' 71 48 9 '#777684' $true
Fill-Round 184 31 47 20 5 '#211E35'
Draw-Text 'BETA' 196 35 9 '#B9B1DC' $true

Fill-Round 16 89 222 58 10 '#12131B'
Stroke-Round 16 89 222 58 10 '#262732'
Fill-Round 27 101 34 34 9 '#544695'
Draw-Text 'A' 39 106 17 '#F1ECFF' $true
Draw-Text 'Ruang kerja' 72 99 10 '#9493A0'
Draw-Text 'AnAI Studio' 72 116 13 '#EAE9F1' $true
Draw-Text '⌄' 213 109 14 '#888795'
Draw-Text 'MENU UTAMA' 27 176 10 '#777684' $true

$navLabels = @('Dashboard', 'AI Video Editor', 'AI Photo Editor', 'Template Viral', 'Editing Academy', 'Project Saya', 'Pengaturan')
$navY = 207
for ($i = 0; $i -lt $navLabels.Length; $i++) {
  $y = $navY + ($i * 47)
  if ($i -eq 0) {
    Fill-Round 14 $y 226 39 9 '#242137'
    Stroke-Round 14 $y 226 39 9 '#393253'
  }
  $iconColor = if ($i -eq 0) { '#B2A5FF' } else { '#858491' }
  Draw-Circle 27 ($y + 12) 14 $iconColor
  Draw-Circle 31 ($y + 16) 6 '#101119'
  $labelColor = if ($i -eq 0) { '#ECE9FF' } else { '#9B9AA6' }
  Draw-Text $navLabels[$i] 51 ($y + 10) 13 $labelColor ($i -eq 0)
  if ($i -eq 1) { Draw-Circle 220 ($y + 16) 6 '#9B88FF' }
}

Fill-Round 15 618 223 67 10 '#151421'
Stroke-Round 15 618 223 67 10 '#302A48'
Fill-Round 26 633 29 29 8 '#2B2548'
Draw-Text '▤' 33 636 15 '#C1B6FF' $true
Draw-Text 'Belajar editing' 66 630 11 '#E8E4F7' $true
Draw-Text 'Mulai dari dasar, pelan-pelan.' 66 649 9 '#A09CAF'
Draw-Text '›' 218 639 19 '#9B96AE'
Draw-Line 16 716 238 716 '#252630'
Draw-Text 'Pusat bantuan' 51 735 12 '#9695A1'
Draw-Circle 27 738 13 '#858491'
Draw-Circle 31 742 5 '#0C0D14'
Draw-Line 16 775 238 775 '#252630'
Fill-Round 21 794 31 31 16 '#705DAD'
Draw-Text 'A' 31 800 13 '#F0ECFF' $true
Draw-Text 'Creator' 62 795 12 '#E2E1EA' $true
Draw-Text 'Ruang pribadi' 62 813 9 '#92919F'
Draw-Text '•••' 209 803 12 '#858491'

# Top bar
Fill-Box 254 0 1346 67 '#0C0D14'
Draw-Line 254 66 1600 66 '#20212A'
Draw-Text 'AnAI' 286 25 12 '#858491'
Draw-Text '›' 322 24 13 '#686875'
Draw-Text 'Studio' 339 25 12 '#D5D3DF' $true
Fill-Round 1190 17 245 34 8 '#12131B'
Stroke-Round 1190 17 245 34 8 '#292A34'
Draw-Text '⌕' 1204 22 17 '#8B8A97'
Draw-Text 'Cari di AnAI...' 1228 26 11 '#81808D'
Fill-Round 1448 17 34 34 9 '#12131B'
Stroke-Round 1448 17 34 34 9 '#292A34'
Draw-Text '♧' 1457 22 17 '#A3A0B1'
Draw-Circle 1472 19 6 '#A797FF'
Fill-Round 1495 18 31 31 16 '#54468D'
Draw-Text 'A' 1505 23 13 '#F2EEFF' $true

# Hero panel
Fill-Round 280 95 1285 366 18 '#13131F'
Stroke-Round 280 95 1285 366 18 '#39344E'
Draw-Circle 320 138 6 '#9F8AFF'
Draw-Text 'RUANG KREATIF ANAI' 337 132 11 '#A8A0CF' $true
Draw-Text 'Ide kreatifmu, jadi karya' 318 166 47 '#F4F3F9' $true 'Segoe UI Semibold'
Draw-Text 'yang siap dibagikan.' 318 219 47 '#BFAEFF' $true 'Segoe UI Semibold'
Draw-Text 'Mulai dari satu ide. AnAI membantumu memahami proses editing' 321 291 15 '#A1A0AD'
Draw-Text 'dan menyiapkan langkah berikutnya.' 321 314 15 '#A1A0AD'
Fill-Round 320 350 182 43 9 '#8068FF'
Draw-Text '✧' 337 362 17 '#FFFFFF' $true
Draw-Text 'Mulai berkarya' 360 365 13 '#FFFFFF' $true
Draw-Text '→' 478 363 17 '#FFFFFF' $true
Draw-Text 'Lihat cara kerja  ↗' 525 363 12 '#C3BDDC' $true
Draw-Text '✓  Proses kreatif tetap dalam kendalimu' 321 414 11 '#8A8997'
Draw-Glow 950 100 310 '#8068FF' 46
Draw-Glow 1380 105 170 '#62BCC7' 42

# Preview card
Fill-Round 1074 127 423 281 14 '#1D1D29'
Stroke-Round 1074 127 423 281 14 '#44414F'
Draw-Circle 1091 147 6 '#A58EFF'
Draw-Text 'AI REFERENCE STUDIO' 1104 143 9 '#AAA5C3' $true
Draw-Text '•••' 1460 142 15 '#8A8997'
Fill-Round 1090 165 391 178 9 '#61536F'
Fill-Round 1090 165 391 178 9 '#8D6372' 110
Draw-Circle 1335 143 146 '#D88975' 80
Draw-Circle 1100 284 105 '#9265BC' 110
Fill-Round 1090 165 391 178 9 '#11121A' 25
Draw-Text '01 / 04' 1104 178 9 '#E7DDEB' $true
Draw-Text 'VISUAL STUDY' 1390 178 9 '#E7DDEB' $true
Draw-Circle 1277 210 46 '#2B263A' 180
Draw-Circle 1283 214 34 '#B67D7A'
Fill-Round 1246 241 93 99 36 '#28263B'
Fill-Round 1246 278 93 63 10 '#1C1D28'
Draw-Circle 1262 223 4 '#C89286'
Fill-Round 1257 226 7 35 3 '#303042'
Fill-Round 1293 226 7 35 3 '#303042'
Fill-Round 1269 281 47 59 15 '#39314C'
Draw-Circle 1264 226 42 '#000000' 35
Fill-Round 1265 224 44 44 22 '#28253A' 205
Stroke-Round 1265 224 44 44 22 '#FFFFFF' 1
Draw-Text '▶' 1280 235 14 '#FFFFFF' $true
Fill-Round 1441 319 30 17 4 '#0B0C12' 200
Draw-Text '0:18' 1448 321 9 '#F6F4FA'
Draw-Text 'CONTOH ALUR' 1094 359 9 '#777687' $true
Draw-Text 'Reference to story' 1094 377 13 '#E2DFEA' $true
for ($i = 0; $i -lt 11; $i++) {
  $x = 1227 + ($i * 19)
  $shade = if ($i % 3 -eq 0) { '#9D7DCA' } elseif ($i % 3 -eq 1) { '#CE8C92' } else { '#6F7795' }
  Fill-Round $x 364 16 20 3 $shade
}
Draw-Text '◷ 18s' 1230 389 9 '#8A8997'
Draw-Text '9:16' 1440 389 9 '#8A8997'
Fill-Round 1216 415 284 48 10 '#242330'
Stroke-Round 1216 415 284 48 10 '#454254'
Fill-Round 1228 425 27 27 8 '#342C55'
Draw-Text '✧' 1235 430 14 '#D3CAFF'
Draw-Text 'Mulai dari referensi' 1265 422 10 '#E8E6EF' $true
Draw-Text 'Jadikan inspirasi sebagai arah' 1265 439 9 '#9A98A6'
Draw-Text '↗' 1470 430 14 '#9995A8'

# Status strip
Fill-Round 280 480 1285 61 10 '#11121A'
Stroke-Round 280 480 1285 61 10 '#272832'
Fill-Round 296 496 29 29 8 '#302B20'
Draw-Text '✦' 303 501 15 '#E8D899'
Draw-Text 'Ruang untuk bereksperimen.' 339 494 13 '#E4E0F0' $true
Draw-Text 'Pilih alat, pelajari prosesnya, lalu sempurnakan hasilmu.' 339 514 12 '#B2B0BD'
Draw-Circle 1362 507 7 '#69D0A7'
Draw-Text 'Studio siap digunakan' 1376 500 10 '#9998A5'

# Tools section
Draw-Text 'M U L A I   D I   S I N I' 280 585 10 '#A59CC9' $true
Draw-Text 'Apa yang ingin kamu buat?' 280 609 29 '#F4F3F9' $true 'Segoe UI Semibold'
Draw-Text 'Pilih ruang kerja yang sesuai dengan idemu hari ini.' 282 650 13 '#A09FAC'
Draw-Text 'Lihat semua fitur  →' 1407 630 11 '#B9B3D0' $true

$toolAccents = @('#8C7AFF', '#64B4BE', '#CD826B')

# Featured video editor tile
Fill-Round 280 683 635 248 16 '#181622'
Fill-Round 280 683 635 248 16 '#6246C2' 34
Stroke-Round 280 683 635 248 16 '#51427D' 1.2
Draw-Circle 737 688 198 '#8C72FF' 38
Fill-Round 297 700 37 37 11 '#473A77'
Draw-Circle 309 712 13 '#AA95FF'
Fill-Round 741 700 154 24 7 '#29223B'
Draw-Text 'PALING POPULER' 753 706 9 '#D0C4FF' $true
Draw-Text 'VIDEO STUDIO  ·  AI ASSIST' 298 750 10 '#B9A9F5' $true
Draw-Text 'AI Video Editor' 297 770 24 '#F6F2FF' $true 'Segoe UI Semibold'
Draw-Text 'Ubah video referensi menjadi arahan editing' 299 809 12 '#C0BDCC'
Draw-Text 'yang tetap bisa kamu atur sendiri.' 299 829 12 '#C0BDCC'
Draw-Text 'Mulai edit video  →' 299 870 12 '#B8A6FF' $true

# Lively storyboard artwork inside the featured tile
Fill-Round 667 715 222 154 12 '#23213A'
Fill-Round 674 722 208 140 9 '#493B63'
Draw-Circle 806 718 86 '#F0A283' 145
Draw-Circle 686 809 78 '#A17BDC' 165
Stroke-Round 682 729 192 112 8 '#D8A6C9' 1
Fill-Round 763 751 52 71 23 '#272338'
Fill-Round 778 742 24 30 12 '#DFA78F'
Fill-Round 752 772 75 66 24 '#29263D'
Draw-Circle 775 739 37 '#F0C19D' 52
Draw-Text 'FRAME 01 / 04' 687 733 8 '#F3EAF6' $true
Draw-Text '09:16' 842 733 8 '#F3EAF6' $true
Stroke-Round 768 764 42 42 22 '#FFFFFF' 1
Draw-Text '▶' 782 775 14 '#FFFFFF' $true
Fill-Round 678 842 200 15 4 '#14131E' 225
for ($j = 0; $j -lt 9; $j++) {
  $clipColor = if ($j % 3 -eq 0) { '#9D7DCA' } elseif ($j % 3 -eq 1) { '#CE8C92' } else { '#7D8EA9' }
  Fill-Round (683 + ($j * 20)) 846 16 7 2 $clipColor
}

# Photo editor tile
$x = 928
Fill-Round $x 683 300 248 15 '#142026'
Fill-Round $x 683 300 248 15 '#3A9CA4' 27
Stroke-Round $x 683 300 248 15 '#30545D' 1.1
Fill-Round 944 700 37 37 11 '#244854'
Draw-Circle 956 712 13 '#74C4CA'
Fill-Round 1092 700 119 23 7 '#1D3037'
Draw-Text 'SEGERA HADIR' 1102 706 9 '#A7D9DB'
Draw-Text 'PHOTO STUDIO' 944 750 9 '#A0C5C9' $true
Draw-Text 'AI Photo Editor' 944 770 18 '#EDF6F5' $true 'Segoe UI Semibold'
Draw-Text 'Rapikan warna,' 944 806 11 '#B2C5C5'
Draw-Text 'suasana dan komposisi' 944 824 11 '#B2C5C5'
Draw-Text 'Buka editor foto  →' 944 867 11 '#82D2D1' $true
Fill-Round 1112 760 94 114 11 '#243943'
Fill-Round 1117 765 84 104 8 '#4D7C7D'
Draw-Circle 1168 776 36 '#E8C393' 230
Fill-Round 1117 818 84 51 8 '#55AA9B'
Fill-Round 1117 837 84 32 8 '#31535A'
Draw-Circle 1125 821 63 '#B5CE90' 170
Stroke-Round 1124 772 68 79 34 '#D5F0D9' 1

# Viral template tile
$x = 1248
Fill-Round $x 683 317 248 15 '#21191D'
Fill-Round $x 683 317 248 15 '#C36A55' 24
Stroke-Round $x 683 317 248 15 '#614039' 1.1
Fill-Round 1264 700 37 37 11 '#57372E'
Draw-Circle 1276 712 13 '#D58A75'
Fill-Round 1412 700 137 23 7 '#332629'
Draw-Text 'PILIHAN KREATOR' 1421 706 8 '#E4B8A7'
Draw-Text 'IDE SIAP PAKAI' 1264 750 9 '#C9A69B' $true
Draw-Text 'Template Viral' 1264 770 18 '#F5EEEB' $true 'Segoe UI Semibold'
Draw-Text 'Ritme dan format yang' 1264 806 11 '#C2B3AE'
Draw-Text 'pas untuk konten sosial.' 1264 824 11 '#C2B3AE'
Draw-Text 'Jelajahi template  →' 1264 867 11 '#E7A08A' $true
Fill-Round 1454 751 83 121 11 '#443039'
Fill-Round 1460 757 71 109 8 '#9A5E66'
Draw-Circle 1483 772 35 '#F1B394' 220
Fill-Round 1473 803 47 52 18 '#352A3A'
Stroke-Round 1467 765 58 82 23 '#EBC3B5' 1
Fill-Round 1470 829 52 12 4 '#231D29' 220
Draw-Circle 1485 832 5 '#EFA18B'

# Workflow
Fill-Round 280 965 1285 278 14 '#12131B'
Stroke-Round 280 965 1285 278 14 '#2A2B35'
Draw-Text 'A L U R   Y A N G   L E B I H   J E L A S' 304 991 10 '#A59CC9' $true
Draw-Text 'Dari inspirasi jadi ceritamu.' 304 1015 27 '#F4F3F9' $true 'Segoe UI Semibold'
Draw-Text 'AnAI membantu memecah proses editing menjadi langkah yang mudah diikuti.' 306 1054 12 '#A09FAC'
Fill-Round 1211 1005 319 30 7 '#211E32'
Draw-Text '✧  Dibuat untuk belajar sambil berkarya' 1223 1013 10 '#B9B3D0'

$stepX = @(304, 715, 1126)
$stepTitles = @('Tambahkan referensi', 'Pelajari arah edit', 'Sempurnakan sendiri')
$stepDescriptions = @('Pilih contoh video atau foto yang', 'AI membantu menguraikan ritme,', 'Atur lagi efek, transisi, dan detailnya')
$stepDescriptions2 = @('memberi gambaran gaya yang kamu suka.', 'nuansa, dan pilihan visual.', 'sesuai selera kreatifmu.')
$stepColors = @('#8C7AFF', '#CD826B', '#69C2A2')
Draw-Line 337 1123 1159 1123 '#5A4D85' 2
Draw-Circle 325 1111 24 '#8068FF' 45
Draw-Circle 736 1111 24 '#CD826B' 42
Draw-Circle 1147 1111 24 '#69C2A2' 45
for ($i = 0; $i -lt 3; $i++) {
  $x = $stepX[$i]
  Fill-Round ($x + 15) 1105 36 36 10 $stepColors[$i] 50
  Draw-Circle ($x + 27) 1117 12 $stepColors[$i]
  Draw-Text ('0' + ($i + 1)) ($x + 342) 1111 11 '#6D6C79' $true
  Draw-Text $stepTitles[$i] ($x + 15) 1153 13 '#E0DEE8' $true
  Draw-Text $stepDescriptions[$i] ($x + 15) 1176 10 '#A09FAC'
  Draw-Text $stepDescriptions2[$i] ($x + 15) 1193 10 '#A09FAC'
  Draw-Line ($x + 15) 1225 ($x + 355) 1225 '#3A354F'
}

# Academy and projects
Fill-Round 280 1270 700 333 13 '#12131B'
Stroke-Round 280 1270 700 333 13 '#2A2B35'
Draw-Text 'A N A I   A C A D E M Y' 302 1292 10 '#A59CC9' $true
Draw-Text 'Belajar sedikit demi sedikit.' 302 1315 24 '#F4F3F9' $true 'Segoe UI Semibold'
Draw-Text 'Tips singkat agar setiap edit terasa lebih terarah.' 304 1350 11 '#A09FAC'
Fill-Round 917 1290 39 39 10 '#292341'
Draw-Text '▤' 928 1298 17 '#C5B9FF' $true

$lessonNames = @('Mengenal ritme video', 'Warna yang bercerita', 'Transisi yang terasa halus')
$lessonTimes = @('6 menit  ·  Pemula', '9 menit  ·  Pemula', '7 menit  ·  Pemula')
for ($i = 0; $i -lt 3; $i++) {
  $y = 1384 + ($i * 58)
  Draw-Line 302 $y 958 $y '#292A33'
  Fill-Round 304 ($y + 14) 31 31 8 @('#244037','#312B50','#492F28')[$i]
  Draw-Text ('0' + ($i + 1)) 312 ($y + 21) 10 @('#92D9BF','#BAAAFF','#DDA690')[$i] $true
  Draw-Text $lessonNames[$i] 348 ($y + 11) 12 '#D7D5DF' $true
  Draw-Text $lessonTimes[$i] 348 ($y + 31) 9 '#A09FAC'
  Draw-Text '↗' 935 ($y + 18) 13 '#9A98A6'
}
Draw-Text 'Buka semua materi  →' 303 1570 10 '#B4A9DA' $true

Fill-Round 997 1270 568 333 13 '#12131B'
Stroke-Round 997 1270 568 333 13 '#2A2B35'
Draw-Text 'R U A N G   K E R J A M U' 1019 1292 10 '#A59CC9' $true
Draw-Text 'Proyek terbaru' 1019 1315 24 '#F4F3F9' $true 'Segoe UI Semibold'
Fill-Round 1225 1390 60 54 11 '#1A1924'
Stroke-Round 1225 1390 60 54 11 '#403A59'
Draw-Text '+' 1247 1396 30 '#D1C8FF' $true
Draw-Text 'Ruang ini siap untuk ide pertamamu' 1086 1462 13 '#D9D7E2' $true
Draw-Text 'Mulai proyek baru dan simpan progres kreatifmu di sini.' 1067 1488 10 '#A09FAC'
Fill-Round 1172 1511 217 37 8 '#262435'
Stroke-Round 1172 1511 217 37 8 '#403C54'
Draw-Text '+  Buat proyek baru' 1217 1521 11 '#E5E2EF' $true
Draw-Line 997 1566 1565 1566 '#292A33'
Draw-Text 'Semua proyek tersimpan di ruang kerjamu' 1017 1579 9 '#92909E'

# Settings and footer
Fill-Round 280 1632 1285 63 10 '#11121A'
Stroke-Round 280 1632 1285 63 10 '#272832'
Fill-Round 296 1648 31 31 8 '#292341'
Draw-Text '⚙' 304 1654 15 '#B1A5DF'
Draw-Text 'Pengaturan ruang kerja' 340 1644 11 '#D9D7E1' $true
Draw-Text 'Atur preferensi tampilan dan akunmu.' 340 1664 9 '#A09FAC'
Fill-Round 1245 1648 95 30 7 '#171821'
Stroke-Round 1245 1648 95 30 7 '#2A2B35'
Draw-Circle 1258 1660 6 '#69D0A7'
Draw-Text 'Tema gelap' 1272 1657 9 '#B1AFBA'
Draw-Text 'Buka pengaturan  →' 1381 1658 10 '#C0B8DC' $true
Draw-Text '© 2026 AnAI Studio' 280 1726 10 '#92909E'
Draw-Text 'Dibuat untuk membantu ide bergerak.' 770 1726 10 '#92909E'
Draw-Text 'Kembali ke atas  ↗' 1440 1726 10 '#A9A1C8'

$output = Join-Path $PSScriptRoot 'anai-stage1-dashboard.png'
$bitmap.Save($output, [System.Drawing.Imaging.ImageFormat]::Png)
$script:graphics.Dispose()
$bitmap.Dispose()
Write-Output $output
