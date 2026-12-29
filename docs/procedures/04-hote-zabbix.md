# 04 · Ajouter un hôte dans Zabbix

1. Installer l'agent Zabbix sur la machine et renseigner `/etc/zabbix/zabbix_agent2.conf` :
   ```
   Server=192.168.56.24
   ServerActive=192.168.56.24
   Hostname=SRV-NOUVEAU          # doit être identique au nom déclaré dans Zabbix
   ```
   puis `sudo systemctl restart zabbix-agent2`.
2. OPNsense : vérifier que `SRV_ZBX` peut joindre la machine sur **10050/tcp** (ajouter son adresse à l'alias `AEGIS_SERVERS`).
3. Zabbix → **Collecte de données → Hôtes → Créer un hôte** : nom identique au `Hostname`, groupe (`Aegis - Linux Servers` ou `Aegis - Windows Servers`), interface agent avec l'IP, modèle `Linux by Zabbix agent` ou `Windows by Zabbix agent`.
4. Attendre quelques minutes : l'icône **ZBX** doit passer au vert et les **Dernières données** se remplir.

Cause n°1 d'échec : un nom d'hôte différent entre l'agent et Zabbix (voir [INC-03](../incidents.md)).
