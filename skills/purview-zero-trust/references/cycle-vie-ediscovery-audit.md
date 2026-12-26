# Cycle de vie, eDiscovery, audit

Vérifié le 2026-12-26 dans Microsoft Learn.

## Rétention : ordre des principes
1. La rétention l'emporte sur la suppression.
2. La plus longue rétention l'emporte.
3. Pour la suppression, l'explicite l'emporte : étiquette avant politique, politique ciblée avant politique globale.
4. La plus courte suppression l'emporte.

Une mise en attente eDiscovery passe avant tout.

| | Politique | Étiquette de rétention |
|---|---|---|
| Portée | Boîte, site, Teams, Viva Engage, Copilot | Élément ou dossier |
| Suit l'élément déplacé dans le tenant | Non | Oui |
| Enregistrement, révision avant destruction, événement déclencheur | Non | Oui |

- Portée adaptative : requête réévaluée chaque jour, vise les boîtes inactives, **incompatible** avec le verrou de conservation.
- Verrou de conservation : personne ne peut ensuite désactiver ou assouplir la politique, même un administrateur. Exiger un avis juridique écrit.
- Propagation : jusqu'à 7 jours.
- SharePoint et OneDrive : 30 jours de grâce après le retrait d'une politique.
- Limites : 1 000 étiquettes ; 10 000 politiques de toutes sortes ; 1 800 pour Exchange (viser 25 par boîte, maximum 50) ; 100 sites par politique statique ; 13 politiques « tous les sites ».
- Une politique « supprimer seulement » détruit des données : la traiter comme un changement destructeur.
- La durée vient du calendrier de conservation du client, jamais du niveau T1 à T3.

## eDiscovery
- Expérience unifiée dans le portail Purview : la recherche de contenu est maintenant un dossier eDiscovery. Les guides qui parlent de « collections », de « jobs » ou du portail de conformité sont périmés.
- Base : recherche, statistiques, export, mises en attente, gestion de dossiers. Premium (E5) : jeux de révision, indexation avancée, OCR, fils de conversation, accès d'application Graph.
- Graph : `/security/cases/ediscoveryCases/{id}/searches/{id}/estimateStatistics` (et non `/estimate`).
- Chaîne de possession : consigner requête, date, opérateur, volume, empreinte SHA-256 de l'export, transfert.

Séquence : mandat écrit, dossier, membres restreints, mise en attente, recherche, statistiques, échantillon, export, journal, fermeture et levée de la mise en attente.

## Audit
- Conservation : 180 jours par défaut ; un an pour Entra ID, Exchange et SharePoint avec E5.
- Délai courant : 60 à 90 minutes, sans garantie.
- Recherche : 180 jours au plus, 10 recherches simultanées dont une seule sans filtre. Export : 50 000 lignes, ou 1 million en Premium.
- Vérifier l'activation dans **Exchange Online PowerShell** : `Get-AdminAuditLogConfig | Format-List UnifiedAuditLogIngestionEnabled`. Security & Compliance PowerShell répond toujours `False`, même si l'audit est actif.
- Pour garder plus longtemps : politique de rétention d'audit ou envoi vers Sentinel.

Sources :
- https://learn.microsoft.com/en-us/purview/retention
- https://learn.microsoft.com/en-us/purview/retention-limits
- https://learn.microsoft.com/en-us/purview/edisc
- https://learn.microsoft.com/en-us/purview/audit-search
