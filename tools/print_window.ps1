# STL Export PLUS - development tool (not shipped in the .rbz).
# Saves a PNG of ONE window, drawn by the window itself (PrintWindow with
# PW_RENDERFULLCONTENT): the other windows of the desktop never appear in
# the picture, even when they cover it. Used for the SketchUcation
# screenshots (tools\make_screenshots.rb).
#   powershell -File tools\print_window.ps1 -Process SketchUp -Title "STL Export PLUS - Export" -Out x.png [-Contains]
#   powershell -File tools\print_window.ps1 -Process bambu-studio -Largest -Out x.png
# -Process: only the windows of that program (never a browser tab or a
# folder with the same words in its title). -Contains: the title only has to
# contain the text. -Largest: the biggest visible window of the program.
# -PressEnter: after the picture, Enter is posted to that window only (to
# confirm a dialog of a program started by the test).
# The picture is cropped to the window: a program that is not DPI aware is
# drawn at its own (smaller) size, and its invisible borders come out black.
# Keep this file ASCII: Windows PowerShell 5.1 reads a .ps1 without BOM as ANSI.

param(
    [Parameter(Mandatory = $true)][string]$Process,
    [string]$Title = '',
    [Parameter(Mandatory = $true)][string]$Out,
    [switch]$Contains,
    [switch]$Largest,
    [switch]$PressEnter
)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing @'
using System;
using System.Text;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class PW {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr p);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  public static string Titles = "";
  // text == null: the largest visible titled window of the processes.
  public static IntPtr Find(string text, bool contains, uint[] pids) {
    IntPtr found = IntPtr.Zero; long best = 0;
    EnumWindows((h, p) => {
      if (!IsWindowVisible(h)) return true;
      uint pid; GetWindowThreadProcessId(h, out pid);
      if (Array.IndexOf(pids, pid) < 0) return true;
      var sb = new StringBuilder(512); GetWindowText(h, sb, 512);
      string t = sb.ToString();
      if (t.Length == 0) return true;
      RECT r; GetWindowRect(h, out r);
      long area = (long)(r.Right - r.Left) * (r.Bottom - r.Top);
      Titles += "  [" + t + "] " + (r.Right - r.Left) + "x" + (r.Bottom - r.Top) + "\n";
      if (text == null) { if (area > best) { best = area; found = h; } return true; }
      if (contains ? t.Contains(text) : t == text) { found = h; return false; }
      return true;
    }, IntPtr.Zero);
    return found;
  }
  // Crop to the drawn (opaque) part, then remove the black edges.
  public static Bitmap Trim(Bitmap b) {
    int w = b.Width, h = b.Height;
    var d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    int[] px = new int[w * h];
    Marshal.Copy(d.Scan0, px, 0, w * h);
    b.UnlockBits(d);
    int l = w, t = h, r = -1, bo = -1;
    for (int y = 0; y < h; y++)
      for (int x = 0; x < w; x++)
        if (((px[y * w + x] >> 24) & 255) != 0) {
          if (x < l) l = x; if (x > r) r = x; if (y < t) t = y; if (y > bo) bo = y;
        }
    if (r < 0) return b;
    int L = l, R = r, T = t, B = bo;
    Func<int, bool> darkCol = x => { int n = 0; for (int y = T; y <= B; y++) if (Dark(px[y * w + x])) n++; return n > (B - T + 1) * 8 / 10; };
    while (R > L && darkCol(L)) L++;
    while (R > L && darkCol(R)) R--;
    Func<int, bool> darkRow = y => { int n = 0; for (int x = L; x <= R; x++) if (Dark(px[y * w + x])) n++; return n > (R - L + 1) * 8 / 10; };
    while (B > T && darkRow(T)) T++;
    while (B > T && darkRow(B)) B--;
    return b.Clone(new Rectangle(L, T, R - L + 1, B - T + 1), PixelFormat.Format32bppArgb);
  }
  static bool Dark(int c) { return ((c >> 16) & 255) < 16 && ((c >> 8) & 255) < 16 && (c & 255) < 16; }
}
'@
[PW]::SetProcessDPIAware() | Out-Null
$pids = [uint32[]]@(Get-Process $Process -ErrorAction SilentlyContinue | ForEach-Object { [uint32]$_.Id })
if ($pids.Count -eq 0) { Write-Host "Program not running: $Process"; exit 1 }
$wanted = if ($Largest) { [NullString]::Value } else { $Title }
$h = [PW]::Find($wanted, [bool]$Contains, $pids)
if ($h -eq [IntPtr]::Zero) { Write-Host "Window not found in $Process : $Title"; Write-Host "Visible windows of $Process :"; Write-Host ([PW]::Titles); exit 1 }
$r = New-Object PW+RECT
[PW]::GetWindowRect($h, [ref]$r) | Out-Null
$w = $r.Right - $r.Left; $hh = $r.Bottom - $r.Top
$bmp = New-Object System.Drawing.Bitmap $w, $hh
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc()
$ok = [PW]::PrintWindow($h, $hdc, 2) # PW_RENDERFULLCONTENT
$g.ReleaseHdc($hdc)
$g.Dispose()
if (-not $ok) { Write-Host 'PrintWindow failed'; $bmp.Dispose(); exit 1 }
$cut = [PW]::Trim($bmp)
$cut.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Host "Saved $Out ($($cut.Width) x $($cut.Height), window $w x $hh)"
if ($PressEnter) {
    [PW]::PostMessage($h, 0x100, [IntPtr]0x0D, [IntPtr]0x001C0001) | Out-Null # WM_KEYDOWN Enter
    [PW]::PostMessage($h, 0x101, [IntPtr]0x0D, [IntPtr]0xC01C0001) | Out-Null # WM_KEYUP Enter
    Write-Host 'Enter posted'
}
$cut.Dispose(); if (-not [object]::ReferenceEquals($cut, $bmp)) { $bmp.Dispose() }
