# Étiquettes, client MIP, Adobe, scanner

Vérifié le 2026-12-26, sauf mention contraire.

## Quel outil étiquette quoi

| Fichier | Office intégré | Client Purview IP / PowerShell | SharePoint (service) | Acrobat |
|---|---|---|---|---|
| .docx, .xlsx, .pptx | Oui | Oui | Oui | – |
| .doc, .xls, .ppt | **Non** | Oui (sans coédition) | Documenté pour l'étiquetage automatique ; tester | – |
| PDF simple | Export depuis Office | Oui | Si la prise en charge PDF est activée | Pro et Standard |
| PDF signé numériquement | – | **Non** | À tester | Modifier le fichier invalide la signature |
| PDF/A | Export bloqué si l'étiquette chiffre | Tester | Tester | Tester |
| Protégé par mot de passe | Non | Pas de chiffrement natif | Échec possible | Non |
| Images | Non | Classification seulement | Oui par OCR (étiquetage automatique) | – |

Règles pratiques :
- **Étiqueter avant de signer.** Sinon, protéger le conteneur (site T2 ou T3) et appliquer le DLP au contenu.
- Anciens formats : convertir en Open XML, conserver l'original si le calendrier de conservation l'exige. La conversion change les métadonnées et l'empreinte cryptographique : à valider pour les enregistrements.
- Archives PDF/A : une étiquette **sans** chiffrement, ou protection du conteneur. Le chiffrement contredit l'objectif d'archivage à long terme.
- « Imprimer en PDF » retire l'étiquette et le chiffrement. Exporter plutôt.
- Outlook ne transmet pas le chiffrement aux pièces jointes PDF.
- `scripts/Test-LabelReadiness.ps1` compte ces cas avant un déploiement.

## Adobe Acrobat
- Acrobat Pro ou Standard 22.003.20258 ou plus récent : application, modification, étiquette par défaut et obligatoire, sans module externe.
- Acrobat Reader : **lecture** des PDF étiquetés ou protégés, pas d'application.
- Activation : Préférences > Sécurité > « Enable Microsoft Purview Information Protection », ou registre `bMIPLabelling` (DWORD) = 1 sous `HKLM\SOFTWARE\WOW6432Node\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown`. Ce chemin vise Acrobat 32 bits et provient de la communauté Adobe ; pour 64 bits, essayer sans `WOW6432Node` et confirmer dans la page Adobe.
- Fermer Acrobat avant de modifier le registre.

## Client Microsoft Purview Information Protection
- Contient : scanner, étiqueteur de fichiers, visionneuse, module PowerShell `PurviewInformationProtection`. Il **ne contient plus** de complément Office.
- La stratégie Office « Use the Azure Information Protection add-in » doit être désactivée ou non configurée, sinon le bouton Confidentialité disparaît.
- Chaque version est prise en charge **un an**. Ex. : 3.1.310.0 l'était jusqu'au 2026-06-30. Vérifier la version installée contre les notes de version.
- ARM64 : visionneuse et étiqueteur seulement.
- Journaux : `%localappdata%\Microsoft\MSIP`. « Reset Settings » supprime les politiques locales : reconnexion à Internet requise.
- Mise à niveau silencieuse vers 3.x : clé `AllowMajorVersionUpgrade`.

## Étiquetage automatique

| | Côté client | Côté service |
|---|---|---|
| Où | Word, Excel, PowerPoint, Outlook | SharePoint, OneDrive (au repos), Exchange (en transit) |
| Recommandation à l'utilisateur | Oui | Non |
| Simulation | Non | Oui, obligatoire |
| PDF, images | Non | Oui |
| Remplace une étiquette manuelle plus basse | Non | Si l'option est activée |

- Une étiquette manuelle de priorité supérieure n'est jamais remplacée.
- Limites : 500 000 fichiers par jour et par tenant ; 100 politiques ; simulation arrêtée au-delà de 20 millions de fichiers.
- Simulation : environ 12 h.
- SharePoint et OneDrive : une étiquette chiffrante doit avoir « Attribuer les permissions maintenant » et une expiration « Jamais ».
- Exchange : la pièce jointe est analysée, mais l'étiquette va sur le courriel. Les boîtes au repos ne sont pas couvertes.
- Une étiquette par défaut compte comme automatique : elle peut être remplacée par une plus haute.
- PowerShell : `New-AutoSensitivityLabelPolicy -Mode TestWithoutNotifications`. `Enable` est la valeur par défaut.

## Conteneurs
Portée « Groupes et sites » requise. Activer `EnableMIPLabels` dans les paramètres de groupe Entra, puis `Execute-AzureAdLabelSync`. Le réglage « appareils non gérés » n'a aucun effet sans la politique d'accès conditionnel de restrictions SharePoint.

## Chiffrement T3 : points à tester
Ouverture par un partenaire, coédition, mobile, recherche, eDiscovery, sauvegarde, applications métier, départ du propriétaire (super utilisateur RMS), Copilot (droits VIEW et EXTRACT requis).

Sources :
- https://learn.microsoft.com/en-us/purview/sensitivity-labels-office-apps
- https://learn.microsoft.com/en-us/purview/apply-sensitivity-label-automatically
- https://learn.microsoft.com/en-us/purview/information-protection-client
- https://learn.microsoft.com/en-us/troubleshoot/microsoft-365/purview/sensitivity-labels/known-issues-ip-client
- https://helpx.adobe.com/enterprise/kb/mpip-support-acrobat.html
