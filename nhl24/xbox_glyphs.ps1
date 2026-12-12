# Xbox button glyphs for NHL 24 on the NHL24 PC port (PS4 CUSA37933, base game v01.00).
# Usage: xbox_glyphs.ps1 install|uninstall|status [game folder]
# NHL 24 stores its icons compressed, so the new icons are added to the end of four archive files
# and the game's index (contentlaunchsb.toc) is pointed at them. The index changes are 8 bytes each
# and are saved to backup_original.bin on the first install; uninstall puts those bytes back and
# cuts the archives back to their original length, so the game is restored exactly.
param([string]$Cmd = "status", [string]$GameDir = "")
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Stop-Mod([string]$msg) { Write-Host $msg -ForegroundColor Red; exit 1 }

function Find-Game {
    if ($GameDir) { return $GameDir }
    $dir = $here
    for ($i = 0; $i -lt 4 -and $dir; $i++) {
        $p = Join-Path $dir "game"
        if (Test-Path -LiteralPath (Join-Path $p "eboot.bin")) { return $p }
        $dir = Split-Path -Parent $dir
    }
    Write-Host "Could not find the NHL 24 game folder next to this mod."
    Write-Host "Put the xbox-glyphs folder inside the port's folder (next to launcher.exe, e.g. in mods\),"
    Write-Host "or paste the game folder (the one that contains eboot.bin) and press Enter:"
    return (Read-Host).Trim().Trim('"')
}

if ($Cmd -notin "install", "uninstall", "status") { Stop-Mod "Usage: xbox_glyphs.ps1 install|uninstall|status [game folder]" }
$root = Find-Game
if (-not $root -or -not (Test-Path -LiteralPath (Join-Path $root "Data"))) { Stop-Mod "Game folder not found or has no Data folder: $root" }

$man = Get-Content -LiteralPath (Join-Path $here "xbox_glyphs.json") -Raw | ConvertFrom-Json
$ents = $man.entries
$apps = $man.appends
$bakPath = Join-Path $here "backup_original.bin"
$binPath = Join-Path $here "xbox_glyphs.bin"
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
function Open-Read($p) {
    if (-not $handles.ContainsKey($p)) {
        if (-not (Test-Path -LiteralPath $p)) { Close-All; Stop-Mod "Game file missing: $p" }
        $handles[$p] = [System.IO.File]::Open($p, "Open", "Read", "ReadWrite")
    }
    return $handles[$p]
}

# current state: the index entries, then the archive tails
$cur = New-Object System.Collections.Generic.List[byte[]]
$orig = 0; $new = 0; $bad = @()
$appOrig = 0; $appNew = 0
try {
    foreach ($e in $ents) {
        $f = Open-Read (Get-FilePath $e)
        [void]$f.Seek([int64]$e.offset, "Begin")
        $b = Read-Exact $f ([int]$e.size)
        $cur.Add($b)
        $h = Get-Hash $b
        if ($h -eq $e.orig_sha1) { $orig++ } elseif ($h -eq $e.new_sha1) { $new++ } else { $bad += $e.name }
    }
    foreach ($a in $apps) {
        $f = Open-Read (Get-FilePath $a)
        if ($f.Length -eq [int64]$a.offset) { $appOrig++ }
        elseif ($f.Length -eq ([int64]$a.offset + [int64]$a.size)) {
            [void]$f.Seek([int64]$a.offset, "Begin")
            if ((Get-Hash (Read-Exact $f ([int]$a.size))) -eq $a.new_sha1) { $appNew++ } else { $bad += "archive " + $a.file }
        } else { $bad += "archive " + $a.file + " (unexpected length)" }
    }
} finally { Close-All }

if ($Cmd -eq "status") {
    Write-Host $root
    Write-Host "Index entries - PlayStation: $orig  Xbox: $new  (of $($ents.Count))"
    Write-Host "Archives      - original: $appOrig  with Xbox icons added: $appNew  (of $($apps.Count))"
    if ($bad.Count) { Write-Host "Unrecognised: $($bad.Count)" -ForegroundColor Yellow }
    elseif ($new -eq $ents.Count -and $appNew -eq $apps.Count) { Write-Host "The mod is installed." -ForegroundColor Green }
    elseif ($orig -eq $ents.Count -and $appOrig -eq $apps.Count) { Write-Host "The mod is not installed." }
    else { Write-Host "The mod is partly installed. Run Install or Uninstall to finish." -ForegroundColor Yellow }
    exit 0
}
if ($bad.Count) {
    Stop-Mod ("Stopped, nothing changed: these parts match neither the original game (CUSA37933 v01.00) nor this mod:`n  " + (($bad | Select-Object -First 20) -join "`n  "))
}

