#Requires -Version 5.1
<#
.SYNOPSIS
    Installs, checks, or removes the unofficial Infinity Nikki transparency workaround.
.DESCRIPTION
    Creates a standalone read-only Engine.ini. Never overwrites an unrelated INI.
    Close the game before installing or uninstalling. Official approval is not confirmed.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('Install', 'Status', 'Uninstall')]
    [string]$Action = 'Status',

    # Steam, Epic or standalone launcher/game root, or Windows config folder.
    [string]$GamePath
)

$ErrorActionPreference = 'Stop'
$expected = "[SystemSettings]`r`nr.OIT.SortedPixels.Layers=0`r`n"
$relativeConfig = 'X6Game\Saved\Config\Windows'
$gameFolderNames = @('InfinityNikki', 'Infinity Nikki', 'InfinityNikkiEpic', 'InfinityNikkiGlobal', 'Infinity Nikki Global', 'InfinityNikkiEpicLauncher', 'InfinityNikkiGlobal Launcher', 'Infinity Nikki Global Launcher', 'Infinity Nikki Epic Launcher')

function Test-ConfigFolder {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return $false }
    $fullPath = (Get-Item -LiteralPath $Path).FullName.TrimEnd('\')
    if ($fullPath -notmatch '(?i)\\X6Game\\Saved\\Config\\Windows$') { return $false }
    return (Test-Path -LiteralPath (Join-Path $fullPath 'GameUserSettings.ini') -PathType Leaf)
}

function Get-SteamRoots {
    $roots = @()
    foreach ($key in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        $entry = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        if ($entry) {
            $roots += @($entry.SteamPath, $entry.InstallPath)
        }
    }
    if (${env:ProgramFiles(x86)}) { $roots += (Join-Path ${env:ProgramFiles(x86)} 'Steam') }
    if ($env:ProgramFiles) { $roots += (Join-Path $env:ProgramFiles 'Steam') }
    $roots | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) } |
        ForEach-Object { (Get-Item -LiteralPath $_).FullName } | Sort-Object -Unique
}

function Get-ExistingDirectory {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    $Path = [Environment]::ExpandEnvironmentVariables($Path.Trim().Trim('"'))
    if (Test-Path -LiteralPath $Path -PathType Container -ErrorAction SilentlyContinue) {
        (Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue).FullName
    }
}

