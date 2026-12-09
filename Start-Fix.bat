@echo off
setlocal
cd /d "%~dp0"
set "NIKKI_FIX_ROOT=%~dp0"
set "NIKKI_FIX_LANG=en"
rem Use Windows display language, not regional format. Default to English.
powershell.exe -NoProfile -Command "if ((Get-UICulture).TwoLetterISOLanguageName -eq 'it') { exit 20 }; exit 0"
if "%errorlevel%"=="20" set "NIKKI_FIX_LANG=it"
rem Optional explicit language: Start-Fix.bat it or Start-Fix.bat en
if /i "%~1"=="it" set "NIKKI_FIX_LANG=it"
if /i "%~1"=="en" set "NIKKI_FIX_LANG=en"
title Infinity Nikki Transparency Fix
if not exist "%~dp0Fix-InfinityNikki.ps1" goto missing
if not exist "%~dp0Fix-InfinityNikki-GUI.ps1" goto missing
rem Only check the two local scripts for the Windows download marker.
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; foreach($name in @('Fix-InfinityNikki.ps1','Fix-InfinityNikki-GUI.ps1')) { if(Get-Item -LiteralPath (Join-Path $env:NIKKI_FIX_ROOT $name) -Stream Zone.Identifier -ErrorAction SilentlyContinue) { exit 10 } }; exit 0"
if errorlevel 11 goto failed
if errorlevel 10 goto blocked
if errorlevel 1 goto failed
goto launch
:blocked
echo.
if /i "%NIKKI_FIX_LANG%"=="it" goto blocked_it
echo Windows has marked these PowerShell files as downloaded from the Internet.
echo Review the two .ps1 files in Notepad before trusting them.
echo This will remove the download marker from these two files only.
echo It will NOT change your permanent PowerShell policy or disable antivirus.
choice /C YN /N /M "Trust these two scripts and continue? [Y/N] "
goto check_choice
:blocked_it
echo Windows ha contrassegnato questi file PowerShell come scaricati da Internet.
echo Controlla i due file .ps1 con Blocco note prima di eseguirli.
echo Verra rimosso il blocco di download solo da questi due file.
echo Non verranno modificate le policy permanenti di PowerShell ne disattivato l'antivirus.
choice /C SN /N /M "Ti fidi dei due script e vuoi continuare? [S/N] "
:check_choice
if not errorlevel 1 goto cancelled
if errorlevel 2 goto cancelled
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; foreach($name in @('Fix-InfinityNikki.ps1','Fix-InfinityNikki-GUI.ps1')) { Unblock-File -LiteralPath (Join-Path $env:NIKKI_FIX_ROOT $name) }"
if errorlevel 1 goto failed
:launch
rem RemoteSigned applies to this PowerShell process only. Group Policy still wins.
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File "%~dp0Fix-InfinityNikki-GUI.ps1" -Language %NIKKI_FIX_LANG%
if errorlevel 1 goto failed
exit /b 0
:missing
if /i "%NIKKI_FIX_LANG%"=="it" (
    echo Estrai tutti i file dello ZIP in una cartella, poi fai doppio clic su Start-Fix.bat.
) else (
    echo Please extract the entire ZIP into a folder, then double-click Start-Fix.bat.
)
goto failed
:cancelled
if /i "%NIKKI_FIX_LANG%"=="it" (
    echo Nessuna modifica effettuata al gioco.
) else (
    echo No changes made to the game.
)
exit /b 0
:failed
echo.
if /i "%NIKKI_FIX_LANG%"=="it" (
    echo Impossibile avviare lo strumento. Consulta il README.
    echo Non disattivare antivirus o anti-cheat per eseguire questo strumento.
) else (
    echo The tool could not start. See the README for troubleshooting.
    echo Do not disable antivirus or anti-cheat to run this tool.
)
pause
exit /b 1
