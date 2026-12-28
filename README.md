# Aegis Infra Lab · Infrastructure d'entreprise sécurisée

**Alexandre Kiefer** · Technicien support, systèmes & réseaux, orienté cybersécurité
📍 Savigny-sur-Orge, Île-de-France · 🔗 [Portfolio](https://kieferalexandre1-creator.github.io/) · [LinkedIn](https://www.linkedin.com/in/alexandre-kiefer-847334282/) · [GitHub](https://github.com/kieferalexandre1-creator)

[![Qualité du code](https://github.com/kieferalexandre1-creator/Aegis-Infra-Lab/actions/workflows/qualite.yml/badge.svg)](https://github.com/kieferalexandre1-creator/Aegis-Infra-Lab/actions/workflows/qualite.yml)
![Statut](https://img.shields.io/badge/V1-Terminée-3dff9a)
![VirtualBox](https://img.shields.io/badge/VirtualBox-5%20VM-183A61?logo=virtualbox&logoColor=white)
![Windows Server](https://img.shields.io/badge/Windows%20Server-2022-0078D4?logo=windows&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-12-A81D33?logo=debian&logoColor=white)
![OPNsense](https://img.shields.io/badge/OPNsense-pare--feu-D94F00?logo=opnsense&logoColor=white)
![Zabbix](https://img.shields.io/badge/Zabbix-7.4-CC2936)

> [!NOTE]
> **Aegis** reproduit l'infrastructure d'une PME, entièrement virtualisée : pare-feu OPNsense, Active Directory, DNS, DHCP, GPO, serveur web NGINX en HTTPS avec autorité de certification interne, supervision Zabbix et sauvegarde testée.
> Chaque brique est installée, configurée, **testée** puis documentée, captures à l'appui.
> La suite (automatisation Linux, Ansible, Docker, tests automatisés) est dans [Borealis Linux Lab](https://github.com/kieferalexandre1-creator/Borealis-Linux-Lab).

---

## En bref

| | |
|---|---|
| **Machines** | 5 VM : OPNsense, Windows Server 2022, Debian 12 (NGINX), Zabbix, poste Windows |
| **Domaine** | `aegis.local` · OU, groupes par service, comptes créés par script PowerShell |
| **Réseau** | `192.168.56.0/24` derrière OPNsense · DNS et DHCP sur le contrôleur de domaine |
| **Sécurité** | Filtrage par alias et journalisation, GPO, HTTPS TLS 1.3, zone d'administration authentifiée |
| **Exploitation** | Supervision Zabbix (3 hôtes), sauvegarde et restauration testées, 5 incidents résolus et documentés |

**Documents** : [Architecture](docs/architecture.md) · [Règles de pare-feu](docs/regles-pare-feu.md) · [Incidents](docs/incidents.md) · [Procédures](docs/procedures/) · [Bilan](docs/BILAN.md)

---

## Sommaire

1. [Objectifs](#objectifs)
2. [Architecture](#architecture)
3. [OPNsense · pare-feu et filtrage](#opnsense--pare-feu-et-filtrage)
4. [Windows Server 2022 et Active Directory](#windows-server-2022-et-active-directory)
5. [DNS et DHCP](#dns-et-dhcp)
6. [Poste client et GPO](#poste-client-et-gpo)
7. [Sauvegarde et restauration](#sauvegarde-et-restauration)
8. [Debian 12 et portail NGINX](#debian-12-et-portail-nginx)
9. [HTTPS et autorité de certification interne](#https-et-autorité-de-certification-interne)
10. [Supervision avec Zabbix](#supervision-avec-zabbix)
11. [Tests et validations](#tests-et-validations)
12. [Incidents résolus](#incidents-résolus)
13. [Compétences mises en pratique](#compétences-mises-en-pratique)
14. [Contenu du dépôt](#contenu-du-dépôt)
15. [Évolutions et conclusion](#évolutions-et-conclusion)

---

## Objectifs

Reproduire progressivement une infrastructure d'entreprise cohérente, sécurisée et documentée, pour :

- administrer des environnements **Windows et Linux** ;
- déployer et gérer **Active Directory** : utilisateurs, groupes, droits, **GPO** ;
- configurer **DNS** et **DHCP**, intégrer des postes au domaine ;
- segmenter le réseau et contrôler les flux avec **OPNsense** ;
- publier un service web **NGINX** en **HTTPS** ;
- superviser systèmes et services avec **Zabbix** ;
- mettre en place une **sauvegarde** et vérifier la **restauration** ;
- automatiser avec **PowerShell** et **Bash** ;
- documenter chaque configuration, test et résultat.

L'objectif n'est pas d'empiler des technologies, mais de comprendre leur rôle, de les faire fonctionner **ensemble** et de le prouver par des tests.

---

## Architecture

### Environnement technique

<img width="1536" height="1024" alt="Environnement technique et choix technologiques" src="https://github.com/user-attachments/assets/2d3db288-8ff5-40bb-ac7e-0c61f2e93d9b" />

### Architecture de l'infrastructure

<img width="1536" height="1024" alt="Architecture de l'infrastructure Aegis" src="https://github.com/user-attachments/assets/de56d94f-fa52-4a39-a197-06e905f504b8" />

| Machine | Adresse | Système | Rôles |
|---|---|---|---|
| `OPNsense-FW` | `192.168.56.2` (LAN) | OPNsense | Routage, filtrage, NAT, journaux |
| `SRV-AEGISAD` | `192.168.56.10` | Windows Server 2022 | AD DS, DNS, DHCP, sauvegarde |
| `SRV-AEGIS-WEB` | `192.168.56.22` | Debian 12 | NGINX HTTPS, portail interne |
| `Zabbix server` | `192.168.56.24` | Debian | Zabbix 7.4, MariaDB |
| `WIN-CLIENT01` | DHCP `.20` à `.50` | Windows | Poste joint au domaine |

Schéma détaillé, plan d'adressage et couches de sécurité : [docs/architecture.md](docs/architecture.md).

### Principes de sécurité appliqués

La sécurité est intégrée à chaque couche (réseau, systèmes, utilisateurs, services, supervision, sauvegarde) plutôt que machine par machine.

<img width="1448" height="1086" alt="Principes de sécurité appliqués" src="https://github.com/user-attachments/assets/a887f090-2806-4a12-861f-b3f742b2adcc" />

---

## OPNsense · pare-feu et filtrage

OPNsense est la pièce centrale du réseau : **pare-feu et routeur**, il relie les zones du lab, contrôle les flux entre elles et gère l'accès à Internet. Objectif : qu'aucune machine ne communique librement avec toutes les autres.

### Machine virtuelle

| Paramètre | Valeur |
|---|---|
| Nom de la VM | `OPNsense-FW` |
| Système | FreeBSD 64-bit |
| Ressources | 2 vCPU · 4 Go de RAM · 20 à 32 Go de disque |
| WAN | NAT VirtualBox (accès Internet via l'hôte) |
| LAN | réseau interne Aegis |

<img width="374" height="206" alt="Machine virtuelle OPNsense" src="https://github.com/user-attachments/assets/9d9e51c9-ab7a-4ed0-8270-0535b833a2c1" />

### Interface d'administration

Le tableau de bord donne l'état du système, des services, des passerelles et des interfaces LAN et WAN.

<img width="225" height="227" alt="Tableau de bord OPNsense" src="https://github.com/user-attachments/assets/c5223775-27a3-48e5-9b76-7d4370290d0c" />

### Rôle d'OPNsense dans le lab

Routage entre sous-réseaux, règles de pare-feu, filtrage entre zones, séparation postes / serveurs / services, moindre privilège, journalisation et tests de flux.

<img width="1312" height="1199" alt="Schéma du rôle d'OPNsense dans Aegis Infra Lab" src="https://github.com/user-attachments/assets/bcdf33cb-8f2e-4bcc-a655-fa13c91ad6d0" />

### Réseau en place

| Interface | Zone | Sous-réseau |
|---|---|---|
| WAN | Internet | NAT VirtualBox |
| LAN | Réseau Aegis | `192.168.56.0/24` |

OPNsense LAN `192.168.56.2` · SRV-AEGISAD `192.168.56.10` · plage DHCP `192.168.56.20` à `.50`.

Architecture cible : zones **Utilisateurs, Infrastructure, Services, Supervision, Sauvegarde** séparées par OPNsense.

<img width="1280" height="355" alt="Interfaces réseau OPNsense" src="https://github.com/user-attachments/assets/02062444-51a2-471f-95a3-b90ada471e0e" />

### Filtrage et alias

Règles fondées sur le **moindre privilège** : n'autoriser que les communications nécessaires.

<img width="1026" height="498" alt="Règles de pare-feu OPNsense" src="https://github.com/user-attachments/assets/4588ae7a-b9eb-4bd8-ad44-b2814caa520a" />

| Alias | Contenu | Rôle |
|---|---|---|
| `SRV_AD` | `192.168.56.10` | Active Directory, DNS, DHCP |
| `SRV_WEB` | `192.168.56.22` | Serveur web NGINX |
| `SRV_ZBX` | `192.168.56.24` | Supervision Zabbix |
| `AEGIS_SERVERS` | ensemble des serveurs | Regroupement |
| `WEB_PORTS` | `80`, `443` | HTTP et HTTPS |

Avec un alias, une adresse qui change ne casse plus les règles : on modifie l'alias, toutes les règles suivent.

Règle d'accès au serveur web :

```
Action      : PASS
Protocole   : IPv4 TCP
Source      : LAN net
Destination : SRV_WEB
Ports       : WEB_PORTS
```

OPNsense applique **la première règle qui correspond** : l'ordre des règles a été pris en compte. Politique complète : [docs/regles-pare-feu.md](docs/regles-pare-feu.md).

### Validation d'un flux autorisé

Les journaux montrent des entrées `pass` : le trafic légitime traverse bien le pare-feu.

<img width="377" height="209" alt="Journal OPNsense : flux autorisé" src="https://github.com/user-attachments/assets/67f81f02-2bf9-4556-93a7-224255b771ec" />

### Validation d'un flux bloqué

Trafic du LAN volontairement dirigé vers un service interdit : il est identifié, bloqué et journalisé par la règle `USER_RULE: Block LAN to Services`.

<img width="1026" height="498" alt="Journal OPNsense : flux bloqué" src="https://github.com/user-attachments/assets/5208f4c7-e05b-401b-901a-07a3a2f1c2de" />

---

## Windows Server 2022 et Active Directory

Windows Server 2022 centralise les services d'infrastructure : **Active Directory, DNS, DHCP et GPO**.

| Paramètre | Valeur |
|---|---|
| VM | `WIN-SRV-AD01` (nom d'hôte `SRV-AEGISAD`) |
| Rôle | Contrôleur de domaine `aegis.local` |
| Adresse | `192.168.56.10/24` · passerelle `192.168.56.2` · DNS `192.168.56.10` |
| Rôles installés | AD DS, DNS, DHCP, services de fichiers et de stockage |

<img width="1620" height="703" alt="Rôles installés dans le Gestionnaire de serveur" src="https://github.com/user-attachments/assets/8be086e8-0ebf-475c-8962-b8a6b95d83e0" />

Adresse fixe pour rester joignable en permanence ; la passerelle est OPNsense et le serveur utilise son propre DNS.

<img width="391" height="450" alt="Configuration réseau du contrôleur de domaine" src="https://github.com/user-attachments/assets/795167c2-74c9-4bfc-8531-274bc439dd70" />

<img width="352" height="219" alt="Domaine aegis.local" src="https://github.com/user-attachments/assets/457d874b-d863-4422-b6db-5572d74f1f49" />

### OU, groupes et utilisateurs

| Élément | Contenu |
|---|---|
| OU principale | `AEGIS-ENTREPRISE` |
| Sous-OU | `Utilisateurs`, `Groupes`, `Ordinateurs`, `Serveurs` |
| Groupes de sécurité | `Informatique`, `RH`, `Comptabilite` |
| Comptes de test | `jdupont` (Informatique), `cmartin` (RH), `tbernard` (Comptabilite) |

<img width="398" height="205" alt="Structure des unités d'organisation" src="https://github.com/user-attachments/assets/8d803896-45bc-4eb9-9832-7362b1b77d79" />

### Automatisation PowerShell

Le script [`scripts/windows/New-AegisAD.ps1`](scripts/windows/New-AegisAD.ps1) crée les OU, les groupes et les comptes, puis rattache chaque compte à son groupe. Le mot de passe temporaire est **demandé à l'exécution** (`Read-Host -AsSecureString`), jamais écrit dans le script, et doit être changé à la première connexion. Relancé, le script ne recrée pas ce qui existe déjà ; `-WhatIf` permet une simulation.

<img width="944" height="716" alt="Exécution du script PowerShell" src="https://github.com/user-attachments/assets/a4622450-8487-4978-8622-4fab1ea9f2b7" />

<img width="151" height="121" alt="Utilisateurs de test" src="https://github.com/user-attachments/assets/9ad979a4-f7ba-40dd-ad95-446b90405a0d" />

Les droits passent **par les groupes**, jamais directement par les utilisateurs : administration plus simple et moins d'erreurs.

<img width="322" height="88" alt="Groupes de sécurité" src="https://github.com/user-attachments/assets/ea069b9c-ff0a-42b1-8534-35d554f74de5" />

---

## DNS et DHCP

### DNS

Zone `aegis.local` sur SRV-AEGISAD : résolution des noms internes et localisation du contrôleur de domaine, indispensable à Active Directory.

Résolution du contrôleur de domaine depuis WIN-CLIENT01 :

<img width="295" height="59" alt="Résolution DNS du contrôleur de domaine" src="https://github.com/user-attachments/assets/654d10b7-9a78-4b70-8ea9-6624f5db2fae" />

Enregistrements SRV utilisés par Active Directory :

<img width="410" height="111" alt="Enregistrements SRV Active Directory" src="https://github.com/user-attachments/assets/fec133e4-bef1-4254-b163-fdf98c3647bc" />

### DHCP

Étendue `192.168.56.20` à `192.168.56.50` sur `192.168.56.0/24`.

<img width="472" height="236" alt="Étendue DHCP" src="https://github.com/user-attachments/assets/a51abb00-6d73-4118-b1f3-ef3cdf4a0157" />

Options distribuées : passerelle `192.168.56.2`, DNS `192.168.56.10`, suffixe `aegis.local`.

<img width="502" height="290" alt="Options de l'étendue DHCP" src="https://github.com/user-attachments/assets/74126015-0e64-4932-8b7f-f451aa326082" />

WIN-CLIENT01 reçoit `192.168.56.20`, la passerelle et le suffixe DNS :

<img width="323" height="127" alt="Configuration reçue par le poste client" src="https://github.com/user-attachments/assets/19eb264f-c8f7-4a42-8f69-5bc53d159b07" />

Le bail apparaît dans la console DHCP :

<img width="855" height="257" alt="Bail DHCP dans la console" src="https://github.com/user-attachments/assets/e1be41b5-10dc-4901-886f-0f12c6214d4c" />

---

## Poste client et GPO

### Jonction au domaine

WIN-CLIENT01 est joint à `aegis.local`, apparaît comme objet ordinateur, puis est déplacé dans l'OU dédiée pour recevoir les GPO.

<img width="403" height="149" alt="Poste dans Active Directory" src="https://github.com/user-attachments/assets/4808fda3-c574-46c1-b42f-dc68160964d7" />

<img width="327" height="62" alt="Poste dans l'OU Ordinateurs" src="https://github.com/user-attachments/assets/69e702f2-7f86-4e93-a74e-c17ff2c80a8c" />

Connexion avec un compte AD : l'authentification centralisée fonctionne.

<img width="237" height="77" alt="Connexion avec un compte du domaine" src="https://github.com/user-attachments/assets/f080706c-637d-47c3-aa68-a9f7225efbd2" />

### GPO · restriction du Panneau de configuration

GPO liée à l'OU `Utilisateurs` : accès au Panneau de configuration et aux paramètres Windows interdit.

<img width="831" height="529" alt="Paramètre de la GPO" src="https://github.com/user-attachments/assets/deb4ad0e-b452-4519-be17-e704cae84ef9" />

Sur le poste, l'ouverture est refusée : la stratégie est bien appliquée.

<img width="473" height="270" alt="Accès au Panneau de configuration refusé" src="https://github.com/user-attachments/assets/4c667ee0-a4d4-474e-a4f5-5602da3bf991" />

### GPO · verrouillage automatique

Verrouillage de session après **300 secondes** d'inactivité, contre l'accès à une session laissée ouverte.

<img width="544" height="228" alt="Paramètre de verrouillage automatique" src="https://github.com/user-attachments/assets/342be955-794a-40f3-bc9a-71451dfff933" />

<img width="510" height="401" alt="Session verrouillée automatiquement" src="https://github.com/user-attachments/assets/6b121a4e-4554-47e7-8a4e-0e9e927b417c" />

---

## Sauvegarde et restauration

Sauvegarde complète de SRV-AEGISAD avec **Sauvegarde Windows Server** : données, applications et état du système, sur un volume dédié `E:` séparé du disque système.

<img width="324" height="280" alt="Sauvegarde complète sélectionnée" src="https://github.com/user-attachments/assets/0632605e-0634-41b3-a268-564d82da34f0" />

<img width="326" height="288" alt="Destination sur le volume dédié" src="https://github.com/user-attachments/assets/b13a3fe3-393f-48a9-be47-fe0b0efcc271" />

<img width="1129" height="719" alt="Sauvegarde réussie" src="https://github.com/user-attachments/assets/52426e85-9eac-47a9-8abe-4ad184d9974f" />

### Test de restauration

Un fichier de test est créé, sauvegardé, puis supprimé. Il est récupéré depuis la dernière sauvegarde et restauré à son emplacement d'origine : **la sauvegarde est exploitable**.

<img width="367" height="289" alt="Assistant de récupération" src="https://github.com/user-attachments/assets/652dbb82-bccb-4cd9-a7e5-724b81babdb0" />

<img width="395" height="303" alt="Fichier restauré" src="https://github.com/user-attachments/assets/890fd8d9-259b-4a78-a0c2-c9acdda97908" />

---

## Debian 12 et portail NGINX

| Paramètre | Valeur |
|---|---|
| VM | `SRV-DEBIAN01` (supervisée sous le nom `SRV-AEGIS-WEB`) |
| Système | Debian 12 · 2 vCPU · 2 à 4 Go de RAM · 20 à 30 Go |
| Adresse | `192.168.56.22/24` · passerelle `192.168.56.2` · DNS `192.168.56.10` |

### NGINX

NGINX installé, activé au démarrage et vérifié avec `systemctl` (`active (running)`), puis testé depuis un poste du réseau.

<img width="598" height="395" alt="Page NGINX accessible depuis le réseau" src="https://github.com/user-attachments/assets/db39b389-d909-4613-82ac-26cba26275f8" />

### Nom interne

Enregistrement A `web.aegis.local` dans la zone AD : le portail est joignable par son nom.

<img width="371" height="263" alt="Enregistrement DNS web.aegis.local" src="https://github.com/user-attachments/assets/bd8fa447-9c24-4a80-afbd-83e3be6434e1" />

### Portail interne

La page par défaut est remplacée par un portail technique : environnement Windows, réseau et pare-feu, serveur Debian, services web, sauvegarde, documentation, sécurité et protection des données.

<img width="695" height="434" alt="Portail Aegis Internal Portal" src="https://github.com/user-attachments/assets/e5f5c5a0-f1d9-46bd-9f48-f83e79e2ad00" />

### Page d'état des services

Nom d'hôte, IP, uptime, disque, mémoire, état de NGINX et de SSH, résolution DNS AD : des valeurs **réelles**, régénérées automatiquement par un timer systemd ([`scripts/linux/aegis-status.sh`](scripts/linux/aegis-status.sh), [`config/systemd/`](config/systemd/)).

<img width="637" height="384" alt="Page d'état des services" src="https://github.com/user-attachments/assets/07855c23-0a93-44f4-ba07-c783fe9e0260" />

### Zone d'administration

Zone protégée par authentification, séparée des pages publiques ; les journaux NGINX tracent les accès et les erreurs.

<img width="236" height="199" alt="Zone d'administration authentifiée" src="https://github.com/user-attachments/assets/413b0dce-2176-4e1b-91bd-139e7d9cf380" />

### Protection des données

Section documentant les principes appliqués : minimisation, identités fictives, accès centralisés, moindre privilège, journalisation, sauvegarde, conservation limitée. Le lab n'est pas présenté comme « certifié RGPD » : il montre comment intégrer ces principes dès la conception.

<img width="956" height="461" alt="Section protection des données" src="https://github.com/user-attachments/assets/93673d25-e4f7-429c-bab8-6fbb899803a2" />

### Suivi des incidents et journal des changements

Chaque incident est documenté (problème, cause, vérifications, résolution, résultat) et chaque changement est associé à un objectif et à un état de validation.

<img width="690" height="428" alt="Suivi des incidents" src="https://github.com/user-attachments/assets/e32f0ef2-8d78-4c5c-88e3-9e0a038ecc9b" />

<img width="639" height="241" alt="Journal des changements" src="https://github.com/user-attachments/assets/9ed7cb07-7a63-42a6-b866-dd7d3bf7f9af" />

---

## HTTPS et autorité de certification interne

- Autorité interne **Aegis Root CA**, distincte du certificat serveur.
- Certificat pour `web.aegis.local` signé par cette autorité ([`scripts/linux/aegis-ca.sh`](scripts/linux/aegis-ca.sh)).
- NGINX en écoute sur 443, **redirection automatique HTTP → HTTPS** ([`config/nginx/aegis-portal.conf`](config/nginx/aegis-portal.conf)).
- Aegis Root CA ajoutée aux autorités de confiance du poste client : connexion sans avertissement.
- Connexion en **TLS 1.3**, chiffrement **AES-128-GCM**, **SHA-256**.

<img width="856" height="487" alt="Connexion HTTPS au portail" src="https://github.com/user-attachments/assets/8163c3e4-1f7e-466d-8fb8-2aee180f4fbc" />

Firefox confirme que la connexion est sécurisée et que le certificat est vérifié par l'autorité interne :

<img width="847" height="529" alt="Connexion sécurisée vérifiée par Firefox" src="https://github.com/user-attachments/assets/804ce53d-4280-4be0-8849-ec121f96d59e" />

Chaîne de confiance : certificat `web.aegis.local` signé par Aegis Root CA :

<img width="799" height="661" alt="Certificat signé par Aegis Root CA" src="https://github.com/user-attachments/assets/5280fe1e-ca86-4797-890d-1d224b373f1b" />

---

## Supervision avec Zabbix

Zabbix 7.4 centralise la surveillance : disponibilité, CPU, mémoire, stockage, réseau, services DNS et DHCP, NGINX (connexions, requêtes, temps de réponse) et alertes par sévérité.

### Hôtes supervisés

| Groupe | Hôte | Adresse | Modèles |
|---|---|---|---|
| Aegis - Windows Servers | `SRV-AEGIS-AD` | `192.168.56.10` | Windows by Zabbix agent |
| Aegis - Linux Servers | `SRV-AEGIS-WEB` | `192.168.56.22` | Linux by Zabbix agent · Nginx by Zabbix agent |
| Zabbix servers | `Zabbix server` | `192.168.56.24` | autosupervision |

Agents sur le port **10050/tcp**.

<img width="752" height="298" alt="Groupes d'hôtes Zabbix" src="https://github.com/user-attachments/assets/fbc457de-d361-425f-95c4-7a5f97a31ba9" />

<img width="845" height="417" alt="Hôtes et modèles associés" src="https://github.com/user-attachments/assets/beefa6bf-f4f0-44d0-a708-2b984bb42fcc" />

### NGINX

Métriques fournies par `stub_status`, **accessible uniquement en local** pour ne pas exposer ces informations sur le réseau.

### Services Windows

DNS et DHCP sont surveillés individuellement (`service.info["DNS",state]`) : on distingue la disponibilité de la machine de celle des services qu'elle héberge.

<img width="876" height="253" alt="État du service DNS" src="https://github.com/user-attachments/assets/dec48055-ee03-4ffb-8df6-a95d095ebbd7" />

<img width="875" height="241" alt="État du service DHCP" src="https://github.com/user-attachments/assets/359c23c5-e40f-439f-8667-f3412e10a3e1" />

### Tableau de bord « Aegis Infrastructure Monitoring »

Ressources, réseau, services, NGINX, disponibilité des hôtes et problèmes par sévérité, sur un seul écran.

<img width="884" height="385" alt="Tableau de bord Aegis Infrastructure Monitoring" src="https://github.com/user-attachments/assets/09e6c7d1-8fe5-48c3-973f-d41380e1a1c7" />

| Domaine | Métriques |
|---|---|
| CPU · mémoire · stockage | Utilisation |
| Réseau | Trafic entrant et sortant |
| Disponibilité | État des agents et des hôtes : **3 disponibles, 0 indisponible** |
| Windows | DNS, DHCP et services |
| NGINX | Connexions, requêtes, temps de réponse |
| Alertes | Désastre · Haut · Moyen · Avertissement · Information |

Pendant les tests, Zabbix a détecté de vrais événements sur SRV-AEGIS-AD (charge CPU élevée, agent temporairement indisponible, horloge désynchronisée), puis enregistré automatiquement leur résolution.

<img width="1536" height="1024" alt="Résultat de la supervision" src="https://github.com/user-attachments/assets/7dcb2400-793e-4f78-91a0-13c67787e70f" />

---

## Tests et validations

<img width="1536" height="1024" alt="Tests et validations finales" src="https://github.com/user-attachments/assets/70d1b45e-049f-4082-897a-92e8d4062081" />

Le script [`scripts/windows/Test-AegisInfra.ps1`](scripts/windows/Test-AegisInfra.ps1) rejoue les principales vérifications depuis WIN-CLIENT01 : appartenance au domaine, configuration DHCP reçue, DNS (A et SRV), ports du contrôleur de domaine, HTTPS et redirection HTTP, accès à Zabbix. Synthèse des résultats : [docs/BILAN.md](docs/BILAN.md).

---

## Incidents résolus

Démarche suivie : **symptôme → collecte d'informations → analyse des journaux et configurations → cause → correction → test**.

| Incident | Cause | Correction |
|---|---|---|
| Perte de réseau au démarrage d'OPNsense | WAN et LAN sur le même segment VirtualBox | WAN en NAT, LAN sur le réseau Aegis, réaffectation des interfaces |
| Zabbix ne joint pas MariaDB | `Access denied for user 'zabbix'@'localhost' (using password: NO)` | Utilisateur, droits et paramètres de connexion corrigés |
| Hôtes mal associés dans Zabbix | Noms d'hôte et modèles différents entre agent et serveur | Agents reconfigurés, modèles adaptés |
| Métriques NGINX absentes | Pas de page `stub_status` | Page créée, limitée au local, testée avec `curl` |
| Tableau de bord peu lisible | Valeurs brutes | Éléments en pourcentage |

Fiches détaillées : [docs/incidents.md](docs/incidents.md).

---

## Compétences mises en pratique

| Domaine | Compétences |
|---|---|
| 🪟 Windows Server | Windows Server 2022, AD DS, domaine `aegis.local`, DNS, DHCP, GPO, Sauvegarde Windows Server |
| 🐧 Linux | Debian 12, services systemd, configuration réseau, timers |
| 🌐 Web | NGINX, virtual host, redirection HTTP → HTTPS, TLS 1.2 / 1.3, authentification HTTP Basic |
| 🔐 PKI | Autorité de certification interne, signature de certificat, chaîne de confiance |
| 📊 Supervision | Zabbix server et agents, modèles, déclencheurs, tableaux de bord |
| 🔥 Sécurité réseau | OPNsense, WAN / LAN, règles, alias, filtrage, journalisation |
| 🌍 Réseau | TCP/IP, adressage IPv4, DNS, DHCP, ports, analyse des flux |
| 💻 Virtualisation | VirtualBox, interconnexion de machines virtuelles |
| ⚙️ Automatisation | PowerShell (Active Directory, tests), Bash |
| 🛠️ Dépannage | Analyse de journaux, diagnostic de services et du réseau, validation des corrections |

Le projet fait **travailler les briques ensemble** : Windows fournit l'identité et le DNS, NGINX le service web, Zabbix la visibilité et OPNsense le contrôle des flux.

---

## Contenu du dépôt

```
Aegis-Infra-Lab/
├── README.md
├── .github/workflows/qualite.yml       # contrôle qualité automatique (ShellCheck, PSScriptAnalyzer, nginx -t)
├── scripts/
│   ├── windows/
│   │   ├── New-AegisAD.ps1             # OU, groupes et comptes Active Directory
│   │   └── Test-AegisInfra.ps1         # tests de validation depuis le poste client
│   └── linux/
│       ├── aegis-ca.sh                 # autorité interne et certificat du portail
│       └── aegis-status.sh             # page d'état des services
├── config/
│   ├── nginx/aegis-portal.conf         # HTTPS, redirection, zone admin, stub_status local
│   └── systemd/                        # service et timer de la page d'état
└── docs/
    ├── architecture.md                 # schéma, machines, adressage, couches de sécurité
    ├── regles-pare-feu.md              # alias et règles OPNsense
    ├── incidents.md                    # 5 incidents : cause, correction, résultat
    ├── procedures/                     # 5 fiches d'exploitation
    └── BILAN.md                        # bilan de la V1
```

Aucune clé privée, aucun mot de passe et aucun fichier d'authentification ne sont publiés (voir `.gitignore`).

---

## Évolutions et conclusion

### V2 envisagée

- Segmentation en zones et VLAN (Utilisateurs, Infrastructure, Services, Supervision, Sauvegarde)
- Serveur de sauvegarde dédié et politique de rétention
- Automatisation Ansible (travaillée dans [Borealis](https://github.com/kieferalexandre1-creator/Borealis-Linux-Lab))
- Durcissement Windows et Linux selon des référentiels de sécurité
- Supervision d'OPNsense dans Zabbix
- Centralisation des journaux (SIEM) et scénarios de détection

Ces pistes ne font pas partie du périmètre réalisé dans la V1.

### Conclusion

Aegis reproduit, à mon échelle, l'infrastructure d'une PME : Active Directory, DNS, DHCP, GPO, web en HTTPS, supervision et pare-feu, dans un environnement virtualisé. Au-delà de l'installation, le projet m'a surtout fait travailler l'**intégration**, la **sécurisation**, la **supervision** et le **diagnostic** : rechercher la cause d'un dysfonctionnement, corriger, puis le prouver par un test.

**Aegis Infra Lab V1 · infrastructure déployée, sécurisée, supervisée et documentée ✅**
