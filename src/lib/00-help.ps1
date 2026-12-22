#!/usr/bin/env pwsh


# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()




function u-help {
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

        $defLines = @($cmd.Definition.Trim() -split '\r?\n')
        $endBlock = $cmd.ScriptBlock.Ast.EndBlock
        $body = if ($endBlock) { $endBlock.Extent.Text.Trim() } else { '' }

        if ( $body -match '^([^{\r\n]+?)\s+@args\b' ) {
            $bin, $flags = -split $matches[1].Trim()
            Write-Host "$($cmd.Name) -> $bin $flags -h`n" -ForegroundColor Cyan
            & $bin $flags -h
        }
        else {
            if ( $defLines.Count -le 5 -and -not $cmd.ScriptBlock.Ast.GetHelpContent().Synopsis ) {
                Write-Host "$($cmd.Name) { $($cmd.Definition.Trim()) }" -ForegroundColor Cyan
            }
            Get-Help $cmd.Name
        }

        return

    }

    # 2. Otherwise, list all commands with explicit params OR wrapped @args commands
    Write-Host "NOTE: All '/' commands also work with 'u-' instead of '/'." -ForegroundColor DarkGray
    Write-Host "Tip: Run '/help <name>' to see underlying CLI flags for @args commands." -ForegroundColor DarkGray
    Write-Host "Built-in Bash aliases (also have '/' & 'u-' versions): ls, cat, cp, mv, rm, pwd, clear, man, echo`n" -ForegroundColor DarkGray

    foreach ( $file in $PathAllFiles ) {
        $tokens = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile( $file, [ref]$tokens, [ref]$null )
        $ast.FindAll( { $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true ) | ForEach-Object {
            $fn = $_.Name; $slash = if ( $fn -like 'u-*' ) { $fn -replace '^u-', '/' } else { "/$fn" }
            $paramNodes = @($_.Parameters; $_.Body.ParamBlock.Parameters) | Where-Object { $_ -and -not ($_.Attributes.NamedArguments.ArgumentName -contains 'ValueFromPipeline') }
            $params = $paramNodes.Name.VariablePath.UserPath
            $sig = if ( $params ) { " (`$$( $params -join ', $' ))" } else { '' }
            $fnAst = $_
            $prev = $fnAst.Extent.StartLineNumber - 1
            $inline = ($tokens | Where-Object { $_.Kind -eq 'Comment' -and $_.Extent.StartOffset -gt $fnAst.Extent.StartOffset -and $_.Extent.EndOffset -lt $fnAst.Extent.EndOffset } | Select-Object -First 1).Text -replace '^<#\s*|\s*#>$|^#\s*', ''
            $above = ($tokens | Where-Object { $_.Kind -eq 'Comment' -and $_.Extent.EndLineNumber -eq $prev -and $_.Extent.StartColumnNumber -eq 1 } | Select-Object -Last 1).Text -replace '^<#\s*|\s*#>$|^#\s*', ''
            $blocks = @($fnAst.Body.BeginBlock, $fnAst.Body.ProcessBlock, $fnAst.Body.EndBlock) | Where-Object { $_ }
            $stmts = @($blocks.Statements)
            $single = if ( $stmts.Count -eq 1 -and $stmts[0].Extent.Text -notmatch '[\r\n]' ) { $stmts[0].Extent.Text.Trim() } else { $null }
            $info = if ( $fnAst.GetHelpContent().Synopsis ) { $fnAst.GetHelpContent().Synopsis.Trim() }
            elseif ($inline) { $inline.Trim() }
            elseif ($above -and $above -notmatch '^---') { $above.Trim() }
            elseif ($single -and $single.Length -le 60) { $single }
            else { $null }
            if ( $info ) { "$slash$sig $( $PSStyle.Foreground.BrightBlack )# $info$( $PSStyle.Reset )" } else { "$slash$sig" }

        }
    }

}
