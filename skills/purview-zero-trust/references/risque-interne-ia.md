# Risque interne, communications, IA

Vérifié le 2026-12-26 dans Microsoft Learn, sauf mention contraire.

## Quelle solution pour quel besoin

| Besoin | Solution |
|---|---|
| Empêcher deux groupes de communiquer ou de partager | Information Barriers |
| Détecter des messages inappropriés ou à risque réglementaire | Communication Compliance |
| Repérer un comportement à risque (départ, exfiltration) | Insider Risk Management |
| Comprendre le contenu touché par un incident | Data Security Investigations |
| Voir l'usage de l'IA et les données exposées | DSPM |
| Bloquer une action précise | DLP |

## Insider Risk
- Prérequis : audit actif. Connecteur RH pour les modèles de départ et d'utilisateurs à risque. Defender for Endpoint pour les violations de sécurité.
- Fuites de données avec DLP comme déclencheur : la règle doit produire des incidents de gravité **High**. Low ou Medium ne génèrent aucune alerte.
- Activer les indicateurs avant de créer la politique. Premières alertes après environ 24 h ; analyse préalable jusqu'à 48 h.
- Le nom d'une politique ne peut plus être changé. Comptes invités exclus.
- Pseudonymisation active par défaut : la garder. Lever l'anonymat dans un processus documenté.
- Certains indicateurs sont facturés à l'utilisation.
- Avant tout déploiement : évaluation relative à la vie privée, avis des RH et du juridique, information des employés selon la loi applicable, séparation des rôles.

## Data Security Investigations
Analyse par IA générative (recherche vectorielle, catégorisation, examen). Facturation à l'utilisation pour le stockage et la capacité IA. L'option d'analyses proactives de DSPM actualise toutes les 24 h : **coût continu tant qu'elle est active**. S'ouvre depuis Defender XDR ou un cas Insider Risk.

## Copilot et IA
- Copilot respecte les droits existants. Le surpartage SharePoint est donc le premier risque : corriger les accès avant d'ajouter des politiques.
- Fichiers chiffrés : Copilot exige les droits VIEW et EXTRACT. Retirer EXTRACT aux T3 empêche leur utilisation.
- DLP pour Copilot : modèle **Personnalisé**, seul emplacement de la politique.

| Condition | Effet | État |
|---|---|---|
| Étiquette de confidentialité | Contenu non traité, mais peut paraître en citation | Disponible, E5 |
| SIT dans la requête | Pas de réponse | Préversion |
| SIT dans la requête | Pas de recherche web | Disponible, E5 |
| Courriel externe | Exclu | Préversion |

- SIT et étiquette : règles séparées, même politique possible. Fichiers téléversés dans la requête non analysés. Courriels antérieurs au 2025-01-01 non couverts. Délai jusqu'à 4 h.
- PowerShell : `-EnforcementPlanes @("CopilotExperiences")` avec `-Locations` ; règle avec `-RestrictAccess` et non `-BlockAccess`.
- IA grand public (navigateur) : DLP d'appareil sur le collage et le téléversement. Appareils Windows intégrés requis.
- Requêtes et réponses : audit, eDiscovery, rétention et Communication Compliance disponibles.

Sources :
- https://learn.microsoft.com/en-us/purview/insider-risk-management-configure
- https://learn.microsoft.com/en-us/purview/data-security-investigations
- https://learn.microsoft.com/en-us/purview/ai-microsoft-purview
- https://learn.microsoft.com/en-us/purview/dlp-microsoft365-copilot-location-learn-about
