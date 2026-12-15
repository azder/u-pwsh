#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()

function u-ln-h {
    param(
        [Parameter( Mandatory )]$name,
        [Parameter( Mandatory )]$target
    )
    New-Item -ItemType HardLink -Name $name -Value $target
}

function u-ln-s {
    param(
        [Parameter( Mandatory )]$name,
        [Parameter( Mandatory )]$target
    )
    New-Item -ItemType SymbolicLink -Name $name -Value $target
}

function u-ln-d {
    param(
        [Parameter( Mandatory )]$name,
        [Parameter( Mandatory )]$target
    )
    New-Item -ItemType Junction -Name $name -Value $target
}
