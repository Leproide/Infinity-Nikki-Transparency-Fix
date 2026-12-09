# Infinity Nikki – AMD Polaris Transparency Fix

[English](#english) | [Italiano](#italiano)

## English

An unofficial PowerShell workaround for broken hair and clothing transparency in Infinity Nikki on Windows (Steam, Epic Games Store, and the standalone Infold launcher). Now with a simple graphical interface: no terminal knowledge required, no compiled EXE. Version 1.3.0 supports English and Italian in the GUI, CLI and batch launcher.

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

These layouts are examples; custom launcher names and install locations can vary. The Steam workaround was personally tested on RX 480. A community tester with the standalone launcher confirmed automatic detection, status, installation and removal on a real installation. They use an RTX 2080 Ti and have never experienced the rendering bug, so this is not confirmation of the visual fix on standalone. Epic detection is implemented but has not yet been confirmed on a real installation.

It is marked read-only to prevent ordinary overwrites. This attribute is not a security boundary: the game or launcher could still replace or ignore the file.

## Requirements

- Windows with PowerShell 5.1 or later.
- Infinity Nikki installed through Steam, Epic Games Store, or the standalone launcher, and launched at least once.
- Write access to the game's configuration folder.
- Close the game and its launcher before installing or uninstalling.

## Quick start — no PowerShell knowledge required

If you know how to download a ZIP and double-click a file, congratulations: you are now qualified for emergency magical-dress technical support.

### 1. Download the complete package

- Open the [latest GitHub release](https://github.com/Leproide/Infinity-Nikki-Transparency-Fix/releases/latest).
- Under **Assets**, download the ZIP named `Infinity-Nikki-Transparency-Fix-v1.3.0.zip` (or the equivalent ZIP for a newer release). If the release package is unavailable, use **Code → Download ZIP** on the repository page instead.
- Right-click the ZIP in your Downloads folder, select **Extract All...**, then **Extract**. Do not run files directly inside the ZIP preview.
- Open the extracted folder. If there is another folder inside, open that too. You should see all four files listed below. Keep them together.

| File | What it is for |
| --- | --- |
| `Start-Fix.bat` | **Double-click this to open the tool.** |
| `Fix-InfinityNikki-GUI.ps1` | The graphical interface. Leave it in the same folder. |
| `Fix-InfinityNikki.ps1` | The actual fix; also usable from PowerShell. |
| `README.md` | These instructions. |

Windows sometimes hides file extensions. In that case, the launcher may simply appear as `Start-Fix`, with the type **Windows Batch File**. To show extensions in Windows 11, open File Explorer and choose **View → Show → File name extensions**. In Windows 10, use the **View** tab and check **File name extensions**.

### 2. Open the tool

1. If you have never launched Infinity Nikki on this PC, launch it once normally, then close it.
2. Close Infinity Nikki **and its launcher**. If the launcher is still in the system tray near the clock, exit it there as well.
3. Double-click `Start-Fix.bat`.
4. If Windows has marked the two PowerShell scripts as downloaded from the Internet, the launcher will explain this and ask whether you trust them. You can right-click each `.ps1` file and open it in Notepad to inspect its code. Press **Y** (or **S** on the Italian launcher) to remove the download marker from those two scripts only, or **N** to cancel. No permanent execution-policy setting is changed.
5. The graphical window should appear and automatically check for an installation. A console window may remain open in the background; this is normal. Leave it open until you close the tool.

Only run software you trust. If Windows or your antivirus displays a security warning, review it rather than blindly dismissing it. Do not disable your antivirus or the game's anti-cheat. The batch launcher uses a process-only `RemoteSigned` policy; an enforced organizational Group Policy can still prevent execution.

### GUI screenshot — English

![Infinity Nikki Transparency Fix v1.3.0 — English interface](screenshots/gui-en.png)

Actual screenshot of v1.3.0 running on Windows, showing automatic Steam installation detection and the status of an existing read-only workaround file.

### Language selection

The tool uses the Windows display language (`Get-UICulture`, not the regional format). Italian Windows uses Italian; every other language falls back to English. Use the English / Italiano selector at the top right of the GUI to change the language immediately. This choice lasts until you close the tool; the next launch uses the Windows display language again. Native Windows dialog buttons and system errors may still use the OS language.

To force a language at startup, open a terminal in the extracted folder and use `Start-Fix.bat en` or `Start-Fix.bat it`. You can also use `-Language en`, `-Language it`, or `-Language Auto` with either PowerShell script.

### 3. Fix the hair

1. Read the unofficial-workaround warning. Infold has not yet confirmed that using it is permitted or free of account risk. If you prefer to avoid that risk, use the in-game graphics settings or contact support instead.
2. Leave the game-folder field empty if automatic detection succeeded.
3. Click **Install fix** and confirm the warning only if you wish to proceed.
4. Wait for `Workaround present and marked read-only.` in the activity area.
5. Close the tool and start Infinity Nikki normally through your usual launcher.
6. Check the same hairstyle and outfit that previously looked broken.

That's it. No terminal commands, no executable installers, no computer science degree. Your stylist can go back to styling.

### 4. Check or undo the fix

- **Check status**: checks whether the expected configuration file exists. It does not change anything or prove the game loads the file.
- **Remove fix**: close Infinity Nikki and its launcher first, then reopen the tool, click this button and confirm. The tool removes only a matching workaround file and leaves other configuration files alone.
- **Auto detect**: clears the manual path and checks again automatically.
- **Browse...**: lets you select the game folder manually if automatic detection fails or finds multiple installations.

If the tool cannot find the game, do not select your Downloads folder. Select the folder where Infinity Nikki is actually installed. Steam users can find it through **Library → right-click Infinity Nikki → Manage → Browse local files**. For Epic or the standalone launcher, use the game's installation-location option where available. Select the folder containing `X6Game` (or its parent game/launcher folder), click **OK**, and retry. The tool also accepts the `X6Game` folder or the actual `Saved\Config\Windows` directory.

If the activity area reports that an existing `Engine.ini` has different contents, stop: the utility deliberately refuses to overwrite or delete someone else's settings.

### Compatibility and testing

| Distribution | Detection / script | Visual workaround |
| --- | --- | --- |
| Steam | Previously tested | Reported working on RX 480 8 GB |
| Standalone Infold launcher | Confirmed by a community tester | Not yet independently confirmed on affected hardware |
| Epic Games Store | Implemented, awaiting real-world confirmation | Not yet confirmed |

The graphical interface is a front end for the same CLI. Version 1.3.0 has been tested on Windows with both English and Italian interfaces, including Steam auto-detection and the localized status output. The screenshots above show the actual tool. Full regression testing of all actions in both languages and real-world Epic installation testing remain outstanding. Feedback is welcome, especially from players with affected GPUs and Epic installations.

## Advanced usage (PowerShell CLI)

If you prefer the terminal, open the extracted folder in File Explorer, click the address bar, type `powershell`, and press Enter. Review the script before running it. If you trust the downloaded script and Windows has blocked it, run:

```powershell
Unblock-File -LiteralPath .\Fix-InfinityNikki.ps1
```

If your local policy is Restricted, you can start a separate PowerShell process with `-ExecutionPolicy RemoteSigned` for this session only, or use `Start-Fix.bat`. Do not change a system-wide execution policy or override an enforced policy just for this workaround.

### Check installation (default, no changes)

```powershell
.\Fix-InfinityNikki.ps1 -Action Status
```

To force English or Italian regardless of Windows settings:

```powershell
.\Fix-InfinityNikki.ps1 -Action Status -Language en
.\Fix-InfinityNikki.ps1 -Action Status -Language it
```

The default `-Language Auto` selects the Windows display language.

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

**I double-clicked the batch file and nothing happened:** extract the complete ZIP first, keep the files together, and check the console for an error. If your PC blocks PowerShell through an organizational policy, do not bypass it. Contact your administrator or use the in-game settings.

**The tool says to close the game or launcher:** close both and check the notification area near the clock for a launcher icon. Then retry. The script does not forcibly kill processes.

**Access denied:** the game directory may not be writable by your account. Do not take ownership of Windows or game folders or disable protection. If you own the PC and understand the permissions, you may need to run the batch file as administrator; otherwise contact the administrator.

**I want to report a problem:** copy the activity text and include your launcher, GPU model and relevant error. Remove personal usernames, account IDs or other private information before posting publicly.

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


---

## Italiano

Workaround PowerShell non ufficiale per i problemi di trasparenza di capelli e vestiti in Infinity Nikki su Windows (Steam, Epic Games Store e launcher Infold). Dalla v1.3.0, interfaccia grafica, launcher e messaggi dello script sono disponibili in italiano e inglese. Nessun EXE compilato e nessuna conoscenza di PowerShell richiesta per la GUI.

*Perché evidentemente essere un sistemista significa anche fornire assistenza tecnica di emergenza per vestiti magici.*

> [!WARNING]
> Questo non è un aggiornamento ufficiale Infold. Non è stato confermato che l'uso del workaround sia consentito o privo di rischi per l'account. Chiedi conferma all'assistenza ufficiale prima di utilizzarlo. Se preferisci evitare questo rischio, prova le impostazioni grafiche del gioco.

### Come sono diventato per sbaglio il supporto tecnico di Infinity Nikki

La mia ragazza giocava tranquillamente quando la sua AMD Radeon RX 480 8 GB ha deciso che la profondità di capelli e vestiti trasparenti fosse un'opinione. Alcuni tessuti venivano renderizzati davanti ai capelli, anziché dietro.

Naturalmente, da sistemista, sono stato arruolato nell'assistenza tecnica non retribuita. Ho trovato un workaround documentato dalla community che ha risolto il difetto visibile sulla sua RX 480 con la versione Steam 3.0 (dicembre 2026), senza abbassare l'intero preset grafico. Sono stati segnalati problemi analoghi anche su RX 580, ma non le ho testate personalmente. Non ho verificato in modo indipendente il caricamento del file o la causa esatta del difetto.

[Guarda gli screenshot del bug su Imgur](https://imgur.com/a/kCWYnw8).

Ho già informato l'assistenza ufficiale di Infold, fornendo screenshot, workaround e il suggerimento di valutare un profilo grafico specifico per le GPU AMD Polaris interessate. Spero che gli sviluppatori risolvano il bug e rendano questo repository completamente inutile. Sarebbe il miglior risultato possibile.

### Cosa fa il fix

Crea un file separato `Engine.ini`, in sola lettura, con questo unico parametro:

```ini
[SystemSettings]
r.OIT.SortedPixels.Layers=0
```

Il parametro è pensato per evitare il percorso problematico di rendering delle trasparenze (OIT). La sua semantica esatta nel renderer personalizzato di Infold non è confermata pubblicamente. Altri effetti trasparenti potrebbero cambiare. Il file viene scritto in `X6Game\Saved\Config\Windows` all'interno dell'installazione individuata. La sola lettura impedisce le normali sovrascritture, ma non impedisce al gioco di sostituire o ignorare il file.

### Requisiti

- Windows con PowerShell 5.1 o successivo.
- Infinity Nikki installato tramite Steam, Epic o launcher ufficiale e avviato almeno una volta.
- Permessi di scrittura nella cartella del gioco.
- Gioco e relativo launcher chiusi durante l'installazione o rimozione del fix.

### Guida passo per passo: non serve PowerShell

Se sai scaricare uno ZIP e fare doppio clic su un file, congratulazioni: sei ufficialmente qualificato per l'assistenza tecnica di emergenza ai vestiti magici.

#### 1. Scarica ed estrai tutto

1. Apri la [pagina dell'ultima release](https://github.com/Leproide/Infinity-Nikki-Transparency-Fix/releases/latest).
2. Nella sezione **Assets**, scarica `Infinity-Nikki-Transparency-Fix-v1.3.0.zip` (oppure lo ZIP della versione più recente). In alternativa, dalla pagina del repository: **Code → Download ZIP**.
3. Apri la cartella Download di Windows. Fai clic destro sullo ZIP, scegli **Estrai tutto...**, quindi **Estrai**.
4. Apri la cartella estratta (anche l'eventuale sottocartella). Non avviare i file dall'anteprima dello ZIP e non spostarli separatamente.

| File | A cosa serve |
| --- | --- |
| `Start-Fix.bat` | **Fai doppio clic su questo file.** |
| `Fix-InfinityNikki-GUI.ps1` | Interfaccia grafica. |
| `Fix-InfinityNikki.ps1` | Script del fix, utilizzabile anche da terminale. |
| `README.md` | Istruzioni. |

Se Windows nasconde le estensioni, vedrai solo `Start-Fix` con tipo **File batch di Windows**. Per mostrare le estensioni: in Esplora file su Windows 11 scegli **Visualizza → Mostra → Estensioni nomi file**; su Windows 10 usa la scheda **Visualizza** e abilita le estensioni.

#### 2. Avvia il programma

1. Se non hai mai avviato il gioco, aprilo una volta e chiudilo.
2. Chiudi Infinity Nikki e il suo launcher. Controlla anche le icone vicino all'orologio: se il launcher è ancora aperto, esci da lì.
3. Fai doppio clic su `Start-Fix.bat`.
4. Se Windows ha bloccato i due script PowerShell perché scaricati da Internet, il programma ti chiederà conferma. Puoi controllarli aprendoli con Blocco note. Se ti fidi, premi **S** (o **Y** se il launcher è in inglese) per sbloccare solo quei due script; **N** per annullare. Non viene modificata la policy permanente di PowerShell.
5. Apparirà la finestra grafica, con il rilevamento automatico. Se resta aperta anche una finestra del terminale, è normale: lasciala aperta fino alla chiusura del tool.

Esegui solo software di cui ti fidi. Non disabilitare antivirus o anti-cheat e non aggirare policy imposte dal tuo amministratore.

#### Screenshot della GUI — Italiano

![Infinity Nikki Transparency Fix v1.3.0 — Interfaccia italiana](screenshots/gui-it.png)

Screenshot reale della v1.3.0 su Windows: rilevamento automatico dell’installazione Steam e verifica dello stato del file del fix in sola lettura.

#### 3. Lingua dell'interfaccia

La lingua viene rilevata automaticamente dalla lingua di visualizzazione di Windows (`Get-UICulture`), non dal formato di data e ora. Windows in italiano: italiano. Tutte le altre lingue: inglese. In alto a destra puoi passare da **English** a **Italiano** immediatamente. Alla successiva apertura verrà riletta la lingua del PC.

I pulsanti nativi delle finestre di Windows e gli errori di sistema possono restare nella lingua del sistema operativo. Per forzare la lingua all'avvio da terminale: `Start-Fix.bat it` oppure `Start-Fix.bat en`.

#### 4. Installa il fix

1. Leggi l'avviso: il fix non è ufficiale e l'autorizzazione di Infold non è confermata. Se non vuoi correre rischi per l'account, non procedere e contatta l'assistenza.
2. Se il gioco è stato individuato automaticamente, lascia vuota la casella del percorso.
3. Premi **Installa fix** e conferma solo se desideri procedere.
4. Attendi il messaggio `Fix presente e impostato in sola lettura.` nell'area attività.
5. Chiudi il programma e avvia Infinity Nikki dal launcher abituale.
6. Controlla la stessa acconciatura e lo stesso vestito che mostravano il difetto.

Fine. Non occorre imparare PowerShell per sistemare i capelli di Nikki.

#### 5. Verifica o annulla il fix

- **Verifica stato**: controlla se il file previsto è presente, senza modifiche. Non dimostra che il gioco lo carichi.
- **Rimuovi fix**: chiudi prima gioco e launcher, riapri il tool e conferma. Verrà rimosso solo un `Engine.ini` con contenuto corrispondente al workaround.
- **Rileva gioco**: cancella il percorso manuale e ripete il rilevamento automatico.
- **Sfoglia...**: seleziona manualmente la cartella d'installazione se il rilevamento fallisce o trova più installazioni.

Non selezionare la cartella Download. Su Steam: **Libreria → clic destro su Infinity Nikki → Gestisci → Sfoglia i file locali**. Su Epic o Infold cerca l'opzione per aprire il percorso d'installazione. Seleziona la cartella contenente `X6Game`, la cartella del gioco/launcher, `X6Game` stessa oppure `Saved\Config\Windows`.

Se esiste un `Engine.ini` con contenuti differenti, il programma si rifiuta di sovrascriverlo o cancellarlo. Non eliminare impostazioni altrui per forzare il fix.

### Compatibilità e test

| Installazione | Rilevamento / script | Fix grafico |
| --- | --- | --- |
| Steam | Testato in precedenza | Funzionamento riscontrato su RX 480 8 GB |
| Launcher Infold | Confermato da una persona della community | Non verificato su GPU con il bug |
| Epic Games Store | Implementato, in attesa di test reale | Non confermato |

La persona che ha testato il launcher standalone possiede una RTX 2080 Ti e non riscontra il bug, quindi non può confermare la correzione visiva. La GUI v1.3.0 è stata verificata su Windows in entrambe le lingue, con rilevamento automatico di Steam e messaggi di stato localizzati, come mostrato negli screenshot. Restano da verificare tutte le altre operazioni in entrambe le lingue e un’installazione reale Epic.

### Utilizzo avanzato: PowerShell

Apri la cartella estratta in Esplora file, scrivi `powershell` nella barra degli indirizzi e premi Invio. Controlla il codice e, solo se ti fidi e Windows ha bloccato il file, esegui:

```powershell
Unblock-File -LiteralPath .\Fix-InfinityNikki.ps1
```

Comandi:

```powershell
.\Fix-InfinityNikki.ps1 -Action Status
.\Fix-InfinityNikki.ps1 -Action Install
.\Fix-InfinityNikki.ps1 -Action Uninstall
.\Fix-InfinityNikki.ps1 -Action Install -WhatIf
```

Lingua manuale:

```powershell
.\Fix-InfinityNikki.ps1 -Action Status -Language it
.\Fix-InfinityNikki.ps1 -Action Status -Language en
```

Il valore predefinito `-Language Auto` usa la lingua di visualizzazione di Windows. Anche `Fix-InfinityNikki-GUI.ps1` accetta il parametro `-Language`.

Percorso manuale, valido con tutte le azioni:

```powershell
.\Fix-InfinityNikki.ps1 -Action Install -GamePath 'D:\SteamLibrary\steamapps\common\Infinity Nikki'
```

Il rilevamento usa registro e manifest Steam, manifest Epic e informazioni di disinstallazione di Windows e cartelle note per Infold. Controlla i percorsi comuni senza scansioni ricorsive di interi dischi. Richiede un `GameUserSettings.ini` esistente nella cartella di configurazione. Se trova più installazioni si ferma e chiede di indicare il percorso.

### Sicurezza e limiti

- Non modifica eseguibili, DLL, asset, file di configurazione estranei o i file cifrati `GameUserSettings.ini` e `GameUserSettings_bak.ini`.
- Non usa iniezione, accesso alla memoria, manipolazione della rete, servizi in background o bypass dell'anti-cheat.
- Non modifica permanentemente l'Execution Policy. La modalità `RemoteSigned` del launcher si applica al processo corrente; eventuali Group Policy prevalgono.
- L'installazione ripetuta assicura la sola lettura al file corrispondente. La rimozione cancella soltanto un file con lo stesso contenuto, anche se creato manualmente.
- Durante le prove Microsoft Sysinternals Process Monitor ha fatto chiudere il gioco. Sospetto un intervento dell'anti-cheat, ma non posso confermarlo. Ho spiegato l'accaduto all'assistenza. Non ripetere quel test a gioco aperto: farmi bannare l'account della mia ragazza mentre cercavo di sistemarle i capelli sarebbe una mossa di carriera spettacolarmente stupida.

### Risoluzione dei problemi

- **Non succede niente:** estrai tutto lo ZIP, mantieni i quattro file insieme e controlla i messaggi del terminale. Se una policy aziendale blocca PowerShell, non aggirarla.
- **Chiudi gioco e launcher:** esci da entrambi, controllando anche l'area notifiche. Lo script non termina forzatamente i processi.
- **Accesso negato:** verifica i permessi della cartella del gioco. Non disattivare protezioni e non modificare alla cieca le ACL. Solo se sei proprietario del PC e comprendi le implicazioni, valuta l'avvio del batch come amministratore.
- **Il bug rimane:** verifica lo stato del file e riprova dopo aver riavviato il gioco con stesso vestito e acconciatura. Un file presente non garantisce che venga caricato. Se appaiono nuovi difetti grafici o il gioco non parte, rimuovi il fix. Prova le impostazioni grafiche integrate (rendering, dettagli scena o texture bassi) e contatta l'assistenza.
- **Vuoi segnalare un problema:** copia l'area attività e indica launcher, GPU ed errore. Elimina nomi utente, ID account e dati personali prima di pubblicare.

### Riferimenti e crediti

- [Tweak Unreal Engine della community, fonte del parametro](https://gist.github.com/DiceTsuki/e3ee44aeecc0daeb2c05f5f9d75aacfd)
- [PCGamingWiki – Infinity Nikki](https://www.pcgamingwiki.com/wiki/Infinity_Nikki)
- [Percorsi Epic e standalone documentati dalla community](https://steamcommunity.com/sharedfiles/filedetails/?id=3473783790)
- [Documentazione Epic sui manifest](https://dev.epicgames.com/documentation/unreal-engine/multiple-launcher-unreal-engine-installs)
- [Assistenza ufficiale Infinity Nikki](https://support-infinitynikki.infoldgames.com/)

Progetto indipendente, non affiliato né approvato da Infold Games, Papergames, AMD, Valve o Epic Games.

**Buono styling, e che i vostri capelli vengano finalmente renderizzati nell'ordine corretto.**