$data = New-Object System.Collections.Generic.List[byte[]]
$appData = New-Object System.Collections.Generic.List[byte[]]
if ($Cmd -eq "install") {
    if (-not (Test-Path -LiteralPath $bakPath)) {
        if ($new) { Stop-Mod "Stopped: the mod is already (partly) installed but backup_original.bin is missing." }
        $out = [System.IO.File]::Create($bakPath)
        try { foreach ($b in $cur) { $out.Write($b, 0, $b.Length) } } finally { $out.Close() }
    }
    $src = [System.IO.File]::OpenRead($binPath)
    try {
        foreach ($e in $ents) {
            [void]$src.Seek([int64]$e.pos, "Begin")
            $b = Read-Exact $src ([int]$e.size)
            if ((Get-Hash $b) -ne $e.new_sha1) { Stop-Mod "Stopped, nothing changed: xbox_glyphs.bin is damaged. Download the mod again." }
            $data.Add($b)
        }
        foreach ($a in $apps) {
            [void]$src.Seek([int64]$a.pos, "Begin")
            $b = Read-Exact $src ([int]$a.size)
            if ((Get-Hash $b) -ne $a.new_sha1) { Stop-Mod "Stopped, nothing changed: xbox_glyphs.bin is damaged. Download the mod again." }
            $appData.Add($b)
        }
    } finally { $src.Close() }
} else {
    if (-not (Test-Path -LiteralPath $bakPath)) {
        if ($new -eq 0 -and $appNew -eq 0) { Write-Host "The mod is not installed; nothing to do."; exit 0 }
        Stop-Mod "backup_original.bin is missing; nothing to restore from."
    }
    $src = [System.IO.File]::OpenRead($bakPath)
    try {
        foreach ($e in $ents) {  # the backup holds the original index entries back to back, in manifest order
            $b = Read-Exact $src ([int]$e.size)
            if ((Get-Hash $b) -ne $e.orig_sha1) { Stop-Mod "Stopped, nothing changed: backup_original.bin does not belong to this version of the mod." }
            $data.Add($b)
        }
    } finally { $src.Close() }
}

# open everything for writing before writing anything
try {
    foreach ($e in @($ents) + @($apps)) {
        $p = Get-FilePath $e
        if (-not $handles.ContainsKey($p)) { $handles[$p] = [System.IO.File]::Open($p, "Open", "ReadWrite", "Read") }
    }
} catch {
    Close-All
    Stop-Mod "Cannot write to the game files. Close the game and its launcher, then try again (run as administrator if the game is inside Program Files)."
}
try {
    if ($Cmd -eq "install") {
        # archives first, so the index never points at data that is not there yet
        for ($i = 0; $i -lt $apps.Count; $i++) {
            $f = $handles[(Get-FilePath $apps[$i])]
            if ($f.Length -eq [int64]$apps[$i].offset) {
                [void]$f.Seek([int64]$apps[$i].offset, "Begin")
                $f.Write($appData[$i], 0, $appData[$i].Length)
                $f.Flush()
            }
        }
    }
    for ($i = 0; $i -lt $ents.Count; $i++) {
        $f = $handles[(Get-FilePath $ents[$i])]
        [void]$f.Seek([int64]$ents[$i].offset, "Begin")
        $f.Write($data[$i], 0, $data[$i].Length)
    }
    if ($Cmd -eq "uninstall") {
        foreach ($a in $apps) {
            $f = $handles[(Get-FilePath $a)]
            $f.Flush()
            if ($f.Length -gt [int64]$a.offset) { $f.SetLength([int64]$a.offset) }
        }
    }
} finally { Close-All }

if ($Cmd -eq "install") { Write-Host "Installed: Xbox glyphs added ($($ents.Count) index entries, $($apps.Count) archives)." -ForegroundColor Green }
else {
    Remove-Item -LiteralPath $bakPath
    Write-Host "Uninstalled: PlayStation glyphs restored ($($ents.Count) index entries, $($apps.Count) archives)." -ForegroundColor Green
}
