#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()


function u-listening {
    param(
        [Parameter( Mandatory )][int]$port
    )

    netstat -ano -p tcp | Select-String ":$port\b.*\bLISTENING\b"
}






function u-port {
    param(
        [Parameter( Mandatory )][int]$Port,
        [string]$Proto = 'tcp'
    )

    $endpoints = if ( $Proto -eq 'tcp' ) {
        Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
    }
    else {
        Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue
    }

    $owners = $endpoints.OwningProcess | Select-Object -Unique
    if ($owners) {
        Get-Process -Id $owners -ErrorAction SilentlyContinue | ForEach-Object {
            $pm  = [math]::Round($_.PM / 1MB, 1)
            $ws  = [math]::Round($_.WS / 1MB, 1)
            $npm = [math]::Round($_.NPM / 1KB, 0)
            $cpu = [math]::Round($_.CPU, 2)
            "PID: $($_.Id), Name: $($_.ProcessName), PM: ${pm}M, WS: ${ws}M, NPM: ${npm}K, CPU: ${cpu}s, SI: $($_.SI), Path: $($_.Path)"
        }
    }

}




function u-free-port {
    param( [Parameter( Mandatory )]$port )

    u-listening $port | ForEach-Object {
        $prid = $_.ToString().Split( ' ', [System.StringSplitOptions]::RemoveEmptyEntries )[4]
        if ( $prid ) { u-kill $prid }
    }
}