function Get-SteamGameRoots {
    $libraries = @()
    foreach ($root in @(Get-SteamRoots)) {
        $libraries += $root
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf -PathType Leaf) {
            try {
                $data = [IO.File]::ReadAllText($vdf)
                foreach ($match in [regex]::Matches($data, '(?m)^\s*"path"\s*"([^"]+)"')) {
                    $libraries += $match.Groups[1].Value.Replace('\\', '\')
                }
            } catch { Write-Verbose "Cannot read Steam library list: $vdf" }
        }
    }
    foreach ($library in ($libraries | Sort-Object -Unique)) {
        if (-not (Get-ExistingDirectory $library)) { continue }
        $steamapps = Join-Path $library 'steamapps'
        $installDir = 'Infinity Nikki'
        $manifest = Join-Path $steamapps 'appmanifest_3164330.acf'
        if (Test-Path -LiteralPath $manifest -PathType Leaf) {
            try {
                $manifestData = [IO.File]::ReadAllText($manifest)
                if ($manifestData -match '(?m)^\s*"installdir"\s*"([^"\\/]+)"') {
                    $installDir = $Matches[1]
                }
            } catch { Write-Verbose "Cannot read Steam game manifest: $manifest" }
        }
        Get-ExistingDirectory (Join-Path $steamapps ('common\' + $installDir))
    }
}

function Get-EpicGameRoots {
    if (-not $env:ProgramData) { return }
    $manifestDir = Join-Path $env:ProgramData 'Epic\EpicGamesLauncher\Data\Manifests'
    foreach ($manifest in @(Get-ChildItem -LiteralPath $manifestDir -Filter '*.item' -File -ErrorAction SilentlyContinue)) {
        try {
            $data = [IO.File]::ReadAllText($manifest.FullName) | ConvertFrom-Json
            # Epic app IDs can be opaque; match title or recognizable installation path.
            if ("$($data.DisplayName) $($data.InstallLocation)" -match 'Infinity[\s_-]*Nikki') {
                Get-ExistingDirectory $data.InstallLocation
            }
        } catch { Write-Verbose "Cannot read Epic manifest: $($manifest.FullName)" }
    }
    $installed = Join-Path $env:ProgramData 'Epic\UnrealEngineLauncher\LauncherInstalled.dat'
    if (Test-Path -LiteralPath $installed -PathType Leaf) {
        try {
            $data = [IO.File]::ReadAllText($installed) | ConvertFrom-Json
            foreach ($entry in $data.InstallationList) {
                if ("$($entry.AppName) $($entry.InstallLocation)" -match 'Infinity[\s_-]*Nikki') {
                    Get-ExistingDirectory $entry.InstallLocation
                }
            }
        } catch { Write-Verbose "Cannot read Epic installation list: $installed" }
    }
}

function Get-LauncherRoots {
    # Windows uninstall registration can locate a launcher on a custom drive.
    $uninstallKeys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
    )
    foreach ($key in $uninstallKeys) {
        foreach ($subkey in @(Get-ChildItem -LiteralPath $key -ErrorAction SilentlyContinue)) {
            $entry = Get-ItemProperty -LiteralPath $subkey.PSPath -ErrorAction SilentlyContinue
            if (-not $entry -or "$($entry.DisplayName) $($subkey.PSChildName)" -notmatch 'Infinity[\s_-]*Nikki') { continue }
            Get-ExistingDirectory $entry.InstallLocation
            foreach ($value in @($entry.DisplayIcon, $entry.UninstallString, $entry.QuietUninstallString)) {
                # Extract the executable path only; never execute registry commands.
                if ($value -and $value -match '^\s*"?([^"\r\n]+?\.exe)(?:"|,|\s|$)') {
                    $exe = [Environment]::ExpandEnvironmentVariables($Matches[1])
                    if (Test-Path -LiteralPath $exe -PathType Leaf -ErrorAction SilentlyContinue) {
                        Get-ExistingDirectory (Split-Path -Parent $exe)
                    }
                }
            }
        }
    }
    # Known installation names under common installation directories; no recursive drive scan.
    $parents = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)
    if ($env:LOCALAPPDATA) { $parents += (Join-Path $env:LOCALAPPDATA 'Programs') }
    foreach ($drive in @(Get-PSDrive -PSProvider FileSystem)) {
        if ($drive.Root -notmatch '^[A-Za-z]:\\$') { continue }
        $parents += @($drive.Root, (Join-Path $drive.Root 'Games'), (Join-Path $drive.Root 'Program Files'), (Join-Path $drive.Root 'Program Files (x86)'))
    }
    foreach ($parent in ($parents | Where-Object { $_ } | Sort-Object -Unique)) {
        if (-not (Get-ExistingDirectory $parent)) { continue }
        foreach ($base in @($parent, (Join-Path $parent 'Epic Games'), (Join-Path $parent 'Infold Games'))) {
            foreach ($name in $gameFolderNames) {
                Get-ExistingDirectory (Join-Path $base $name)
            }
        }
    }
}

function Get-ConfigCandidates {
    param([string]$Root)
    $base = Get-ExistingDirectory $Root
    if (-not $base) { return }
    # Accept a config directory, X6Game itself, a game root, or a launcher root.
    $base
    Join-Path $base 'Saved\Config\Windows'
    Join-Path $base $relativeConfig
    foreach ($name in $gameFolderNames) {
        $child = Get-ExistingDirectory (Join-Path $base $name)
        if (-not $child) { continue }
        Join-Path $child $relativeConfig
        foreach ($inner in $gameFolderNames) {
            $nested = Get-ExistingDirectory (Join-Path $child $inner)
            if ($nested) { Join-Path $nested $relativeConfig }
        }
    }
}

