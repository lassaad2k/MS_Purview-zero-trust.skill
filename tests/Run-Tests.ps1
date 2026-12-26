# Tests sans tenant : les commandes Purview sont simulées.
$ErrorActionPreference = 'Stop'
$racine = Split-Path $PSScriptRoot -Parent
$S = Join-Path $racine 'skills/purview-zero-trust/scripts'
$T = Join-Path ([IO.Path]::GetTempPath()) "purview-tests-$([guid]::NewGuid())"
New-Item -ItemType Directory "$T/f" -Force | Out-Null
$script:echecs = 0
function Test-Cas($Nom, [bool]$Ok) { if ($Ok) { "OK     $Nom" } else { $script:echecs++; "ÉCHEC  $Nom" } }
function Test-Erreur([scriptblock]$B, $Motif) { try { & $B *> $null; $false } catch { "$_" -match $Motif } }
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
function New-Docx($Nom, $Texte, $Extra) {
    $z = [IO.Compression.ZipFile]::Open("$T/f/$Nom", 'Create')
    $w = [IO.StreamWriter]::new($z.CreateEntry('word/document.xml').Open()); $w.Write("<w:t>$Texte</w:t>"); $w.Dispose()
    if ($Extra) { $w = [IO.StreamWriter]::new($z.CreateEntry($Extra).Open()); $w.Write('x'); $w.Dispose() }
    $z.Dispose()
}
try {
    foreach ($f in Get-ChildItem $S -Filter *.ps1) {
        $e = $null; [void][Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$e)
        Test-Cas "Syntaxe $($f.Name)" ($e.Count -eq 0)
    }
    New-Docx 'ok.docx' ('Clause. ' * 60); New-Docx 'court.docx' 'court'; New-Docx 'signe.docx' ('a' * 300) '_xmlsignatures/sig1.xml'
    Set-Content "$T/f/signe.pdf" "%PDF-1.7`n/ByteRange [0 1 2 3]"; Set-Content "$T/f/arch.pdf" "%PDF-1.4`npdfaid:part"
    Set-Content "$T/f/simple.pdf" '%PDF-1.7'; Set-Content "$T/f/vieux.doc" 'x'

    & "$S/Test-LabelReadiness.ps1" -Path "$T/f" -ReportPath "$T/prep.csv" *> $null
    $c = @{}; Import-Csv "$T/prep.csv" | ForEach-Object { $c[[IO.Path]::GetFileName($_.Fichier)] = $_.Cas }
    Test-Cas 'Préparation : DOCX et PDF signés' ($c['signe.docx'] -eq 'Signé' -and $c['signe.pdf'] -eq 'Signé')
    Test-Cas 'Préparation : PDF/A, ancien format, simple' ($c['arch.pdf'] -eq 'PDF/A' -and $c['vieux.doc'] -eq 'Ancien format' -and $c['simple.pdf'] -eq 'Aucun')

    Test-Cas 'Inventaire refuse sans session' (Test-Erreur { & "$S/Get-PurviewInventory.ps1" -OutputPath "$T/i0" } 'Session absente')

    $global:crees = @()
    function global:Get-DlpSensitiveInformationType { [pscustomobject]@{ Name = 'Existant' } }
    function global:New-DlpSensitiveInformationType { param($Name, $Description, $IsExact, $FileData, $ThresholdConfig) $global:crees += "SIT:$Name" }
    'Nom,Fichier,Famille,Langue,Description', 'Bon,f/ok.docx,A,FR,', 'Court,f/court.docx,A,FR,', 'Existant,f/signe.docx,A,FR,' | Set-Content "$T/g.csv"
    & "$S/New-FingerprintSit.ps1" -InputCsv "$T/g.csv" -ReportPath "$T/r.csv" *> $null
    Test-Cas 'Empreintes : rien sans -Apply' ($global:crees.Count -eq 0)
    & "$S/New-FingerprintSit.ps1" -InputCsv "$T/g.csv" -ReportPath "$T/r.csv" -Apply *> $null
    Test-Cas 'Empreintes : seul le gabarit valide est créé' (($global:crees -join ',') -eq 'SIT:Bon')

    $global:crees = @()
    function global:Get-DlpCompliancePolicy { param([switch]$DistributionDetail) [pscustomobject]@{ Name = 'P1'; Mode = 'TestWithoutNotifications'; DistributionStatus = 'Error' } }
    function global:New-DlpCompliancePolicy { param($Name, $Comment, $Mode, $ExchangeLocation, $ExchangeSenderMemberOf, $OneDriveLocation, $OneDriveSharedByMemberOf, $TeamsLocation, $SharePointLocation) $global:crees += "POL:$Mode" }
    function global:New-DlpComplianceRule { param($Name, $Policy, $ContentContainsSensitiveInformation, $ReportSeverityLevel, $AccessScope) $global:crees += 'REGLE' }
    $a = @{ Name = 'POC'; SitName = 'Existant'; PilotGroup = 'pilote@contoso.com' }
    & "$S/New-DlpSimulationPolicy.ps1" @a *> $null
    Test-Cas 'DLP : rien sans -Apply' ($global:crees.Count -eq 0)
    & "$S/New-DlpSimulationPolicy.ps1" @a -Apply *> $null
    Test-Cas 'DLP : créée en simulation' (($global:crees -join ',') -eq 'POL:TestWithoutNotifications,REGLE')
    $a.SitName = 'Absent'
    Test-Cas 'DLP : SIT inconnu refusé' (Test-Erreur { & "$S/New-DlpSimulationPolicy.ps1" @a -Apply } 'introuvables')

    function global:Get-AutoSensitivityLabelPolicy { throw 'refus' }
    & "$S/Get-PurviewInventory.ps1" -OutputPath "$T/inv" *> $null
    $k = Import-Csv "$T/inv/constats.csv"
    Test-Cas 'Inventaire : échec de collecte et distribution signalés' ([bool]($k | Where-Object Constat -like '*refus*') -and [bool]($k | Where-Object Constat -like '*Error*'))

    $global:n = 0
    function global:Export-ActivityExplorerData { param($StartTime, $EndTime, $PageSize, $OutputFormat, $PageCookie, $Filter1) $global:n++
        [pscustomobject]@{ LastPage = ($global:n -ge 3); WaterMark = "w$global:n"; ResultData = "[{`"A`":1},{`"B`":2}]" } }
    & "$S/Export-PurviewActivity.ps1" -Start (Get-Date).AddDays(-1) -End (Get-Date) -OutputPath "$T/act" *> $null
    Test-Cas 'Activité : toutes les pages lues' (@(Import-Csv "$T/act.csv").Count -eq 6)

    $py = if (Get-Command python3 -ErrorAction SilentlyContinue) { 'python3' } else { 'python' }
    $env:PYTHONIOENCODING = 'utf-8'
    & $py "$S/check_purview_ps.py" @(Get-ChildItem $S -Filter *.ps1 | ForEach-Object FullName) *> $null
    Test-Cas 'Vérificateur : scripts fournis acceptés' ($LASTEXITCODE -eq 0)
    Set-Content "$T/mauvais.ps1" 'New-DlpCompliancePolicy -Name a -ExchangeLocation All'
    & $py "$S/check_purview_ps.py" "$T/mauvais.ps1" *> $null
    Test-Cas 'Vérificateur : -Mode absent refusé' ($LASTEXITCODE -eq 1)
} finally { Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue }
if ($script:echecs) { "$script:echecs échec(s)"; exit 1 }
'Tous les tests passent.'
exit 0
