# Purview Zero Trust, un skill pour Claude

[English below](#english)

Un skill qui aide Claude à **concevoir, déployer, scripter, dépanner, pratiquer et documenter** Microsoft Purview, selon un modèle Zero Trust à trois niveaux de données (T1, T2, T3), y compris en tenant hybride.

> Projet communautaire indépendant. Il n'est ni affilié à Microsoft, Anthropic ou Adobe, ni approuvé par eux.

## Ce qu'il couvre

- DLP, types d'information sensible, empreintes, appareils
- Étiquettes de confidentialité, client Purview Information Protection, Adobe Acrobat
- Rétention, eDiscovery, audit
- Insider Risk, Communication Compliance, Information Barriers, Copilot et IA
- 17 ateliers pratiques et des gabarits de livrables en français

## Installer

**Application Claude** : télécharger `purview-zero-trust.skill` dans la section Releases, puis l'ajouter à vos skills, si votre organisation le permet.

**Claude Code**, comme plugin (remplacer `VOTRE-COMPTE`) :

```
/plugin marketplace add VOTRE-COMPTE/purview-zero-trust-skill
/plugin install purview-zero-trust@purview-zero-trust-skill
```

**Claude Code**, à la main : copier `skills/purview-zero-trust` dans `~/.claude/skills/`.

## Essayer

- « Ma politique DLP ne détecte pas nos contrats remplis. Par où commencer ? »
- « Peut-on étiqueter des PDF signés et de vieux fichiers .doc ? »
- « Fais-moi pratiquer l'atelier 4 sur le chiffrement T3. »
- « Prépare la matrice de protection T1/T2/T3 pour un tenant hybride. »

## Scripts

| Script | Rôle | Écrit dans le tenant |
|---|---|---|
| `Get-PurviewInventory.ps1` | Inventaire et constats | Non |
| `New-FingerprintSit.ps1` | SIT par empreinte depuis un CSV | Avec `-Apply` |
| `New-DlpSimulationPolicy.ps1` | Politique DLP pilote, toujours en simulation | Avec `-Apply` |
| `Export-PurviewActivity.ps1` | Export paginé d'Activity Explorer | Non |
| `Test-LabelReadiness.ps1` | Repère les fichiers difficiles à étiqueter | Non |
| `check_purview_ps.py` | Vérifie un script Purview | Non |

Les scripts de tenant demandent le module `ExchangeOnlineManagement` et une session `Connect-IPPSSession`.

## État et limites

- Les scripts sont testés avec des commandes Purview **simulées**, pas dans un vrai tenant. Commencer en laboratoire.
- Les requêtes KQL ne sont pas vérifiées : contrôler le schéma avant usage.
- Les faits produit ont été vérifiés dans Microsoft Learn le 2026-12-26. Purview change souvent : confirmer licences, limites et préversions.
- Ce contenu n'est pas un avis juridique.

## Contribuer et licence

Voir [CONTRIBUTING.md](CONTRIBUTING.md) et [SECURITY.md](SECURITY.md). Licence [MIT](LICENSE).

---

## English

A Claude skill that helps you **design, deploy, script, troubleshoot, practise and document** Microsoft Purview, using a three-tier (T1, T2, T3) Zero Trust data model, hybrid tenants included. The reference files are in French; Claude replies in the language you write in.

**Install:** download `purview-zero-trust.skill` from Releases and add it to your skills in Claude, or use the Claude Code commands above, or copy `skills/purview-zero-trust` into `~/.claude/skills/`.

**Safety:** scripts change nothing in a tenant without `-Apply`, and the pilot DLP policy is always created in simulation mode.

**Status:** scripts are tested against mocked Purview cmdlets, not a live tenant. KQL queries are unverified. Product facts were checked against Microsoft Learn on 2026-12-26. Start in a lab.

Independent community project, not affiliated with or endorsed by Microsoft, Anthropic or Adobe.
