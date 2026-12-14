#!/usr/bin/env pwsh

# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()



$PathCommand = $PSCommandPath
$PathLib   = Join-Path -Path $PSScriptRoot -ChildPath 'lib'
if (-not (Test-Path -Path $PathLib)) {
    New-Item -ItemType Directory -Path $PathLib -Force | Out-Null
}

# ==============================================================================
# 1. LOAD ALL MODULES IN lib
# ==============================================================================
Get-ChildItem -Path $PathLib -Filter '*.ps1' | Sort-Object Name | ForEach-Object {
    . $_.FullName
}

# ==============================================================================
# 2. CORE HELPERS
# ==============================================================================

function u-help {
    Write-Host "NOTE: All '/' commands also work with 'u-' instead of '/'." -ForegroundColor DarkGray
    Write-Host "Built-in Bash aliases (also have '/' & 'u-' versions): ls, cat, cp, mv, rm, pwd, clear, man, echo`n" -ForegroundColor DarkGray

    $files = @($PathCommand) + @(Get-ChildItem -Path $PathLib -Filter '*.ps1' | Sort-Object Name | ForEach-Object { $_.FullName })
    foreach ($file in $files) {
        Get-Content -Path $file | ForEach-Object {
            if ($_ -match '^function\s+([^\s({]+)') {
                $fn = $matches[1]
                $argsPart = $matches[2]
                $slashName = if ($fn -like 'u-*') { $fn -replace '^u-', '/' } else { "/$fn" }
                "$slashName$argsPart"
            }
        }
    }
}

# ==============================================================================
# 3. AUTO-ALIAS ENGINE (Scans index.ps1 + all lib/*.ps1 files)
# ==============================================================================
$allFiles = @($PathCommand) + @(Get-ChildItem -Path $PathLib -Filter '*.ps1' | Sort-Object Name | ForEach-Object { $_.FullName })
foreach ($file in $allFiles) {
    Get-Content -Path $file | ForEach-Object {
        if ($_ -match '^function\s+(\S+)') {
            $fn = $matches[1]
            if ($fn -like 'u-*') {
                Set-Alias -Name ($fn -replace '^u-', '/') -Value $fn -Scope Global
            } else {
                Set-Alias -Name "/$fn" -Value $fn -Scope Global
                Set-Alias -Name "u-$fn" -Value $fn -Scope Global
            }
        }
    }
}

@('ls', 'cat', 'cp', 'mv', 'rm', 'pwd', 'clear', 'man', 'echo') | ForEach-Object {
    Set-Alias -Name "/$_" -Value $_ -Scope Global
    Set-Alias -Name "u-$_" -Value $_ -Scope Global
}
