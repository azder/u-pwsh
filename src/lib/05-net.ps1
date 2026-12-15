#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()


function u-listening {

    param( [Parameter( Mandatory )]$port )

    netstat -ano -p tcp | Select-String ":$port\s" | Select-String "LISTENING"
}





function u-port {

    param( [Parameter( Mandatory )]$port, $protocol = 'tcp' )

    if ( $protocol -eq 'tcp' ) {
        Get-Process -Id (Get-NetTCPConnection -LocalPort $port).OwningProcess
    } else {
        Get-Process -Id (Get-NetUDPEndpoint -LocalPort $port).OwningProcess
    }
}


function u-free-port {
    param( [Parameter( Mandatory )]$port )

    u-listening $port | ForEach-Object {
        $prid = $_.ToString().Split( ' ', [System.StringSplitOptions]::RemoveEmptyEntries )[4]
        if ( $prid ) { u-kill $prid }
    }
}
