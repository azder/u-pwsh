#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()

function df { Get-Volume }
function u-kill { param( [Parameter( Mandatory )]$prid ) taskkill /f /pid $prid }

function which( $command ) {
    Get-Command -Name $command -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Path -ErrorAction SilentlyContinue
}

function touch( $file ) {
    if ( Test-Path $file ) { (Get-Item $file).LastWriteTime = Get-Date }
    else { New-Item -ItemType File -Path $file | Out-Null }
}

function tail( $file, [switch]$f ) {
    if ( $f ) { Get-Content $file -Tail 10 -Wait }
    else { Get-Content $file -Tail 10 }
}

function head( $file ) { Get-Content $file -Head 10 }
function export( $name, $value ) { Set-Item -Force -Path "env:$name" -Value $value }


function grep {
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$regex,

        [Parameter(Position = 1)]
        [string]$path,

        [Parameter(ValueFromPipeline)]
        $InputObject
    )

    process {
        if ($path) {
            if (Test-Path -Path $path -PathType Container) {
                Get-ChildItem -Path $path -Recurse -File | Select-String -Pattern $regex
            } else {
                Select-String -Path $path -Pattern $regex
            }
        }
        elseif ($null -ne $InputObject) {
            $InputObject | Select-String -Pattern $regex
        }
    }
}
