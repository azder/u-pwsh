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



# core helper
function u-help {
    Write-Host "NOTE: All '/' commands also work with 'u-' instead of '/'." -ForegroundColor DarkGray
    Write-Host "Built-in Bash aliases (also have '/' & 'u-' versions): ls, cat, cp, mv, rm, pwd, clear, man, echo`n" -ForegroundColor DarkGray

    $skip = [System.Management.Automation.PSCmdlet]::CommonParameters
    foreach ( $file in $PathAllFiles ) {
        Get-Content -Path $file | ForEach-Object {
            if ( $_ -match '^function\s+([^\s({]+)' ) {
                $fn = $matches[1]
                $cmd = Get-Command -Name $fn -CommandType Function -ErrorAction SilentlyContinue
                $p = @($cmd.Parameters.Keys | Where-Object { $_ -notin $skip })
                $argsPart = if ( $p ) { ' ($' + ($p -join ', $') + ')' } else { '' }
                $slashName = if ( $fn -like 'u-*' ) { $fn -replace '^u-', '/' } else { "/$fn" }
                "$slashName$argsPart"
            }
        }
    }
}


function u-help2 {
    param(
        [Parameter( Position = 0 )]
        [string]$Command
    )

    # 1. If a specific command is passed (e.g., `/help gatus` or `/help u-gatus`), show its underlying CLI help
    if ( $Command ) {
        $target = $Command -replace '^/', 'u-'
        $cmd = Get-Command -Name $target, $Command -CommandType Function -ErrorAction SilentlyContinue | Select-Object -First 1
        if ( -not $cmd ) {
            Write-Warning "Command '$Command' not found."
            return
        }

        Write-Host "Definition: $( $cmd.Name ) { $($cmd.Definition.Trim() ) }`n" -ForegroundColor Cyan

        # If it wraps an external command with @args, invoke that command with -h
        if ( $cmd.Definition -match '^\s*(?:param\s*\([^)]*\)\s*)?(.+?)\s+@args\b' ) {
            $matched = $matches[1].Trim()
            $main, $subs = -split $matched
            Write-Host "Running '$matched -h':`n" -ForegroundColor DarkGray
            & $main $subs -h
        }
        else {
            Get-Help $cmd.Name
        }
        return
    }

    # 2. Otherwise, list all commands with explicit params OR wrapped @args commands
    Write-Host "NOTE: All '/' commands also work with 'u-' instead of '/'." -ForegroundColor DarkGray
    Write-Host "Tip: Run '/help <name>' to see underlying CLI flags for @args commands." -ForegroundColor DarkGray
    Write-Host "Built-in Bash aliases (also have '/' & 'u-' versions): ls, cat, cp, mv, rm, pwd, clear, man, echo`n" -ForegroundColor DarkGray

    $skip = [System.Management.Automation.PSCmdlet]::CommonParameters
    foreach ( $file in $PathAllFiles ) {
        Get-Content -Path $file | ForEach-Object {
            if ( $_ -match '^function\s+([^\s({]+)' ) {
                $fn = $matches[1]
                $cmd = Get-Command -Name $fn -CommandType Function -ErrorAction SilentlyContinue
                $p = @($cmd.Parameters.Keys | Where-Object { $_ -notin $skip })

                $slashName = if ( $fn -like 'u-*' ) { $fn -replace '^u-', '/' } else { "/$fn" }

                if ( $p ) {
                    "$slashName (`$$( $p -join ', $' ))"
                }
                elseif ($cmd.Definition -match '^\s*(.+?)\s+@args\b') {
                    "$slashName $($PSStyle.Foreground.BrightBlack)# $($matches[1].Trim()) @args$($PSStyle.Reset)"
                }
                else {
                    "$slashName"
                }
            }
        }
    }
}
