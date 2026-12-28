#!/usr/bin/env bash
# shellcheck disable=SC2015  # ok() et ko() renvoient toujours 0 : A && ok || ko est sûr ici
# Borealis Linux Lab - chapitre 9 : tests fonctionnels et de sécurité
# À lancer depuis BOREALIS-CTL :  ./tests/run-tests.sh
# Chaque test affiche OK ou ÉCHEC ; le code retour est le nombre d'échecs.
set -uo pipefail

SRV01=192.168.56.30
SRV02=${SRV02:-192.168.56.31}     # SRV02= ./tests/run-tests.sh pour ignorer SRV02
USER_ADMIN=alex
WEB_PORT=8080
echecs=0
tests=0

ok()    { tests=$((tests+1)); printf '  [OK]    %s\n' "$1"; }
ko()    { tests=$((tests+1)); echecs=$((echecs+1)); printf '  [ÉCHEC]  %s\n' "$1"; }
titre() { printf '\n== %s ==\n' "$1"; }

port_ouvert() { timeout 3 bash -c "</dev/tcp/$1/$2" 2>/dev/null; }

tester_ssh() {
  local h=$1
  titre "SSH sur $h"
  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$USER_ADMIN@$h" true 2>/dev/null; then
    ok "connexion par clé acceptée pour $USER_ADMIN"
  else
    ko "connexion par clé refusée pour $USER_ADMIN"
  fi
  if ssh -o BatchMode=yes -o PubkeyAuthentication=no -o PreferredAuthentications=password,keyboard-interactive \
       -o ConnectTimeout=5 "$USER_ADMIN@$h" true 2>/dev/null; then
    ko "connexion par mot de passe ACCEPTÉE (devrait être refusée)"
  else
    ok "connexion par mot de passe refusée"
  fi
  if ssh -o BatchMode=yes -o ConnectTimeout=5 "root@$h" true 2>/dev/null; then
    ko "connexion root ACCEPTÉE (devrait être refusée)"
  else
    ok "connexion root refusée"
  fi
  local eff
  eff=$(ssh -o BatchMode=yes "$USER_ADMIN@$h" sudo sshd -T 2>/dev/null)
  grep -q '^maxauthtries 3$' <<<"$eff" && ok "MaxAuthTries 3 appliqué" || ko "MaxAuthTries 3 absent"
}

tester_ports() {
  local h=$1; shift
  titre "Ports exposés sur $h (attendus : $*)"
  for p in 21 22 23 25 80 443 3306 5432 8080; do
    local attendu=non
    for a in "$@"; do [[ $a == "$p" ]] && attendu=oui; done
    if port_ouvert "$h" "$p"; then
      [[ $attendu == oui ]] && ok "port $p ouvert (attendu)" || ko "port $p ouvert alors qu'il ne devrait pas"
    else
      [[ $attendu == oui ]] && ko "port $p fermé alors qu'il devrait être ouvert" || ok "port $p fermé"
    fi
  done
}

tester_services() {
  local h=$1
  titre "Services sur $h"
  local ufw
  ufw=$(ssh -o BatchMode=yes "$USER_ADMIN@$h" 'sudo ufw status' 2>/dev/null)
  grep -q 'Status: active' <<<"$ufw" && ok "UFW actif" || ko "UFW inactif"
  ssh -o BatchMode=yes "$USER_ADMIN@$h" 'sudo fail2ban-client status sshd' >/dev/null 2>&1 \
    && ok "fail2ban surveille sshd" || ko "fail2ban ne surveille pas sshd"
}

tester_docker() {
  local h=$1
  titre "Service conteneurisé sur $h"
  local code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$h:$WEB_PORT/" || true)
  [[ $code == 200 ]] && ok "page web servie (HTTP 200)" || ko "page web injoignable (HTTP $code)"
  local info
  info=$(ssh -o BatchMode=yes "$USER_ADMIN@$h" \
    "sudo docker inspect borealis-web --format '{{.Config.User}}|{{.HostConfig.ReadonlyRootfs}}|{{.HostConfig.CapDrop}}|{{.State.Health.Status}}'" 2>/dev/null)
  IFS='|' read -r u ro caps health <<<"$info"
  [[ -n $u && $u != root && $u != 0 ]] && ok "conteneur non root (utilisateur $u)" || ko "conteneur lancé en root"
  [[ $ro == true ]] && ok "système de fichiers en lecture seule" || ko "système de fichiers modifiable"
  [[ $caps == *ALL* ]] && ok "toutes les capacités Linux retirées" || ko "capacités non retirées"
  [[ $health == healthy ]] && ok "healthcheck : healthy" || ko "healthcheck : ${health:-inconnu}"
}

echo "Borealis Linux Lab · tests du $(date '+%Y-%m-%d %H:%M') depuis $(hostname)"
tester_ssh "$SRV01";   tester_ports "$SRV01" 22;   tester_services "$SRV01"
if [[ -n $SRV02 ]]; then
  tester_ssh "$SRV02"; tester_ports "$SRV02" 22 "$WEB_PORT"; tester_services "$SRV02"; tester_docker "$SRV02"
fi

printf '\n== Résultat : %d test(s), %d échec(s) ==\n' "$tests" "$echecs"
exit "$echecs"
