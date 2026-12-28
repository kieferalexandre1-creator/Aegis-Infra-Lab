# 05 · Service web conteneurisé (BOREALIS-SRV02)

**État du service**
```bash
sudo docker ps --filter name=borealis-web
sudo docker inspect borealis-web --format '{{.State.Health.Status}}'
sudo docker logs --tail 50 borealis-web
curl -I http://192.168.56.31:8080/
```

**Redémarrer**
```bash
sudo docker restart borealis-web
```

**Mettre à jour l'image** (depuis BOREALIS-CTL) : le playbook recrée le conteneur avec les mêmes paramètres de sécurité.
```bash
ansible borealis_docker -m community.docker.docker_image -a "name=nginxinc/nginx-unprivileged:stable-alpine source=pull force_source=true" --become
ansible-playbook playbooks/04-docker.yml
```

**Modifier le site** : déposer les fichiers dans `/srv/borealis/web/site/` (groupe `borealis-web`). Le volume est monté en lecture seule dans le conteneur : le conteneur ne peut pas modifier le site.

**Point de vigilance** : Docker écrit ses propres règles iptables et un port publié peut contourner UFW. C'est pour cela que le port est publié uniquement sur l'IP du lab (`192.168.56.31:8080`) et non sur toutes les interfaces. À vérifier depuis une autre machine avec `./tests/run-tests.sh`.
