# Ateliers : pratiquer le modèle à trois niveaux

## Animer
- Demander : tenant de laboratoire (jamais la production), licence, éléments hybrides disponibles, temps.
- **Un atelier à la fois.** Donner objectif, étapes, vérification, puis attendre le résultat. Ne pas dérouler tout le programme.
- Faire prédire le résultat avant l'exécution : l'écart entre prédiction et réalité est ce qui s'apprend.
- En cas d'échec, guider avec `depannage.md` avant de donner la solution.
- Suivre l'avancement : atelier, état, preuve, question ouverte.
- Données fictives seulement. Prévoir le nettoyage.

## Jeu de laboratoire
Utilisateurs : `labo.t1`, `labo.t2`, `labo.t3`, un invité. Groupes à extension messagerie : `GRP-T2-Confidentiel`, `GRP-T3-HautementConfidentiel`. Site : `Labo-ZeroTrust`. En hybride : créer `GRP-T3` dans AD et le synchroniser.

## Programme

| # | Atelier | Vérification |
|---|---|---|
| 0 | Préparer : licences, rôles, audit actif, comptes, pilote | Audit à `True` dans Exchange Online PowerShell |
| 1 | Classer 12 documents fictifs en T1, T2, T3 et justifier | Le tableau distingue sensibilité et certitude de détection |
| 2 | Accès conditionnel par niveau, en mode rapport seulement | Journal de connexion : politique évaluée pour chaque compte |
| 3 | Créer 5 étiquettes, ordre, publication au pilote | `labo.t1` voit les étiquettes prévues, bon ordre |
| 4 | Chiffrement T3 réservé au groupe | `labo.t2` refusé, `labo.t3` ouvre ; le nom de l'étiquette reste visible à l'interne |
| 5 | Étiquette de conteneur sur une équipe | Invité bloqué ; un nouveau fichier n'hérite **pas** de l'étiquette |
| 6 | SIT personnalisé et empreinte de contrat | Contrat rempli détecté en mode partiel, manqué en mode exact |
| 7 | DLP en simulation, trois règles (T1 audit, T2 avertir, T3 bloquer) | Correspondances dans Activity Explorer, aucun blocage |
| 8 | Étiquetage automatique en simulation | Fichiers prévus trouvés ; l'étiquette manuelle plus haute reste |
| 9 | Cas difficiles : PDF signé, PDF/A, .doc, mot de passe | `Test-LabelReadiness.ps1` les classe ; décision écrite pour chacun |
| 10 | Hybride : scanner en découverte sur un partage | Rapport du scanner, aucun fichier modifié |
| 11 | DLP d'appareil : USB, impression, collage dans une IA web | Événement d'audit, puis avertissement |
| 12 | Rétention : politique et étiquette en conflit | L'apprenant prédit le gagnant avec les quatre principes |
| 13 | Information Barriers et Communication Compliance | Explique quand choisir l'une ou l'autre |
| 14 | Insider Risk et eDiscovery sur un scénario de départ | Chronologie, mise en attente, export et chaîne de possession |
| 15 | Copilot : exclure T3 | Contenu T3 non résumé |
| 16 | Bilan : matrice finale, plan d'activation, nettoyage | Livrable tiré de `livrables.md` |

Parcours court (une demi-journée) : 0, 1, 3, 4, 6, 7. Les délais de propagation empêchent de tout enchaîner : préparer 3 et 7 la veille.

## Format d'un atelier
**Objectif**, **Durée et délai de propagation**, **Prérequis**, **Étapes** (portail puis PowerShell), **Prédiction**, **Vérification**, **Si ça échoue**, **Nettoyage**, **À retenir**.

## Questions d'évaluation
1. Un SIT détecte un NAS avec confiance faible. La donnée est-elle T1 ? (Non : la confiance mesure la détection, pas la sensibilité.)
2. Un fichier T3 est déplacé dans un site T1. Que se passe-t-il ? (L'étiquette et le chiffrement suivent le fichier ; les réglages du site ne changent pas.)
3. Politique A : garder 7 ans. Politique B : supprimer après 3 ans. Résultat ? (Gardé 7 ans, puis supprimé.)
4. Pourquoi l'empreinte exacte rate-t-elle un contrat signé ? (Le texte rempli diffère du gabarit.)
5. Un collègue hors du groupe T3 voit-il le nom de l'étiquette ? (Oui à l'interne ; il ne peut pas ouvrir le contenu.)
