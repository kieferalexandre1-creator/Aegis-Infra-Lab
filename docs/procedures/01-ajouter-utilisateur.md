# 01 · Ajouter un utilisateur

**Principe** : le compte est déclaré dans Ansible, pas créé à la main, pour rester identique sur tous les serveurs.

1. Sur BOREALIS-CTL, ouvrir `ansible/group_vars/borealis.yml`.
2. Ajouter la ligne dans `borealis_users`, avec **le groupe correspondant au besoin réel** (moindre privilège) :
   ```yaml
   - { name: dev02, groups: [borealis-dev] }
   ```
3. Vérifier à blanc puis appliquer :
   ```bash
   ansible-playbook playbooks/01-baseline.yml --check --diff
   ansible-playbook playbooks/01-baseline.yml
   ```
4. Contrôler sur le serveur : `id dev02` doit afficher `borealis-dev`.
5. Si le compte doit se connecter en SSH : l'ajouter aussi à `borealis-admin` (seul groupe autorisé par `AllowGroups`) et déposer sa clé publique dans `~dev02/.ssh/authorized_keys`.

**Départ d'un utilisateur** : `sudo usermod -L dev02` (verrouillage immédiat), puis retirer la ligne du fichier et supprimer le compte une fois ses données récupérées.
