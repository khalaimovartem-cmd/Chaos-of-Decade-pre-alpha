Add-Type -AssemblyName PresentationCore, WindowsBase, System.Drawing

function Read-Picture([string]$path) {
    # WPF decodes WebP through WIC; re-encode to PNG so System.Drawing can use it.
    $s = [IO.File]::OpenRead($path)
    try {
        $dec = [Windows.Media.Imaging.BitmapDecoder]::Create($s, 'PreservePixelFormat', 'OnLoad')
        $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
        $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($dec.Frames[0]))
        $ms = New-Object IO.MemoryStream
        $enc.Save($ms)
        $ms.Position = 0
        return New-Object Drawing.Bitmap $ms
    } finally { $s.Close() }
}

function Convert-CropResize($src, [int]$x, [int]$y, [int]$w, [int]$h, [int]$tw, [int]$th) {
    $dst = New-Object Drawing.Bitmap $tw, $th, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($dst)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.SmoothingMode = 'HighQuality'
    $attr = New-Object Drawing.Imaging.ImageAttributes
    $attr.SetWrapMode('TileFlipXY')
    $g.DrawImage($src, (New-Object Drawing.Rectangle 0, 0, $tw, $th), $x, $y, $w, $h, 'Pixel', $attr)
    $g.Dispose()
    return $dst
}

function Add-Frame($bmp, [string]$color = '#2b2b2b', [int]$width = 2) {
    $g = [Drawing.Graphics]::FromImage($bmp)
    $pen = New-Object Drawing.Pen ([Drawing.ColorTranslator]::FromHtml($color)), $width
    $pen.Alignment = 'Inset'
    $g.DrawRectangle($pen, 0, 0, $bmp.Width - 1, $bmp.Height - 1)
    $g.Dispose()
}

# Uncompressed 32-bit BGRA DDS, the same layout as the mod's existing textures.
function Save-Dds($bmp, [string]$path) {
    $w = $bmp.Width; $h = $bmp.Height
    $rect = New-Object Drawing.Rectangle 0, 0, $w, $h
    $data = $bmp.LockBits($rect, 'ReadOnly', ([Drawing.Imaging.PixelFormat]::Format32bppArgb))
    $pixels = New-Object byte[] ($w * $h * 4)
    for ($row = 0; $row -lt $h; $row++) {
        [Runtime.InteropServices.Marshal]::Copy([IntPtr]::Add($data.Scan0, $row * $data.Stride), $pixels, $row * $w * 4, $w * 4)
    }
    $bmp.UnlockBits($data)
    $hdr = New-Object byte[] 128
    $put = { param($off, $val) [BitConverter]::GetBytes([int]$val).CopyTo($hdr, $off) }
    [Text.Encoding]::ASCII.GetBytes('DDS ').CopyTo($hdr, 0)
    & $put 4 124
    & $put 8 0x100F      # CAPS | HEIGHT | WIDTH | PITCH | PIXELFORMAT
    & $put 12 $h
    & $put 16 $w
    & $put 20 ($w * 4)
    & $put 76 32
    & $put 80 0x41       # ALPHAPIXELS | RGB
    & $put 88 32
    & $put 92 0x00FF0000
    & $put 96 0x0000FF00
    & $put 100 0x000000FF
    & $put 104 0xFF000000
    & $put 108 0x1000    # TEXTURE
    $dir = Split-Path $path
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    $fs = [IO.File]::Create($path)
    $fs.Write($hdr, 0, 128); $fs.Write($pixels, 0, $pixels.Length); $fs.Close()
}

function Save-Preview($bmp, [string]$path) { $bmp.Save($path, [Drawing.Imaging.ImageFormat]::Png) }
function Read-Dds([string]$p) { $b=[IO.File]::ReadAllBytes($p); $h=[BitConverter]::ToInt32($b,12); $w=[BitConverter]::ToInt32($b,16); $bmp=New-Object Drawing.Bitmap $w,$h,([Drawing.Imaging.PixelFormat]::Format32bppArgb); $d=$bmp.LockBits((New-Object Drawing.Rectangle 0,0,$w,$h),'WriteOnly',$bmp.PixelFormat); for($r=0;$r -lt $h;$r++){ [Runtime.InteropServices.Marshal]::Copy($b,128+$r*$w*4,[IntPtr]::Add($d.Scan0,$r*$d.Stride),$w*4) }; $bmp.UnlockBits($d); $bmp }
