param(
    [string]$Animation,
    [string]$Python,
    [string]$CemuFolder,
    [switch]$BuildOnly,
    [switch]$ValidateGui
)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$RelativeMotion = 'hm\wp\wp03\mot\w03_00\w03_00.lmt'

function Find-World {
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    $libraries = @($steam)
    if ($steam -and (Test-Path "$steam/steamapps/libraryfolders.vdf")) {
        $libraries += [regex]::Matches((Get-Content "$steam/steamapps/libraryfolders.vdf" -Raw), '"path"\s+"([^"]+)"') |
            ForEach-Object { $_.Groups[1].Value.Replace('\\','\') }
    }
    foreach ($library in ($libraries | Where-Object { $_ } | Select-Object -Unique)) {
        $candidate = Join-Path $library 'steamapps/common/Monster Hunter World'
        if (Test-Path "$candidate/MonsterHunterWorld.exe") { return $candidate }
    }
}
function Find-Python {
    foreach ($name in @('py.exe','python.exe')) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command -and $command.Source -notlike '*WindowsApps*') { return $command.Source }
    }
}
function Select-File([string]$title,[string]$filter) {
    $dialog = New-Object Windows.Forms.OpenFileDialog
    $dialog.Title=$title; $dialog.Filter=$filter
    try { if ($dialog.ShowDialog() -eq 'OK') { return $dialog.FileName } } finally { $dialog.Dispose() }
}
function Select-Folder([string]$description) {
    $dialog = New-Object Windows.Forms.FolderBrowserDialog
    $dialog.Description = $description
    try { if ($dialog.ShowDialog() -eq 'OK') { return $dialog.SelectedPath } } finally { $dialog.Dispose() }
}
function Find-ExtractedMotion([string]$folder) {
    if (!$folder -or !(Test-Path -LiteralPath $folder -PathType Container)) { return }
    $direct = Join-Path $folder $RelativeMotion
    if (Test-Path -LiteralPath $direct -PathType Leaf) { return $direct }
    Get-ChildItem -LiteralPath $folder -Filter 'w03_00.lmt' -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName.EndsWith($RelativeMotion,[StringComparison]::OrdinalIgnoreCase) } |
        Select-Object -First 1 -ExpandProperty FullName
}
function Build-Pack([string]$motion,[string]$interpreter) {
    if (!(Test-Path -LiteralPath $motion -PathType Leaf)) { throw 'Choose your extracted w03_00.lmt first.' }
    if (!(Test-Path -LiteralPath $interpreter -PathType Leaf)) { throw 'Choose a Python interpreter first.' }
    $output = & $interpreter (Join-Path $Root 'build.py') $motion 2>&1
    if ($LASTEXITCODE -ne 0) { throw ("Build failed. Install NumPy for the selected Python and check the animation file.`n" + ($output -join "`n")) }
    $pack = Join-Path $Root 'MH3U_LongSwordIceborne'
    if (!(Test-Path "$pack/patch_iceborne.asm")) { throw 'The builder did not produce the graphic pack.' }
    return $pack
}
function Install-Pack([string]$pack,[string]$cemu) {
    if (!$cemu -or !(Test-Path -LiteralPath $cemu -PathType Container)) { throw 'Choose the folder containing Cemu.exe.' }
    $cemu=(Resolve-Path -LiteralPath $cemu).Path
    if (Get-Process -Name 'Cemu*' -ErrorAction SilentlyContinue | Where-Object { $_.Path -and (Split-Path $_.Path) -eq $cemu }) { throw 'Close this Cemu installation before installing the pack.' }
    $portable=Join-Path $cemu 'portable'
    $config=if (Test-Path "$portable/graphicPacks") { $portable } else { $cemu }
    $packs=Join-Path $config 'graphicPacks'
    if (!(Test-Path -LiteralPath $packs -PathType Container)) { throw 'The selected Cemu installation has no graphicPacks directory.' }
    $target=Join-Path $packs 'MH3U_LongSwordIceborne'
    if (Test-Path -LiteralPath $target) {
        $backup=Join-Path $config ("LongSword-backup-"+(Get-Date -Format yyyyMMdd-HHmmss-fff))
        Copy-Item -LiteralPath $target -Destination $backup -Recurse
    }
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    Copy-Item -LiteralPath "$pack/rules.txt","$pack/patch_iceborne.asm" -Destination $target -Force
    $settings=Join-Path $config 'settings.xml'
    if (Test-Path -LiteralPath $settings -PathType Leaf) {
        $doc=New-Object Xml.XmlDocument
        $doc.PreserveWhitespace=$true
        $doc.Load($settings)
        $entries=$doc.SelectSingleNode('/content/GraphicPack')
        if ($entries) {
            Copy-Item -LiteralPath $settings -Destination ($settings+'.longsword-backup-'+(Get-Date -Format yyyyMMdd-HHmmss-fff))
            foreach ($entry in @($entries.SelectNodes('Entry'))) {
                $path=$entry.GetAttribute('filename').Replace('\','/')
                if ($path -match '(?:^|/)MH3U_LongSword(?:World|Iceborne)/rules\.txt$') {
                    [void]$entries.RemoveChild($entry)
                }
            }
            $entry=$doc.CreateElement('Entry')
            $entry.SetAttribute('filename','graphicPacks/MH3U_LongSwordIceborne/rules.txt')
            [void]$entries.AppendChild($entry)
            $doc.Save($settings)
        }
    }
    return $target
}

if ($BuildOnly) {
    if (!$Python) { $Python=Find-Python }
    $pack = Build-Pack $Animation $Python
    if ($CemuFolder) { Install-Pack $pack $CemuFolder } else { $pack }
    return
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$form=New-Object Windows.Forms.Form
$form.Text='Long Sword Iceborne Installer'
$form.ClientSize=New-Object Drawing.Size(760,530)
$form.StartPosition='CenterScreen'
$form.FormBorderStyle='FixedDialog'
$form.MaximizeBox=$false
$form.Font=New-Object Drawing.Font('Segoe UI',10)
$form.BackColor=[Drawing.Color]::FromArgb(246,248,250)
function Add-Label([string]$text,[int]$x,[int]$y,[int]$w,[int]$h) {
    $label=New-Object Windows.Forms.Label
    $label.Text=$text; $label.SetBounds($x,$y,$w,$h)
    $form.Controls.Add($label)
    return $label
}
function Add-Box([int]$y,[string]$value) {
    $box=New-Object Windows.Forms.TextBox
    $box.SetBounds(22,$y,585,30);$box.Text=$value
    $form.Controls.Add($box);return $box
}
function Add-Button([string]$text,[int]$x,[int]$y,[int]$w,[scriptblock]$action) {
    $button=New-Object Windows.Forms.Button
    $button.Text=$text;$button.SetBounds($x,$y,$w,33)
    $button.Add_Click($action)
    $form.Controls.Add($button)
    return $button
}
$title=Add-Label 'Iceborne Long Sword for MH3U' 22 16 715 36
$title.Font=New-Object Drawing.Font('Segoe UI',19,[Drawing.FontStyle]::Bold)
[void](Add-Label 'USA v32 · Build the mod using one locally extracted World animation file.' 22 58 715 26)
[void](Add-Label '1. Monster Hunter World installation (optional if already extracted)' 22 91 715 23)
$world=Add-Box 116 (Find-World)
[void](Add-Button 'Browse...' 619 113 119 { $v=Select-Folder 'Select the World installation';if($v){$world.Text=$v} })
[void](Add-Button 'Open Chunk folder' 22 153 166 {
    $p=Join-Path $world.Text 'Chunk'
    if(Test-Path -LiteralPath $p){Start-Process explorer.exe -ArgumentList ('"'+$p+'"')}else{[Windows.Forms.MessageBox]::Show('Choose your World installation first.')}
})
[void](Add-Button 'Get MHWNoChunk' 199 153 170 { Start-Process 'https://github.com/JodoZT/MHWNoChunk/releases' })
[void](Add-Button 'Launch extractor' 380 153 170 {
    $exe=Select-File 'Choose MHWNoChunk.exe' 'MHWNoChunk|MHWNoChunk.exe|Executables|*.exe'
    if($exe){
        [Windows.Forms.MessageBox]::Show("In MHWNoChunk, enable Combine all chunks, drag in a chunk file, find hm/wp/wp03/mot/w03_00/w03_00.lmt, select it, and extract it to a folder. Then click Find extracted file here.")
        Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe)
    }
})
[void](Add-Label '2. Extracted animation file' 22 198 715 23)
$motion=Add-Box 223 ''
[void](Add-Button 'Choose file' 619 220 119 { $v=Select-File 'Select w03_00.lmt' 'Long Sword animation|w03_00.lmt';if($v){$motion.Text=$v} })
[void](Add-Button 'Find extracted file' 22 260 178 {
    $folder=Select-Folder 'Choose the folder where MHWNoChunk extracted the animation'
    if($folder){$v=Find-ExtractedMotion $folder;if($v){$motion.Text=$v}else{[Windows.Forms.MessageBox]::Show('The Long Sword animation file was not found in that folder.')}}
})
[void](Add-Label '3. Python with NumPy' 22 302 715 23)
$pythonBox=Add-Box 327 (Find-Python)
[void](Add-Button 'Browse...' 619 324 119 { $v=Select-File 'Choose Python interpreter' 'Python|python.exe;py.exe|Executables|*.exe';if($v){$pythonBox.Text=$v} })
[void](Add-Button 'Get Python' 22 365 140 { Start-Process 'https://www.python.org/downloads/windows/' })
[void](Add-Button 'Install NumPy' 174 365 140 {
    try { if(!$pythonBox.Text){throw 'Choose Python first.'};$out=& $pythonBox.Text -m pip install numpy 2>&1;if($LASTEXITCODE){throw ($out -join "`n")};[Windows.Forms.MessageBox]::Show('NumPy is ready.')}catch{[Windows.Forms.MessageBox]::Show($_.Exception.Message)}
})
[void](Add-Label '4. Cemu installation folder (leave blank to build the pack only)' 22 410 715 23)
$cemuBox=Add-Box 435 ''
[void](Add-Button 'Browse...' 619 432 119 { $v=Select-Folder 'Choose folder containing Cemu.exe and graphicPacks';if($v){$cemuBox.Text=$v} })
$go=Add-Button 'Build / Install' 535 478 203 {
    try {
        $form.Enabled=$false
        $form.Cursor=[Windows.Forms.Cursors]::WaitCursor
        $pack=Build-Pack $motion.Text $pythonBox.Text
        if($cemuBox.Text){$pack=Install-Pack $pack $cemuBox.Text}
        [Windows.Forms.MessageBox]::Show("Success. The pack is at:`n$pack`n`nIf you installed into Cemu, verify Long Sword - Iceborne Counters is enabled and the earlier Long Sword World pack is disabled.")
        Start-Process explorer.exe -ArgumentList ('"'+$pack+'"')
    }catch{[Windows.Forms.MessageBox]::Show($_.Exception.Message,'Installer error')}
    finally{$form.Enabled=$true;$form.Cursor=[Windows.Forms.Cursors]::Default}
}
$go.BackColor=[Drawing.Color]::FromArgb(33,104,82)
$go.ForeColor=[Drawing.Color]::White
$go.FlatStyle='Flat'
$form.AcceptButton=$go
if ($ValidateGui) {
    Write-Output ("GUI created successfully (" + $form.Controls.Count + " controls).")
    $form.Dispose()
    return
}
[void]$form.ShowDialog()
