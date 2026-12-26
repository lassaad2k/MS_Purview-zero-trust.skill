<#
.SYNOPSIS
  Exporte toutes les pages d'Activity Explorer en JSON et CSV. Lecture seule.
.EXAMPLE
  ./Export-PurviewActivity.ps1 -Start (Get-Date).AddDays(-7) -End (Get-Date) -Activity LabelApplied
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][datetime]$Start,
    [Parameter(Mandatory)][datetime]$End,
    [string[]]$Activity,
    [string]$OutputPath = "./activite-purview-$(Get-Date -Format yyyyMMdd-HHmm)",
    [int]$MaxPages = 1000
)
$ErrorActionPreference = 'Stop'
if ($End -le $Start) { throw 'La fin doit suivre le début.' }
if (-not (Get-Command Export-ActivityExplorerData -ErrorAction SilentlyContinue)) {
    throw "Session absente. Exécuter d'abord : Connect-IPPSSession -UserPrincipalName <compte>"
}
$requete = @{ StartTime = $Start; EndTime = $End; PageSize = 5000; OutputFormat = 'Json' }
if ($Activity) { $requete.Filter1 = @('Activity') + $Activity }

$tout = [System.Collections.Generic.List[object]]::new()
$page = 0; $curseur = $null
do {
    if ($curseur) { $requete.PageCookie = $curseur }
    $r = Export-ActivityExplorerData @requete
    $page++
    if ($r.ResultData) { foreach ($e in ($r.ResultData | ConvertFrom-Json)) { $tout.Add($e) } }
    Write-Host "Page $page : $($tout.Count) enregistrements"
    if ($r.LastPage -ne $true) {
        if (-not $r.WaterMark -or $r.WaterMark -eq $curseur) { throw "Pagination interrompue à la page $page : export incomplet." }
        $curseur = $r.WaterMark
    }
} while ($r.LastPage -ne $true -and $page -lt $MaxPages)
if ($r.LastPage -ne $true) { Write-Warning "Limite de $MaxPages pages atteinte : export incomplet." }

ConvertTo-Json -InputObject $tout.ToArray() -Depth 10 | Set-Content "$OutputPath.json" -Encoding utf8
# Les enregistrements n'ont pas tous les mêmes champs : réunir toutes les colonnes.
$cols = [string[]]@($tout | ForEach-Object { $_.PSObject.Properties.Name } | Select-Object -Unique)
if ($cols) {
    $tout | ForEach-Object {
        $o = [ordered]@{}
        foreach ($c in $cols) {
            $v = $_.$c
            $o[$c] = if ($v -is [array] -or $v -is [pscustomobject]) { ConvertTo-Json -InputObject $v -Depth 6 -Compress } else { $v }
        }
        [pscustomobject]$o
    } | Export-Csv "$OutputPath.csv" -NoTypeInformation -Encoding utf8
}
Write-Host "Total : $($tout.Count). Fichiers : $OutputPath.json, .csv"
