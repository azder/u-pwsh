#!/usr/bin/env pwsh


#Requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$RepoOwner = 'azder'
$RepoName  = 'u-pwsh'
$Branch    = 'trunk'

# 1. Ensure $PROFILE directory and target install path exist
$ProfileDir = Split-Path -Path $PROFILE -Parent
if (-not (Test-Path -Path $ProfileDir)) {
    New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
}
$InstallDir = Join-Path -Path $ProfileDir -ChildPath $RepoName

# 2. Download and extract the repository archive to a temp folder
$TempDir = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "$RepoName-$([guid]::NewGuid().ToString('N'))"
$ZipPath = Join-Path -Path $TempDir -ChildPath "$RepoName.zip"
$ZipUrl  = 'https://{0}/{1}/{2}/archive/refs/heads/{3}.zip' -f 'github.com', $RepoOwner, $RepoName, $Branch

try {
    New-Item -ItemType Directory -Path $TempDir -Force | Out-Null
    Write-Host "Downloading $RepoOwner/$RepoName ($Branch)..." -ForegroundColor Cyan
    Invoke-RestMethod -Uri $ZipUrl -OutFile $ZipPath

    Expand-Archive -Path $ZipPath -DestinationPath $TempDir -Force
    $ExtractedSrc = Join-Path -Path $TempDir -ChildPath "$RepoName-$Branch\src"

    if (-not (Test-Path -Path $ExtractedSrc)) {
        throw "Could not find 'src' directory in the downloaded archive."
    }

    # 3. Automatically back up existing installation if present
    if (Test-Path -Path $InstallDir) {
        $Timestamp = Get-Date -Format 'yyyyMMddHHmmss'
        $BackupDir = "$InstallDir.$Timestamp.backup"
        if (Test-Path -Path $BackupDir) {
            throw "Backup destination already exists: $BackupDir"
        }
        Move-Item -Path $InstallDir -Destination $BackupDir
        Write-Host "Existing '$RepoName' directory backed up to: $BackupDir" -ForegroundColor Yellow
    }

    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Copy-Item -Path (Join-Path -Path $ExtractedSrc -ChildPath '*') -Destination $InstallDir -Recurse -Force
}
finally {
    if (Test-Path -Path $TempDir) {
        Remove-Item -Path $TempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 4. Ensure $PROFILE exists
if (-not (Test-Path -Path $PROFILE)) {
    New-Item -ItemType File -Path $PROFILE -Force | Out-Null
}

# 5. Wire up the loader in $PROFILE (idempotent)
$EntryScript = Join-Path -Path $InstallDir -ChildPath 'index.ps1'
$Marker      = "# >>> $RepoName >>>"
$EndMarker   = "# <<< $RepoName <<<"
$LoaderBlock = @"

$Marker
if (Test-Path -Path "$EntryScript") { . "$EntryScript" }
$EndMarker
"@

$CurrentProfile = Get-Content -Path $PROFILE -Raw -ErrorAction SilentlyContinue
if ($null -eq $CurrentProfile) { $CurrentProfile = '' }

if ($CurrentProfile -notmatch [regex]::Escape($Marker)) {
    Add-Content -Path $PROFILE -Value $LoaderBlock
    Write-Host "Added $RepoName loader to $PROFILE" -ForegroundColor Green
} else {
    Write-Host "Updated $RepoName files in $InstallDir (loader already present in $PROFILE)" -ForegroundColor Green
}

Write-Host "Done! Restart PowerShell or run: . `$PROFILE" -ForegroundColor Cyan
