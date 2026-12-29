# Incidents rencontrés et résolus

Méthode suivie à chaque fois : **symptôme → collecte d'informations → analyse des journaux et configurations → cause → correction → test**.

---

## INC-01 · Perte de réseau au démarrage d'OPNsense

| | |
|---|---|
| **Symptôme** | Au démarrage d'OPNsense, plusieurs VM perdent leur accès réseau et Internet. |
| **Analyse** | Les interfaces WAN et LAN du pare-feu étaient sur le même segment VirtualBox : un routeur entre deux fois le même réseau crée une architecture incohérente. |
| **Correction** | WAN sur le NAT VirtualBox, LAN sur le réseau interne Aegis (`192.168.56.0/24`), puis réaffectation des interfaces dans OPNsense. |
| **Résultat** | Connectivité rétablie pour toutes les VM, routage cohérent. |
| **Retenu** | Vérifier le « câblage virtuel » (carte réseau, mode, réseau attaché) avant de toucher à la configuration du routeur. |

## INC-02 · Zabbix ne se connecte pas à MariaDB

| | |
|---|---|
| **Symptôme** | Le serveur Zabbix ne démarre pas correctement. |
| **Analyse** | Journal : `Access denied for user 'zabbix'@'localhost' (using password: NO)` : le serveur ne transmettait aucun mot de passe à la base. |
| **Correction** | Vérification de l'utilisateur et des droits dans MariaDB, puis des paramètres de connexion (`DBPassword`) du serveur et de l'interface web Zabbix. Redémarrage des services. |
| **Résultat** | Communication avec MariaDB rétablie, Zabbix opérationnel. |
| **Retenu** | Le message d'erreur exact (`using password: NO`) indique où chercher. |

## INC-03 · Données de supervision incohérentes

| | |
|---|---|
| **Symptôme** | Hôtes ou métriques mal associés dans Zabbix. |
| **Analyse** | Noms d'hôte, adresses IP et modèles devaient correspondre exactement entre l'agent et le serveur. |
| **Correction** | Configuration des agents, puis association des modèles : `Windows by Zabbix agent` pour SRV-AEGIS-AD, `Linux by Zabbix agent` et `Nginx by Zabbix agent` pour SRV-AEGIS-WEB. |
| **Résultat** | Métriques CPU, mémoire, stockage, réseau et services remontées correctement. |

## INC-04 · Métriques NGINX indisponibles

| | |
|---|---|
| **Symptôme** | Le modèle NGINX de Zabbix ne recevait pas de données. |
| **Analyse** | Les métriques NGINX nécessitent une page `stub_status`. |
| **Correction** | Page `stub_status` configurée et **limitée aux accès locaux** (voir [`config/nginx/aegis-portal.conf`](../config/nginx/aegis-portal.conf)), testée avec `curl` avant d'être exploitée par Zabbix. |
| **Résultat** | Connexions actives, requêtes et temps de réponse supervisés, sans exposer ces informations sur le réseau. |

## INC-05 · Widgets du tableau de bord

| | |
|---|---|
| **Symptôme** | Certains widgets affichaient des valeurs brutes peu lisibles. |
| **Correction** | Sélection des éléments exprimés en pourcentage plutôt que des valeurs brutes. |
| **Résultat** | Tableau de bord lisible d'un coup d'œil. |
