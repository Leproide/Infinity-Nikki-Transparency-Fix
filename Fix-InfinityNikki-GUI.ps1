#Requires -Version 5.1
# Windows Forms front end for the same inspectable PowerShell CLI.
[CmdletBinding()]
param([string]$GamePath, [ValidateSet('Auto','en','it')][string]$Language = 'Auto')
$ErrorActionPreference = 'Stop'
if ($Language -eq 'Auto') {
    $Language = if ((Get-UICulture).TwoLetterISOLanguageName -eq 'it') { 'it' } else { 'en' }
}
function Get-FixText([string]$English, [string]$Italian) {
    if ($script:Language -eq 'it') { return $Italian }
    return $English
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$cli = Join-Path $PSScriptRoot 'Fix-InfinityNikki.ps1'
if (-not (Test-Path -LiteralPath $cli -PathType Leaf)) {
    [void][System.Windows.Forms.MessageBox]::Show((Get-FixText 'Extract all files from the ZIP into the same folder.' 'Estrai tutti i file dello ZIP nella stessa cartella.'), (Get-FixText 'Missing script' 'Script mancante'), 'OK', 'Error')
    exit 1
}
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Infinity Nikki Transparency Fix - v1.3.0'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object System.Drawing.Size(880, 550)
$form.MinimumSize = New-Object System.Drawing.Size(900, 590)
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$form.AutoScaleMode = 'Dpi'

# Table layout keeps the main buttons and output usable when resized.
$layout = New-Object System.Windows.Forms.TableLayoutPanel
$layout.Dock = 'Fill'
$layout.Padding = New-Object System.Windows.Forms.Padding(16)
$layout.ColumnCount = 1
$layout.RowCount = 7
[void]$layout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
foreach ($height in @(45, 80, 30, 45, 50, 25)) {
    [void]$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', $height)))
}
[void]$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 100)))
$form.Controls.Add($layout)

$heading = New-Object System.Windows.Forms.Label

$heading.Font = New-Object System.Drawing.Font('Segoe UI', 17, [System.Drawing.FontStyle]::Bold)
$heading.Dock = 'Fill'
$header = New-Object System.Windows.Forms.TableLayoutPanel
$header.Dock = 'Fill'
$header.ColumnCount = 2
$header.RowCount = 1
[void]$header.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
[void]$header.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 130)))
$languageBox = New-Object System.Windows.Forms.ComboBox
$languageBox.DropDownStyle = 'DropDownList'
$languageBox.Dock = 'Fill'
[void]$languageBox.Items.Add('English')
[void]$languageBox.Items.Add('Italiano')
$languageBox.SelectedIndex = if ($Language -eq 'it') { 1 } else { 0 }
$header.Controls.Add($heading, 0, 0)
$header.Controls.Add($languageBox, 1, 0)
$layout.Controls.Add($header, 0, 0)
$notice = New-Object System.Windows.Forms.Label

$notice.Dock = 'Fill'
$layout.Controls.Add($notice, 0, 1)
$pathLabel = New-Object System.Windows.Forms.Label

$pathLabel.Dock = 'Fill'
$layout.Controls.Add($pathLabel, 0, 2)

$pathRow = New-Object System.Windows.Forms.TableLayoutPanel
$pathRow.Dock = 'Fill'
$pathRow.ColumnCount = 3
$pathRow.RowCount = 1
[void]$pathRow.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
[void]$pathRow.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 130)))
[void]$pathRow.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 130)))
$pathBox = New-Object System.Windows.Forms.TextBox
$pathBox.Dock = 'Fill'
$pathBox.Text = $GamePath
$browse = New-Object System.Windows.Forms.Button

$browse.Dock = 'Fill'
$auto = New-Object System.Windows.Forms.Button

$auto.Dock = 'Fill'
$pathRow.Controls.Add($pathBox, 0, 0)
$pathRow.Controls.Add($browse, 1, 0)
$pathRow.Controls.Add($auto, 2, 0)
$layout.Controls.Add($pathRow, 0, 3)

$buttons = New-Object System.Windows.Forms.TableLayoutPanel
$buttons.Dock = 'Fill'
$buttons.ColumnCount = 3
$buttons.RowCount = 1
foreach ($i in 1..3) { [void]$buttons.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 33.3333))) }
$install = New-Object System.Windows.Forms.Button

$install.Dock = 'Fill'
$install.Font = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
$status = New-Object System.Windows.Forms.Button

$status.Dock = 'Fill'
$remove = New-Object System.Windows.Forms.Button

$remove.Dock = 'Fill'
$buttons.Controls.Add($install, 0, 0)
$buttons.Controls.Add($status, 1, 0)
$buttons.Controls.Add($remove, 2, 0)
$layout.Controls.Add($buttons, 0, 4)

$resultLabel = New-Object System.Windows.Forms.Label

$resultLabel.Dock = 'Fill'
$layout.Controls.Add($resultLabel, 0, 5)
$output = New-Object System.Windows.Forms.TextBox
$output.Multiline = $true
$output.ReadOnly = $true
$output.ScrollBars = 'Both'
$output.WordWrap = $true
$output.Dock = 'Fill'
$layout.Controls.Add($output, 0, 6)
$controls = @($install, $status, $remove, $browse, $auto, $pathBox, $languageBox)

