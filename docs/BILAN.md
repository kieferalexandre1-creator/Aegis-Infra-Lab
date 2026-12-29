# Bilan d'Aegis Infra Lab · V1

![Statut](https://img.shields.io/badge/V1-Terminée-3dff9a)

## Ce qui a été construit

Une infrastructure de PME complète et virtualisée : **5 machines**, **1 domaine Active Directory**, un pare-feu en coupure, un portail web en HTTPS et une supervision centralisée.

| Brique | Réalisé |
|---|---|
| Pare-feu | OPNsense : WAN / LAN séparés, alias, règles de filtrage, journalisation |
| Identités | Domaine `aegis.local`, OU, groupes de sécurité par service, comptes créés par script PowerShell |
| Réseau | DNS (zone `aegis.local`, enregistrements A et SRV), DHCP (`.20` à `.50` avec options) |
| Postes | WIN-CLIENT01 joint au domaine, connexion avec un compte AD, 2 GPO appliquées |
| Web | NGINX sur Debian 12, portail interne, `web.aegis.local` en DNS, HTTPS avec autorité interne |
| Supervision | Zabbix 7.4 : 3 hôtes, Windows, Linux et NGINX, tableau de bord, alertes par sévérité |
| Continuité | Sauvegarde complète du contrôleur de domaine, restauration testée |

## Résultats vérifiés (captures dans le README)

| Test | Résultat |
|---|---|
| Flux autorisé vers le serveur web | ✅ entrées `pass` dans les journaux OPNsense |
| Flux interdit vers la zone Services | ✅ bloqué et journalisé (`USER_RULE: Block LAN to Services`) |
| Résolution DNS du contrôleur de domaine | ✅ |
| Enregistrements SRV Active Directory | ✅ |
| Bail DHCP reçu par le poste client | ✅ `192.168.56.20`, passerelle et suffixe DNS corrects |
| Jonction au domaine et connexion avec un compte AD | ✅ |
| GPO Panneau de configuration interdit | ✅ accès refusé sur le poste |
| GPO verrouillage après 300 s | ✅ |
| HTTPS sur `web.aegis.local` | ✅ TLS 1.3, AES-128-GCM, certificat reconnu par le navigateur |
| Disponibilité des hôtes dans Zabbix | ✅ 3 disponibles, 0 indisponible |
| Services DNS et DHCP supervisés | ✅ Running |
| Restauration d'un fichier supprimé | ✅ restauré à son emplacement d'origine |

## Incidents résolus

5 incidents documentés avec leur diagnostic : voir [incidents.md](incidents.md).

## Ce que j'ai appris

- Une infrastructure se construit par couches qui dépendent les unes des autres : sans DNS, pas d'Active Directory ; sans routage correct, pas de pare-feu utile.
- Un test n'est complet que s'il vérifie **aussi** ce qui doit être refusé (flux bloqué, GPO de restriction).
- Une sauvegarde ne compte qu'une fois sa restauration réussie.
- Les journaux (OPNsense, Zabbix, MariaDB) donnent presque toujours la piste de la cause.

## Suite

Les évolutions (segmentation en zones, VLAN, SIEM, automatisation) sont prévues dans la V2. L'automatisation Linux et les tests automatisés sont travaillés dans [Borealis Linux Lab](https://github.com/kieferalexandre1-creator/Borealis-Linux-Lab).
