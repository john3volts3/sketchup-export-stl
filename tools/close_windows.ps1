# STL Export PLUS - development tool: during -Seconds, closes (WM_CLOSE =
# Cancel) every visible top-level window whose title is exactly one of
# -Titles (comma separated), and writes how many it closed to -Out. Used by timer_loop_test.rb
# to answer the Windows save dialog without a person.
# Keep this file ASCII.
param(
    [Parameter(Mandatory = $true)][string]$Titles,
    [Parameter(Mandatory = $true)][string]$Out,
    [int]$Seconds = 15
)
Add-Type @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class Closer {
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  public static List<IntPtr> Find(string[] titles) {
    var found = new List<IntPtr>();
    EnumWindows((h, p) => {
      if (!IsWindowVisible(h)) return true;
      var sb = new System.Text.StringBuilder(256);
      GetWindowText(h, sb, 256);
      if (Array.IndexOf(titles, sb.ToString()) >= 0) found.Add(h);
      return true;
    }, IntPtr.Zero);
    return found;
  }
}
'@
$list = [string[]]($Titles -split ',')
$closed = 0
$seen = @{}
$end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end) {
    foreach ($h in [Closer]::Find($list)) {
        if (-not $seen.ContainsKey($h)) {
            $seen[$h] = $true
            Start-Sleep -Milliseconds 700
            [void][Closer]::PostMessage($h, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero)
            $closed++
            Set-Content -Path $Out -Value $closed
        }
    }
    Start-Sleep -Milliseconds 200
}
Set-Content -Path $Out -Value $closed
