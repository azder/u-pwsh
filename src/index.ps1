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
foreach ( $scriptFile in $PathAllFiles ) {
    $astTree = [System.Management.Automation.Language.Parser]::ParseFile( $scriptFile, [ref]$null, [ref]$null )
    $astTree.FindAll( { $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true ) | ForEach-Object {
        $funcName = $_.Name
        if ( $funcName -like 'u-*' ) {
            Set-Alias -Name ($funcName -replace '^u-', '/') -Value $funcName -Scope Global
        }
        else {
            Set-Alias -Name "/$funcName" -Value $funcName -Scope Global
            Set-Alias -Name "u-$funcName" -Value $funcName -Scope Global
        }
    }
}


@('ls', 'cat', 'cp', 'mv', 'rm', 'pwd', 'clear', 'man', 'echo') | ForEach-Object {
    Set-Alias -Name "/$_" -Value $_ -Scope Global
    Set-Alias -Name "u-$_" -Value $_ -Scope Global
}



