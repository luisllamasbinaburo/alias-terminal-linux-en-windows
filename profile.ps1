# Loaded from your PowerShell profile (install.ps1 adds the line that loads it).
#
# PowerShell ships its own aliases with these names (ls -> Get-ChildItem, rm -> Remove-Item...),
# and they win over the .bat files, so "ls -la" or "rm -rf" fail in PowerShell.
# Removing them makes PowerShell run the same commands as cmd and the Explorer address bar.
#
# Remove a name from this list if you prefer the PowerShell version of that command.
foreach ($name in 'ls', 'rm', 'cp', 'mv', 'kill', 'curl', 'wget') {
    if (Test-Path "Alias:$name") {
        Remove-Item "Alias:$name" -Force
    }
}
