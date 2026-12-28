# 06 · Restaurer une sauvegarde

Les archives sont dans `/var/backups/borealis/` (une par nuit, 7 conservées), chacune avec son empreinte `.sha256`.

1. Vérifier l'archive avant de restaurer :
   ```bash
   sudo /opt/borealis/scripts/backup.sh --verifier
   ls -lh /var/backups/borealis/
   ```
2. **Restaurer un seul fichier** sans toucher au reste (ex. `dev/rapport.txt`), dans un dossier temporaire :
   ```bash
   mkdir -p /tmp/restauration
   sudo tar -xzpf /var/backups/borealis/borealis-srv01-borealis-AAAAMMJJ-HHMMSS.tar.gz \
        -C /tmp/restauration srv/borealis/dev/rapport.txt
   sudo cp -a /tmp/restauration/srv/borealis/dev/rapport.txt /srv/borealis/dev/
   ```
3. **Restaurer tout `/srv/borealis`** (après un incident) :
   ```bash
   sudo mv /srv/borealis /srv/borealis.incident-$(date +%F)     # on garde l'état abîmé pour analyse
   sudo tar -xzpf /var/backups/borealis/<archive>.tar.gz --numeric-owner -C /
   ```
4. Contrôler les droits restaurés :
   ```bash
   ls -ld /srv/borealis/*          # groupes et 2770 / 2775 conservés
   ansible-playbook playbooks/03-verification.yml --limit borealis-srv01   # depuis CTL
   ```

**À retenir** : une sauvegarde n'est fiable que si sa restauration a été testée. Faire ce test une fois par mois.
