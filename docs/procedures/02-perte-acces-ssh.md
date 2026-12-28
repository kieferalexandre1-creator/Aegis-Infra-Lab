# 02 · Perte d'accès SSH

**Garder son calme : la console VirtualBox reste toujours accessible.**

| Message côté client | Cause probable | Action |
|---|---|---|
| `Connection timed out` | VM éteinte, IP changée, UFW | Console VirtualBox → `hostname -I`, `sudo ufw status` |
| `Connection refused` | sshd arrêté ou en erreur | Console → `sudo systemctl status ssh`, `sudo sshd -t` |
| `Permission denied (publickey)` | mauvaise clé, droits de `~/.ssh`, compte hors `borealis-admin` | Console → vérifier `authorized_keys`, `chmod 700 ~/.ssh`, `chmod 600 ~/.ssh/authorized_keys`, `id alex` |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | VM recréée ou clonée | Vérifier que c'est bien la bonne VM, puis `ssh-keygen -R 192.168.56.30` sur le client |

**Diagnostic depuis la console** :
```bash
sudo sshd -t                                   # erreur de syntaxe ?
sudo journalctl -u ssh -n 50 --no-pager        # pourquoi la connexion est refusée
sudo ufw status numbered                       # SSH autorisé depuis 192.168.56.0/24 ?
sudo fail2ban-client status sshd               # mon IP est-elle bannie ?
sudo fail2ban-client set sshd unbanip 192.168.56.1
```

**Dernier recours** : restaurer l'instantané VirtualBox le plus récent, puis rejouer les playbooks.

**Retour d'expérience** : toujours garder une session ouverte quand on modifie SSH ou le pare-feu, et valider avec `sshd -t` avant de recharger.
