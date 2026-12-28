# Captures d'écran

Les captures des chapitres 1 à 4 sont hébergées par GitHub (liens dans le README principal).

Captures du chapitre 7 à déposer ici, avec ces noms exacts :

| Fichier | Contenu |
|---|---|
| `07-01-ctl.png` | `hostnamectl` et `hostname -I` sur borealis-ctl |
| `07-02-cle-ctl.png` | `ssh alex@192.168.56.30 hostname` sans mot de passe |
| `07-03-ansible-version.png` | `ansible --version` |
| `07-04-ping.png` | `PLAY RECAP` du playbook 00 |
| `07-05-idempotence.png` | 2ᵉ lancement du playbook 01 avec `changed=0` |
| `07-06-ufw.png` | `sudo ufw status verbose` |
| `07-07-fail2ban.png` | `sudo fail2ban-client status sshd` |
| `07-08-verification.png` | playbook 03 tout vert |
| `07-09-test-negatif.png` | playbook 03 en échec après `chmod 0777` |
| `07-10-retour-vert.png` | playbook 03 vert après correction |

Avant d'ajouter une capture : masquer toute adresse IP publique, mot de passe ou clé privée.

Chapitres 8 et 9 :

| Fichier | Contenu |
|---|---|
| `08-01-docker-ps.png` | `sudo docker ps` sur srv02 (conteneur `healthy`) |
| `08-02-page-web.png` | la page Borealis ouverte dans le navigateur Windows (`http://192.168.56.31:8080`) |
| `08-03-inspect.png` | `docker inspect` : utilisateur 101, ReadonlyRootfs true, CapDrop [ALL] |
| `09-01-tests.png` | `./tests/run-tests.sh` avec le résultat final 0 échec |
| `09-02-lynis.png` | indices de durcissement Lynis affichés par le playbook 05 |
