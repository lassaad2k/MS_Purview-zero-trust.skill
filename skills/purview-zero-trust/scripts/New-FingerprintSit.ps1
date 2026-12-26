<#
.SYNOPSIS
  Valide des gabarits puis crée des SIT par empreinte. Sans -Apply, rien n'est créé.
.DESCRIPTION
  CSV : Nom,Fichier,Famille,Langue,Description. Les chemins relatifs partent du dossier du CSV.
.EXAMPLE
  ./New-FingerprintSit.ps1 -InputCsv ./gabarits.csv
  ./New-FingerprintSit.ps1 -InputCsv ./gabarits.csv -Apply
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$InputCsv,
    [ValidateRange(30, 90)][int]$Low = 40,
    [ValidateRange(30, 90)][int]$Medium = 60,
    [ValidateRange(30, 90)][int]$High = 80,
    [string]$ReportPath = "./rapport-empreintes-$(Get-Date -Format yyyyMMdd-HHmm).csv",
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if (-not ($Low -lt $Medium -and $Medium -lt $High)) { throw 'Les seuils doivent respecter Low < Medium < High.' }
if ($Apply -and -not (Get-Command New-DlpSensitiveInformationType -ErrorAction SilentlyContinue)) {
    throw "Session absente. Exécuter d'abord : Connect-IPPSSession -UserPrincipalName <compte>"
}
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Get-DocxInfo([string]$Path) {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $entree = $zip.GetEntry('word/document.xml')
        if (-not $entree) { return $null }
        $lecteur = [System.IO.StreamReader]::new($entree.Open())
        try { $xml = $lecteur.ReadToEnd() } finally { $lecteur.Dispose() }
        $texte = -join ([regex]::Matches($xml, '<w:t(?:\s[^>]*)?>([^<]*)</w:t>') | ForEach-Object { $_.Groups[1].Value })
        [pscustomobject]@{
            Longueur = $texte.Length
            Incorpore = [bool]($zip.Entries | Where-Object FullName -like 'word/embeddings/*')
        }
    } finally { $zip.Dispose() }
}

$base = Split-Path (Resolve-Path $InputCsv) -Parent
$lignes = @(Import-Csv $InputCsv -Encoding utf8)
if (-not $lignes) { throw 'Le CSV est vide.' }
$colonnes = $lignes[0].PSObject.Properties.Name
foreach ($c in 'Nom', 'Fichier') { if ($c -notin $colonnes) { throw "Colonne manquante : $c" } }

$existants = @{}
if (Get-Command Get-DlpSensitiveInformationType -ErrorAction SilentlyContinue) {
    Get-DlpSensitiveInformationType | ForEach-Object { $existants[$_.Name] = $true }
} else { Write-Warning 'Hors session : les doublons avec le tenant ne sont pas vérifiés.' }

$noms = @{}; $empreintes = @{}
$rapport = foreach ($l in $lignes) {
    $erreurs = @(); $avis = @()
    $chemin = if ([IO.Path]::IsPathRooted($l.Fichier)) { $l.Fichier } else { Join-Path $base $l.Fichier }
    if ([string]::IsNullOrWhiteSpace($l.Nom)) { $erreurs += 'Nom vide' }
    elseif ($noms.ContainsKey($l.Nom)) { $erreurs += 'Nom en double dans le CSV' }
    elseif ($existants.ContainsKey($l.Nom)) { $erreurs += 'Existe déjà dans le tenant' }
    if ($l.Nom) { $noms[$l.Nom] = $true }
    if (-not (Test-Path $chemin -PathType Leaf)) { $erreurs += 'Fichier introuvable' }
    else {
        if ((Get-Item $chemin).Length -gt 4MB) { $erreurs += 'Plus de 4 Mo' }
        $h = (Get-FileHash $chemin -Algorithm SHA256).Hash
        if ($empreintes.ContainsKey($h)) { $erreurs += "Même contenu que $($empreintes[$h])" } else { $empreintes[$h] = $l.Nom }
        if ([IO.Path]::GetExtension($chemin) -eq '.docx') {
            try {
                $info = Get-DocxInfo $chemin
                if (-not $info) { $erreurs += 'DOCX sans contenu lisible' }
                else {
                    if ($info.Longueur -lt 256) { $erreurs += "Texte trop court ($($info.Longueur) caractères, minimum 256)" }
                    if ($info.Longueur -gt 204800) { $erreurs += 'Texte trop long (maximum 204 800 caractères)' }
                    if ($info.Incorpore) { $avis += 'Documents incorporés ignorés par Purview' }
                }
            } catch { $erreurs += 'DOCX illisible (protégé ou corrompu)' }
        } else { $avis += 'Longueur du texte non vérifiée pour ce format' }
    }
    $etat = if ($erreurs) { 'Rejeté' } else { 'Valide' }
    if ($Apply -and -not $erreurs) {
        try {
            $desc = if ($l.Description) { $l.Description } else { "Empreinte : $($l.Nom)" }
            New-DlpSensitiveInformationType -Name $l.Nom -Description $desc -IsExact $false `
                -FileData ([IO.File]::ReadAllBytes((Resolve-Path $chemin))) `
                -ThresholdConfig @{ low = $Low; medium = $Medium; high = $High } | Out-Null
            $etat = 'Créé'
        } catch { $etat = 'Échec'; $erreurs += $_.Exception.Message }
    }
    [pscustomobject]@{ Nom = $l.Nom; Famille = $l.Famille; Langue = $l.Langue; Etat = $etat; Erreurs = $erreurs -join ' | '; Avis = $avis -join ' | ' }
}
if (@($rapport).Count -gt 100) { Write-Warning 'Environ 100 empreintes au maximum par tenant.' }
$rapport | Export-Csv $ReportPath -NoTypeInformation -Encoding utf8
$rapport | Format-Table -AutoSize -Wrap | Out-Host
if (-not $Apply) { Write-Host 'Essai à blanc : rien n''a été créé. Relancer avec -Apply après révision.' }
