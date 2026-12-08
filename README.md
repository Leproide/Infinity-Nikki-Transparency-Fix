# Infinity Nikki – AMD Polaris Transparency Fix

An unofficial PowerShell workaround for broken hair and clothing transparency in Infinity Nikki on Windows (Steam, Epic Games Store, and the standalone Infold launcher).

*Because apparently being a system administrator also means providing emergency technical support for magical dresses.*

> [!WARNING]
> This is a community workaround, not an official Infold patch. Permission to use custom configuration files and the absence of account penalties have **not** been confirmed. Ask official support before using it. If you prefer to avoid that risk, use the in-game graphics settings instead.

## How I accidentally became Infinity Nikki tech support

My girlfriend was happily playing Infinity Nikki when her AMD Radeon RX 480 8 GB decided that hair and transparent clothing were merely suggestions, rather than objects with an actual depth order.

Transparent clothing was being rendered in front of hair that should have been in front of it. Not exactly the fashion statement she was going for.

Naturally, being a sysadmin, I was recruited into unpaid technical support. After some research, I found a community-documented graphics override that appeared to fix the problem without turning the entire game into a potato.

[See screenshots of the bug on Imgur](https://imgur.com/a/kCWYnw8).

The manual workaround resolved the visible artifact on her RX 480 8 GB with the Steam version of Infinity Nikki 3.0 (December 2026), without lowering the overall graphics preset. Similar issues have been reported on RX 580 cards, although I have not personally tested those cards. The exact cause and whether the game applied the custom file were not independently verified.

## Dear Infold, please make this repository obsolete

I have already contacted the official Infinity Nikki support team, provided screenshots, documented the workaround, and suggested investigating whether the relevant graphics setting could be configured automatically on affected AMD Polaris GPUs, for example through a hardware-specific device profile.

Hopefully, the developers will fix the underlying issue so nobody needs this script anymore. That would be the best possible outcome for this project.

Official approval of the workaround has not yet been confirmed. This is not an official patch, and I cannot guarantee that using custom configuration files is permitted or that it is free of account risk.

## What the workaround does

No DLLs, no questionable executables, no dark magic. Just a separate `Engine.ini` containing exactly one graphics override:

```ini
[SystemSettings]
r.OIT.SortedPixels.Layers=0
```

This community-documented override is intended to avoid the problematic order-independent transparency (OIT) rendering path. The exact semantics of this variable in Infold's customized renderer are not publicly confirmed. Other transparency effects may look different.

The file is placed in the detected game configuration folder. Typical layouts:

```text
Steam:      <SteamLibrary>\steamapps\common\Infinity Nikki\InfinityNikki\X6Game\Saved\Config\Windows\Engine.ini
Epic:       <InstallRoot>\InfinityNikkiEpicLauncher\InfinityNikkiEpic\X6Game\Saved\Config\Windows\Engine.ini
Standalone: <InstallRoot>\InfinityNikkiGlobal Launcher\InfinityNikkiGlobal\X6Game\Saved\Config\Windows\Engine.ini
```

These layouts are examples; custom launcher names and install locations can vary. The Steam workaround was personally tested on RX 480; automatic detection and the workaround on Epic and standalone installations have not yet been tested on real installations.

It is marked read-only to prevent ordinary overwrites. This attribute is not a security boundary: the game or launcher could still replace or ignore the file.

## Requirements

- Windows with PowerShell 5.1 or later.
- Infinity Nikki installed through Steam, Epic Games Store, or the standalone launcher, and launched at least once.
- Write access to the game's configuration folder.
- Close the game and its launcher before installing or uninstalling.

## Usage (your unpaid IT department is here to help)

Download the script from this repository, open PowerShell in its directory, and inspect its contents before running it. If Windows marks a trusted downloaded script as blocked, you can use `Unblock-File -LiteralPath .\Fix-InfinityNikki.ps1` after reviewing it. No persistent execution-policy changes are required.

### Check installation (default, no changes)

```powershell
.\Fix-InfinityNikki.ps1 -Action Status
```

### Install

```powershell
.\Fix-InfinityNikki.ps1 -Action Install
```

The script discovers installations using:

| Distribution | Detection method |
| --- | --- |
| Steam | Registry, `libraryfolders.vdf`, and app manifest `3164330` |
| Epic Games Store | Epic `.item` manifests and `LauncherInstalled.dat` |
| Standalone Infold launcher | Windows uninstall registration (including custom launcher directories) and known directory names |

It also checks common installation directories on mounted drive-letter volumes. It does not recursively scan entire disks. Each candidate must contain an existing `GameUserSettings.ini` in its configuration directory. If several distinct installations match, the script stops and lists them instead of picking one at random.

If the launcher stores game data at a separate nonstandard path not exposed by these sources, use `-GamePath`.

If automatic detection fails, specify the game installation folder:

```powershell
.\Fix-InfinityNikki.ps1 -Action Install -GamePath 'D:\SteamLibrary\steamapps\common\Infinity Nikki'
```

Examples for Epic and standalone (replace paths as needed):

```powershell
.\Fix-InfinityNikki.ps1 -Action Install -GamePath 'D:\Epic Games\InfinityNikkiEpicLauncher'
.\Fix-InfinityNikki.ps1 -Action Install -GamePath 'D:\Games\InfinityNikkiGlobal Launcher'
```

The inner `InfinityNikki`, `InfinityNikkiEpic` or `InfinityNikkiGlobal` folder, `X6Game` folder, or the actual `Saved\Config\Windows` folder is also accepted. Use `-GamePath` with any action if multiple installations are detected. In the standalone/Epic Infold launcher, use the arrow next to Start Game and choose Open Installation Location if needed.

### Preview changes

```powershell
.\Fix-InfinityNikki.ps1 -Action Install -WhatIf
```

### Remove the workaround

```powershell
.\Fix-InfinityNikki.ps1 -Action Uninstall
```

Uninstall removes only an `Engine.ini` whose contents match this standalone workaround, including one created manually. It refuses to delete a file containing additional settings or different data. No other configuration file is removed or restored because none is edited.

## Safety and scope

- No executable, DLL, game asset, or existing unrelated configuration is patched.
- `GameUserSettings.ini` and `GameUserSettings_bak.ini` are never edited, decrypted, or removed.
- No memory access, injection, network manipulation, or anti-cheat bypass is performed.
- Existing unrelated `Engine.ini` files are left untouched. Re-running Install on the matching file is safe and only ensures the read-only attribute is set.
- No background service, scheduled task, or automatic reapplication is installed.
- The utility does not disable or circumvent the game's anti-cheat. I tried Microsoft Sysinternals Process Monitor to check whether the INI was being read, and the game immediately closed. I suspect the anti-cheat objected, but I cannot confirm that. Do not repeat this test with the game running. I also explained this incident to official support. Getting my girlfriend's account banned while trying to fix her hair would be a spectacularly bad career move.

## Troubleshooting

If the issue persists, check the script's status, restart the game, and compare the same hairstyle and outfit under the same graphics settings. A matching file on disk does not prove that the game applies the override. If an update removes the file or changes the rendering behavior, do not assume that reapplying it is safe or effective.

If other rendering artifacts appear or the game fails to start, close it and run Uninstall. Try the in-game low rendering/scene detail or texture settings as an alternative and contact official support.

## References and credits

- [Community Unreal Engine CVar tweaks (source of the transparency override)](https://gist.github.com/DiceTsuki/e3ee44aeecc0daeb2c05f5f9d75aacfd)
- [PCGamingWiki – Infinity Nikki](https://www.pcgamingwiki.com/wiki/Infinity_Nikki)
- [Community documentation of Epic and standalone directory layouts](https://steamcommunity.com/sharedfiles/filedetails/?id=3473783790)
- [Epic documentation on launcher installation manifests](https://dev.epicgames.com/documentation/unreal-engine/multiple-launcher-unreal-engine-installs)
- [Infinity Nikki official support](https://support-infinitynikki.infoldgames.com/)

This independent project is not affiliated with or endorsed by Infold Games, Papergames, AMD, Valve, or Epic Games.

**Happy styling, and may your hair finally render in the correct order.**
