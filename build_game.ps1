Add-Type -AssemblyName System.Drawing

$root = 'C:\Users\user\Documents\Trae-CN\default'
$tmp  = Join-Path $root 'assets3\_packed'
if(!(Test-Path $tmp)){ New-Item -ItemType Directory -Path $tmp | Out-Null }

$map = [ordered]@{
  'cover' = 'assets3\s1_cover.jpg'
  'a1'    = 'assets3\a1_v8.jpg'
  'a1b'   = 'assets3\a1b.jpg'
  'a1c'   = 'assets3\a1_03_rocket_laugh.jpg'
  'a1d'   = 'assets3\a1d.jpg'
  'a1e'   = 'assets3\a1e.jpg'
  's2'    = 'assets3\s2.jpg'
  's3'    = 'assets3\s3.jpg'
  'a2c'   = 'assets3\a2c.jpg'
  'a2d'   = 'assets3\a2d.jpg'
  's4'    = 'assets3\s4.jpg'
  'a3a'   = 'assets3\a3a.jpg'
  'a3b'   = 'assets3\a3b.jpg'
  's5'    = 'assets3\s5.jpg'
  'a3c'   = 'assets3\a3c.jpg'
  'a3d'   = 'assets3\a3d.jpg'
  'a3e'   = 'assets3\a3e.jpg'
  'a4a'   = 'assets3\a4a.jpg'
  'a4b'   = 'assets3\a4b.jpg'
  'a4d'   = 'assets3\a4d.jpg'
  'chat_slippers' = 'assets3\chat_slippers.jpg'
  'chat_meme'     = 'assets3\chat_meme.jpg'
}

function Compress-Jpeg([string]$src, [string]$dst, [int]$maxW, [long]$quality){
  $img = [System.Drawing.Image]::FromFile($src)
  $ratio = [Math]::Min(1.0, $maxW / $img.Width)
  $w = [int]($img.Width * $ratio)
  $h = [int]($img.Height * $ratio)
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.DrawImage($img, 0, 0, $w, $h)
  $g.Dispose()
  $img.Dispose()
  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' } | Select-Object -First 1
  $ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, $quality)
  $bmp.Save($dst, $codec, $ep)
  $bmp.Dispose()
}

$html = [System.IO.File]::ReadAllText((Join-Path $root 'game.template.html'), [System.Text.Encoding]::UTF8)
$total = 0

foreach($k in $map.Keys){
  $p = Join-Path $root $map[$k]
  if(!(Test-Path $p)){ throw "Missing image: $p" }
  $packed = Join-Path $tmp ($k + '.jpg')
  Compress-Jpeg $p $packed 1000 72
  $bytes = [System.IO.File]::ReadAllBytes($packed)
  $total += $bytes.Length
  $b64 = [Convert]::ToBase64String($bytes)
  $html = $html.Replace('%%' + $k + '%%', 'data:image/jpeg;base64,' + $b64)
  Write-Host ("packed {0}: {1} KB" -f $k, [Math]::Round($bytes.Length / 1KB, 1))
}

# unused placeholders -> empty
foreach($k in @('a2a','a2b','a4c')){
  $html = $html.Replace('%%' + $k + '%%', '')
}

$outName = [string][char]0x5934 + [char]0x9876 + [char]0x7684 + [char]0x6570 + [char]0x5B57 + '.html'
$outPath = Join-Path $root $outName
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outPath, $html, $utf8)

# GitHub Pages entry
[System.IO.File]::WriteAllText((Join-Path $root 'index.html'), $html, $utf8)

Write-Host ""
Write-Host ("TOTAL packed: {0} MB" -f [Math]::Round($total / 1MB, 2))
Write-Host ("OUTPUT: {0}" -f $outPath)
Write-Host ("HTML size: {0} MB" -f [Math]::Round((Get-Item $outPath).Length / 1MB, 2))
