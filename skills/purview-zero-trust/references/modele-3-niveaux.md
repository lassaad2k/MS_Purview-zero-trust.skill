# Modèle Zero Trust à trois niveaux

Vérifié le 2026-12-26 dans Microsoft Learn, sauf mention « choix de conception ».

## Principe
Vérifier explicitement, accorder le moindre privilège, présumer la compromission. Zero Trust ne promet pas une protection absolue : il réduit la probabilité et l'ampleur d'une fuite. Le niveau de la donnée dicte les exigences sur l'identité, l'appareil et l'application.

## Identité et appareil (Microsoft)

| Mécanisme | T1 Point de départ | T2 Entreprise | T3 Sécurité spécialisée |
|---|---|---|---|
| MFA | Risque de connexion moyen ou élevé | Faible, moyen ou élevé | Toute nouvelle session |
| Changement de mot de passe | Utilisateur à risque élevé | Idem | Idem |
| Protection d'application Intune | Oui | Oui | Oui |
| Appareil | PC conforme ou joint au domaine ; téléphones personnels permis | Conforme ou joint | Conforme ou joint |

Les politiques fondées sur le risque exigent Entra ID P2 ; l'accès conditionnel exige P1.

## Données (choix de conception, à adapter au client)

| | T1 Faible | T2 Moyen | T3 Élevé |
|---|---|---|---|
| Étiquettes | Personnel, Public, Général | Confidentiel | Hautement confidentiel |
| Chiffrement | Non | Au besoin (tous les employés) | Oui, groupe T3 seulement |
| Marquage | Aucun ou pied de page | Pied de page | En-tête, filigrane |
| Application | Manuelle ou par défaut | Recommandée, puis automatique | Automatique et manuelle |
| Site ou équipe | Privé par défaut | Privé, invités limités | Privé, sans invité, contexte d'authentification |
| DLP externe | Audit | Avertir, dérogation justifiée | Bloquer |
| DLP appareil | Audit | Avertir (USB, impression) | Bloquer |
| Copilot | Permis | Permis selon les droits | Exclure du traitement |
| Rétention | Selon le calendrier de conservation, jamais selon le niveau de confidentialité | | |

« Personnel » dans T1 signifie contenu non professionnel. Des **renseignements personnels** relèvent de T2 ou T3 : ne pas confondre les deux.

## Erreurs fréquentes des cours et blogues

| Énoncé | Correction |
|---|---|
| « Le niveau de confiance d'un SIT indique la fiabilité ou la sensibilité du document » | Il indique la **certitude de la détection** : la quantité de preuves près de l'élément principal. Faible = 65, moyen = 75, élevé = 85. |
| « Confiance faible = permissions, élevée = étiquette hautement confidentielle » | Aucun lien avec les niveaux T1 à T3. Une donnée T3 peut être détectée avec une confiance faible. La sensibilité dépend du **type** et du **volume** ; la confiance décide si l'on peut automatiser l'action. |
| « Un utilisateur voit l'étiquette seulement si une politique lui donne Lecture » | La politique d'étiquettes **publie** (voir et appliquer). Le droit d'accès vient du **chiffrement**. Les utilisateurs internes voient le nom d'une étiquette appliquée même si elle ne leur est pas publiée ; les invités et autres organisations ne la voient pas. |
| « L'utilisateur autorisé modifie la priorité » | L'administrateur ordonne les étiquettes. L'utilisateur peut seulement changer l'étiquette d'un élément. |
| « Une étiquette d'équipe protège les fichiers » | Elle règle le conteneur. Les fichiers n'en héritent pas : prévoir une étiquette par défaut de bibliothèque ou l'étiquetage automatique. |
| « Information Barriers fait partie de Communication Compliance » | Deux solutions distinctes : l'une empêche la communication, l'autre l'analyse après coup. |
| « Une seule étiquette par fichier » | Une étiquette de confidentialité **de votre organisation**, plus une étiquette de rétention. |

## Décider le niveau et l'action : deux axes

1. **Sensibilité** : quel préjudice si la donnée sort ? Donne T1, T2 ou T3.
2. **Certitude de détection** : donne le degré d'automatisation.

| | Confiance faible | Moyenne | Élevée |
|---|---|---|---|
| T2 | Auditer | Recommander l'étiquette | Étiqueter automatiquement |
| T3 | Auditer et réviser | Recommander, DLP avec avertissement | Étiqueter et bloquer |

Microsoft suggère d'associer confiance élevée et petit nombre d'occurrences (5 à 10), confiance faible et grand nombre (20 et plus).

## Étiquettes : règles de structure
- Au plus 5 étiquettes principales et 5 sous-étiquettes chacune, sinon l'adoption baisse.
- La plus restrictive en bas de la liste (priorité la plus haute).
- Les **groupes d'étiquettes** remplacent les étiquettes parentes : un groupe ne s'applique pas. Ne jamais mettre un parent comme étiquette par défaut ou automatique.
- 500 étiquettes au plus peuvent chiffrer avec des utilisateurs et droits précis.
- Droits de chiffrement : utiliser des groupes **à extension messagerie**. Les groupes de sécurité sans courriel ne sont pas pris en charge.

## Tenant hybride

| Point | Conséquence |
|---|---|
| Serveurs de fichiers et SharePoint Server | Le service infonuagique ne les voit pas : scanner Purview Information Protection et emplacement DLP « dépôts locaux » |
| Boîtes aux lettres locales | L'étiquetage intégré exige Exchange Online dans la plupart des clients Outlook |
| Appareils | Jonction hybride ou conformité Intune pour satisfaire T2 et T3 ; intégration à Purview pour le DLP d'appareil |
| Groupes T3 synchronisés | Vérifier l'attribut courriel après synchronisation, et protéger ces groupes : qui les modifie dans AD obtient l'accès T3 |
| Comptes d'administration | Comptes infonuagiques seulement, non synchronisés (choix de conception) |
| Accès au service RMS | L'accès conditionnel peut bloquer l'ouverture de fichiers chiffrés par des partenaires : tester avant T3 |

## Ordre de déploiement
1. Audit actif, rôles, licences
2. Identité et appareils (T1 partout)
3. Taxonomie d'étiquettes, publication à un pilote, sans chiffrement
4. Conteneurs (sites et équipes)
5. SIT et DLP en simulation
6. Étiquetage automatique en simulation
7. T3 : chiffrement, groupe restreint, contexte d'authentification
8. DLP d'appareil, dépôts locaux, Copilot
9. Rétention (chantier parallèle avec les archives et le juridique)
10. Insider Risk, une fois la gouvernance approuvée

Sources :
- https://learn.microsoft.com/en-us/security/zero-trust/zero-trust-identity-device-access-policies-overview
- https://learn.microsoft.com/en-us/purview/sit-sensitive-information-type-learn-about
- https://learn.microsoft.com/en-us/purview/sensitivity-labels
- https://learn.microsoft.com/en-us/purview/sensitivity-labels-teams-groups-sites
