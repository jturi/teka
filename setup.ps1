<#
.SYNOPSIS
    Builds RustCommander from this repository and installs it on Windows.

.DESCRIPTION
    1. Checks the build tools (Rust via rustup, Visual Studio Build Tools with the C++ workload);
       with -InstallPrerequisites it installs missing ones through winget.
    2. Builds RustCommander.exe with build.ps1 (skip with -SkipBuild).
    3. Installs it with the program's own installer (RustCommander.exe --install):
       Start menu shortcut, optional desktop shortcut, entry in Settings -> Apps.
       Default folder: C:\Program Files\RustCommander when run as administrator,
       otherwise %LOCALAPPDATA%\Programs\RustCommander (no UAC prompt needed).

.EXAMPLE
    .\setup.ps1                         # build and install for the current user
.EXAMPLE
    .\setup.ps1 -Desktop -Launch        # also a desktop shortcut, start it afterwards
.EXAMPLE
    .\setup.ps1 -Dir "C:\Program Files\RustCommander"   # asks for administrator rights
.EXAMPLE
    .\setup.ps1 -Interactive            # show the graphical installer instead
.EXAMPLE
    .\setup.ps1 -Uninstall              # remove it again (settings are kept)
#>
[CmdletBinding()]
param(
    [string]$Dir,
    [switch]$Desktop,
    [switch]$SkipBuild,
    [switch]$Interactive,
    [switch]$Launch,
    [switch]$Uninstall,
    [switch]$InstallPrerequisites,
    # internal: build only (used before an elevated install)
    [Parameter(DontShow)][switch]$BuildOnly
)

$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$exe = Join-Path $here 'RustCommander.exe'
$uninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RustCommander'

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-ProtectedDir([string]$path) {
    foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:windir)) {
        if ($root -and $path.TrimEnd('\').StartsWith($root.TrimEnd('\'), [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    $false
}

function Get-InstalledDir {
    $loc = (Get-ItemProperty -Path $uninstallKey -Name InstallLocation -ErrorAction SilentlyContinue).InstallLocation
    if ($loc -and (Test-Path (Join-Path $loc 'RustCommander.exe'))) { return $loc }
    $null
}

function Test-Cargo {
    $portable = Join-Path $here '..\_tools\rust\cargo\bin\cargo.exe'
    (Test-Path $portable) -or [bool](Get-Command cargo -ErrorAction SilentlyContinue)
}

function Test-MsvcTools {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (-not (Test-Path $vswhere)) { return $false }
    $found = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    [bool]$found
}

function Install-WithWinget([string]$id, [string[]]$extra) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw "winget is not available; install $id manually." }
    Write-Step "Installing $id with winget"
    & winget install --id $id --exact --accept-package-agreements --accept-source-agreements @extra
    if ($LASTEXITCODE) { throw "winget could not install $id (exit code $LASTEXITCODE)." }
}

# ------------------------------------------------------------------ uninstall
if ($Uninstall) {
    $installed = Get-InstalledDir
    if (-not $installed) { Write-Host 'RustCommander is not installed for this user.'; exit 0 }
    Write-Step "Uninstalling RustCommander from $installed"
    $p = Start-Process -FilePath (Join-Path $installed 'RustCommander.exe') -ArgumentList '--uninstall', '--silent' -Wait -PassThru
    if ($p.ExitCode) { throw "Uninstall failed (exit code $($p.ExitCode))." }
    Write-Host 'Done. Settings were kept.' -ForegroundColor Green
    exit 0
}

if ([Environment]::OSVersion.Platform -ne 'Win32NT') { throw 'RustCommander runs on Windows only.' }

# ------------------------------------------------------------------ elevation for protected folders
if ($Dir -and (Test-ProtectedDir $Dir) -and -not (Test-Admin)) {
    if (-not $SkipBuild) {
        # build as the normal user (build cache in the user's TEMP), install elevated
        & $PSCommandPath -BuildOnly -InstallPrerequisites:$InstallPrerequisites
    }
    Write-Step "Installing to $Dir needs administrator rights - confirm the Windows prompt"
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-SkipBuild', '-Dir', "`"$Dir`"")
    if ($Desktop) { $argList += '-Desktop' }
    if ($Interactive) { $argList += '-Interactive' }
    $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -Verb RunAs -Wait -PassThru
    if ($p.ExitCode) { exit $p.ExitCode }
    if ($Launch) { $d = Get-InstalledDir; if ($d) { Start-Process (Join-Path $d 'RustCommander.exe') } }
    exit 0
}

# ------------------------------------------------------------------ prerequisites + build
if (-not $SkipBuild) {
    if (-not (Test-Cargo)) {
        if ($InstallPrerequisites) {
            Install-WithWinget 'Rustlang.Rustup' @()
            $env:PATH = (Join-Path $env:USERPROFILE '.cargo\bin') + ';' + $env:PATH
        } else {
            throw "Rust is not installed. Install it from https://rustup.rs or run: .\setup.ps1 -InstallPrerequisites"
        }
    }
    if (-not (Test-MsvcTools)) {
        if ($InstallPrerequisites) {
            Install-WithWinget 'Microsoft.VisualStudio.2022.BuildTools' @('--override', '--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended')
        } else {
            throw "Visual Studio Build Tools 2022 (C++ workload with the Windows SDK) are missing. Install them or run: .\setup.ps1 -InstallPrerequisites"
        }
    }

    Write-Step 'Building RustCommander.exe (the first build takes several minutes)'
    $ok = $false
    for ($try = 1; $try -le 2 -and -not $ok; $try++) {
        try { & (Join-Path $here 'build.ps1'); $ok = $true }
        catch {
            # an antivirus may still hold the fresh exe while the icon/version are embedded
            if ($try -eq 1 -and "$_" -match 'EndUpdateResource') { Write-Warning 'Resource step failed, retrying...'; Start-Sleep -Seconds 2 }
            else { throw }
        }
    }
}
if ($BuildOnly) { return }

if (-not (Test-Path $exe)) { throw "$exe not found - run without -SkipBuild first." }

# ------------------------------------------------------------------ install
if ($Interactive) {
    Write-Step 'Opening the RustCommander installer'
    $p = Start-Process -FilePath $exe -ArgumentList '--install' -Wait -PassThru
} else {
    $target = if ($Dir) { $Dir } elseif (Get-InstalledDir) { "$(Get-InstalledDir) (update)" } elseif (Test-Admin) { "$env:ProgramFiles\RustCommander" } else { "$env:LOCALAPPDATA\Programs\RustCommander" }
    Write-Step "Installing RustCommander to $target"
    $argList = @('--install', '--silent')
    if ($Dir) { $argList += "--dir=`"$($Dir.TrimEnd('\'))`"" }
    if ($Desktop) { $argList += '--desktop' }
    $p = Start-Process -FilePath $exe -ArgumentList $argList -Wait -PassThru
}
if ($p.ExitCode) { throw "Installation failed (exit code $($p.ExitCode))." }

$installed = Get-InstalledDir
if ($installed) {
    Write-Host "RustCommander is installed in $installed" -ForegroundColor Green
    Write-Host 'Start it from the Start menu; remove it in Settings -> Apps or with .\setup.ps1 -Uninstall.'
    if ($Launch) { Start-Process (Join-Path $installed 'RustCommander.exe') }
} elseif (-not $Interactive) {
    Write-Warning 'The installer finished but no install entry was found.'
}
