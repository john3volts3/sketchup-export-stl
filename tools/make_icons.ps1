# STL Export PLUS - development tool (not shipped in the .rbz).
# Draws the toolbar icon (16 and 24 px PNG) into stl_export_plus\icons.
#   powershell -File tools\make_icons.ps1
# Keep this file ASCII: Windows PowerShell 5.1 reads a .ps1 without BOM as ANSI.

Add-Type -AssemblyName System.Drawing
$icons = Join-Path (Split-Path -Parent $PSScriptRoot) 'stl_export_plus\icons'
New-Item -ItemType Directory -Force $icons | Out-Null

# Palette: K frame and print head, G rails, O printed part, B bed.
$palette = @{
    'K' = [System.Drawing.Color]::FromArgb(255, 38, 50, 56)
    'G' = [System.Drawing.Color]::FromArgb(255, 144, 164, 174)
    'O' = [System.Drawing.Color]::FromArgb(255, 245, 130, 32)
    'B' = [System.Drawing.Color]::FromArgb(255, 31, 95, 174)
}

# Bed slinger printer seen from the front (i3 / Ender 3 style), drawn pixel
# by pixel so it stays sharp: frame, X gantry with the head, orange part being
# printed, blue bed wider than the frame. '.' = transparent.
$grids = @{
    24 = @(
        '........................',
        '..KKKKKKKKKKKKKKKKKKKK..',
        '..KK................KK..',
        '..KK................KK..',
        '..KK................KK..',
        '..KK.....KKKKKK.....KK..',
        '..KK.....KKKKKK.....KK..',
        '..KKGGGGGKKKKKKGGGGGKK..',
        '..KKGGGGGKKKKKKGGGGGKK..',
        '..KK.....KKKKKK.....KK..',
        '..KK......KKKK......KK..',
        '..KK.......KK.......KK..',
        '..KK.......KK.......KK..',
        '..KK.....OOOOOO.....KK..',
        '..KK.....OOOOOO.....KK..',
        '..KK.....OOOOOO.....KK..',
        '..KK.....OOOOOO.....KK..',
        'BBBBBBBBBBBBBBBBBBBBBBBB',
        'BBBBBBBBBBBBBBBBBBBBBBBB',
        '..KK......GGGG......KK..',
        '..KK......GGGG......KK..',
        '.KKKKKKKKKKKKKKKKKKKKKK.',
        '.KKKKKKKKKKKKKKKKKKKKKK.',
        '.KK..................KK.'
    )
    16 = @(
        '................',
        '.KKKKKKKKKKKKKK.',
        '.K............K.',
        '.K....KKKK....K.',
        '.KGGGGKKKKGGGGK.',
        '.KGGGGKKKKGGGGK.',
        '.K....KKKK....K.',
        '.K.....KK.....K.',
        '.K....OOOO....K.',
        '.K....OOOO....K.',
        '.K....OOOO....K.',
        'BBBBBBBBBBBBBBBB',
        'BBBBBBBBBBBBBBBB',
        '.K....GGGG....K.',
        'KKKKKKKKKKKKKKKK',
        'KK............KK'
    )
}

function Draw-Export([int]$size) {
    $grid = $grids[$size]
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    for ($y = 0; $y -lt $size; $y++) {
        for ($x = 0; $x -lt $size; $x++) {
            $c = [string]$grid[$y][$x]
            if ($palette.ContainsKey($c)) { $bmp.SetPixel($x, $y, $palette[$c]) }
        }
    }
    $bmp.Save((Join-Path $icons "export_$size.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

foreach ($size in 16, 24) {
    Draw-Export $size
}
Write-Host "Icons written to $icons"

# SketchUcation listing icons: the 24 px drawing enlarged by a whole factor
# (sharp pixels), centered on a transparent square.
$store = Join-Path (Split-Path -Parent $PSScriptRoot) 'docs\sketchucation'
New-Item -ItemType Directory -Force $store | Out-Null
foreach ($pair in @(@(54, 2), @(512, 21))) {
    $side = $pair[0]; $k = $pair[1]
    $grid = $grids[24]
    $bmp = New-Object System.Drawing.Bitmap $side, $side
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $offset = [int](($side - 24 * $k) / 2)
    for ($y = 0; $y -lt 24; $y++) {
        for ($x = 0; $x -lt 24; $x++) {
            $c = [string]$grid[$y][$x]
            if ($palette.ContainsKey($c)) {
                $g.FillRectangle((New-Object System.Drawing.SolidBrush $palette[$c]), $offset + $x * $k, $offset + $y * $k, $k, $k)
            }
        }
    }
    $g.Dispose()
    $bmp.Save((Join-Path $store "icon_$side.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}
Write-Host "Listing icons written to $store"
