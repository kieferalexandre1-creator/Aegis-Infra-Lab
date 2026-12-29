# Politique de filtrage OPNsense

Principe : **tout ce qui n'est pas explicitement autorisé est refusé**. OPNsense applique la **première règle** qui correspond au trafic : l'ordre des règles compte.

## Alias

| Alias | Contenu | Rôle |
|---|---|---|
| `SRV_AD` | `192.168.56.10` | Active Directory, DNS, DHCP |
| `SRV_WEB` | `192.168.56.22` | Serveur web NGINX |
| `SRV_ZBX` | `192.168.56.24` | Supervision Zabbix |
| `AEGIS_SERVERS` | `SRV_AD`, `SRV_WEB`, `SRV_ZBX` | Ensemble des serveurs |
| `WEB_PORTS` | `80`, `443` | HTTP et HTTPS |

Un alias évite de réécrire les règles quand une adresse change : on modifie l'alias, toutes les règles suivent.

## Règles (interface LAN)

| # | Action | Source | Destination | Port | Description | État |
|---|---|---|---|---|---|---|
| 1 | ✅ pass | LAN net | `SRV_WEB` | `WEB_PORTS` | Accès au portail web | En place |
| 2 | ⛔ block | LAN net | Services | any | `USER_RULE: Block LAN to Services`, journalisée | En place, testée |
| 3 | ✅ pass | LAN net | `SRV_AD` | services AD et DNS | Authentification et résolution de noms | Prévue |
| 4 | ✅ pass | `SRV_ZBX` | `AEGIS_SERVERS` | 10050/tcp | Supervision par l'agent Zabbix | Prévue |
| 5 | ✅ pass | Utilisateurs | Internet | web | Accès Internet des postes | Prévue |
| — | ⛔ block | any | any | any | Refus par défaut | Cible |

## Validation

- **Flux autorisé** : entrées `pass` visibles dans les journaux OPNsense (capture dans le README).
- **Flux bloqué** : entrées associées à `USER_RULE: Block LAN to Services` (capture dans le README).

## Évolution prévue

Création des zones Utilisateurs, Infrastructure, Services, Supervision et Sauvegarde, avec une règle explicite par flux nécessaire :

| Source | Destination | Autorisé |
|---|---|---|
| Utilisateurs | Infrastructure (AD, DNS) | services nécessaires uniquement |
| Utilisateurs | Services (web) | 443 |
| Supervision | toutes les zones | 10050 |
| Utilisateurs | Sauvegarde | ⛔ jamais |
