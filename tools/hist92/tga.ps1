Add-Type -AssemblyName System.Drawing

# Uncompressed 32-bit TGA, bottom-up, the layout of the mod's existing flags.
function Save-Tga($bmp, [string]$path) {
    $w = $bmp.Width; $h = $bmp.Height
    $hdr = New-Object byte[] 18
    $hdr[2] = 2
    [BitConverter]::GetBytes([int16]$w).CopyTo($hdr, 12)
    [BitConverter]::GetBytes([int16]$h).CopyTo($hdr, 14)
    $hdr[16] = 32; $hdr[17] = 8
    $px = New-Object byte[] ($w * $h * 4)
    $i = 0
    for ($y = $h - 1; $y -ge 0; $y--) {
        for ($x = 0; $x -lt $w; $x++) {
            $c = $bmp.GetPixel($x, $y)
            $px[$i] = $c.B; $px[$i + 1] = $c.G; $px[$i + 2] = $c.R; $px[$i + 3] = 255; $i += 4
        }
    }
    $dir = Split-Path $path
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    $fs = [IO.File]::Create($path); $fs.Write($hdr, 0, 18); $fs.Write($px, 0, $px.Length); $fs.Close()
}

function Read-Tga([string]$path) {
    $b = [IO.File]::ReadAllBytes($path)
    $w = [BitConverter]::ToInt16($b, 12); $h = [BitConverter]::ToInt16($b, 14); $bp = $b[16] / 8
    $top = ($b[17] -band 32) -ne 0
    $bmp = New-Object Drawing.Bitmap $w, $h
    $p = 18 + $b[0]
    for ($k = 0; $k -lt $w * $h; $k++) {
        $o = $p + $k * $bp
        $x = $k % $w; $row = [Math]::Floor($k / $w)
        $y = if ($top) { $row } else { $h - 1 - $row }
        $bmp.SetPixel($x, $y, [Drawing.Color]::FromArgb(255, [int]$b[$o + 2], [int]$b[$o + 1], [int]$b[$o]))
    }
    return $bmp
}

function Resize-Bitmap($src, [int]$w, [int]$h) {
    $dst = New-Object Drawing.Bitmap $w, $h, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($dst)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.SmoothingMode = 'HighQuality'
    $attr = New-Object Drawing.Imaging.ImageAttributes; $attr.SetWrapMode('TileFlipXY')
    $g.DrawImage($src, (New-Object Drawing.Rectangle 0, 0, $w, $h), 0, 0, $src.Width, $src.Height, 'Pixel', $attr)
    $g.Dispose()
    return $dst
}
