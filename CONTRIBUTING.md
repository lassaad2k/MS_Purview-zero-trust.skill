# Contribuer

1. Ouvrir une issue pour une erreur ou une idée.
2. Appuyer tout fait produit (limite, licence, préversion) sur une page Microsoft Learn, et mettre à jour la date de vérification du fichier.
3. Séparer les faits documentés des conseils de terrain.
4. Tout script qui modifie un tenant fait un essai à blanc par défaut et exige `-Apply`. Une politique naît en simulation.
5. Enregistrer les `.ps1` en UTF-8 avec BOM.
6. Aucune donnée réelle : ni nom de tenant, ni GUID, ni courriel, ni document d'un client.

Avant la demande de fusion :

```
pwsh ./tests/Run-Tests.ps1
python3 tools/build_skill.py
```

Contributions are welcome in English too.
