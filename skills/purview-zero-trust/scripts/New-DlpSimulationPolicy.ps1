<#
.SYNOPSIS
  Crée une politique DLP pilote, toujours en simulation. Sans -Apply, affiche le plan.
.DESCRIPTION
  Charges : Exchange, OneDrive, Teams (groupe pilote) et SharePoint (sites).
  Les appareils et Copilot demandent leurs propres règles.
  Le groupe doit être une liste de distribution ou un groupe de sécurité à extension messagerie.
.EXAMPLE
  ./New-DlpSimulationPolicy.ps1 -Name 'POC-T3-Contrats' -SitName 'Contrat A FR','Contrat A EN' -PilotGroup pilote@contoso.com
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateLength(1, 55)][string]$Name,
    [Parameter(Mandatory)][string[]]$SitName,
    [Parameter(Mandatory)][string]$PilotGroup,
    [string[]]$SharePointSite,
    [ValidateSet('Low', 'Medium', 'High')][string]$Confidence = 'Medium',
    [ValidateRange(1, 500)][int]$MinCount = 1,
    [switch]$ExternalOnly,
    [switch]$WithTips,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if ($SharePointSite.Count -gt 100) { throw 'Maximum de 100 sites par politique.' }
$min = @{ Low = 65; Medium = 75; High = 85 }[$Confidence]

$politique = @{
    Name = $Name
    Comment = "Pilote en simulation, créé le $(Get-Date -Format yyyy-MM-dd)"
    Mode = $(if ($WithTips) { 'TestWithNotifications' } else { 'TestWithoutNotifications' })
    ExchangeLocation = 'All'
    ExchangeSenderMemberOf = $PilotGroup
    OneDriveLocation = 'All'
    OneDriveSharedByMemberOf = $PilotGroup
    TeamsLocation = $PilotGroup
}
if ($SharePointSite) { $politique.SharePointLocation = $SharePointSite }

$types = @($SitName | ForEach-Object { @{ name = $_; minconfidence = $min; maxconfidence = 100; mincount = $MinCount; maxcount = -1 } })
$regle = @{
    Name = "$Name-Regle"
    Policy = $Name
    ContentContainsSensitiveInformation = @{ operator = 'And'; groups = @(@{ operator = 'Or'; name = 'Default'; sensitivetypes = $types }) }
    ReportSeverityLevel = 'Low'
}
if ($ExternalOnly) { $regle.AccessScope = 'NotInOrganization' }

Write-Host '--- Politique ---'; $politique | ConvertTo-Json -Depth 5 | Out-Host
Write-Host '--- Règle ---'; $regle | ConvertTo-Json -Depth 8 | Out-Host
if (-not $Apply) { Write-Host 'Essai à blanc : rien n''a été créé. Relancer avec -Apply après révision.'; return }

if (-not (Get-Command New-DlpCompliancePolicy -ErrorAction SilentlyContinue)) {
    throw "Session absente. Exécuter d'abord : Connect-IPPSSession -UserPrincipalName <compte>"
}
$connus = @(Get-DlpSensitiveInformationType | ForEach-Object Name)
$inconnus = @($SitName | Where-Object { $_ -notin $connus })
if ($inconnus) { throw "SIT introuvables : $($inconnus -join ', ')" }
if (Get-DlpCompliancePolicy | Where-Object Name -eq $Name) { throw "La politique existe déjà : $Name" }

New-DlpCompliancePolicy @politique | Out-Null
try { New-DlpComplianceRule @regle | Out-Null }
catch {
    Write-Warning "La politique existe, mais sans règle. Corriger, ou retirer avec : Remove-DlpCompliancePolicy '$Name'"
    throw
}
Write-Host "Créée en simulation. Vérifier : Get-DlpCompliancePolicy '$Name' -DistributionDetail"
