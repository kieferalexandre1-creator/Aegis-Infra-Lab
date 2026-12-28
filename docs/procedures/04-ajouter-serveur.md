# 04 · Ajouter un serveur au lab

1. VirtualBox : cloner une VM Debian existante (nouvelles adresses MAC, clone intégral).
2. Console de la nouvelle VM :
   ```bash
   sudo hostnamectl set-hostname borealis-srv0X
   sudo nano /etc/network/interfaces          # nouvelle IP en 192.168.56.0/24
   sudo rm /etc/ssh/ssh_host_* && sudo dpkg-reconfigure openssh-server
   sudo systemctl restart networking ssh
   ```
3. Ajouter la clé publique de BOREALIS-CTL dans `~alex/.ssh/authorized_keys`.
4. Déclarer le serveur dans `ansible/inventory.ini`, puis :
   ```bash
   ansible-playbook playbooks/00-ping.yml --limit borealis-srv0X
   ansible-playbook playbooks/01-baseline.yml --limit borealis-srv0X
   ansible-playbook playbooks/02-ssh-ufw.yml --limit borealis-srv0X
   ansible-playbook playbooks/03-verification.yml --limit borealis-srv0X
   ```
5. Mettre à jour le tableau d'adressage du README.

Le nouveau serveur est conforme en quelques minutes, sans configuration manuelle : c'est l'intérêt d'Ansible.
