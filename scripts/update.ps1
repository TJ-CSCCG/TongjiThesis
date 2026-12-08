# Updates the files the template owns, listed in scripts/template-files.txt, in
# a thesis in progress to a TongjiThesis release: `.\make.bat update [vX.Y.Z]
# [force]`. The Windows counterpart of scripts/update.sh, whose header gives the
# steps and the hash both scripts take; a change to one is made in the other.
# TONGJI_UPDATE_ZIP and TONGJI_UPDATE_API work as they do there.
#
# Windows PowerShell 5.1 reads a script without a byte order mark in the
# system code page, so this file holds ASCII only.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = 'TJ-CSCCG/TongjiThesis'
$Asset = 'TongjiThesis-update.zip'
$Manifest = 'scripts/template-files.sha256'
$Marker = 'x-release-please-version'
$VersionPattern = [regex]'v[0-9]+\.[0-9]+\.[0-9]+'
# Latin-1 maps each byte to one character and back, so a file's bytes survive.
$Latin1 = [Text.Encoding]::GetEncoding(28591)
$Root = Split-Path -Parent $PSScriptRoot

function Say([string]$Text) { [Console]::Out.WriteLine($Text) }

function Get-TemplateHash([string]$Path) {
  $lines = $Latin1.GetString([IO.File]::ReadAllBytes($Path)).Replace("`r", '').Split("`n")
  for ($i = 0; $i -lt $lines.Length; $i++) {
    if ($lines[$i].Contains($Marker)) { $lines[$i] = $VersionPattern.Replace($lines[$i], 'v0.0.0', 1) }
  }
  $sha = [Security.Cryptography.SHA256]::Create()
  try { $bytes = $sha.ComputeHash($Latin1.GetBytes([string]::Join("`n", $lines))) } finally { $sha.Dispose() }
  return -join ($bytes | ForEach-Object { $_.ToString('x2') })
}

function Get-ClassVersion([string]$Path) {
  foreach ($line in [IO.File]::ReadAllLines($Path)) {
    if ($line -match '\\ProvidesClass\{tongjithesis\}\[(v[^\] ]+)') { return $Matches[1] }
  }
  return ''
}

# The entries of a manifest, path to hash, in its order; none when it is missing.
function Read-Manifest([string]$Path) {
  $entries = [ordered]@{}
  if (Test-Path -LiteralPath $Path -PathType Leaf) {
    foreach ($line in [IO.File]::ReadAllLines($Path)) {
      if (-not $line) { continue }
      if ($line -notmatch '^([0-9a-f]{64}|unhashed)  (\S+)$') { throw "$Path has a line that is not a hash and a path: $line" }
      $entries[$Matches[2]] = $Matches[1]
    }
  }
  return $entries
}

function Get-ProjectPath([string]$Path) { return Join-Path $Root $Path }

function Test-Inside([string]$Path) { return -not ($Path -match '^/|\\|\.\.|:') }

function Test-SameFile([string]$A, [string]$B) {
  return (Get-FileHash -LiteralPath $A).Hash -eq (Get-FileHash -LiteralPath $B).Hash
}

function Show-List([string]$Word, $Items) {
  $prefix = if ($Word) { '  ' + $Word.PadRight(10) } else { '  ' }
  foreach ($item in $Items) { Say "$prefix$item" }
}

