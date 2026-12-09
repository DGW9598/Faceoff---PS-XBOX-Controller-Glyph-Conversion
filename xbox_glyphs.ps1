# Xbox button glyphs for NHL 27 on Faceoff (PPSA34063, game version 01.003.001).
# Usage: xbox_glyphs.ps1 install|uninstall|status [game folder]
# Overwrites blocks in place (no file changes size). Originals are saved to backup_original.bin
# on the first install so uninstall restores the game exactly. Needs nothing but Windows.
param([string]$Cmd = "status", [string]$GameDir = "")
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Stop-Mod([string]$msg) { Write-Host $msg -ForegroundColor Red; exit 1 }

function Find-Game {
    if ($GameDir) { return $GameDir }
    $dir = $here
    for ($i = 0; $i -lt 4 -and $dir; $i++) {
        $p = Join-Path $dir "game_path.txt"
        if (Test-Path -LiteralPath $p) { return (Get-Content -LiteralPath $p -Raw).Trim().Trim([char]0xFEFF) }
        $dir = Split-Path -Parent $dir
    }
    Write-Host "Could not find Faceoff's game_path.txt next to this mod."
    Write-Host "Put the xbox-glyphs folder inside Faceoff\mods, or paste the game folder"
    Write-Host "(the one that contains eboot.bin, e.g. ...\NHL27\PPSA34063-app0) and press Enter:"
    return (Read-Host).Trim().Trim('"')
}

if ($Cmd -notin "install", "uninstall", "status") { Stop-Mod "Usage: xbox_glyphs.ps1 install|uninstall|status [game folder]" }
$root = Find-Game
if (-not $root -or -not (Test-Path -LiteralPath (Join-Path $root "Data"))) { Stop-Mod "Game folder not found or has no Data folder: $root" }

$man = Get-Content -LiteralPath (Join-Path $here "xbox_glyphs.json") -Raw | ConvertFrom-Json
$ents = $man.entries
$bakPath = Join-Path $here "backup_original.bin"
$sha = [System.Security.Cryptography.SHA1]::Create()
function Get-Hash([byte[]]$b) { return ([BitConverter]::ToString($sha.ComputeHash($b)) -replace "-", "").ToLower() }
function Get-FilePath($e) { return (Join-Path $root ($e.file -replace "/", "\")) }
function Read-Exact($stream, [int]$n) {
    $buf = New-Object byte[] $n
    $got = 0
    while ($got -lt $n) {
        $r = $stream.Read($buf, $got, $n - $got)
        if ($r -le 0) { break }
        $got += $r
    }
    if ($got -ne $n) { return ,(New-Object byte[] 0) }
    return ,$buf
}

$handles = @{}
function Close-All { foreach ($h in $handles.Values) { $h.Close() }; $handles.Clear() }

# read the current state of every block
$cur = New-Object System.Collections.Generic.List[byte[]]
$orig = 0; $new = 0; $bad = @()
try {
    foreach ($e in $ents) {
        $p = Get-FilePath $e
        if (-not $handles.ContainsKey($p)) {
            if (-not (Test-Path -LiteralPath $p)) { Close-All; Stop-Mod "Game file missing: $p" }
            $handles[$p] = [System.IO.File]::Open($p, "Open", "Read", "ReadWrite")
        }
        $f = $handles[$p]
        [void]$f.Seek([int64]$e.offset, "Begin")
        $b = Read-Exact $f ([int]$e.size)
        $cur.Add($b)
        $h = Get-Hash $b
        if ($h -eq $e.orig_sha1) { $orig++ } elseif ($h -eq $e.new_sha1) { $new++ } else { $bad += $e.name }
    }
} finally { Close-All }
$nFiles = ($ents | ForEach-Object { $_.file } | Sort-Object -Unique).Count

if ($Cmd -eq "status") {
    Write-Host $root
    Write-Host "PlayStation: $orig  Xbox: $new  unrecognised: $($bad.Count)  (of $($ents.Count) blocks in $nFiles files)"
    exit 0
}
if ($bad.Count) {
    Stop-Mod ("Stopped, nothing changed: these blocks match neither the original game (01.003.001) nor this mod:`n  " + ($bad -join "`n  "))
}

$data = New-Object System.Collections.Generic.List[byte[]]
if ($Cmd -eq "install") {
    if (-not (Test-Path -LiteralPath $bakPath)) {
        if ($new) { Stop-Mod "Stopped: the mod is already (partly) installed but backup_original.bin is missing." }
        $out = [System.IO.File]::Create($bakPath)
        try { foreach ($b in $cur) { $out.Write($b, 0, $b.Length) } } finally { $out.Close() }
    }
    $src = [System.IO.File]::OpenRead((Join-Path $here "xbox_glyphs.bin"))
    try {
        foreach ($e in $ents) {
            [void]$src.Seek([int64]$e.pos, "Begin")
            $b = Read-Exact $src ([int]$e.size)
            if ((Get-Hash $b) -ne $e.new_sha1) { Stop-Mod "Stopped, nothing changed: xbox_glyphs.bin is damaged. Download the mod again." }
            $data.Add($b)
        }
    } finally { $src.Close() }
} else {
    if (-not (Test-Path -LiteralPath $bakPath)) {
        if ($new -eq 0) { Write-Host "The mod is not installed; nothing to do."; exit 0 }
        Stop-Mod "backup_original.bin is missing; nothing to restore from."
    }
    $src = [System.IO.File]::OpenRead($bakPath)
    try {
        foreach ($e in $ents) {  # the backup holds the original blocks back to back, in manifest order
            $b = Read-Exact $src ([int]$e.size)
            if ((Get-Hash $b) -ne $e.orig_sha1) { Stop-Mod "Stopped, nothing changed: backup_original.bin does not belong to this version of the mod." }
            $data.Add($b)
        }
    } finally { $src.Close() }
}

# open everything for writing before writing anything
try {
    foreach ($e in $ents) {
        $p = Get-FilePath $e
        if (-not $handles.ContainsKey($p)) { $handles[$p] = [System.IO.File]::Open($p, "Open", "ReadWrite", "Read") }
    }
} catch {
    Close-All
    Stop-Mod "Cannot write to the game files. Close the game and Faceoff, then try again (run as administrator if the game is inside Program Files)."
}
try {
    for ($i = 0; $i -lt $ents.Count; $i++) {
        $f = $handles[(Get-FilePath $ents[$i])]
        [void]$f.Seek([int64]$ents[$i].offset, "Begin")
        $f.Write($data[$i], 0, $data[$i].Length)
    }
} finally { Close-All }

if ($Cmd -eq "install") { Write-Host "Installed: Xbox glyphs written ($($ents.Count) blocks in $nFiles files)." -ForegroundColor Green }
else {
    Remove-Item -LiteralPath $bakPath
    Write-Host "Uninstalled: PlayStation glyphs restored ($($ents.Count) blocks in $nFiles files)." -ForegroundColor Green
}