function Get-ConfigPath {
    if ($GamePath) {
        $roots = @(Get-ExistingDirectory $GamePath)
    } else {
        $roots = @(Get-SteamGameRoots; Get-EpicGameRoots; Get-LauncherRoots)
    }
    $candidates = @($roots | Sort-Object -Unique | ForEach-Object { Get-ConfigCandidates $_ })
    $found = @($candidates | Where-Object { Test-ConfigFolder $_ } |
        ForEach-Object { (Get-Item -LiteralPath $_).FullName } | Sort-Object -Unique)
    if ($found.Count -eq 0) {
        throw 'Configuration folder not found. Run the game once, close it, then use -GamePath with the installation or configuration folder. In the Infold launcher, use Open Installation Location.'
    }
    if ($found.Count -gt 1) {
        throw ('Multiple installations found. Specify -GamePath explicitly: ' + ($found -join '; '))
    }
    return $found[0]
}

function Test-MatchingIni {
    param([string]$Path)
    # Accept equivalent line endings and a trailing newline, not other settings.
    $actual = [IO.File]::ReadAllText($Path)
    return ($actual.TrimEnd("`r", "`n").Replace("`r`n", "`n") -ceq $expected.TrimEnd("`r", "`n").Replace("`r`n", "`n"))
}

try {
    $config = Get-ConfigPath
    $ini = Join-Path $config 'Engine.ini'
    Write-Host "Configuration: $config"
    Write-Host "Action: $Action"

    if ($Action -ne 'Status') {
        $running = @(Get-Process -Name 'X6Game*', 'InfinityNikki*' -ErrorAction SilentlyContinue)
        # The Infold launcher may be named simply launcher.exe or xstarter.exe.
        $gameRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $config)))
        $launcherRoot = Split-Path -Parent $gameRoot
        if ($launcherRoot) {
            foreach ($proc in @(Get-Process -Name 'launcher', 'xstarter' -ErrorAction SilentlyContinue)) {
                try {
                    if ($proc.Path -and $proc.Path.StartsWith($launcherRoot.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { $running += $proc }
                } catch { Write-Verbose 'Cannot inspect launcher executable path.' }
            }
        }
        if ($running.Count -gt 0) { throw 'Close Infinity Nikki and its launcher before continuing.' }
    }

    $exists = Test-Path -LiteralPath $ini
    if ($exists) {
        $item = Get-Item -LiteralPath $ini -Force
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Engine.ini is not a regular file. No changes made.'
        }
        if (-not (Test-MatchingIni $ini)) {
            if ($Action -eq 'Status') {
                Write-Host 'Status: Existing Engine.ini differs from this workaround. It has not been modified.' -ForegroundColor Yellow
                return
            }
            throw 'Existing Engine.ini contains different data. Refusing to modify or remove it.'
        }
    }

    switch ($Action) {
        'Status' {
            if (-not $exists) { Write-Host 'Status: Not installed.'; return }
            Write-Host "Status: Matching Engine.ini exists. Read-only: $($item.IsReadOnly)"
            Write-Host 'File presence does not prove that the game loads or applies it.'
        }
        'Install' {
            Write-Warning 'Unofficial workaround. Account safety and official permission are not confirmed.'
            if ($PSCmdlet.ShouldProcess($ini, 'Create or protect matching Engine.ini')) {
                if (-not $exists) {
                    # CreateNew prevents overwriting an existing file, even if it appeared after the check.
                    $stream = [IO.File]::Open($ini, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
                    try {
                        $bytes = [Text.Encoding]::ASCII.GetBytes($expected)
                        $stream.Write($bytes, 0, $bytes.Length)
                    } finally { $stream.Dispose() }
                }
                (Get-Item -LiteralPath $ini).IsReadOnly = $true
                Write-Host 'Workaround present and marked read-only.' -ForegroundColor Green
                Write-Host 'Start the game normally and check the affected hairstyle/outfit.'
            }
        }
        'Uninstall' {
            if (-not $exists) { Write-Host 'Status: Already absent.'; return }
            if ($PSCmdlet.ShouldProcess($ini, 'Remove matching Engine.ini')) {
                $wasReadOnly = $item.IsReadOnly
                try {
                    $item.IsReadOnly = $false
                    Remove-Item -LiteralPath $ini -Force
                } catch {
                    if (Test-Path -LiteralPath $ini -PathType Leaf) {
                        (Get-Item -LiteralPath $ini).IsReadOnly = $wasReadOnly
                    }
                    throw
                }
                Write-Host 'Workaround removed.' -ForegroundColor Green
            }
        }
    }
} catch {
    Write-Error -ErrorRecord $_
    exit 1
}
