# Dépannage

Demander d'abord : quoi, où, depuis quand, pour qui, et un exemple précis. Donner une hypothèse principale, le test qui la confirme, puis la correction. Ne pas lister dix causes sans les classer.

## Politique DLP qui ne se déclenche pas : dans cet ordre
1. **Délai** : politique récente ? (environ 1 h pour les appareils, jusqu'à 4 h pour Copilot)
2. **Mode et distribution** : `Get-DlpCompliancePolicy "Nom" -DistributionDetail | Format-List Mode,Enabled,DistributionStatus,DistributionResults`
3. **Portée** : utilisateur, site, groupe ; appareil **et** utilisateur ; unité administrative
4. **Détection seule** : `Test-DataClassification -TextToClassify "..."`. Aucun résultat : le SIT est en cause, pas la politique
5. **Seuils** : confiance et nombre d'occurrences de la règle comparés au résultat
6. **Fichier** : plus de 2 millions de caractères, 4 Mo pour une empreinte, image sans OCR, protégé par mot de passe
7. **Condition de partage** : le contenu a-t-il vraiment été partagé à l'externe ?
8. **Autre règle** : une règle plus prioritaire arrête le traitement
9. **Journal** : Activity Explorer ou l'audit montrent-ils la correspondance ? Si oui, c'est l'action ou la notification qui échoue

## Trop de faux positifs
Relever les éléments fautifs, puis : exiger des éléments d'appui, réduire la proximité, monter la confiance ou le nombre, exclure les gabarits et exemples publics, utiliser EDM si la valeur existe dans une base. Mesurer précision **et** rappel avant et après.

## Étiquette absente dans Office
1. Étiquette publiée à l'utilisateur, et portée « Fichiers » incluse
2. Format Open XML (le bouton n'apparaît pas pour .doc)
3. Stratégie du complément AIP activée : la désactiver
4. Version d'Office par abonnement (éditions perpétuelles non prises en charge)
5. Boîte dans Exchange Online pour Outlook
6. Délai, puis fermeture et réouverture de l'application

## Étiquetage automatique sans effet
Encore en simulation, fichier ouvert, étiquette manuelle égale ou supérieure (`CannotOverrideCurrentLabel`), PDF non activé, étiquette chiffrante avec expiration, plafond quotidien, étiquette parente choisie.

## Adobe
Lecture seule : c'est Reader, pas Pro ou Standard. Menu absent : version, `bMIPLabelling`, redémarrage. Refus sur un document : signé, certifié ou protégé par mot de passe.

## Fichier chiffré inaccessible
Vérifier dans l'ordre : droits du groupe (courriel présent), compte utilisé pour ouvrir, accès conditionnel sur le service RMS, expiration, application compatible.

## Rétention
Rien n'est supprimé : une rétention plus longue ou une mise en attente l'emporte. Politique en erreur : `Get-RetentionCompliancePolicy "Nom" -DistributionDetail`. Attendre 7 jours avant de recréer : recréer relance le délai.

## Quand ouvrir un billet chez Microsoft
Après avoir réuni : ID de politique et de règle, heure UTC, utilisateur, chemin, capture de `-DistributionDetail`, et la preuve que le SIT seul fonctionne.
