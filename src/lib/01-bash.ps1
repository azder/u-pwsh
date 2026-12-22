#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()


function u-ll {
    Get-ChildItem -Force @args | Select-Object Mode, LastWriteTime, @{
        Name = 'Size'
        Expression = {
            if ( $_.PSIsContainer ) { '<DIR>' }
            elseif ($_.Length -ge 1GB) { '{0:N1}G' -f ($_.Length / 1GB) }
            elseif ($_.Length -ge 1MB) { '{0:N1}M' -f ($_.Length / 1MB) }
            elseif ($_.Length -ge 1KB) { '{0:N1}K' -f ($_.Length / 1KB) }
            else { "$( $_.Length )B" }
        }
    }, Name
}




function u-df { Get-Volume }
function u-kill { param( [Parameter( Mandatory )]$prid ) taskkill /f /pid $prid }

function u-which( $cmd ) {
    (Get-Command $cmd -CommandType Application -ErrorAction SilentlyContinue).Source
}


function u-touch( $file ) {
    if ( Test-Path $file ) { (Get-Item $file).LastWriteTime = Get-Date }
    else { New-Item -ItemType File -Path $file | Out-Null }
}

function u-tail( $file, [switch]$f ) {
    if ( $f ) { Get-Content $file -Tail 10 -Wait }
    else { Get-Content $file -Tail 10 }
}

function u-head( $file ) { Get-Content $file -Head 10 }
function u-export( $name, $value ) { Set-Item -Force -Path "env:$name" -Value $value }


function u-grep {
    param(
        [Parameter( Mandatory, Position = 0 )]
        [string]$regex,

        [Parameter( Position = 1 )]
        [string]$path,

        [Parameter( ValueFromPipeline )]
        $InputObject
    )

    process {
        if ( $path ) {
            if ( Test-Path -Path $path -PathType Container ) {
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
