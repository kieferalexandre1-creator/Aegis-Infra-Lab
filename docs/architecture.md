# Architecture d'Aegis Infra Lab

## Vue d'ensemble

```mermaid
flowchart TB
    NET["Internet"]
    subgraph VB["VirtualBox"]
        FW["OPNsense-FW<br/>WAN : NAT · LAN : 192.168.56.2<br/>routage · filtrage · journalisation"]
        subgraph LAN["Réseau Aegis · 192.168.56.0/24"]
            AD["SRV-AEGISAD · .10<br/>Windows Server 2022<br/>AD DS · DNS · DHCP · sauvegarde"]
            WEB["SRV-AEGIS-WEB · .22<br/>Debian 12 · NGINX HTTPS<br/>portail web.aegis.local"]
            ZBX["Zabbix server · .24<br/>Zabbix 7.4 · MariaDB"]
            CLI["WIN-CLIENT01 · DHCP .20<br/>poste du domaine"]
        end
    end
    NET <--> FW
    FW <--> LAN
    CLI -- "Kerberos · LDAP · DNS" --> AD
    CLI -- "HTTPS 443" --> WEB
    ZBX -- "agent 10050" --> AD
    ZBX -- "agent 10050" --> WEB
```

## Machines

| Machine | Noms utilisés (VM · hôte · Zabbix) | Adresse | Système | Rôles |
|---|---|---|---|---|
| Pare-feu | `OPNsense-FW` | `192.168.56.2` (LAN) | OPNsense (FreeBSD) | Routage, filtrage, NAT, journaux |
| Contrôleur de domaine | `WIN-SRV-AD01` · `SRV-AEGISAD` · `SRV-AEGIS-AD` | `192.168.56.10` | Windows Server 2022 | AD DS, DNS, DHCP, Sauvegarde Windows Server |
| Serveur web | `SRV-DEBIAN01` · `SRV-AEGIS-WEB` | `192.168.56.22` | Debian 12 | NGINX HTTPS, portail interne, page d'état |
| Supervision | `Zabbix server` | `192.168.56.24` | Debian | Zabbix 7.4, MariaDB |
| Poste client | `WIN-CLIENT01` | DHCP (`.20` à `.50`) | Windows | Poste joint au domaine |

## Plan d'adressage

| Plage | Usage |
|---|---|
| `192.168.56.2` | Passerelle (OPNsense LAN) |
| `192.168.56.10` à `.19` | Serveurs d'infrastructure |
| `192.168.56.20` à `.50` | Étendue DHCP des postes |
| `192.168.56.22` · `.24` | Serveurs de services (adresses fixes) |

Options DHCP distribuées : passerelle `192.168.56.2`, DNS `192.168.56.10`, suffixe `aegis.local`.

## Couches de sécurité

| Couche | Mesures en place |
|---|---|
| Réseau | OPNsense en coupure, règles par alias, refus de ce qui n'est pas autorisé, journalisation `pass` / `block` |
| Identités | Comptes nominatifs dans AD, groupes de sécurité par service, mot de passe temporaire à changer |
| Postes | GPO : Panneau de configuration interdit, verrouillage de session après 300 s |
| Services web | HTTPS (TLS 1.2 / 1.3), autorité interne Aegis Root CA, redirection HTTP → HTTPS, zone d'administration authentifiée, métriques `stub_status` limitées au local |
| Continuité | Sauvegarde complète du contrôleur de domaine sur un volume dédié, restauration testée |
| Visibilité | Zabbix : ressources, services DNS / DHCP, NGINX, disponibilité, alertes par sévérité |

## Cible (évolutions prévues)

Zones séparées par OPNsense : **Utilisateurs · Infrastructure · Services · Supervision · Sauvegarde**, puis VLAN, SIEM et automatisation Ansible (voir [Borealis Linux Lab](https://github.com/kieferalexandre1-creator/Borealis-Linux-Lab)).
