# 05 · Modifier une règle OPNsense

1. **Exprimer le besoin** : qui (source) doit joindre quoi (destination), sur quel port, pourquoi.
2. Utiliser ou créer un **alias** (Pare-feu → Alias) plutôt qu'une adresse en dur.
3. Pare-feu → Règles → LAN → **Ajouter** : action `Pass`, source, destination, port, description explicite, **journalisation activée**.
4. Placer la règle **au-dessus** des règles de blocage : OPNsense applique la première règle correspondante.
5. **Appliquer**, puis tester le flux.
6. Vérifier dans **Pare-feu → Journaux → Vue en direct** : le flux voulu apparaît en `pass`, et un flux non prévu reste en `block`.
7. Mettre à jour [`docs/regles-pare-feu.md`](../regles-pare-feu.md).

Avant toute modification importante : **Système → Configuration → Sauvegardes → Télécharger la configuration**.