# Downloads the release's update zip into $Zip and checks it.
function Get-Update([string]$Version, [string]$Zip) {
  if ($env:TONGJI_UPDATE_ZIP) {
    if (-not (Test-Path -LiteralPath $env:TONGJI_UPDATE_ZIP -PathType Leaf)) { throw "TONGJI_UPDATE_ZIP=$($env:TONGJI_UPDATE_ZIP) is not a file" }
    Say "Installing $($env:TONGJI_UPDATE_ZIP), a local file, without a digest check."
    Copy-Item -LiteralPath $env:TONGJI_UPDATE_ZIP -Destination $Zip
    return
  }
  $api = if ($env:TONGJI_UPDATE_API) { $env:TONGJI_UPDATE_API } else { "https://api.github.com/repos/$Repo/releases" }
  $url = if ($Version) { "$api/tags/$Version" } else { "$api/latest" }
  try {
    $release = (Invoke-WebRequest -UseBasicParsing -TimeoutSec 60 -Uri $url -Headers @{ Accept = 'application/vnd.github+json' }).Content | ConvertFrom-Json
  } catch {
    $hint = if ($Version) { ", is there a release ${Version}?" } else { '' }
    throw "could not read $url ($($_.Exception.Message)$hint), so the download cannot be checked. Nothing was changed."
  }
  $tag = $release.tag_name
  $entry = @($release.assets | Where-Object { $_.name -eq $Asset })
  if ($entry.Count -eq 0) {
    throw "release $tag has no ${Asset}: older releases have none, and a release published minutes ago may still be attaching it. Nothing was changed."
  }
  if ("$($entry[0].digest)" -notmatch '^sha256:([0-9a-f]{64})$') {
    throw "GitHub gives no SHA-256 digest for $Asset of $tag, so the download cannot be checked. Nothing was changed."
  }
  $digest = $Matches[1]
  Say "Downloading $Asset of $tag ..."
  try {
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 300 -Uri $entry[0].browser_download_url -OutFile $Zip
  } catch {
    throw "could not download $($entry[0].browser_download_url) ($($_.Exception.Message)). Nothing was changed."
  }
  if ((Get-FileHash -Algorithm SHA256 -LiteralPath $Zip).Hash.ToLowerInvariant() -ne $digest) {
    throw "the SHA-256 of the download is not the digest GitHub gives for $Asset ($digest). Nothing was changed."
  }
}

