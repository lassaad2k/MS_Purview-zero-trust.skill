# PowerShell et KQL

## Bonne session

| Besoin | Connexion |
|---|---|
| DLP, étiquettes, rétention, SIT, Activity Explorer | `Connect-IPPSSession -UserPrincipalName ...` |
| État de l'audit, `Search-UnifiedAuditLog`, règles de transport | `Connect-ExchangeOnline -UserPrincipalName ...` |
| Fichiers locaux, scanner | Module `PurviewInformationProtection` (Windows, installé avec le client) |

Les deux premières viennent du module `ExchangeOnlineManagement`. Pour une tâche planifiée, préférer un certificat à un mot de passe.

## Pièges

| Piège | Correction |
|---|---|
| `-WhatIf` avec Security & Compliance | Ne fonctionne pas. Essai à blanc maison et `-Apply` |
| `-Mode` omis | La politique est active immédiatement |
| `Get-DlpDetailReport`, `Get-DlpDetectionsReport`, `Get-DlpSiDetectionsReport`, `Get-DlpIncidentDetailReport` | Retirées. `Export-ActivityExplorerData` |
| `Export-ActivityExplorerData` sans boucle | 100 enregistrements par défaut, 5 000 par page. Boucler sur `LastPage` avec `WaterMark` |
| `Get-AdminAuditLogConfig` dans la mauvaise session | Toujours `False` |
| Module `AzureInformationProtection` | Renommé `PurviewInformationProtection` |
| `-BlockAccess` pour Copilot | `-RestrictAccess` |
| Groupes Microsoft 365 dans `ExchangeSenderMemberOf` ou `OneDriveSharedByMemberOf` | Non pris en charge : liste de distribution ou groupe de sécurité à extension messagerie |
| `-ExchangeLocation` avec un groupe | N'accepte que `All` ; cibler avec `ExchangeSenderMemberOf` |

## Règle de script
Paramètres typés, `-Apply` pour écrire, journal horodaté, erreurs par élément sans arrêter le lot, état avant changement exporté, aucun secret, UTF-8 avec BOM.

## KQL
**Non vérifié lors de la rédaction** : les schémas varient selon les connecteurs. Exécuter d'abord `NomTable | getschema` et adapter. Ne pas présenter ces requêtes comme testées.

Defender XDR, alertes DLP :
```kusto
AlertInfo
| where Timestamp > ago(30d)
| where ServiceSource == "Microsoft Data Loss Prevention"
| summarize Alertes = dcount(AlertId) by Titre = Title, Severity, bin(Timestamp, 1d)
```
Defender XDR, correspondances de règles :
```kusto
CloudAppEvents
| where Timestamp > ago(7d)
| where ActionType == "DlpRuleMatch"
| extend Donnees = parse_json(RawEventData)
| project Timestamp, AccountDisplayName, Application, ObjectName, Donnees
```
Sentinel, activité d'étiquetage (connecteur Microsoft Purview Information Protection) :
```kusto
MicrosoftPurviewInformationProtection
| where TimeGenerated > ago(7d)
| summarize Nombre = count() by Operation, bin(TimeGenerated, 1d)
```
Résultat vide : vérifier connecteur, licence, délai, puis portée, avant de conclure qu'il n'y a pas d'activité.

Sources :
- https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/new-dlpcompliancepolicy
- https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/export-activityexplorerdata
- https://learn.microsoft.com/powershell/module/exchange/Get-DlpDetailReport
