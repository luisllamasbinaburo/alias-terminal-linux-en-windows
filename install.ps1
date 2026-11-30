<#
.SYNOPSIS
    Installs the aliases for the current user. No administrator rights needed.

.DESCRIPTION
    - Copies the .bat files and profile.ps1 to %LOCALAPPDATA%\alias-linux
    - Adds that folder to the user PATH (cmd, PowerShell, Win+R and the Explorer address bar)
    - Adds one line to your PowerShell profiles (7 and 5.1) that loads profile.ps1
    Running it again updates the installed files.

.PARAMETER Uninstall
    Undoes all of the above.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'

$installDir = Join-Path $env:LOCALAPPDATA 'alias-linux'
$marker = '# alias-terminal-linux-en-windows'
$profileLine = "if (Test-Path '$installDir\profile.ps1') { . '$installDir\profile.ps1' } $marker"

$documents = [Environment]::GetFolderPath('MyDocuments')
$profilePaths = @(
    (Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1')         # PowerShell 7
    (Join-Path $documents 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')  # Windows PowerShell 5.1
)

# --- User PATH --------------------------------------------------------------
# Read and written straight from the registry so entries like %USERPROFILE%\...
# are kept as they are instead of being expanded.

function Get-UserPath {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment')
    try { $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames') } finally { $key.Close() }
}

function Set-UserPath([string]$value) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    try { $key.SetValue('Path', $value, 'ExpandString') } finally { $key.Close() }

    # Tell Explorer and new terminals that the environment changed, so no reboot is needed
    if (-not ('AliasLinux.Native' -as [type])) {
        Add-Type -Namespace AliasLinux -Name Native -MemberDefinition @'
[DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint msg, UIntPtr wParam, string lParam, uint flags, uint timeout, out UIntPtr result);
'@
    }
    $result = [UIntPtr]::Zero
    $HWND_BROADCAST = [IntPtr]0xffff
    $WM_SETTINGCHANGE = 0x1A
    $SMTO_ABORTIFHUNG = 2
    [void][AliasLinux.Native]::SendMessageTimeout($HWND_BROADCAST, $WM_SETTINGCHANGE, [UIntPtr]::Zero, 'Environment', $SMTO_ABORTIFHUNG, 5000, [ref]$result)
}

function Test-SamePath([string]$a, [string]$b) {
    [Environment]::ExpandEnvironmentVariables($a).TrimEnd('\') -eq $b.TrimEnd('\')
}

$pathEntries = @((Get-UserPath) -split ';' | Where-Object { $_ })

# --- Uninstall --------------------------------------------------------------

if ($Uninstall) {
    $kept = @($pathEntries | Where-Object { -not (Test-SamePath $_ $installDir) })
    if ($kept.Count -ne $pathEntries.Count) {
        Set-UserPath ($kept -join ';')
        Write-Host "Removed from PATH: $installDir"
    }

    foreach ($path in $profilePaths) {
        if (Test-Path $path) {
            $lines = @(Get-Content $path)
            $clean = @($lines | Where-Object { $_ -notlike "*$marker*" })
            if ($clean.Count -ne $lines.Count) {
                Set-Content $path $clean -Encoding UTF8
                Write-Host "Cleaned profile: $path"
            }
        }
    }

    if (Test-Path $installDir) {
        Remove-Item $installDir -Recurse -Force
        Write-Host "Deleted: $installDir"
    }

    Write-Host "`nUninstalled. Open a new terminal for the change to apply."
    return
}

# --- Install ----------------------------------------------------------------

$bats = @(Get-ChildItem (Join-Path $PSScriptRoot '*.bat'))
if (-not $bats) { throw "No .bat files found next to install.ps1 ($PSScriptRoot)" }

# 1. Copy the files (clearing old ones first, in case an alias was renamed or removed)
New-Item -ItemType Directory -Force $installDir | Out-Null
Get-ChildItem $installDir -Filter '*.bat' | Remove-Item -Force
$bats | Copy-Item -Destination $installDir -Force
Copy-Item (Join-Path $PSScriptRoot 'profile.ps1') $installDir -Force
# Files from a downloaded zip are marked as "from the internet"; unblock them so the profile can load profile.ps1
Get-ChildItem $installDir | Unblock-File
Write-Host "Copied $($bats.Count) aliases to $installDir"

# 2. User PATH
if ($pathEntries | Where-Object { Test-SamePath $_ $installDir }) {
    Write-Host "Already in PATH: $installDir"
} else {
    Set-UserPath ((@($pathEntries) + $installDir) -join ';')
    Write-Host "Added to the user PATH: $installDir"
}
if (-not (($env:Path -split ';') | Where-Object { $_ -and (Test-SamePath $_ $installDir) })) {
    $env:Path = "$env:Path;$installDir"
}

# 3. PowerShell profiles
foreach ($path in $profilePaths) {
    if ((Test-Path $path) -and (Select-String -Path $path -SimpleMatch $marker -Quiet)) {
        Write-Host "Profile already set up: $path"
        continue
    }
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    Add-Content $path $profileLine -Encoding UTF8
    Write-Host "Profile set up: $path"
}

# 4. Warn about other commands with the same name that come earlier in the PATH
#    (for example an old copy in System32, or the ls.exe from Git)
$shadowed = foreach ($bat in $bats) {
    $first = Get-Command $bat.BaseName -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($first -and -not (Test-SamePath (Split-Path $first.Source) $installDir)) {
        $first.Source
    }
}
if ($shadowed) {
    Write-Warning "These files come earlier in the PATH and will run instead of the aliases:"
    $shadowed | ForEach-Object { Write-Host "    $_" }
    $oldCopies = @($shadowed | Where-Object { (Split-Path $_) -eq (Join-Path $env:SystemRoot 'System32') })
    if ($oldCopies) {
        Write-Host "`nThe ones in System32 look like an old install. To delete them, run as administrator:"
        Write-Host "    Remove-Item $(($oldCopies | ForEach-Object { "'$_'" }) -join ', ')"
    }
}

Write-Host "`nDone. Open a new terminal to start using the aliases."
