# Livrables

Gabarits en français avec champs `[À COMPLÉTER]`. Remplir tout ce qui est connu et ne laisser que les vrais inconnus. Produire le format demandé. Ne jamais inventer un résultat de test : inscrire « non testé ».

## Document de POC
1. Sommaire : décision demandée en trois lignes
2. Objectif et critères de réussite mesurables
3. Portée : utilisateurs, charges, exclusions
4. Architecture et niveau visé (T1, T2, T3)
5. Configuration : tableau politique, règle, condition, action, mode
6. Plan de test : cas positifs, négatifs, limites
7. Résultats : correspondances, précision, rappel, incidents
8. Limites connues et risques résiduels
9. Recommandation : activer, ajuster ou arrêter
10. Annexes : scripts, retour arrière, sources datées

## Matrice de protection

| Donnée | Propriétaire | Niveau | Détecteur | Confiance, nombre | Étiquette | DLP interne | DLP externe | Appareil | Copilot | Rétention (réf. calendrier) |
|---|---|---|---|---|---|---|---|---|---|---|

## Inventaire de gabarits (empreintes)
Colonnes du CSV attendu par `New-FingerprintSit.ps1` : `Nom,Fichier,Famille,Langue,Description`

## Fiche de décision d'activation
Politique et règle ; période de simulation ; correspondances révisées ; précision ; rappel ; faux positifs restants ; effet sur les utilisateurs ; communication faite ; retour arrière ; approbateur ; date.

## Fiche de limite
Constat ; condition précise ; effet ; preuve (capture, version) ; contournement ; propriétaire ; date de réévaluation. Utile pour PDF signés, archives et anciens documents Word.

## Présentation à des décideurs
Risque et exemple concret, ce qui a été fait, résultat mesuré, limites, décision demandée. Une idée par diapositive, détails techniques en annexe.

## Cadre légal
Le demander à chaque mandat : territoire, secteur, lois sur les renseignements personnels, exigences contractuelles, calendrier de conservation, lieu d'hébergement. Relier chaque contrôle à une exigence citée par le client. Signaler que l'interprétation revient à son service juridique.
