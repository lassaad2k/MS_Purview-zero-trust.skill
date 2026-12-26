<#
.SYNOPSIS
  Inventaire en lecture seule de la configuration Purview, avec constats.
.EXAMPLE
  Connect-IPPSSession -UserPrincipalName admin@contoso.com
  ./Get-PurviewInventory.ps1 -OutputPath ./inventaire
#>
[CmdletBinding()]
param([string]$OutputPath = "./inventaire-purview-$(Get-Date -Format yyyyMMdd-HHmm)")

$ErrorActionPreference = 'Stop'
if (-not (Get-Command Get-DlpCompliancePolicy -ErrorAction SilentlyContinue)) {
    throw "Session absente. Exécuter d'abord : Connect-IPPSSession -UserPrincipalName <compte>"
}
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$collecte = [ordered]@{
    DlpPolitiques        = { Get-DlpCompliancePolicy -DistributionDetail }
    DlpRegles            = { Get-DlpComplianceRule }
    Etiquettes           = { Get-Label }
    EtiquettesPolitiques = { Get-LabelPolicy }
    AutoEtiquetage       = { Get-AutoSensitivityLabelPolicy }
    RetentionPolitiques  = { Get-RetentionCompliancePolicy -DistributionDetail }
    RetentionEtiquettes  = { Get-ComplianceTag }
    PorteesAdaptatives   = { Get-AdaptiveScope }
    TypesSensibles       = { Get-DlpSensitiveInformationType }
}
$donnees = @{}
$constats = [System.Collections.Generic.List[object]]::new()
function Add-Constat($Gravite, $Objet, $Message) {
    $constats.Add([pscustomobject]@{ Gravite = $Gravite; Objet = $Objet; Constat = $Message })
}

$resume = foreach ($nom in $collecte.Keys) {
    try {
        $r = @(& $collecte[$nom])
        $donnees[$nom] = $r
        ConvertTo-Json -InputObject $r -Depth 6 | Set-Content (Join-Path $OutputPath "$nom.json") -Encoding utf8
        [pscustomobject]@{ Element = $nom; Nombre = $r.Count; Etat = 'Collecté' }
    } catch {
        # Un échec n'est pas un zéro : il doit rester visible.
        Add-Constat 'À vérifier' $nom "Non collecté : $($_.Exception.Message)"
        [pscustomobject]@{ Element = $nom; Nombre = $null; Etat = 'Non collecté' }
    }
}

foreach ($p in @($donnees.DlpPolitiques) + @($donnees.AutoEtiquetage)) {
    if (-not $p) { continue }
    if ("$($p.Mode)" -like 'Test*') { Add-Constat 'Info' $p.Name "En simulation ($($p.Mode)) depuis le $($p.WhenCreated)" }
    if ("$($p.Mode)" -eq 'Disable') { Add-Constat 'Info' $p.Name 'Désactivée' }
}
foreach ($p in @($donnees.DlpPolitiques) + @($donnees.RetentionPolitiques)) {
    if ($p -and $p.DistributionStatus -and "$($p.DistributionStatus)" -notin 'Success', 'Pending') {
        Add-Constat 'Élevée' $p.Name "Distribution : $($p.DistributionStatus)"
    }
}
if ($donnees.ContainsKey('DlpRegles')) {
    $n = $donnees.DlpRegles.Count
    if ($n -ge 480) { Add-Constat 'Moyenne' 'Règles DLP' "$n règles sur une limite de 600" }
    foreach ($r in $donnees.DlpRegles) { if ($r.Disabled) { Add-Constat 'Info' $r.Name 'Règle désactivée' } }
}

$resume | Export-Csv (Join-Path $OutputPath 'resume.csv') -NoTypeInformation -Encoding utf8
$constats | Export-Csv (Join-Path $OutputPath 'constats.csv') -NoTypeInformation -Encoding utf8
$resume | Format-Table -AutoSize | Out-Host
$constats | Format-Table -AutoSize -Wrap | Out-Host
Write-Host "Résultats : $OutputPath"
