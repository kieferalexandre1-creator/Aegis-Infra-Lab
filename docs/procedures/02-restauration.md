# 02 · Restaurer depuis la Sauvegarde Windows Server

La sauvegarde complète de SRV-AEGISAD est stockée sur le volume dédié `E:`.

**Restaurer un fichier**
1. Ouvrir **Sauvegarde Windows Server** → **Récupérer…**
2. Choisir la sauvegarde (date), puis **Fichiers et dossiers**.
3. Sélectionner l'élément, restaurer à l'**emplacement d'origine**.
4. Vérifier le contenu du fichier restauré.

**Vérifier l'état des sauvegardes**
```powershell
wbadmin get versions
wbadmin get items -version:<identifiant>
```

**Contrôle mensuel** : supprimer volontairement un fichier de test, le restaurer et le vérifier. Une sauvegarde jamais restaurée n'est pas une sauvegarde fiable.
