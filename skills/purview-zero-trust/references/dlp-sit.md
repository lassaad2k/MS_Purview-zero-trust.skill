# DLP et types d'information sensible

Vérifié le 2026-12-26 dans Microsoft Learn, sauf « conseil de terrain ».

## Choisir le bon détecteur

| Besoin | Détecteur | Limite principale |
|---|---|---|
| Numéro au format connu | SIT intégré ou personnalisé (regex, mots-clés) | Faux positifs sans éléments d'appui |
| Valeurs exactes d'une base (clients, employés) | EDM | Table à maintenir et à téléverser |
| Formulaire ou contrat type | Empreinte | Texte original requis |
| Nature d'un document (CV, code source) | Classifieur entraînable | Boîte grise, exemples nécessaires |
| Contenu déjà étiqueté | Condition d'étiquette | Dépend de l'adoption |

## Empreintes
- Charges : Exchange, SharePoint, OneDrive, Teams, appareils (analyse avancée requise sur les appareils). L'étiquetage automatique les accepte aussi.
- Fichier analysé : 4 Mo au plus. Gabarit : 256 à 204 800 caractères extraits.
- Environ 100 empreintes par tenant (paquet de règles de 300 Ko).
- Correspondance partielle : seuils de 30 à 90 %. `IsExact` ne détecte que le texte identique : un contrat **rempli** ne correspond plus. Utiliser le mode partiel pour des gabarits à remplir.
- Non détecté : fichiers protégés par mot de passe, images seules, documents auxquels il manque du texte du gabarit, fichiers de plus de 4 Mo. Les documents incorporés au gabarit sont ignorés.
- Recréer une empreinte à partir d'un gabarit déjà utilisé n'est pas pris en charge : modifier l'existante.
- E5 requis pour créer ou modifier.

Conseils de terrain :
- Une empreinte par langue : la version anglaise ne détecte pas la française.
- Vider le gabarit de ses données et garder le texte juridique commun.
- Des gabarits d'une même famille partagent des clauses et se déclenchent ensemble. Regrouper par famille dans une même règle.
- Partir de 40/60/80, tester avec 5 contrats remplis et 5 documents voisins non visés, puis ajuster.

## Modes

| Mode | Effet |
|---|---|
| `TestWithoutNotifications` | Simulation silencieuse. Choix de départ. |
| `TestWithNotifications` | Simulation avec conseils visibles. En simulation avec conseils, une action « Bloquer » s'affiche comme « Bloquer avec dérogation » : prévenir les pilotes. |
| `Enable` | Appliqué. **C'est la valeur par défaut** : toujours préciser `-Mode`. |
| `Disable` | Arrêté |

## Limites

| Élément | Limite |
|---|---|
| Règles DLP par tenant | 600 |
| Politique, règle | 100 Ko chacune |
| Nom de politique ou de règle | 64 caractères |
| Texte analysé par fichier | 2 millions de premiers caractères |
| Niveaux d'imbrication | 3 |
| Portée Exchange | 50 groupes |
| Portée SharePoint | 100 sites |
| Portée OneDrive | 100 utilisateurs ou 50 groupes |

## Quelle règle gagne
- Exchange, SharePoint, OneDrive : la règle la plus prioritaire avec l'action la plus restrictive. Toutes les correspondances sont journalisées.
- Appareils : cumul des actions les plus restrictives. « Sans dérogation » l'emporte sur « avec dérogation ».

## Appareils
- Windows 10 1809+, Windows 11, Windows Server 2019+ (ni contrôleur de domaine ni Server Core), trois dernières versions majeures de macOS.
- Prérequis : appareils intégrés. S'ils sont déjà dans Defender for Endpoint, activer la surveillance des appareils suffit.
- L'utilisateur **et** l'appareil doivent être dans la portée.
- Images analysées seulement si l'OCR est activé. Étiquettes d'un autre tenant non reconnues.
- `Block` ou `Warn` dans `EndpointDlpRestrictions` exige `-NotifyUser`.
- Synchronisation d'environ 1 h ; groupes autorisés, 24 h.
- Protection juste-à-temps : bloque la sortie tant que l'évaluation n'est pas finie. Piloter d'abord : effet visible hors ligne. Absente de macOS.

## Passer de la simulation à l'activation (conseil de terrain)
Seuils de départ, à faire approuver par le propriétaire de la donnée :
1. Au moins 2 semaines de simulation couvrant un cycle normal (fin de mois comprise)
2. Réviser au moins 50 correspondances par règle, ou toutes s'il y en a moins
3. Précision = vrais positifs / (vrais + faux positifs). Avertir dès 80 %, bloquer dès 95 %
4. Tester aussi le rappel : déposer des documents connus et compter ceux détectés. Une simulation sans faux positif peut simplement ne rien voir.
5. Processus de dérogation et de soutien prêt avant le premier blocage
6. Activer par étapes : audit, avertissement, blocage avec dérogation, blocage

Sources :
- https://learn.microsoft.com/en-us/purview/document-fingerprinting
- https://learn.microsoft.com/en-us/purview/dlp-policy-reference
- https://learn.microsoft.com/en-us/purview/endpoint-dlp-learn-about
- https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/new-dlpcompliancepolicy
