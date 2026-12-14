# STL Export PLUS - development tool (not shipped in the .rbz).
# Draws the toolbar icons (16 and 24 px PNG) into stl_export_plus\icons.
#   powershell -File tools\make_icons.ps1
# Keep this file ASCII: Windows PowerShell 5.1 reads a .ps1 without BOM as ANSI.

Add-Type -AssemblyName System.Drawing
$icons = Join-Path (Split-Path -Parent $PSScriptRoot) 'stl_export_plus\icons'
New-Item -ItemType Directory -Force $icons | Out-Null

$blue = [System.Drawing.Color]::FromArgb(255, 31, 95, 174)
$orange = [System.Drawing.Color]::FromArgb(255, 245, 130, 32)
$gray = [System.Drawing.Color]::FromArgb(255, 80, 80, 80)

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    $p
}

# Export icon: blue tile, white "STL", orange "+" below.
function Draw-Export([int]$size) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear([System.Drawing.Color]::Transparent)
    $s = $size / 24.0
    $g.FillPath((New-Object System.Drawing.SolidBrush $blue), (New-RoundRect 0 0 ($size - 1) ($size - 1) (3 * $s)))

    if ($size -eq 16) {
        # 16 px: pixel letters (a font is blurred at this size).
        $glyphs = @(
            @('####', '##..', '####', '..##', '####'),
            @('####', '.##.', '.##.', '.##.', '.##.'),
            @('##..', '##..', '##..', '##..', '####')
        )
        for ($k = 0; $k -lt 3; $k++) {
            for ($row = 0; $row -lt 5; $row++) {
                for ($col = 0; $col -lt 4; $col++) {
                    if ($glyphs[$k][$row][$col] -eq '#') { $bmp.SetPixel(1 + 5 * $k + $col, 2 + $row, [System.Drawing.Color]::White) }
                }
            }
        }
        for ($i = 0; $i -lt 6; $i++) {
            foreach ($j in 0, 1) {
                $bmp.SetPixel(5 + $i, 10 + $j, $orange)
                $bmp.SetPixel(7 + $j, 8 + $i, $orange)
            }
        }
        $g.Dispose()
        $bmp.Save((Join-Path $icons "export_$size.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        return
    }

    $font = New-Object System.Drawing.Font('Arial', [float](9.2 * $s), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $fmt = New-Object System.Drawing.StringFormat
    $fmt.Alignment = 'Center'
    $fmt.LineAlignment = 'Center'
    $rect = New-Object System.Drawing.RectangleF(([float](-1 * $s)), ([float](0.5 * $s)), ([float]($size + 2 * $s)), ([float](11 * $s)))
    $g.DrawString('STL', $font, [System.Drawing.Brushes]::White, $rect, $fmt)

    $pen = New-Object System.Drawing.Pen($orange, [float](3 * $s))
    $cx = $size / 2.0
    $cy = 17.3 * $s
    $arm = 4.6 * $s
    $g.DrawLine($pen, [float]($cx - $arm), [float]$cy, [float]($cx + $arm), [float]$cy)
    $g.DrawLine($pen, [float]$cx, [float]($cy - $arm), [float]$cx, [float]($cy + $arm))
    $g.Dispose()
    $bmp.Save((Join-Path $icons "export_$size.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

# Settings icon: gray tile, white gear.
function Draw-Settings([int]$size) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.Clear([System.Drawing.Color]::Transparent)
    $s = $size / 24.0
    $g.FillPath((New-Object System.Drawing.SolidBrush $gray), (New-RoundRect 0 0 ($size - 1) ($size - 1) (3 * $s)))

    $cx = 11.5 * $s
    $cy = 11.5 * $s
    $pts = @()
    $teeth = 8
    for ($i = 0; $i -lt $teeth * 4; $i++) {
        $a = [Math]::PI * 2 * ($i - 0.5) / ($teeth * 4)
        $r = if (($i % 4) -lt 2) { 8.6 * $s } else { 6.4 * $s }
        $pts += New-Object System.Drawing.PointF([float]($cx + $r * [Math]::Cos($a)), [float]($cy + $r * [Math]::Sin($a)))
    }
    $g.FillPolygon([System.Drawing.Brushes]::White, [System.Drawing.PointF[]]$pts)
    $hole = 3.0 * $s
    $g.FillEllipse((New-Object System.Drawing.SolidBrush $gray), [float]($cx - $hole), [float]($cy - $hole), [float](2 * $hole), [float](2 * $hole))
    $g.Dispose()
    $bmp.Save((Join-Path $icons "settings_$size.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

foreach ($size in 16, 24) {
    Draw-Export $size
    Draw-Settings $size
}
Write-Host "Icons written to $icons"
