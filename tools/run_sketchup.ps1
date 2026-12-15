# STL Export PLUS - development tool (not shipped in the .rbz).
#
# Starts SketchUp with -RubyStartup <script>, waits for the report written by
# the script (a line starting with "DONE "), closes that SketchUp and prints
# the report.
#
#   powershell -File tools\run_sketchup.ps1 -Script tools\run_tests.rb -Report tools\results\tests.txt -Deploy
#
# -Model <file.skp>: a copy of that model is made in tools\results and its path
# is passed to the script in the environment variable STLXP_MODEL (the
# original file is never opened).
# -Deploy: stl_export_plus.rb and stl_export_plus\ are copied first into the Plugins
# folder of SketchUp.
#
# The welcome screen of SketchUp blocks -RubyStartup: it is switched off for
# the run and ALWAYS switched back on after (also at the next run when a run
# was stopped before its end). PrivatePreferences.json is backed up before
# the first write (5 latest copies kept); a file over 20 MB is not touched.
#
# Keep this file ASCII: Windows PowerShell 5.1 reads a .ps1 without BOM as ANSI.

param(
    [Parameter(Mandatory = $true)][string]$Script,
    [Parameter(Mandatory = $true)][string]$Report,
    [string]$Model = '',
    [string]$Version = '2021',
    [int]$Timeout = 300,
    [switch]$Deploy
)

$ErrorActionPreference = 'Stop'
$tools = $PSScriptRoot
$project = Split-Path -Parent $tools
$results = Join-Path $tools 'results'
New-Item -ItemType Directory -Force $results | Out-Null
$Script = (Resolve-Path $Script).Path
$Report = [IO.Path]::GetFullPath($Report)

function Backup-Preferences([string]$path) {
    $root = Join-Path $env:USERPROFILE 'claude-backups'
    $relative = 'LOCALAPPDATA' + $path.Substring($env:LOCALAPPDATA.Length)
    $copy = Join-Path (Join-Path $root (Get-Date -Format 'yyyy-MM-dd_HHmmss')) $relative
    try {
        New-Item -ItemType Directory -Force (Split-Path -Parent $copy) | Out-Null
        Copy-Item $path $copy -Force
        if ((Get-Item $copy).Length -ne (Get-Item $path).Length) { return $false }
    } catch {
        return $false
    }
    Write-Host "  Preferences backed up: $copy"
    try {
        Get-ChildItem $root -Directory | Sort-Object Name -Descending |
            ForEach-Object { Join-Path $_.FullName $relative } | Where-Object { Test-Path $_ } |
            Select-Object -Skip 5 | ForEach-Object { Remove-Item $_ -Force }
    } catch {
        Write-Host "  Older backups not removed: $($_.Exception.Message)"
    }
    $true
}

if (Get-Process SketchUp -ErrorAction SilentlyContinue) {
    Write-Host 'SketchUp is running: close it first (an open session is never touched).'
    exit 2
}

$location = Get-Item "HKLM:\SOFTWARE\SketchUp\SketchUp $Version\InstallLocation" -ErrorAction SilentlyContinue
$exe = if ($location) { Join-Path $location.GetValue('') 'SketchUp.exe' } else { $null }
if (-not $exe -or -not (Test-Path $exe)) { Write-Host "SketchUp $Version not found"; exit 2 }

if ($Deploy) {
    $plugins = Join-Path $env:APPDATA "SketchUp\SketchUp $Version\SketchUp\Plugins"
    Copy-Item (Join-Path $project 'stl_export_plus.rb') $plugins -Force
    robocopy (Join-Path $project 'stl_export_plus') (Join-Path $plugins 'stl_export_plus') /MIR /NJH /NJS /NFL /NDL /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { Write-Host "Deployment to SketchUp $Version failed"; exit 2 }
    Write-Host "  Deployed to $plugins"
}

