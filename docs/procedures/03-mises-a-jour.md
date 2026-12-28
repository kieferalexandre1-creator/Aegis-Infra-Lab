# 03 · Mises à jour

Les correctifs de sécurité sont installés automatiquement (`unattended-upgrades`, déployé par le playbook 01). Une fois par mois, mise à jour complète :

1. Instantané VirtualBox des serveurs concernés.
2. Depuis BOREALIS-CTL :
   ```bash
   ansible borealis -m ansible.builtin.apt -a "update_cache=true upgrade=dist" --become
   ```
3. Redémarrage si un nouveau noyau a été installé :
   ```bash
   ansible borealis -m ansible.builtin.stat -a "path=/var/run/reboot-required" --become
   ansible borealis -m ansible.builtin.reboot --become        # uniquement si nécessaire
   ```
4. Contrôle après mise à jour :
   ```bash
   ansible-playbook playbooks/03-verification.yml
   ./tests/run-tests.sh
   ```
5. Noter la date et le résultat dans le journal d'exploitation.
