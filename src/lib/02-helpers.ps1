#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseApprovedVerbs', '')]
param()


# Open a specific file in Notepad
function u-edit ($file) { notepad $file }

# Output the u-pwsh installation directory
function u-uwu { Split-Path -Path $PSScriptRoot -Parent }

# Search files by name in current directory (or $path, or across all drives with -All)
function u-find ($pattern, $path, [switch]$All) {
    $targets = if ($All) {
        (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -ne $null }).Root
    } elseif ($path) {
        @($path)
    } else {
        @('.')
    }

    Get-ChildItem -Path $targets -Recurse -Filter "*$pattern*" -File -ErrorAction SilentlyContinue |
            Select-Object -ExpandProperty FullName
}

function u-find-process {
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string]$Query
    )

    Get-CimInstance Win32_Process | Where-Object {
        $_.Name -like "*$Query*" -or $_.CommandLine -like "*$Query*"
    } | Select-Object ProcessId, Name, CommandLine | Format-Table -AutoSize -Wrap
}