if ($Model) {
    $copy = Join-Path $results ('model-' + [IO.Path]::GetFileName($Model))
    # The copy may have been opened and changed by hand: it is kept aside
    # (never overwritten) when it differs from the model.
    if ((Test-Path $copy) -and ((Get-FileHash $copy).Hash -ne (Get-FileHash $Model).Hash)) {
        $kept = $copy -replace '\.skp$', ('.kept-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.skp')
        Move-Item $copy $kept
        Write-Host "  $copy had been changed: kept as $kept"
    }
    Copy-Item $Model $copy -Force
    $env:STLXP_MODEL = $copy
} else {
    $env:STLXP_MODEL = ''
}
$env:STLXP_REPORT = $Report

# Welcome screen off for the run (UTF-8 without BOM, read and written as such).
$prefs = Join-Path $env:LOCALAPPDATA "SketchUp\SketchUp $Version\SketchUp\PrivatePreferences.json"
$utf8 = New-Object System.Text.UTF8Encoding $false
$welcomeOn = '("WelcomeDialog":\s*\{\s*"ShowOnStartup":\s*)true'
$welcomeOff = '("WelcomeDialog":\s*\{\s*"ShowOnStartup":\s*)false'
$welcomeNote = Join-Path $results "welcome-off-$Version.txt"
$welcomeSwitched = $false
if ((Test-Path $prefs) -and (Get-Item $prefs).Length -gt 20MB) {
    Write-Host "  $prefs is over 20 MB: not touched (click the start button of the welcome screen)."
} elseif (Test-Path $prefs) {
    $text = [IO.File]::ReadAllText($prefs, $utf8)
    if ($text -match $welcomeOn) {
        if (Backup-Preferences $prefs) {
            [IO.File]::WriteAllText($prefs, ($text -replace $welcomeOn, '${1}false'), $utf8)
            Set-Content -Path $welcomeNote -Value "Welcome screen of SketchUp $Version switched off by run_sketchup.ps1 on $(Get-Date -Format s)"
            $welcomeSwitched = $true
        } else {
            Write-Host "  $prefs could not be backed up: not touched (click the start button of the welcome screen)."
        }
    } elseif ((Test-Path $welcomeNote) -and $text -match $welcomeOff) {
        Write-Host '  The welcome screen was left off by a stopped run: switched back on after this run.'
        $welcomeSwitched = $true
    }
}

# Audible signal before SketchUp 2017 opens: the user has to click a button
# in it (other versions start without any action, so no sound).
if ($Version -eq '2017') {
    try {
        [System.Media.SystemSounds]::Exclamation.Play()
        Start-Sleep -Milliseconds 500
        [Console]::Beep(880, 250)
        [Console]::Beep(1175, 350)
    } catch { }
}

$start = Get-Date
Write-Host "SketchUp $Version - running $Script ..."
$process = Start-Process $exe -ArgumentList '-RubyStartup', ('"{0}"' -f $Script) -PassThru
$done = $false
try {
    while (((Get-Date) - $start).TotalSeconds -lt $Timeout) {
        Start-Sleep -Seconds 2
        if ((Test-Path $Report) -and (Get-Item $Report).LastWriteTime -gt $start) {
            if ((Get-Content $Report -Encoding UTF8 -Raw) -match '(?m)^DONE ') { $done = $true; break }
        }
        if ($process.HasExited) { break }
    }
} finally {
    # Only the SketchUp started here is closed.
    Start-Sleep -Seconds 1
    if (-not $process.HasExited) { Stop-Process -Id $process.Id -Force }
    Start-Sleep -Seconds 2
    if ($welcomeSwitched -and (Test-Path $prefs)) {
        try {
            $text = [IO.File]::ReadAllText($prefs, $utf8)
            [IO.File]::WriteAllText($prefs, ($text -replace $welcomeOff, '${1}true'), $utf8)
            Remove-Item $welcomeNote -ErrorAction SilentlyContinue
            Write-Host '  Welcome screen switched back on.'
        } catch {
            Write-Host "  Could not switch the welcome screen back on: $($_.Exception.Message)"
        }
    }
}

if ($done) {
    Get-Content $Report -Encoding UTF8 | ForEach-Object { Write-Host $_ }
    exit 0
}
Write-Host "No report after $Timeout s (or SketchUp closed)"
exit 1