function Invoke-Update([string]$Version, [bool]$Force, [string]$Tmp) {
  $cls = Get-ProjectPath 'style/tongjithesis.cls'
  if (-not (Test-Path -LiteralPath $cls -PathType Leaf)) { throw 'style/tongjithesis.cls not found: this is not a TongjiThesis project' }
  $old = Get-ClassVersion $cls
  if (-not $old) { throw 'style/tongjithesis.cls has no version on its \ProvidesClass line' }

  $zip = Join-Path $Tmp $Asset
  Get-Update $Version $zip
  $newDir = Join-Path $Tmp 'new'
  try { Expand-Archive -LiteralPath $zip -DestinationPath $newDir } catch { throw "could not unpack $Asset. Nothing was changed." }
  $newManifestPath = Join-Path $newDir $Manifest
  if (-not ((Test-Path -LiteralPath $newManifestPath -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $newDir 'style/tongjithesis.cls') -PathType Leaf))) {
    throw "$Asset holds no TongjiThesis update. Nothing was changed."
  }
  $new = Get-ClassVersion (Join-Path $newDir 'style/tongjithesis.cls')
  $newEntries = Read-Manifest $newManifestPath
  if (-not $new -or -not $newEntries.Contains('style/tongjithesis.cls')) { throw "$Asset holds no class with a version in its $Manifest. Nothing was changed." }
  # The next update compares the project with this manifest, so it must describe the zip.
  foreach ($path in $newEntries.Keys) {
    if (-not (Test-Inside $path)) { throw "$Asset names a path outside the project: $path. Nothing was changed." }
    $file = Join-Path $newDir $path
    if (-not (Test-Path -LiteralPath $file -PathType Leaf) -or ($newEntries[$path] -ne 'unhashed' -and (Get-TemplateHash $file) -ne $newEntries[$path])) {
      throw "$path in $Asset does not match its $Manifest. Nothing was changed."
    }
  }
  $manifestPath = Get-ProjectPath $Manifest
  $oldEntries = Read-Manifest $manifestPath

  $replace = New-Object System.Collections.Generic.List[string]
  $add = New-Object System.Collections.Generic.List[string]
  $remove = New-Object System.Collections.Generic.List[string]
  $keep = New-Object System.Collections.Generic.List[string]
  $conflict = New-Object System.Collections.Generic.List[string]
  # What to do with each file of the new version.
  foreach ($path in $newEntries.Keys) {
    $file = Get-ProjectPath $path
    # A file listed without a hash (the workflows and version.txt, see scripts/template-files.txt) has no edit check.
    if ($newEntries[$path] -eq 'unhashed') {
      if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { $add.Add($path) }
      elseif (-not (Test-SameFile $file (Join-Path $newDir $path))) { $replace.Add($path) }
      continue
    }
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
      $before = $oldEntries[$path]
      if ($Force -or -not $before -or $before -ne $newEntries[$path]) { $add.Add($path) }
      else { $keep.Add("$path (you deleted it; $new does not change it)") }
      continue
    }
    if (Test-SameFile $file (Join-Path $newDir $path)) { continue }
    $hash = Get-TemplateHash $file
    $before = $oldEntries[$path]
    if ($Force -or $hash -eq $newEntries[$path] -or $hash -eq $before) { $replace.Add($path) }
    elseif ($before -eq $newEntries[$path]) { $keep.Add("$path (you changed it; $new does not)") }
    else { $conflict.Add($path) }
  }
  # Template files of the old version that the new one no longer has.
  foreach ($path in $oldEntries.Keys) {
    $file = Get-ProjectPath $path
    if (-not (Test-Inside $path) -or $newEntries.Contains($path) -or -not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
    if ($Force -or $oldEntries[$path] -eq 'unhashed' -or (Get-TemplateHash $file) -eq $oldEntries[$path]) { $remove.Add($path) }
    else { $keep.Add("$path (you changed it; $new no longer has it)") }
  }

  if ($conflict.Count -gt 0) {
    $why = if (Test-Path -LiteralPath $manifestPath -PathType Leaf) { "you changed these template files, and $new changes them too:" } else { "$Manifest is missing, so these files may hold your changes:" }
    throw ((@($why) + @($conflict | ForEach-Object { "  $_" }) + @(
      'Nothing was changed. Move your changes into your own files (the preamble of main.tex,',
      "for example), or replace these files with '.\make.bat update force', which keeps a copy",
      'of each in .template-backup\.')) -join [Environment]::NewLine)
  }

  if ($replace.Count + $add.Count + $remove.Count -eq 0) {
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf) -or -not (Test-SameFile $newManifestPath $manifestPath)) {
      Copy-Item -LiteralPath $newManifestPath -Destination $manifestPath -Force
    }
    Say "TongjiThesis ${new}: the template files are up to date."
    if ($keep.Count -gt 0) { Say 'Kept your changes:'; Show-List '' $keep }
    return
  }

  $backup = ".template-backup/$old"
  $n = 2
  while (Test-Path -LiteralPath (Get-ProjectPath $backup)) { $backup = ".template-backup/$old-$n"; $n++ }
  New-Item -ItemType Directory -Force -Path (Get-ProjectPath $backup) | Out-Null
  $ignore = Get-ProjectPath '.template-backup/.gitignore'
  if (-not (Test-Path -LiteralPath $ignore)) { [IO.File]::WriteAllText($ignore, "*`n") }
  foreach ($path in @($replace) + @($remove)) {
    $copy = Get-ProjectPath "$backup/$path"
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $copy) | Out-Null
    Copy-Item -LiteralPath (Get-ProjectPath $path) -Destination $copy
  }
  foreach ($path in @($replace) + @($add)) {
    $file = Get-ProjectPath $path
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $file) | Out-Null
    Copy-Item -LiteralPath (Join-Path $newDir $path) -Destination $file -Force
  }
  foreach ($path in $remove) { Remove-Item -LiteralPath (Get-ProjectPath $path) -Force }
  Copy-Item -LiteralPath $newManifestPath -Destination $manifestPath -Force

  Say "TongjiThesis $old $([char]0x2192) $new"
  Show-List 'replaced' $replace
  Show-List 'added' $add
  Show-List 'removed' $remove
  if ($keep.Count -gt 0) { Say 'Kept your changes:'; Show-List '' $keep }
  Say "The files replaced or removed are in $backup/."
  Say "What changed: https://github.com/$Repo/compare/$old...$new"
  Say "Read the notes of the versions after $old in https://github.com/$Repo/blob/$new/CHANGELOG.md,"
  Say "then run '.\make.bat cleanall' and compile again."
}

$code = 1
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('tongjithesis-update-' + [guid]::NewGuid().ToString('N'))
try {
  $force = $false
  $version = ''
  foreach ($arg in $args) {
    if ($arg -eq 'force') { $force = $true }
    elseif ($arg -cmatch '^v?[0-9]+\.[0-9]+\.[0-9]+$') { $version = 'v' + $arg.TrimStart('v') }
    else { throw "usage: .\make.bat update [vX.Y.Z] [force] (got '$arg')" }
  }
  New-Item -ItemType Directory -Path $tmp | Out-Null
  Invoke-Update $version $force $tmp
  $code = 0
} catch {
  [Console]::Error.WriteLine("Error: $($_.Exception.Message)")
  $code = 1
} finally {
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
exit $code
