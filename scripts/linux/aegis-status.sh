#!/usr/bin/env bash
# Aegis Infra Lab - génère la page "État des services" du portail à partir de l'état réel du serveur
# Lancé par le timer systemd aegis-status.timer (toutes les 5 minutes).
set -uo pipefail

SORTIE=${SORTIE:-/var/www/aegis/status.html}
DC_NAME=${DC_NAME:-SRV-AEGISAD.aegis.local}

etat() { if systemctl is-active --quiet "$1"; then echo '<span class="ok">actif</span>'; else echo '<span class="ko">arrêté</span>'; fi; }
esc()  { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }

hote=$(hostname | esc)
ip=$(hostname -I | awk '{print $1}')
uptime_txt=$(uptime -p | sed 's/^up //' | esc)
disque=$(df -h / | awk 'NR==2 {print $3" / "$2" ("$5")"}')
memoire=$(free -h | awk '/^Mem:/ {print $3" / "$2}')
nginx_etat=$(etat nginx)
ssh_etat=$(etat ssh)
if dns=$(getent hosts "$DC_NAME" | awk '{print $1}') && [[ -n $dns ]]; then
  dns_etat="<span class=\"ok\">$DC_NAME → $dns</span>"
else
  dns_etat="<span class=\"ko\">$DC_NAME non résolu</span>"
fi
maj=$(date '+%d/%m/%Y %H:%M:%S')

tmp=$(mktemp)
cat > "$tmp" <<HTML
<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><meta http-equiv="refresh" content="60">
<title>Aegis · État des services</title>
<style>
body{font-family:system-ui,sans-serif;background:#0f172a;color:#e2e8f0;margin:0;padding:32px}
h1{font-size:1.4rem}table{border-collapse:collapse;min-width:420px}
td{padding:8px 14px;border-bottom:1px solid #334155}td:first-child{color:#94a3b8}
.ok{color:#4ade80}.ko{color:#f87171}small{color:#64748b}
</style></head><body>
<h1>État des services · $hote</h1>
<table>
<tr><td>Nom d'hôte</td><td>$hote</td></tr>
<tr><td>Adresse IP</td><td>$ip</td></tr>
<tr><td>Uptime</td><td>$uptime_txt</td></tr>
<tr><td>Disque /</td><td>$disque</td></tr>
<tr><td>Mémoire</td><td>$memoire</td></tr>
<tr><td>Service NGINX</td><td>$nginx_etat</td></tr>
<tr><td>Service SSH</td><td>$ssh_etat</td></tr>
<tr><td>DNS Active Directory</td><td>$dns_etat</td></tr>
</table>
<p><small>Mis à jour automatiquement le $maj</small></p>
</body></html>
HTML
install -m 0644 "$tmp" "$SORTIE"
rm -f "$tmp"
