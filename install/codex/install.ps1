# Open Skills installer for Codex, for Windows PowerShell (Windows PowerShell 5.1 or PowerShell 7).
# No admin rights, no network.
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1 [-Yes] [-Dest FOLDER] [skill-name ...]
#   -Yes (or NONINTERACTIVE=1)  install every skill here into ~/.agents/skills, no questions
#   -Dest FOLDER                install into FOLDER instead
# A skill that is already installed is moved to <skills folder>-backups first, never deleted.
param(
  [switch]$Yes,
  [string]$Dest,
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$Skills
)
$ErrorActionPreference = 'Stop'
if ($env:NONINTERACTIVE -eq '1') { $Yes = $true }
# Keep the window open so the message can be read after a right-click > Run with PowerShell.
function Pause-IfAsked { if (-not $Yes) { Read-Host 'Press Enter to close' | Out-Null } }
trap { Write-Host "Install failed: $_"; Pause-IfAsked; exit 1 }

# The user's home folder: the profile folder on Windows, $HOME elsewhere (PowerShell on Linux or macOS).
$HomeDir = $HOME
if ($env:OS -eq 'Windows_NT' -and $env:USERPROFILE) { $HomeDir = $env:USERPROFILE }
elseif ($env:HOME) { $HomeDir = $env:HOME }
if (-not $HomeDir) { throw 'Could not find your home folder. Run again with -Dest FOLDER.' }

# Skill folders sit next to this file (single-skill zip), under skills (all-in-one zip),
# or under ../skills (a copy of the repo).
$src = $null
foreach ($r in @($PSScriptRoot, (Join-Path $PSScriptRoot 'skills'), (Join-Path (Join-Path $PSScriptRoot '..') 'skills'))) {
  if ((Test-Path -LiteralPath $r) -and (Get-ChildItem -LiteralPath $r -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') })) { $src = $r; break }
}
if (-not $src) { throw 'No skill folders (with a SKILL.md) found next to this installer.' }
$all = @(Get-ChildItem -LiteralPath $src -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
  ForEach-Object { $_.Name } | Sort-Object)

if (-not $Yes -and -not $Skills -and $all.Count -gt 1) {
  Write-Host 'Skills in this pack:'
  for ($i = 0; $i -lt $all.Count; $i++) { Write-Host ('  {0}) {1}' -f ($i + 1), $all[$i]) }
  $ans = Read-Host 'Install which? Numbers or names, separated by spaces [all]'
  $Skills = @($ans -split '\s+' | Where-Object { $_ -and $_ -ne 'all' } | ForEach-Object {
      if ($_ -match '^\d+$') {
        if ([int]$_ -lt 1 -or [int]$_ -gt $all.Count) { throw "There is no skill number $_." }
        $all[[int]$_ - 1]
      } else { $_ }
    })
}
if (-not $Skills) { $Skills = $all }
foreach ($s in $Skills) {
  if ($all -notcontains $s) { throw "No such skill in this pack: $s" }
}

$codexUser = Join-Path (Join-Path $HomeDir '.agents') 'skills'
$codexProject = Join-Path (Join-Path (Get-Location).Path '.agents') 'skills'
if ($Dest) { $dests = @($Dest) }
elseif ($Yes) { $dests = @($codexUser) }
else {
  Write-Host 'Install where?'
  Write-Host "  1) $codexUser  (Codex, user-level, default)"
  Write-Host "  2) $codexProject  (Codex, this project)"
  Write-Host '  3) both'
  Write-Host '  4) another folder'
  switch (Read-Host 'Choice [1]') {
    '2' { $dests = @($codexProject) }
    '3' { $dests = @($codexUser, $codexProject) }
    '4' {
      $p = Read-Host 'Folder path'
      if (-not $p) { throw 'No folder given. Nothing installed.' }
      if ($p -eq '~') { $p = $HomeDir }
      elseif ($p.StartsWith('~/') -or $p.StartsWith('~\')) { $p = Join-Path $HomeDir $p.Substring(2) }
      $dests = @($p)
    }
    default { $dests = @($codexUser) }
  }
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
foreach ($d in $dests) {
  $d = $d.TrimEnd([char]'\', [char]'/')
  if (-not $d) { throw 'No folder given. Nothing installed.' }
  New-Item -ItemType Directory -Force -Path $d | Out-Null
  Write-Host "Installing into $d"
  foreach ($s in $Skills) {
    $target = Join-Path $d $s
    $bak = $null
    if (Test-Path -LiteralPath $target) {
      # Backups live beside the skills folder, so Codex never loads them as duplicate skills.
      $bakDir = "$d-backups"
      New-Item -ItemType Directory -Force -Path $bakDir | Out-Null
      $bak = Join-Path $bakDir "$s.bak-$stamp"
      $n = 1
      while (Test-Path -LiteralPath $bak) { $n++; $bak = Join-Path $bakDir "$s.bak-$stamp-$n" }
      Move-Item -LiteralPath $target -Destination $bak
      Write-Host "  backed up existing $s -> $bak"
    }
    Copy-Item -LiteralPath (Join-Path $src $s) -Destination $target -Recurse
    # Carry over the user's personal config, if they had one.
    if ($bak) {
      $cfg = Join-Path $bak 'config.local.yml'
      if ((Test-Path -LiteralPath $cfg) -and -not (Test-Path -LiteralPath (Join-Path $target 'config.local.yml'))) {
        Copy-Item -LiteralPath $cfg -Destination $target
        Write-Host "  kept your $s/config.local.yml"
      }
    }
    Write-Host "  installed $s"
  }
}

Write-Host 'Done. Codex picks up new skills automatically. If one does not appear, restart Codex, then mention it with $ and the skill name.'
Pause-IfAsked
