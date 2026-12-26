<#
.SYNOPSIS
  Repère les fichiers difficiles à étiqueter : signés, PDF/A, anciens formats, protégés.
.DESCRIPTION
  Lecture seule. Heuristique fondée sur la structure des fichiers : confirmer sur un échantillon.
  Dans un PDF à objets compressés, un marqueur peut échapper à la détection.
.EXAMPLE
  ./Test-LabelReadiness.ps1 -Path 'D:\Partage' -ReportPath ./preparation.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [string]$ReportPath = "./preparation-etiquetage-$(Get-Date -Format yyyyMMdd-HHmm).csv",
    [int]$MaxSizeMB = 200
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$openXml = '.docx', '.docm', '.dotx', '.dotm', '.xlsx', '.xlsm', '.xlsb', '.xltx', '.xltm', '.pptx', '.pptm', '.potx', '.potm', '.ppsx', '.ppsm'
$anciens = '.doc', '.dot', '.xls', '.xlt', '.ppt', '.pps', '.pot'
$latin1 = [Text.Encoding]::GetEncoding(28591)

$resultat = Get-ChildItem -LiteralPath $Path -File -Recurse -ErrorAction SilentlyContinue -ErrorVariable refus | ForEach-Object {
    $f = $_; $ext = $f.Extension.ToLowerInvariant(); $cas = @()
    try {
        if ($ext -in $anciens) { $cas += 'Ancien format' }
        elseif ($ext -in $openXml) {
            $s = [IO.File]::OpenRead($f.FullName)
            try { $tete = [byte[]]::new(4); $lu = $s.Read($tete, 0, 4) } finally { $s.Dispose() }
            if ($lu -eq 4 -and $tete[0] -eq 0xD0 -and $tete[1] -eq 0xCF) { $cas += 'Chiffré ou mot de passe' }
            else {
                $zip = [IO.Compression.ZipFile]::OpenRead($f.FullName)
                try { if ($zip.Entries | Where-Object FullName -like '_xmlsignatures/*') { $cas += 'Signé' } } finally { $zip.Dispose() }
            }
        }
        elseif ($ext -eq '.pdf') {
            if ($f.Length -gt $MaxSizeMB * 1MB) { $cas += 'Trop gros pour analyse' }
            else {
                $t = $latin1.GetString([IO.File]::ReadAllBytes($f.FullName))
                if (-not $t.Contains('%PDF-')) { $cas += 'Illisible' }
                if ($t -match '/ByteRange\s*\[') { $cas += 'Signé' }
                if ($t -match '/Encrypt\s') { $cas += 'Chiffré ou mot de passe' }
                if ($t -match 'pdfaid:part') { $cas += 'PDF/A' }
            }
        }
        else { $cas += 'Format hors analyse' }
    } catch { $cas += 'Illisible' }
    $action = if (-not $cas) { 'Étiquetable' }
        elseif ('Signé' -in $cas) { 'Protéger le conteneur ; étiqueter avant signature à l''avenir' }
        elseif ('Chiffré ou mot de passe' -in $cas) { 'Vérifier : déjà étiqueté ou mot de passe à retirer' }
        elseif ('Ancien format' -in $cas) { 'Convertir en Open XML, ou client Purview IP' }
        elseif ('PDF/A' -in $cas) { 'Étiquette sans chiffrement, à tester' }
        else { 'Révision manuelle' }
    [pscustomobject]@{ Fichier = $f.FullName; Extension = $ext; TailleKo = [math]::Round($f.Length / 1KB); Cas = $(if ($cas) { $cas -join ' + ' } else { 'Aucun' }); Action = $action }
}
$resultat | Export-Csv $ReportPath -NoTypeInformation -Encoding utf8
$resultat | Group-Object Cas | Sort-Object Count -Descending | Select-Object Count, Name | Format-Table -AutoSize | Out-Host
if ($refus) { Write-Warning "$($refus.Count) chemins inaccessibles, absents du rapport." }
Write-Host "Rapport : $ReportPath"
