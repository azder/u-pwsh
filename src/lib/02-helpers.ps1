# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseApprovedVerbs', '')]
param()


# Open a specific file in Notepad
function u-edit ($file) { notepad $file }

# Open the PowerShell profile folder in WebStorm
function u-edit-profile { notepad $PROFILE }

# Search files by name across all local drives (or inside a specific $path)
function u-find ($pattern, $path) {
    $targets = if ($path) { @($path) } else { (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -ne $null }).Root }
    Get-ChildItem -Path $targets -Recurse -Filter "*$pattern*" -File -ErrorAction SilentlyContinue |
            Select-Object -ExpandProperty FullName
}
