#!/usr/bin/env pwsh




# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()



$PathCommand = $PSCommandPath
$PathLibDir = Join-Path -Path $PSScriptRoot -ChildPath 'lib'
if ( -not (Test-Path -Path $PathLibDir) ) {
    New-Item -ItemType Directory -Path $PathLibDir -Force | Out-Null
}

$PathLibFiles = Get-ChildItem -Path $PathLibDir -Filter '*.ps1' | Sort-Object Name

# load all modules from lib
$PathLibFiles | ForEach-Object { . $_.FullName }
$PathAllFiles = @($PathCommand) + @($PathLibFiles | ForEach-Object { $_.FullName })


# auto-alias (scans index.ps1 + all lib/*.ps1 files)
foreach ( $file in $PathAllFiles ) {
    Get-Content -Path $file | ForEach-Object {
        if ( $_ -match '^function\s+([^\s({]+)' ) {
            $fn = $matches[1]
            if ( $fn -like 'u-*' ) {
                Set-Alias -Name ($fn -replace '^u-', '/') -Value $fn -Scope Global
            }
            else {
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