function Update-Language {
    $form.Text = (Get-FixText 'Infinity Nikki Transparency Fix - v1.3.0' 'Infinity Nikki - Fix trasparenze - v1.3.0')
    $heading.Text = (Get-FixText 'Infinity Nikki - Hair & Transparency Fix' 'Infinity Nikki - Fix capelli e trasparenze')
    $notice.Text = (Get-FixText "Unofficial graphics workaround. Infold has not confirmed permission or account safety.`r`nClose Infinity Nikki and its launcher before installing or removing the fix." "Workaround grafico non ufficiale. Infold non ha confermato autorizzazione o sicurezza dell'account.`r`nChiudi Infinity Nikki e il suo launcher prima di installare o rimuovere il fix.")
    $pathLabel.Text = (Get-FixText 'Game folder (leave empty for automatic detection):' 'Cartella del gioco (lascia vuoto per il rilevamento automatico):')
    $browse.Text = (Get-FixText 'Browse...' 'Sfoglia...')
    $auto.Text = (Get-FixText 'Auto detect' 'Rileva gioco')
    $install.Text = (Get-FixText 'Install fix' 'Installa fix')
    $status.Text = (Get-FixText 'Check status' 'Verifica stato')
    $remove.Text = (Get-FixText 'Remove fix' 'Rimuovi fix')
    $resultLabel.Text = (Get-FixText 'Activity / result (copyable):' 'Attività / risultato (copiabile):')
}
Update-Language

function Invoke-FixAction {
    param([ValidateSet('Install','Status','Uninstall')][string]$Action)
    if ($Action -eq 'Install') {
        $answer = [System.Windows.Forms.MessageBox]::Show(
            (Get-FixText "This is an unofficial workaround. Infold has not confirmed that it is permitted or free of account risk.`r`n`r`nClose the game and its launcher first. Continue?" "Questo è un workaround non ufficiale. Infold non ha confermato che sia consentito o privo di rischi per l'account.`r`n`r`nChiudi prima il gioco e il launcher. Continuare?"),
            (Get-FixText 'Install unofficial fix' 'Installa fix non ufficiale'), 'YesNo', 'Warning', 'Button2')
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    }
    if ($Action -eq 'Uninstall') {
        $answer = [System.Windows.Forms.MessageBox]::Show(
            (Get-FixText 'Remove the matching Engine.ini and restore the original graphics behavior? Close the game and its launcher first.' 'Rimuovere Engine.ini corrispondente e ripristinare il comportamento grafico originale? Chiudi prima il gioco e il launcher.'),
            (Get-FixText 'Remove fix' 'Rimuovi fix'), 'YesNo', 'Question', 'Button2')
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    }
    foreach ($control in $controls) { $control.Enabled = $false }
    $form.UseWaitCursor = $true
    $actionLabel = switch ($Action) {
        'Install' { Get-FixText 'Install' 'Installazione' }
        'Status' { Get-FixText 'Status' 'Verifica stato' }
        'Uninstall' { Get-FixText 'Uninstall' 'Rimozione' }
    }
    $output.Text = (Get-FixText "Running $actionLabel ...`r`n" "$actionLabel in corso ...`r`n")
    $form.Refresh()
    try {
        $params = @{ Action = $Action; Language = $script:Language; ErrorAction = 'Stop' }
        if (-not [string]::IsNullOrWhiteSpace($pathBox.Text)) { $params.GamePath = $pathBox.Text.Trim().Trim('"') }
        # Invoke the same CLI in this process, without evaluating user input as code.
        & $cli @params *>&1 | ForEach-Object {
            $output.AppendText($_.ToString() + "`r`n")
        }
        if ($Action -eq 'Install') {
            $output.AppendText((Get-FixText "`r`nDone. Open Infinity Nikki normally and check the same outfit and hairstyle.`r`n" "`r`nOperazione completata. Avvia Infinity Nikki normalmente e controlla lo stesso vestito e la stessa acconciatura.`r`n"))
        } elseif ($Action -eq 'Uninstall') {
            $output.AppendText((Get-FixText "`r`nDone. No other game configuration files were changed.`r`n" "`r`nOperazione completata. Nessun altro file di configurazione è stato modificato.`r`n"))
        }
    } catch {
        $output.AppendText((Get-FixText "`r`nERROR: " "`r`nERRORE: ") + $_.Exception.Message + "`r`n")
        $output.AppendText((Get-FixText "Close the game and launcher, check the selected folder, and try again. See README for help.`r`n" "Chiudi il gioco e il launcher, verifica la cartella selezionata e riprova. Consulta il README.`r`n"))
        [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message, (Get-FixText 'Action failed - see activity log' 'Operazione fallita - consulta il registro'), 'OK', 'Error')
    } finally {
        $form.UseWaitCursor = $false
        foreach ($control in $controls) { $control.Enabled = $true }
    }
}
$browse.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = (Get-FixText 'Select your Infinity Nikki installation folder (not the Downloads folder).' 'Seleziona la cartella di installazione di Infinity Nikki (non la cartella Download).')
    $dialog.ShowNewFolderButton = $false
    try {
        if ($dialog.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) { $pathBox.Text = $dialog.SelectedPath; Invoke-FixAction Status }
    } finally { $dialog.Dispose() }
})
$auto.Add_Click({ $pathBox.Clear(); Invoke-FixAction Status })
$install.Add_Click({ Invoke-FixAction Install })
$status.Add_Click({ Invoke-FixAction Status })
$remove.Add_Click({ Invoke-FixAction Uninstall })
$languageBox.Add_SelectedIndexChanged({
    $script:Language = if ($languageBox.SelectedIndex -eq 1) { 'it' } else { 'en' }
    Update-Language
    Invoke-FixAction Status
})
$form.Add_Shown({ Invoke-FixAction Status })
try { [void]$form.ShowDialog() } finally { $form.Dispose() }
