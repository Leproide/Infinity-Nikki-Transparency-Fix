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

    # Steam game root, inner InfinityNikki folder, or Windows config folder.
    [string]$GamePath
)

$ErrorActionPreference = 'Stop'
$expected = "[SystemSettings]`r`nr.OIT.SortedPixels.Layers=0`r`n"
$relativeConfig = 'InfinityNikki\X6Game\Saved\Config\Windows'

function Test-ConfigFolder {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return $false }
    return (Test-Path -LiteralPath (Join-Path $Path 'GameUserSettings.ini') -PathType Leaf)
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

function Get-ConfigPath {
    if ($GamePath) {
        $base = (Get-Item -LiteralPath $GamePath).FullName
        $candidates = @($base, (Join-Path $base $relativeConfig), (Join-Path $base 'X6Game\Saved\Config\Windows'))
    } else {
        $libraries = @()
        foreach ($root in @(Get-SteamRoots)) {
            $libraries += $root
            $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $vdf -PathType Leaf) {
                $data = [IO.File]::ReadAllText($vdf)
                foreach ($match in [regex]::Matches($data, '(?m)^\s*"path"\s*"([^"]+)"')) {
                    $libraries += $match.Groups[1].Value.Replace('\\', '\')
                }
            }
        }
        $candidates = @()
        foreach ($library in ($libraries | Sort-Object -Unique)) {
            $steamapps = Join-Path $library 'steamapps'
            $installDir = 'Infinity Nikki'
            $manifest = Join-Path $steamapps 'appmanifest_3164330.acf'
            if (Test-Path -LiteralPath $manifest -PathType Leaf) {
                $manifestData = [IO.File]::ReadAllText($manifest)
                if ($manifestData -match '(?m)^\s*"installdir"\s*"([^"\\/]+)"') {
                    $installDir = $Matches[1]
                }
            }
            $gameRoot = Join-Path $steamapps ('common\' + $installDir)
            $candidates += (Join-Path $gameRoot $relativeConfig)
        }
    }
    $found = @($candidates | Where-Object { Test-ConfigFolder $_ } |
        ForEach-Object { (Get-Item -LiteralPath $_).FullName } | Sort-Object -Unique)
    if ($found.Count -eq 0) {
        throw 'Configuration folder not found. Run the game once, close it, then use -GamePath with the installation or configuration folder.'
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
